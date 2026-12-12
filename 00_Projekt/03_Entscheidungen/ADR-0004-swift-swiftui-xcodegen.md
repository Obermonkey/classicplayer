# ADR-0004: Swift + SwiftUI, Projekt per XcodeGen
**Status:** angenommen · **Datum:** 12.12.2026

## Entscheidung
- Sprache: Swift, Oberfläche: SwiftUI, Mindestversion: iOS 26.0
- Das Xcode-Projekt wird **nicht eingecheckt**, sondern aus `03_App/project.yml` mit **XcodeGen** erzeugt. So bleibt alles lesbarer Text, und der Cloud-Build kann es erzeugen.
- Frameworks: MediaPlayer (Musikbibliothek), AVFoundation (Wiedergabe, Kamera), Photos, AlarmKit (Wecker).

## Begründung
Ohne Mac kann der Nutzer keine `.xcodeproj` pflegen. Textdateien lassen sich unter Windows und von Claude bearbeiten.
