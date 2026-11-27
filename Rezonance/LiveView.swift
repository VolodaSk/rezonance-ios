import SwiftUI
import Charts

struct LivePoint: Identifiable {
    let id = UUID()
    let t: Double
    let v: Double
    let axis: String
}

struct LiveView: View {
    @State private var running = false
    @State private var last: Live?
    @State private var hist: [LivePoint] = []
    @State private var err: String?
    @State private var t0 = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button(running ? "Zastavit" : "Spustit živá data") {
                        running.toggle()
                        if running { Task { await loop() } }
                    }
                    .bold()
                }
                if let err { Section { Text(err).foregroundStyle(.red) } }
                if let l = last {
                    Section("Aktuální zrychlení") {
                        ForEach(0..<3) { a in
                            let g = [l.x, l.y, l.z][a], r = [l.rx, l.ry, l.rz][a]
                            HStack {
                                Circle().fill(axisColors[a]).frame(width: 10)
                                Text(axisNames[a]).bold()
                                Spacer()
                                Text(String(format: "%+.3f g", g)).monospacedDigit()
                                Text(String(format: "%6.1f mg RMS", r)).monospacedDigit().foregroundStyle(.secondary)
                            }
                        }
                    }
                    Section("Vibrace RMS (30 s)") {
                        Chart(hist) {
                            LineMark(x: .value("s", $0.t), y: .value("mg", $0.v))
                                .foregroundStyle(by: .value("Osa", $0.axis))
                        }
                        .chartForegroundStyleScale(["X": axisColors[0], "Y": axisColors[1], "Z": axisColors[2]])
                        .frame(height: 220)
                    }
                }
            }
            .navigationTitle("Živě")
            .onDisappear { running = false }
        }
    }

    private func loop() async {
        t0 = Date(); hist = []; err = nil
        while running {
            let start = Date()
            do {
                let l: Live = try await Api.shared.get("/api/live", timeout: 5)
                last = l; err = nil
                let t = Date().timeIntervalSince(t0)
                hist.append(LivePoint(t: t, v: l.rx, axis: "X"))
                hist.append(LivePoint(t: t, v: l.ry, axis: "Y"))
                hist.append(LivePoint(t: t, v: l.rz, axis: "Z"))
                hist.removeAll { $0.t < t - 30 }
            } catch {
                err = error.localizedDescription
            }
            let wait = 0.25 - Date().timeIntervalSince(start)
            if wait > 0 { try? await Task.sleep(nanoseconds: UInt64(wait * 1e9)) }
        }
    }
}
