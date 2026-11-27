import SwiftUI
import Charts

struct SpecPoint: Identifiable {
    let id = UUID()
    let f: Double
    let a: Double
    let axis: String
}

struct MeasureView: View {
    @State private var spec: Spectrum?
    @State private var busy = false
    @State private var err: String?
    @AppStorage("avg") private var avg = 4
    @AppStorage("fmax") private var fmax = 200.0
    @AppStorage("logScale") private var logScale = false
    @State private var show = [true, true, true]
    @State private var csvURL: URL?

    private var points: [SpecPoint] {
        guard let s = spec else { return [] }
        let data = [s.x, s.y, s.z]
        var out: [SpecPoint] = []
        for a in 0..<3 where show[a] {
            for (k, v) in data[a].enumerated() {
                let f = Double(k) * s.df
                if f > fmax { break }
                out.append(SpecPoint(f: f, a: logScale ? log10(max(v, 0.01)) : v, axis: axisNames[a]))
            }
        }
        return out
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper("Průměrování: \(avg)×", value: $avg, in: 1...16)
                    Picker("Rozsah", selection: $fmax) {
                        Text("100 Hz").tag(100.0); Text("200 Hz").tag(200.0)
                        Text("500 Hz").tag(500.0); Text("1600 Hz").tag(1600.0)
                    }
                    Button {
                        Task { await measure() }
                    } label: {
                        HStack {
                            Spacer()
                            if busy { ProgressView() } else { Text("Změřit").bold() }
                            Spacer()
                        }
                    }
                    .disabled(busy)
                }
                if let err { Section { Text(err).foregroundStyle(.red) } }
                if let s = spec {
                    Section("Spektrum (\(logScale ? "log mg" : "mg"))") {
                        Chart(points) {
                            LineMark(x: .value("Hz", $0.f), y: .value("mg", $0.a))
                                .foregroundStyle(by: .value("Osa", $0.axis))
                                .lineStyle(StrokeStyle(lineWidth: 1))
                        }
                        .chartForegroundStyleScale(["X": axisColors[0], "Y": axisColors[1], "Z": axisColors[2]])
                        .chartXScale(domain: 0...fmax)
                        .frame(height: 260)
                        HStack {
                            ForEach(0..<3) { a in
                                Toggle(axisNames[a], isOn: $show[a]).toggleStyle(.button).tint(axisColors[a])
                            }
                            Spacer()
                            Toggle("log", isOn: $logScale).toggleStyle(.button)
                        }
                        Text("fs \(s.fs, specifier: "%.0f") Hz, rozlišení \(s.df, specifier: "%.2f") Hz, \(s.avg)× průměr")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Section("Špičky") {
                        ForEach(0..<3) { a in
                            HStack {
                                Circle().fill(axisColors[a]).frame(width: 10)
                                Text(axisNames[a]).bold().frame(width: 20)
                                ForEach(0..<min(3, s.peaks[a].count), id: \.self) { p in
                                    let pk = s.peaks[a][p]
                                    VStack {
                                        Text(pk[0] > 0 ? String(format: "%.1f Hz", pk[0]) : "–").font(.callout)
                                        Text(pk[0] > 0 ? String(format: "%.0f mg", pk[1]) : "").font(.caption2).foregroundStyle(.secondary)
                                    }.frame(maxWidth: .infinity)
                                }
                            }
                        }
                    }
                    if let csvURL {
                        Section { ShareLink("Exportovat CSV", item: csvURL) }
                    }
                }
            }
            .navigationTitle("Měření")
        }
    }

    private func measure() async {
        busy = true; err = nil
        defer { busy = false }
        do {
            let s: Spectrum = try await Api.shared.get("/api/measure?avg=\(avg)&fmax=\(Int(fmax))", timeout: 30)
            spec = s
            csvURL = writeCSV(s)
        } catch {
            err = "Chyba měření: \(error.localizedDescription)"
        }
    }

    private func writeCSV(_ s: Spectrum) -> URL? {
        var t = "freq_hz,x_mg,y_mg,z_mg\n"
        for k in 0..<s.x.count {
            t += String(format: "%.3f,%.2f,%.2f,%.2f\n", Double(k) * s.df, s.x[k], s.y[k], s.z[k])
        }
        let u = FileManager.default.temporaryDirectory.appendingPathComponent("rezonance_\(Int(Date().timeIntervalSince1970)).csv")
        return (try? t.write(to: u, atomically: true, encoding: .utf8)) != nil ? u : nil
    }
}
