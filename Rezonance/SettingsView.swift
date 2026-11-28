import SwiftUI

struct SettingsView: View {
    @AppStorage("host") private var host = "192.168.0.30"

    var body: some View {
        NavigationStack {
            Form {
                Section(footer: Text("IP adresa nebo rezonance.local. Ve vlastní WiFi zařízení (AP) je adresa 192.168.4.1.")) {
                    TextField("Adresa zařízení", text: $host)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section {
                    Button("Použít 192.168.0.30") { host = "192.168.0.30" }
                    Button("Použít vlastní WiFi (192.168.4.1)") { host = "192.168.4.1" }
                }
                Section {
                    Link("Otevřít webové rozhraní", destination: URL(string: "http://\(host)/") ?? URL(string: "http://192.168.0.30/")!)
                    Link("Aktualizace firmwaru (OTA)", destination: URL(string: "http://\(host)/update") ?? URL(string: "http://192.168.0.30/update")!)
                }
                Section {
                    Text("Rezonance iOS 1.1.0").foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Nastavení")
        }
    }
}
