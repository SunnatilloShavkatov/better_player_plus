import CryptoKit
import Foundation

/// Keeps downloaded videos as plain files in the caches directory, so they are never loaded into memory.
///
/// Not thread safe: use it from one thread.
final class VideoFileStorage {

    private static let maxAge: TimeInterval = 30 * 24 * 60 * 60

    private let directory: URL
    private let fileManager = FileManager.default

    /// Removes expired files and, when the files exceed `maxSize` bytes, the least recently used ones.
    /// 0 means no limit.
    init(maxSize: UInt64) {
        let caches = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        directory = caches.appendingPathComponent("BetterPlayerVideoCache", isDirectory: true)
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        prune(maxSize: maxSize)

        // Plugin versions up to 2.2.2 kept whole videos here in a format that is no longer read.
        let oldDirectory = caches.appendingPathComponent("BetterPlayerCache", isDirectory: true)
        DispatchQueue.global(qos: .utility).async {
            try? FileManager.default.removeItem(at: oldDirectory)
        }
    }

    func file(forKey key: String, fileExtension: String) -> URL? {
        let file = location(forKey: key, fileExtension: fileExtension)
        guard fileManager.fileExists(atPath: file.path) else { return nil }
        if isExpired(file) {
            try? fileManager.removeItem(at: file)
            return nil
        }
        // The modification date is the last use, the creation date is the download time.
        try? fileManager.setAttributes([.modificationDate: Date()], ofItemAtPath: file.path)
        return file
    }

    /// Moves `source` into the storage.
    func store(_ source: URL, forKey key: String, fileExtension: String) {
        let file = location(forKey: key, fileExtension: fileExtension)
        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            if fileManager.fileExists(atPath: file.path) {
                try fileManager.removeItem(at: file)
            }
            try fileManager.moveItem(at: source, to: file)
        } catch {
            NSLog("Could not store the video in the cache: %ld", (error as NSError).code)
        }
    }

    func removeAll() {
        try? fileManager.removeItem(at: directory)
    }

    // The key is a URL or comes from the app: hash it, so it is always a valid file name
    // inside the directory and does not reveal the URL.
    private func location(forKey key: String, fileExtension: String) -> URL {
        let hash = SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined()
        return directory.appendingPathComponent(hash).appendingPathExtension(fileExtension)
    }

    private func isExpired(_ file: URL) -> Bool {
        guard let created = (try? file.resourceValues(forKeys: [.creationDateKey]))?.creationDate else { return false }
        return Date().timeIntervalSince(created) > Self.maxAge
    }

    private func prune(maxSize: UInt64) {
        let keys: Set<URLResourceKey> = [.contentModificationDateKey, .fileSizeKey]
        let files = (try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: Array(keys))) ?? []
        var kept = [(url: URL, lastUse: Date, size: UInt64)]()
        for file in files {
            if isExpired(file) {
                try? fileManager.removeItem(at: file)
            } else if let values = try? file.resourceValues(forKeys: keys) {
                kept.append((file, values.contentModificationDate ?? .distantPast, UInt64(values.fileSize ?? 0)))
            }
        }
        guard maxSize > 0 else { return }
        var totalSize = kept.reduce(0) { $0 + $1.size }
        for file in kept.sorted(by: { $0.lastUse < $1.lastUse }) where totalSize > maxSize {
            try? fileManager.removeItem(at: file.url)
            totalSize -= file.size
        }
    }
}
