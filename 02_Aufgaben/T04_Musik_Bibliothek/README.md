# T04: Musikbibliothek und Wiedergabe
**Wer:** Claude · **Status:** in Arbeit · **Grundlage:** ADR-0006, R07

## Ziel
Die eigene Musik (Dateien) ist nach Interpreten, Alben, Titeln, Genres und Ordnern durchsuchbar und spielbar, auch im Hintergrund und bei gesperrtem Bildschirm.

## Quelle (ADR-0006)
Nur eigene Dateien im App-Ordner. Weg aufs iPhone:
- Dateien-App: USB-Stick über den Lightning-Adapter → Ordner kopieren → „Auf meinem iPhone“ → ClassicPlayer
- Oder in der App: Einstellungen → Musik importieren
- Oder am PC über die Dateifreigabe der Apple-Geräte-App

Formate: MP3, AAC/M4A, ALAC, WAV, AIFF, FLAC.

## Schritte
1. [x] Bibliothek: Ordner durchsuchen, Tags + Cover lesen, Ergebnis zwischenspeichern
2. [x] Menüs: Interpreten → Alben → Titel, Alben, Titel, Genres, Ordner, Zufällige Titel
3. [x] Wiedergabe-Engine (AVAudioEngine), lückenlos bei gleichem Format
4. [x] „Jetzt läuft“: Cover, Titel/Interpret/Album, „3 von 12“, Zeitleiste; Rad = Systemlautstärke, Mitte = Spulen-Modus
5. [x] Hintergrundwiedergabe, Sperrbildschirm-Steuerung (Vor/Zurück/Pause), Kopfhörer ab = Pause
6. [x] Einstellungen: Zufall, Wiederholen
7. [x] Cover Flow, Suchen, On-The-Go, Bewertung, Schnellsprung mit Buchstaben
8. [ ] Später: Überblenden, Lautstärkeausgleich, EQ, Akzentfarbe aus Cover

## Fertig wenn
Der Testordner aus `00_Eingang/` und eine FLAC-Datei spielen lückenlos, auch bei gesperrtem Bildschirm, und lassen sich vom Sperrbildschirm aus weiterschalten.

## Log
- 12.12.2026, 11:27: Version 0.2.0 gebaut (Cloud-Build grün, **auf dem Gerät noch nicht getestet**). Schritte 1–6 im Code umgesetzt: `Core/Library/` (Scan, Tags, Cover, Cache, Import), `Core/Playback/` (AVAudioEngine, lückenlos, Sperrbildschirm-Steuerung), `Core/AppModel.swift` (Menübaum wie R07), `Features/Musik/NowPlayingView.swift` (Rad = Systemlautstärke, Mitte = Spulen), Halten-Gesten im Rad. Wiedergabelisten = oberste Ordner.
- 12.12.2026, 12:09: Version 0.3.0 gebaut (grün, **am Gerät zu testen**): Cover Flow, Suchen (Rad wählt Buchstaben, Mitte = eingeben, Vor = Leerzeichen, Zurück = löschen, MENU = Ergebnisliste), On-The-Go (Mitte halten auf Titel oder in „Jetzt läuft“), Bewertung (in „Jetzt läuft“ Mitte drücken: Lautstärke → Spulen → Sterne), Schnellsprung mit Buchstaben bei schnellem Drehen in Listen ab 25 Einträgen. Neues Design laut Rückmeldung (T05-Log).
