import SwiftUI

@main
struct PerfectApp: App {
    @StateObject private var store = Store()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.light)
                .onChange(of: phase) { _, p in
                    // The widget may have ticked tasks while the app was closed.
                    if p == .active { store.reload() }
                }
        }
    }
}
