import SwiftUI

@main
struct JejuFlowApp: App {
    @StateObject private var state = AppState()
    var body: some Scene {
        WindowGroup {
            RootView()
                .tint(JejuTheme.green)
                .environmentObject(state)
                .preferredColorScheme(.light)
        }
    }
}
