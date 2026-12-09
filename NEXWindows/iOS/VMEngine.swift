import Combine
import Foundation

enum VMEngineState: Equatable {
    case unavailable
    case preparing
    case stopped
    case running
    case failed(String)
}

/// Boundary between the SwiftUI app and the future QEMU integration.
///
/// The app must not claim that Windows has started until a real engine adapter
/// reports a successful boot. This placeholder deliberately does not emulate
/// or pretend to boot an operating system.
@MainActor
final class VMEngine: ObservableObject {
    @Published private(set) var state: VMEngineState = .unavailable

    func start(configuration: VMConfiguration, isoURL: URL) async {
        state = .unavailable
        // TODO: Replace with a reviewed, licensed QEMU iOS adapter.
        // Keep this disabled until the engine, display, input, and storage
        // bridges are implemented and tested on a physical iPhone.
    }

    func stop() {
        // TODO: Ask the QEMU adapter to stop and flush its virtual disk.
        state = .unavailable
    }
}
