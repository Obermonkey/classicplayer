# R04: Eigene App ohne Mac aufs iPhone bringen
**Datum:** 12.12.2026 · **Sicherheit:** Ablauf etabliert; Tool-Versionen bei T02 prüfen

## Ablauf
1. **Bauen:** GitHub Actions, `macos`-Runner mit Xcode → unsignierte `.ipa` als Download (Artefakt).
2. **Windows vorbereiten:** „Apple Geräte“-App (Microsoft Store) oder iTunes, wegen der USB-Treiber.
3. **Signieren und Installieren:** Sideloadly (Windows) mit der kostenlosen Apple-ID.
4. **Am iPhone:** Einstellungen → Datenschutz & Sicherheit → **Entwicklermodus** einschalten. Danach unter Allgemein → VPN & Geräteverwaltung dem Entwicklerzertifikat vertrauen.
5. **Alle 7 Tage** neu signieren (Sideloadly „Auto-Refresh“ oder von Hand).

## Alternativen
- AltStore / AltServer (Windows): erneuert automatisch über WLAN, der PC muss dafür laufen.
- **SideStore + Kurzbefehle-Automation:** erneuert auf dem iPhone selbst, ohne PC. **Gewählt**, siehe R06 und ADR-0005.
- Bezahlter Apple-Developer-Account: 1 Jahr Laufzeit.
