import SwiftUI
import SwiftData

@main
struct GTDApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
        }
        .modelContainer(for: [GTDItem.self, GTDProject.self])
        .defaultSize(width: 1100, height: 720)

        #if os(macOS)
        Settings {
            SettingsView()
        }
        #endif
    }
}
