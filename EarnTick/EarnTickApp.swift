import SwiftUI

@main
struct EarnTickApp: App {
    @State private var viewModel = EarningsViewModel()
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environment(viewModel)
        } label: {
            Text(viewModel.menuBarDisplayText)
        }
        .menuBarExtraStyle(.window)

        Window("EarnTick", id: "main") {
            MainWindowView()
                .environment(viewModel)
        }
        .defaultSize(width: 520, height: 420)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // No-op, but having a delegate helps with window management
    }
}
