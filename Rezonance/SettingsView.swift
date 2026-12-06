import SwiftUI

struct SettingsView: View {
    @AppStorage("host") private var host = "1.1.1.1"

    var body: some View {
        NavigationStack {
            Form {
                Section(footer: Text("Připojte telefon k WiFi „Meric rezonanci“ (bez hesla). Adresa zařízení je 1.1.1.1.")) {
                    TextField("Adresa zařízení", text: $host)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section {
                    Button("Použít hotspot zařízení (1.1.1.1)") { host = "1.1.1.1" }
                    Button("Použít domácí síť (192.168.0.30)") { host = "192.168.0.30" }
                }
                Section {
                    Link("Otevřít webové rozhraní", destination: URL(string: "http://\(host)/") ?? URL(string: "http://1.1.1.1/")!)
                    Link("Aktualizace firmwaru (OTA)", destination: URL(string: "http://\(host)/update") ?? URL(string: "http://192.168.0.30/update")!)
                }
                Section {
                    Text("Rezonance iOS 1.2.0").foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Nastavení")
        }
    }
}
