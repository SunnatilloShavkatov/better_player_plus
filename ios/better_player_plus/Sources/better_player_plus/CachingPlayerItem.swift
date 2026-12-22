//  Based on https://github.com/neekeetab/CachingPlayerItem.

import Foundation
import AVFoundation

fileprivate extension URL {

    func withScheme(_ scheme: String) -> URL? {
        var components = URLComponents(url: self, resolvingAgainstBaseURL: false)
        components?.scheme = scheme
        return components?.url
    }

}

/// All methods are called on the main thread.
protocol CachingPlayerItemDelegate: AnyObject {

    /// Is called when the media file is fully downloaded. `file` is temporary: move it to keep it.
    func playerItem(_ playerItem: CachingPlayerItem, didFinishDownloadingTo file: URL)

    /// Is called on downloading error.
    func playerItem(_ playerItem: CachingPlayerItem, downloadingFailedWith error: Error)

}

/// Plays a remote file while downloading it. The data goes to a temporary file and is read back
/// in small parts, so the size of the video does not matter for the memory use.
final class CachingPlayerItem: AVPlayerItem {

    let url: URL
    let cacheKey: String?

    /// Extension of the file in the cache, `nil` when the video can't be cached.
    var cacheFileExtension: String?

    weak var delegate: CachingPlayerItemDelegate?

    private let loader: ResourceLoader

    init(url: URL, cacheKey: String?, headers: Dictionary<NSObject,AnyObject>) {
        guard let assetUrl = url.withScheme("cachingPlayerItemScheme") else {
            fatalError("Urls without a scheme are not supported")
        }
        self.url = url
        self.cacheKey = cacheKey
        loader = ResourceLoader(url: url, headers: headers as? [String: AnyObject] ?? [:])

        let asset = AVURLAsset(url: assetUrl)
        asset.resourceLoader.setDelegate(loader, queue: loader.queue)
        super.init(asset: asset, automaticallyLoadedAssetKeys: nil)

        loader.onFinish = { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let file):
                self.delegate?.playerItem(self, didFinishDownloadingTo: file)
            case .failure(let error):
                self.delegate?.playerItem(self, downloadingFailedWith: error)
            }
        }
    }

    /// Starts the download before playback asks for it.
    func download() {
        loader.queue.async { [loader] in loader.startDownload() }
    }

    func stopDownload() {
        loader.queue.async { [loader] in loader.cancel() }
    }

    deinit {
        // The session keeps the loader alive until it is invalidated.
        loader.queue.async { [loader] in loader.cancel() }
    }

}

/// Apart from `init` and `onFinish`, everything here runs on `queue`.
private final class ResourceLoader: NSObject, AVAssetResourceLoaderDelegate, URLSessionDataDelegate {

    private static let chunkSize = 512 * 1024
    private static let chunkInterval = DispatchTimeInterval.milliseconds(10)

    let queue = DispatchQueue(label: "better_player_plus.CachingPlayerItem")

    /// Set once before the loader is used. Called on the main thread.
    var onFinish: ((Result<URL, Error>) -> Void)?

    private let url: URL
    private let headers: [String: AnyObject]
    private let file = FileManager.default.temporaryDirectory
        .appendingPathComponent("better_player_\(UUID().uuidString).download")

    private var session: URLSession?
    private var response: URLResponse?
    private var writeHandle: FileHandle?
    private var readHandle: FileHandle?
    private var downloadedBytes: Int64 = 0
    private var isDownloaded = false
    private var failure: Error?
    private var pendingRequests = [AVAssetResourceLoadingRequest]()
    private var isServeScheduled = false

    init(url: URL, headers: [String: AnyObject]) {
        self.url = url
        self.headers = headers
    }

    deinit {
        // Does nothing when the file was moved to the cache.
        try? FileManager.default.removeItem(at: file)
    }

    // MARK: Download

    func startDownload() {
        guard session == nil, failure == nil else { return }
        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        configuration.urlCache = nil
        let operationQueue = OperationQueue()
        operationQueue.maxConcurrentOperationCount = 1
        operationQueue.underlyingQueue = queue
        let session = URLSession(configuration: configuration, delegate: self, delegateQueue: operationQueue)
        self.session = session

        var request = URLRequest(url: url)
        for (name, value) in headers {
            if let value = value as? String {
                request.setValue(value, forHTTPHeaderField: name)
            }
        }
        session.dataTask(with: request).resume()
    }

    func cancel() {
        guard !isDownloaded, failure == nil else { return }
        fail(with: URLError(.cancelled), notify: false)
    }

    private func fail(with error: Error, notify: Bool = true) {
        guard failure == nil else { return }
        failure = error
        session?.invalidateAndCancel()
        pendingRequests.forEach { $0.finishLoading(with: error) }
        pendingRequests.removeAll()
        if notify {
            finish(.failure(error))
        }
    }

    private func finish(_ result: Result<URL, Error>) {
        // Holds the loader, and with it the temporary file, until the delegate has moved the file.
        DispatchQueue.main.async { self.onFinish?(result) }
    }

    // MARK: URLSession delegate

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        // An error body (403, 404, 5xx) must not be played or cached as the video.
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            completionHandler(.cancel)
            fail(with: NSError(
                domain: NSURLErrorDomain,
                code: NSURLErrorBadServerResponse,
                userInfo: [NSLocalizedDescriptionKey: "HTTP status \(httpResponse.statusCode)"]
            ))
            return
        }
        do {
            try Data().write(to: file)
            writeHandle = try FileHandle(forWritingTo: file)
            readHandle = try FileHandle(forReadingFrom: file)
        } catch {
            completionHandler(.cancel)
            fail(with: error)
            return
        }
        self.response = response
        completionHandler(.allow)
        servePendingRequests()
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        guard failure == nil else { return }
        do {
            try writeHandle?.write(contentsOf: data)
        } catch {
            // Most likely the disk is full.
            fail(with: error)
            return
        }
        downloadedBytes += Int64(data.count)
        servePendingRequests()
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard failure == nil else { return }
        if let error = error {
            fail(with: error)
            return
        }
        isDownloaded = true
        try? writeHandle?.close()
        writeHandle = nil
        session.finishTasksAndInvalidate()
        servePendingRequests()
        finish(.success(file))
    }

    // MARK: Resource loader delegate

    func resourceLoader(_ resourceLoader: AVAssetResourceLoader, shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest) -> Bool {
        guard failure == nil else { return false }
        startDownload()
        pendingRequests.append(loadingRequest)
        servePendingRequests()
        return true
    }

    func resourceLoader(_ resourceLoader: AVAssetResourceLoader, didCancel loadingRequest: AVAssetResourceLoadingRequest) {
        pendingRequests.removeAll { $0 === loadingRequest }
    }

    // MARK: Serving

    /// Gives every pending request at most one chunk. The pause before the next one lets AVPlayer
    /// cancel a request once it has buffered enough, instead of getting the whole file at once.
    private func servePendingRequests() {
        guard !isServeScheduled, let response = response else { return }
        var hasMoreData = false
        do {
            pendingRequests = try pendingRequests.filter { request in
                if let information = request.contentInformationRequest {
                    information.contentType = response.mimeType
                    information.contentLength = response.expectedContentLength
                    information.isByteRangeAccessSupported = true
                }
                guard let dataRequest = request.dataRequest else {
                    request.finishLoading()
                    return false
                }
                let end = dataRequest.requestedOffset + Int64(dataRequest.requestedLength)
                let available = min(end, downloadedBytes) - dataRequest.currentOffset
                if available > 0, let readHandle = readHandle {
                    try readHandle.seek(toOffset: UInt64(dataRequest.currentOffset))
                    let count = Int(min(available, Int64(Self.chunkSize)))
                    if let data = try readHandle.read(upToCount: count) {
                        dataRequest.respond(with: data)
                    }
                }
                if dataRequest.currentOffset >= end || (isDownloaded && dataRequest.currentOffset >= downloadedBytes) {
                    request.finishLoading()
                    return false
                }
                if dataRequest.currentOffset < downloadedBytes {
                    hasMoreData = true
                }
                return true
            }
        } catch {
            fail(with: error)
            return
        }
        if hasMoreData {
            isServeScheduled = true
            queue.asyncAfter(deadline: .now() + Self.chunkInterval) { [weak self] in
                guard let self = self else { return }
                self.isServeScheduled = false
                self.servePendingRequests()
            }
        }
    }

}
