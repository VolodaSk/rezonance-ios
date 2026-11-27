# Rezonance iOS

iOS aplikace (SwiftUI) pro měřič rezonancí ESP-07 + ADXL345.

- **Měření:** FFT spektrum X/Y/Z, špičky, export CSV
- **Živě:** aktuální zrychlení a graf vibrací RMS
- **Stav:** stav zařízení, log, kalibrace, restart
- **Nastavení:** adresa zařízení (výchozí 192.168.0.30)

## Sestavení

GitHub Actions při každém pushi na `main` sestaví nepodepsané `Rezonance.ipa` (záložka Releases). Do iPhonu ho nahraj přes Sideloadly s vlastním Apple ID. S bezplatným účtem je potřeba aplikaci každých 7 dní znovu podepsat.

Lokálně: `brew install xcodegen && xcodegen generate`, pak otevři `Rezonance.xcodeproj`.
