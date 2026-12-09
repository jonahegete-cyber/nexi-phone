import SwiftUI

@main
struct NEXWindowsApp: App {
    var body: some Scene {
        WindowGroup {
            VMSetupView()
                .preferredColorScheme(.dark)
        }
    }
}
