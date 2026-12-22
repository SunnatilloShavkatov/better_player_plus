import AVFoundation
import FlutterMacOS

/// One AVPlayer that draws its frames into a Flutter texture.
///
/// All methods run on the main thread, except `copyPixelBuffer`, which Flutter calls on its raster thread.
final class BetterPlayer: NSObject, FlutterTexture, FlutterStreamHandler {
    /// How long playback may wait for data before it is reported as failed.
    private static let stallTimeout: TimeInterval = 60
    /// How many times playback is resumed after AVPlayer stopped by itself. Then it counts as a pause.
    private static let maxResumeAttempts = 3
    /// Extra display refreshes after a seek or a new source, so a paused video shows its frame.
    private static let pausedRefreshTicks = 120

    private let player = AVPlayer()
    private let output = AVPlayerItemVideoOutput(pixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
        kCVPixelBufferMetalCompatibilityKey as String: true,
    ])
    private let ticker = FrameTicker()
    private let bufferLock = NSLock()
    private var latestBuffer: CVPixelBuffer?

    var onFrameAvailable: (() -> Void)?
    var eventChannel: FlutterEventChannel?
    var isLooping = false
    var preferredForwardBufferDuration: TimeInterval = 0

    private var eventSink: FlutterEventSink?
    private var pendingError: FlutterError?
    private var observedItem: AVPlayerItem?
    private var itemObservations: [NSKeyValueObservation] = []
    private var endObservers: [NSObjectProtocol] = []
    private var statusObservation: NSKeyValueObservation?
    private var stallTimer: Timer?
    private var resumeTimer: Timer?
    private var resumeAttempts = 0
    /// Asked for while the source was loading.
    private var pendingAudioTrack: (name: String, index: Int)?
    private var key: String?
    private var isInitialized = false
    private var isPlaying = false
    private var playerRate: Float = 1
    private var overriddenDurationMs = 0
    private var remainingPausedTicks = 0

    override init() {
        super.init()
        player.actionAtItemEnd = .pause
        ticker.onTick = { [weak self] in self?.pullFrame() }
        statusObservation = player.observe(\.timeControlStatus) { [weak self] _, _ in
            DispatchQueue.main.async { self?.onTimeControlStatusChanged() }
        }
    }

    deinit { removeItemObservers() }

    // MARK: - Source

    func setDataSource(url: URL, key: String?, headers: [String: String], overriddenDurationMs: Int) {
        clear()
        self.key = key
        self.overriddenDurationMs = overriddenDurationMs
        playerRate = 1

        let options: [String: Any]? = headers.isEmpty ? nil : ["AVURLAssetHTTPHeaderFieldsKey": headers]
        let item = AVPlayerItem(asset: AVURLAsset(url: url, options: options))
        if preferredForwardBufferDuration > 0 {
            item.preferredForwardBufferDuration = preferredForwardBufferDuration
        }
        item.add(output)
        addObservers(item)
        // A failed track load also fails the item, so it is reported there. The item is prepared before it
        // plays: the size it reports depends on the composition.
        item.asset.loadValuesAsynchronously(forKeys: ["tracks", "duration"]) { [weak self] in
            DispatchQueue.main.async {
                guard let self = self, self.observedItem === item else { return }
                self.applyRotation(to: item)
                self.player.replaceCurrentItem(with: item)
                if self.isPlaying { self.updateTicker() }
            }
        }
    }

    /// AVPlayerItemVideoOutput gives frames as they are stored: a rotated video needs a composition to be upright.
    private func applyRotation(to item: AVPlayerItem) {
        guard item.asset.statusOfValue(forKey: "tracks", error: nil) == .loaded,
              let track = item.asset.tracks(withMediaType: .video).first,
              !track.preferredTransform.isIdentity else { return }
        item.videoComposition = AVVideoComposition(propertiesOf: item.asset)
    }

    private func addObservers(_ item: AVPlayerItem) {
        observedItem = item
        // AVFoundation may report on any thread. A change of a replaced item is dropped.
        func onMain(_ action: @escaping (BetterPlayer, AVPlayerItem) -> Void) -> (AVPlayerItem) -> Void {
            { [weak self] item in
                DispatchQueue.main.async {
                    guard let self = self, self.observedItem === item else { return }
                    action(self, item)
                }
            }
        }
        let onStatus = onMain { player, item in player.onStatusChanged(item) }
        let onReady = onMain { player, _ in player.sendInitializedIfReady() }
        let onRanges = onMain { player, item in player.sendBuffered(item) }
        itemObservations = [
            item.observe(\.status) { item, _ in onStatus(item) },
            item.observe(\.presentationSize) { item, _ in onReady(item) },
            item.observe(\.duration) { item, _ in onReady(item) },
            item.observe(\.loadedTimeRanges) { item, _ in onRanges(item) },
        ]
        let center = NotificationCenter.default
        endObservers = [
            center.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main) { [weak self] _ in
                self?.onPlayedToEnd()
            },
            center.addObserver(
                forName: .AVPlayerItemFailedToPlayToEndTime, object: item, queue: .main
            ) { [weak self] notification in
                let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error
                self?.fail(error?.localizedDescription ?? "playback stopped")
            },
        ]
    }

    private func removeItemObservers() {
        itemObservations.forEach { $0.invalidate() }
        itemObservations = []
        endObservers.forEach { NotificationCenter.default.removeObserver($0) }
        endObservers = []
        observedItem = nil
    }

    /// Resets the stream and keeps the player, its texture and its event channel.
    func clear() {
        isInitialized = false
        isPlaying = false
        key = nil
        pendingError = nil
        pendingAudioTrack = nil
        stopStallTimer()
        // Not `player.currentItem`: a source that is still loading is not in the player yet.
        let item = observedItem ?? player.currentItem
        removeItemObservers()
        player.pause()
        item?.remove(output)
        item?.asset.cancelLoading()
        player.replaceCurrentItem(with: nil)
        updateTicker()
    }

    func dispose() {
        clear()
        ticker.onTick = nil
        ticker.stop()
        statusObservation?.invalidate()
        statusObservation = nil
        onFrameAvailable = nil
        eventChannel?.setStreamHandler(nil)
        eventChannel = nil
        eventSink = nil
        bufferLock.lock()
        latestBuffer = nil
        bufferLock.unlock()
    }

    // MARK: - Events

    private func send(_ event: String, _ values: [String: Any] = [:]) {
        var payload = values
        payload["event"] = event
        payload["key"] = key
        eventSink?(payload)
    }

    private func sendError(_ message: String) {
        let error = FlutterError(code: "VideoError", message: "Failed to load video: \(message)", details: nil)
        if let eventSink = eventSink {
            eventSink(error)
        } else {
            pendingError = error
        }
    }

    private func fail(_ message: String) {
        isPlaying = false
        stopStallTimer()
        updateTicker()
        sendError(message)
    }

    private func onStatusChanged(_ item: AVPlayerItem) {
        switch item.status {
        case .failed:
            fail(item.error?.localizedDescription ?? "unknown")
        case .readyToPlay:
            sendInitializedIfReady()
        default:
            break
        }
    }

    private func sendInitializedIfReady() {
        guard !isInitialized, eventSink != nil, let item = player.currentItem, item.status == .readyToPlay else { return }
        let isLive = item.duration.isIndefinite
        if !isLive && durationMs() == 0 { return }
        let hasVideo = item.tracks.contains { $0.assetTrack?.mediaType == .video }
        let size = item.presentationSize
        if hasVideo && size == .zero { return }

        if overriddenDurationMs > 0 && (isLive || durationMs() > Int64(overriddenDurationMs)) {
            item.forwardPlaybackEndTime = CMTime(value: Int64(overriddenDurationMs), timescale: 1000)
        }
        isInitialized = true
        if let track = pendingAudioTrack {
            pendingAudioTrack = nil
            setAudioTrack(name: track.name, index: track.index)
        }
        requestPausedFrame()
        send("initialized", [
            "duration": NSNumber(value: durationMs()),
            "width": NSNumber(value: Double(size.width)),
            "height": NSNumber(value: Double(size.height)),
        ])
        if isPlaying { applyRate() }
    }

    private func sendBuffered(_ item: AVPlayerItem) {
        let ranges = item.loadedTimeRanges.map { value -> [NSNumber] in
            let range = value.timeRangeValue
            return [
                NSNumber(value: BetterPlayerTimeUtils.cmTimeToMillis(range.start)),
                NSNumber(value: BetterPlayerTimeUtils.cmTimeToMillis(range.end)),
            ]
        }
        send("bufferingUpdate", ["values": ranges])
    }

    private func onTimeControlStatusChanged() {
        guard isPlaying else { return }
        switch player.timeControlStatus {
        case .waitingToPlayAtSpecifiedRate:
            send("bufferingStart")
            startStallTimer()
        case .paused:
            // The app did not ask for it. The end of the video also comes here, before its notification.
            scheduleResume()
        default:
            stopStallTimer()
            send("bufferingEnd")
        }
    }

    private func scheduleResume() {
        guard isInitialized, resumeTimer == nil else { return }
        resumeTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            self.resumeTimer = nil
            guard self.isPlaying, self.player.timeControlStatus == .paused else { return }
            self.resumeAttempts += 1
            if self.resumeAttempts > Self.maxResumeAttempts {
                self.pause()
                self.send("pause")
                return
            }
            self.applyRate()
            self.scheduleResume()
        }
    }

    private func startStallTimer() {
        guard stallTimer == nil else { return }
        stallTimer = Timer.scheduledTimer(withTimeInterval: Self.stallTimeout, repeats: false) { [weak self] _ in
            self?.stallTimer = nil
            self?.sendError("playback stalled")
        }
    }

    private func stopStallTimer() {
        stallTimer?.invalidate()
        stallTimer = nil
        resumeTimer?.invalidate()
        resumeTimer = nil
        resumeAttempts = 0
    }

    private func onPlayedToEnd() {
        guard isPlaying else { return }
        if isLooping {
            player.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
                DispatchQueue.main.async {
                    guard let self = self, self.isPlaying else { return }
                    self.applyRate()
                }
            }
            return
        }
        isPlaying = false
        updateTicker()
        send("completed")
    }

    // MARK: - Playback

    func play() {
        isPlaying = true
        if isInitialized { applyRate() }
        updateTicker()
    }

    func pause() {
        isPlaying = false
        stopStallTimer()
        player.pause()
        requestPausedFrame()
    }

    private func applyRate() {
        // Not playImmediately(atRate:): AVPlayer then waits for enough data by itself after a stall.
        player.rate = playerRate
    }

    func seek(toMs location: Int) {
        let time = CMTime(value: Int64(location), timescale: 1000)
        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            DispatchQueue.main.async { self?.requestPausedFrame() }
        }
    }

    func setVolume(_ volume: Double) {
        player.volume = Float(max(0, min(1, volume)))
    }

    func setSpeed(_ speed: Double) {
        playerRate = speed == 0 ? 1 : Float(speed)
        if isPlaying && isInitialized { applyRate() }
    }

    func setTrackParameters(width: Int, height: Int, bitrate: Int) {
        observedItem?.preferredPeakBitRate = Double(bitrate)
        observedItem?.preferredMaximumResolution =
            width == 0 && height == 0 ? .zero : CGSize(width: width, height: height)
    }

    func setAudioTrack(name: String, index: Int) {
        guard isInitialized else {
            pendingAudioTrack = (name, index)
            return
        }
        guard let item = player.currentItem,
              let group = item.asset.mediaSelectionGroup(forMediaCharacteristic: .audible),
              group.options.indices.contains(index) else { return }
        let option = group.options[index]
        let titles = AVMetadataItem.metadataItems(
            from: option.commonMetadata, filteredByIdentifier: .commonIdentifierTitle
        )
        if titles.first?.stringValue == name || option.displayName == name {
            item.select(option, in: group)
        }
    }

    func positionMs() -> Int64 { BetterPlayerTimeUtils.cmTimeToMillis(player.currentTime()) }

    func absolutePositionMs() -> Int64 {
        BetterPlayerTimeUtils.timeIntervalToMillis(player.currentItem?.currentDate()?.timeIntervalSince1970 ?? 0)
    }

    private func durationMs() -> Int64 {
        guard let item = player.currentItem else { return 0 }
        let end = item.forwardPlaybackEndTime
        return BetterPlayerTimeUtils.cmTimeToMillis(end.isValid ? end : item.duration)
    }

    // MARK: - Frames

    private func requestPausedFrame() {
        remainingPausedTicks = Self.pausedRefreshTicks
        updateTicker()
    }

    private func updateTicker() {
        if player.currentItem != nil && (isPlaying || remainingPausedTicks > 0) {
            ticker.start()
        } else {
            ticker.stop()
        }
    }

    private func pullFrame() {
        let time = output.itemTime(forHostTime: CACurrentMediaTime())
        if output.hasNewPixelBuffer(forItemTime: time),
           let buffer = output.copyPixelBuffer(forItemTime: time, itemTimeForDisplay: nil) {
            bufferLock.lock()
            latestBuffer = buffer
            bufferLock.unlock()
            onFrameAvailable?()
        }
        if !isPlaying {
            remainingPausedTicks -= 1
            updateTicker()
        }
    }

    func copyPixelBuffer() -> Unmanaged<CVPixelBuffer>? {
        bufferLock.lock()
        defer { bufferLock.unlock() }
        return latestBuffer.map { Unmanaged.passRetained($0) }
    }

    // MARK: - FlutterStreamHandler

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        eventSink = events
        if let error = pendingError {
            pendingError = nil
            events(error)
        }
        sendInitializedIfReady()
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }
}
