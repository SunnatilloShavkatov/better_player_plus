import AVKit

@objc public class CacheManager: NSObject {

    // Running pre-cache downloads, so that playback can take over one that has not finished.
    private var preCacheItems = [String: CachingPlayerItem]()

    private var maxCacheSize: UInt64 = 100 * 1024 * 1024

    // Created on first use, so that the first configured cache size applies.
    private lazy var storage = VideoFileStorage(maxSize: maxCacheSize)

    ///Setups cache server for HLS streams
    @available(*, deprecated, message: "No setup is required for iOS HLS playback.")
    @objc public func setup(){
        // Intentionally left blank. HLS playback is routed directly through AVURLAsset
        // to keep compatibility with modern fMP4/CMAF playlists.
    }
    
    @objc public func setMaxCacheSize(_ maxCacheSize: NSNumber?){
        if let maxCacheSize = maxCacheSize {
            self.maxCacheSize = maxCacheSize.uint64Value
        }
    }

    // MARK: - Logic
    @objc public func preCacheURL(_ url: URL, cacheKey: String?, videoExtension: String?, withHeaders headers: Dictionary<NSObject,AnyObject>) {
        let key = cacheKey ?? url.absoluteString
        // Nothing to do when the item is already being downloaded or is cached.
        guard url.scheme != nil, preCacheItems[key] == nil,
              cachedFile(for: url, key: key, videoExtension: videoExtension) == nil else { return }
        let item = makeCachingPlayerItem(url, key: key, videoExtension: videoExtension, headers: headers)
        preCacheItems[key] = item
        item.download()
    }

    @objc public func stopPreCache(_ url: URL, cacheKey: String?){
        preCacheItems.removeValue(forKey: cacheKey ?? url.absoluteString)?.stopDownload()
    }

    ///Gets caching player item for normal playback.
    @objc public func getCachingPlayerItemForNormalPlayback(_ url: URL, cacheKey: String?, videoExtension: String?, headers: Dictionary<NSObject,AnyObject>) -> AVPlayerItem? {
        let mimeTypeResult = getMimeType(url:url, explicitVideoExtension: videoExtension)
        if (mimeTypeResult.1 == "application/vnd.apple.mpegurl"){
            var httpHeaders = [String: String]()
            headers.forEach { key, value in
                let convertedKey: String? = key as? String
                let convertedValue: String? = (value as? String)
                    ?? (value as? NSNumber).map { $0.stringValue }
                if let convertedKey = convertedKey, let convertedValue = convertedValue {
                    httpHeaders[convertedKey] = convertedValue
                }
            }
            let playerItem = AVPlayerItem(asset: AVURLAsset(url: url, options: ["AVURLAssetHTTPHeaderFieldsKey": httpHeaders]))
            return playerItem
        } else {
            return getCachingPlayerItem(url, cacheKey: cacheKey, videoExtension: videoExtension, headers: headers)
        }
    }
    

    // Get a player item that plays the cached file, or downloads the video to the cache while playing.
    private func getCachingPlayerItem(_ url: URL, cacheKey: String?, videoExtension: String?, headers: Dictionary<NSObject,AnyObject>) -> AVPlayerItem? {
        // CachingPlayerItem needs a scheme to rewrite; without one the caller falls back to AVPlayerItem.
        guard url.scheme != nil else { return nil }
        let key = cacheKey ?? url.absoluteString
        if let item = preCacheItems.removeValue(forKey: key) {
            return item
        }
        if let file = cachedFile(for: url, key: key, videoExtension: videoExtension) {
            // AVPlayer reads a local file in parts, so it never has to fit in memory.
            return AVPlayerItem(url: file)
        }
        return makeCachingPlayerItem(url, key: key, videoExtension: videoExtension, headers: headers)
    }

    private func makeCachingPlayerItem(_ url: URL, key: String, videoExtension: String?, headers: Dictionary<NSObject,AnyObject>) -> CachingPlayerItem {
        let item = CachingPlayerItem(url: url, cacheKey: key, headers: headers)
        item.cacheFileExtension = cacheFileExtension(for: url, videoExtension: videoExtension)
        item.delegate = self
        return item
    }

    private func cachedFile(for url: URL, key: String, videoExtension: String?) -> URL? {
        guard let fileExtension = cacheFileExtension(for: url, videoExtension: videoExtension) else { return nil }
        return storage.file(forKey: key, fileExtension: fileExtension)
    }

    // AVPlayer recognizes a local file by its extension, so a video of unknown type is not cached.
    private func cacheFileExtension(for url: URL, videoExtension: String?) -> String? {
        let mimeTypeResult = getMimeType(url: url, explicitVideoExtension: videoExtension)
        return mimeTypeResult.1.isEmpty ? nil : mimeTypeResult.0
    }

    // Remove all objects
    @objc public func clearCache(){
        storage.removeAll()
        preCacheItems.values.forEach { $0.stopDownload() }
        preCacheItems.removeAll()
    }

    private func getMimeType(url: URL, explicitVideoExtension: String?) -> (String,String){
        var videoExtension = url.pathExtension
        if (explicitVideoExtension != nil){
            videoExtension = explicitVideoExtension!
        }
        var mimeType = ""
        switch (videoExtension){
        case "m3u":
            mimeType = "application/vnd.apple.mpegurl"
        case "m3u8":
            mimeType = "application/vnd.apple.mpegurl"
        case "3gp":
            mimeType = "video/3gpp"
        case "mp4":
            mimeType = "video/mp4"
        case "m4a":
            mimeType = "video/mp4"
        case "m4p":
            mimeType = "video/mp4"
        case "m4b":
            mimeType = "video/mp4"
        case "m4r":
            mimeType = "video/mp4"
        case "m4v":
            mimeType = "video/mp4"
        case "m1v":
            mimeType = "video/mpeg"
        case "mpg":
            mimeType = "video/mpeg"
        case "mp2":
            mimeType = "video/mpeg"
        case "mpeg":
            mimeType = "video/mpeg"
        case "mpe":
            mimeType = "video/mpeg"
        case "mpv":
            mimeType = "video/mpeg"
        case "ogg":
            mimeType = "video/ogg"
        case "mov":
            mimeType = "video/quicktime"
        case "qt":
            mimeType = "video/quicktime"
        case "webm":
            mimeType = "video/webm"
        case "asf":
            mimeType = "video/ms-asf"
        case "wma":
            mimeType = "video/ms-asf"
        case "wmv":
            mimeType = "video/ms-asf"
        case "avi":
            mimeType = "video/x-msvideo"
        default:
            mimeType = ""
        }
        
        return (videoExtension, mimeType)
    }
    
    ///Checks wheter pre cache is supported for given url.
    @objc public func isPreCacheSupported(url: URL, videoExtension: String?) -> Bool{
        let mimeTypeResult = getMimeType(url:url, explicitVideoExtension: videoExtension)
        return !mimeTypeResult.1.isEmpty && mimeTypeResult.1 != "application/vnd.apple.mpegurl"
    }
}

// MARK: - CachingPlayerItemDelegate
extension CacheManager: CachingPlayerItemDelegate {
    func playerItem(_ playerItem: CachingPlayerItem, didFinishDownloadingTo file: URL) {
        let key = playerItem.cacheKey ?? playerItem.url.absoluteString
        if let fileExtension = playerItem.cacheFileExtension {
            storage.store(file, forKey: key, fileExtension: fileExtension)
        }
        removePreCacheItem(playerItem, key: key)
    }

    func playerItem(_ playerItem: CachingPlayerItem, downloadingFailedWith error: Error) {
        let nsError = error as NSError
        // The full error contains the URL, which may carry an access token.
        NSLog("Error when downloading the video to the cache: %@ %ld", nsError.domain, nsError.code)
        removePreCacheItem(playerItem, key: playerItem.cacheKey ?? playerItem.url.absoluteString)
    }

    private func removePreCacheItem(_ playerItem: CachingPlayerItem, key: String) {
        if preCacheItems[key] === playerItem {
            preCacheItems.removeValue(forKey: key)
        }
    }
}
