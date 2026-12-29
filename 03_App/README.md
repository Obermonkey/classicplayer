# 03_App: Quellcode
Swift/SwiftUI, iOS 26+, Projekt wird aus `project.yml` per XcodeGen erzeugt (ADR-0004).

| Ordner | Inhalt | Aufgabe |
|---|---|---|
| `App/` | App-Einstieg, Info.plist, Berechtigungen | T03 |
| `Core/` | Navigationsmodell, App-Zustand, Wiedergabe-Engine | T03, T04 |
| `UI/ClickWheel/` | Rad-Steuerung, Gestenerkennung, Haptik | T05 |
| `UI/Menue/` | Menülisten, Kopfzeile, „Jetzt läuft“-Layout | T03 |
| `Features/Musik/` | Mediathek, Import-Ordner, Playlists | T04 |
| `Features/Kamera/` | Foto/Video aufnehmen, Galerie | T06 |
| `Features/Uhr/` | Uhr, Stoppuhr, Wecker (AlarmKit) | T07 |
| `Features/Extras/` | Sprachmemos, Notizen | T13 |
| `Features/Einstellungen/` | Einstellungen, Bluetooth-Ausgabe, Info | T08 |
| `Ressourcen/` | eigene Icons, Farben, Sounds (keine Apple-Assets) | – |
| `Tests/` | Unit-Tests (z. B. Winkelberechnung des Rads) | – |
| `Tools/MusikAufbereiten/` | Windows-Skripte zum Aufräumen von MP3s (Tags, Namen, Genres), nicht Teil der App | T04 |
