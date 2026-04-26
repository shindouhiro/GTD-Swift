import SwiftUI

struct SettingsView: View {
    @AppStorage("appearance") private var appearance: String = "system"

    var body: some View {
        TabView {
            generalSettings
                .tabItem {
                    Label("通用", systemImage: "gear")
                }
        }
        .frame(width: 400, height: 200)
    }

    private var generalSettings: some View {
        Form {
            Picker("外观", selection: $appearance) {
                Text("跟随系统").tag("system")
                Text("浅色").tag("light")
                Text("深色").tag("dark")
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
