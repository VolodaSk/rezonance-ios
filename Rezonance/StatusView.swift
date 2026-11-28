import SwiftUI

struct StatusView: View {
    @State private var st: DevStatus?
    @State private var err: String?
    @State private var msg: String?

    var body: some View {
        NavigationStack {
            List {
                if let err { Section { Text(err).foregroundStyle(.red) } }
                if let s = st {
                    Section("Zařízení") {
                        row("Firmware", s.fw)
                        row("Hostname", s.host + ".local")
                        row("IP", s.ip + (s.ip != "-" ? " (\(s.rssi) dBm)" : ""))
                        row("Vlastní AP", s.ap ? "zapnuto" : "vypnuto")
                        row("MQTT", s.mqtt)
                        row("Klipper", s.klipper ? "probíhá měření" : "—")
                        row("ADXL345", s.adxl ? "OK" : "CHYBA")
                        row("Vzorkování", String(format: "%.1f Hz", s.fs))
                        row("Měřítko", String(format: "%.3f mg/LSB", s.cal))
                        if let bp = s.batp, let bv = s.bat {
                            HStack {
                                Text("Baterie")
                                Spacer()
                                Image(systemName: batIcon(bp)).foregroundStyle(bp < 20 ? .red : .green)
                                Text(bp < 0 ? "—" : String(format: "%ld %% (%.2f V)", bp, bv)).foregroundStyle(.secondary)
                            }
                        }
                        if let sl = s.sleep { row("Spánek", sl < 0 ? "vypnut" : "za \(sl) s") }
                        row("Měření", "\(s.meas) (přetečení \(s.ovr))")
                        row("Uptime", uptime(s.uptime))
                        row("Volná RAM", "\(s.heap) B")
                        row("Poslední reset", s.reset)
                    }
                    Section("Akce") {
                        Button("Kalibrovat (1 g) – položit naplocho") { Task { await post("/api/calib") } }
                        Button("Restartovat zařízení", role: .destructive) { Task { await post("/api/restart") } }
                    }
                    Section("Log") {
                        ForEach(Array(s.log.enumerated()), id: \.offset) { Text($0.element).font(.caption.monospaced()) }
                    }
                }
            }
            .navigationTitle("Stav")
            .refreshable { await load() }
            .task {
                while !Task.isCancelled {
                    await load()
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                }
            }
            .alert(msg ?? "", isPresented: Binding(get: { msg != nil }, set: { if !$0 { msg = nil } })) { Button("OK") {} }
        }
    }

    private func row(_ k: String, _ v: String) -> some View {
        HStack { Text(k); Spacer(); Text(v).foregroundStyle(.secondary).multilineTextAlignment(.trailing) }
    }

    private func batIcon(_ p: Int) -> String {
        switch p {
        case ..<10: return "battery.0percent"
        case ..<35: return "battery.25percent"
        case ..<60: return "battery.50percent"
        case ..<85: return "battery.75percent"
        default: return "battery.100percent"
        }
    }

    private func uptime(_ u: Int) -> String {
        String(format: "%dd %02d:%02d:%02d", u / 86400, u / 3600 % 24, u / 60 % 60, u % 60)
    }

    private func load() async {
        do { st = try await Api.shared.get("/api/status", timeout: 5); err = nil }
        catch { err = "Zařízení nedostupné (\(Api.shared.host)): \(error.localizedDescription)" }
    }

    private func post(_ p: String) async {
        do { msg = try await Api.shared.text(p) } catch { msg = error.localizedDescription }
    }
}
