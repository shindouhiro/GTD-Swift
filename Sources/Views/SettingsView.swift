import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            Form {
                Text("GTD Task Manager v1.0")
                    .font(.headline)
            }
            .formStyle(.grouped)
            .padding()
            .tabItem { Label("关于", systemImage: "info.circle") }
        }
        .frame(width: 400, height: 200)
    }
}
