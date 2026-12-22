import FlutterMacOS
import Foundation

public class BetterPlayerPlugin: NSObject, FlutterPlugin {
    private static let unboundedMaxBufferMs = 6_553_600

    private let registrar: FlutterPluginRegistrar
    private var players: [Int64: BetterPlayer] = [:]

    init(registrar: FlutterPluginRegistrar) {
        self.registrar = registrar
        super.init()
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "better_player_channel", binaryMessenger: registrar.messenger)
        registrar.addMethodCallDelegate(BetterPlayerPlugin(registrar: registrar), channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any] ?? [:]
        switch call.method {
        case "init":
            Array(players.keys).forEach(disposePlayer)
            result(nil)
        case "create":
            result(["textureId": NSNumber(value: createPlayer(args))])
        case "preCache", "stopPreCache", "clearCache":
            // No cache on macOS: videos are always streamed.
            result(nil)
        default:
            guard let textureId = (args["textureId"] as? NSNumber)?.int64Value, let player = players[textureId] else {
                result(FlutterMethodNotImplemented)
                return
            }
            handle(call.method, args, player: player, textureId: textureId, result: result)
        }
    }

    private func createPlayer(_ args: [String: Any]) -> Int64 {
        let player = BetterPlayer()
        if let maxBufferMs = (args["maxBufferMs"] as? NSNumber)?.intValue,
           maxBufferMs > 0, maxBufferMs < Self.unboundedMaxBufferMs {
            player.preferredForwardBufferDuration = TimeInterval(maxBufferMs) / 1000
        }
        let textures = registrar.textures
        let textureId = textures.register(player)
        player.onFrameAvailable = { [weak textures] in textures?.textureFrameAvailable(textureId) }
        let eventChannel = FlutterEventChannel(
            name: "better_player_channel/videoEvents\(textureId)", binaryMessenger: registrar.messenger
        )
        eventChannel.setStreamHandler(player)
        player.eventChannel = eventChannel
        players[textureId] = player
        return textureId
    }

    private func disposePlayer(_ textureId: Int64) {
        guard let player = players.removeValue(forKey: textureId) else { return }
        player.dispose()
        registrar.textures.unregisterTexture(textureId)
    }

    private func handle(
        _ method: String, _ args: [String: Any], player: BetterPlayer, textureId: Int64, result: @escaping FlutterResult
    ) {
        func int(_ name: String) -> Int { (args[name] as? NSNumber)?.intValue ?? 0 }

        switch method {
        case "setDataSource":
            result(setDataSource(args["dataSource"] as? [String: Any] ?? [:], player: player))
        case "dispose":
            disposePlayer(textureId)
            result(nil)
        case "setLooping":
            player.isLooping = (args["looping"] as? NSNumber)?.boolValue ?? false
            result(nil)
        case "setVolume":
            player.setVolume((args["volume"] as? NSNumber)?.doubleValue ?? 1)
            result(nil)
        case "setSpeed":
            let speed = (args["speed"] as? NSNumber)?.doubleValue ?? 1
            guard (0...2).contains(speed) else {
                result(FlutterError(code: "unsupported_speed", message: "Speed must be >= 0.0 and <= 2.0", details: nil))
                return
            }
            player.setSpeed(speed)
            result(nil)
        case "play":
            player.play()
            result(nil)
        case "pause":
            player.pause()
            result(nil)
        case "seekTo":
            player.seek(toMs: int("location"))
            result(nil)
        case "position":
            result(NSNumber(value: player.positionMs()))
        case "absolutePosition":
            result(NSNumber(value: player.absolutePositionMs()))
        case "setTrackParameters":
            player.setTrackParameters(width: int("width"), height: int("height"), bitrate: int("bitrate"))
            result(nil)
        case "setAudioTrack":
            player.setAudioTrack(name: args["name"] as? String ?? "", index: int("index"))
            result(nil)
        case "isPictureInPictureSupported":
            // PiP needs an AVPlayerLayer; frames are drawn into a Flutter texture here.
            result(NSNumber(value: false))
        case "enablePictureInPicture", "disablePictureInPicture", "setAutomaticPictureInPicture",
             "setMixWithOthers", "setAspectRatio":
            // Not applicable: macOS always mixes audio, and Flutter scales the texture.
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func setDataSource(_ dataSource: [String: Any], player: BetterPlayer) -> FlutterError? {
        let drmKeys = ["licenseUrl", "certificateUrl", "clearKey"]
        if drmKeys.contains(where: { !((dataSource[$0] as? String) ?? "").isEmpty }) {
            player.clear()
            return FlutterError(
                code: "unsupported_drm", message: "FairPlay, Widevine and ClearKey do not work on macOS", details: nil
            )
        }
        guard let url = url(of: dataSource) else {
            player.clear()
            return FlutterError(code: "invalid_source", message: "The video source is missing or not valid", details: nil)
        }
        player.setDataSource(
            url: url,
            key: dataSource["key"] as? String,
            headers: (dataSource["headers"] as? [String: Any] ?? [:]).compactMapValues { $0 as? String },
            overriddenDurationMs: (dataSource["overriddenDuration"] as? NSNumber)?.intValue ?? 0
        )
        return nil
    }

    private func url(of dataSource: [String: Any]) -> URL? {
        if let asset = dataSource["asset"] as? String {
            let package = dataSource["package"] as? String ?? ""
            let path = package.isEmpty
                ? registrar.lookupKey(forAsset: asset)
                : registrar.lookupKey(forAsset: asset, fromPackage: package)
            // The key is relative to the app bundle on macOS.
            let file = Bundle.main.bundleURL.appendingPathComponent(path)
            return FileManager.default.fileExists(atPath: file.path) ? file : nil
        }
        guard let uri = dataSource["uri"] as? String else { return nil }
        let filePrefix = "file://"
        if uri.hasPrefix(filePrefix) {
            // The path is not percent-encoded, so URL(string:) fails or misreads paths with spaces.
            return URL(fileURLWithPath: String(uri.dropFirst(filePrefix.count)))
        }
        return URL(string: uri)
    }
}
