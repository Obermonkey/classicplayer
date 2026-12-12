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
1. [ ] Bibliothek: Ordner durchsuchen, Tags + Cover lesen, Ergebnis zwischenspeichern
2. [ ] Menüs: Interpreten → Alben → Titel, Alben, Titel, Genres, Ordner, Zufällige Titel
3. [ ] Wiedergabe-Engine (AVAudioEngine), lückenlos bei gleichem Format
4. [ ] „Jetzt läuft“: Cover, Titel/Interpret/Album, „3 von 12“, Zeitleiste; Rad = Systemlautstärke, Mitte = Spulen-Modus
5. [ ] Hintergrundwiedergabe, Sperrbildschirm-Steuerung (Vor/Zurück/Pause), Kopfhörer ab = Pause
6. [ ] Einstellungen: Zufall, Wiederholen
7. [ ] Später in dieser Aufgabe: Cover Flow, Suchen, On-The-Go, Bewertung, Schnellsprung mit Buchstaben
8. [ ] Später: Überblenden, Lautstärkeausgleich, EQ, Akzentfarbe aus Cover

## Fertig wenn
Der Testordner aus `00_Eingang/` und eine FLAC-Datei spielen lückenlos, auch bei gesperrtem Bildschirm, und lassen sich vom Sperrbildschirm aus weiterschalten.
