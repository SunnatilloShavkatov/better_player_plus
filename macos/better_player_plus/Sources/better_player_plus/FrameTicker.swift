import CoreVideo
import Foundation

/// Calls `onTick` on the main thread once per display refresh while it runs.
final class FrameTicker {
    var onTick: (() -> Void)?
    private var link: CVDisplayLink?

    init() {
        CVDisplayLinkCreateWithActiveCGDisplays(&link)
        guard let link = link else { return }
        CVDisplayLinkSetOutputHandler(link) { [weak self] _, _, _, _, _ in
            DispatchQueue.main.async { self?.onTick?() }
            return kCVReturnSuccess
        }
    }

    func start() {
        guard let link = link, !CVDisplayLinkIsRunning(link) else { return }
        CVDisplayLinkStart(link)
    }

    func stop() {
        guard let link = link, CVDisplayLinkIsRunning(link) else { return }
        CVDisplayLinkStop(link)
    }

    deinit { stop() }
}
