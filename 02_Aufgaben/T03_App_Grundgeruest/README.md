# T03: App-Grundgerüst
**Wer:** Claude · **Status:** in Arbeit · **Grundlage:** ADR-0004

## Ziel
Eine startfähige App mit Hauptmenü, Zurück-Navigation und leerem Platz für jede Funktion.

## Schritte
1. [x] `03_App/project.yml` (XcodeGen) anlegen, Bundle-ID festlegen
2. [ ] `App/` mit App-Einstieg, Hochformat fest, dunkler Statusbereich
3. [ ] `Core/`: Navigationsmodell (Menübaum), App-Zustand
4. [ ] `UI/Menue/`: Listenansicht im Classic-Stil (eigene Gestaltung)
5. [x] Hauptmenü: Musik · Fotos · Videos · Kamera · Extras (Uhr, Wecker, Stoppuhr) · Einstellungen · Jetzt läuft
6. [ ] Berechtigungstexte in `Info.plist`: Mediathek, Kamera, Mikrofon, Fotos

## Fertig wenn
Die App lässt sich installieren, das Menü durchklicken und mit Zurück verlassen.

## Log
- 12.12.2026: Erste Testversion (Arbeitsname „ClassicPlayer“, F2 noch offen): `project.yml`, App-Einstieg, Menübaum mit Hauptmenü und Platzhaltern. Schritte 1, 2 (teilweise), 3 (Grundform), 4 (einfache Fassung), 5 erledigt; Schritt 6 (Berechtigungen) folgt mit den Features.
- 12.12.2026: Name entschieden (F2): **MyPod**. Nur der sichtbare Name wurde geändert (`CFBundleDisplayName`, Titel des Hauptmenüs, „Über“). Bundle-ID `local.classicplayer.app`, Projekt- und Dateiname `ClassicPlayer` bleiben, sonst würde iOS eine neue App anlegen und die importierte Musik wäre weg.
