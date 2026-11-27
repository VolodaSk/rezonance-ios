import SwiftUI

@main
struct RezonanceApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                MeasureView().tabItem { Label("Měření", systemImage: "waveform.path.ecg") }
                LiveView().tabItem { Label("Živě", systemImage: "dot.radiowaves.left.and.right") }
                StatusView().tabItem { Label("Stav", systemImage: "info.circle") }
                SettingsView().tabItem { Label("Nastavení", systemImage: "gearshape") }
            }
        }
    }
}

let axisNames = ["X", "Y", "Z"]
let axisColors: [Color] = [.red, .green, .blue]
