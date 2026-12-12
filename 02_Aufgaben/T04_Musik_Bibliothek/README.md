# T04: Musikbibliothek
**Wer:** Claude · **Status:** offen

## Ziel
Die eigene Musik ist nach Interpreten, Alben, Titeln, Genres und Playlists durchsuchbar und spielbar, auch im Hintergrund und bei gesperrtem Bildschirm.

## Zwei Quellen (beide umsetzen)
| Quelle | Weg auf das iPhone | Framework |
|---|---|---|
| A: iOS-Musikmediathek | Sync über „Apple Geräte“-App unter Windows | MediaPlayer (`MPMediaQuery`, `MPMusicPlayerController`) |
| B: App-eigener Ordner | Dateien per Apple-Geräte-App „Dateien“ oder vom USB-Stick (Adapter) | AVFoundation (`AVAudioPlayer`/`AVQueuePlayer`), Tags aus Metadaten |

Quelle B ist für die DJ-Dateien wichtig (T10) und unterstützt auch WAV/AIFF/FLAC.

## Schritte
1. [ ] Mediathek-Zugriff + Listen
2. [ ] Wiedergabe-Engine (eine Schnittstelle für beide Quellen)
3. [ ] „Jetzt läuft“-Ansicht: Cover, Zeit, Shuffle, Wiederholen
4. [ ] Hintergrundwiedergabe + Steuerung am Sperrbildschirm
5. [ ] Import-Ordner (Quelle B) mit Indizierung

## Fertig wenn
Ein synchronisiertes Album und eine importierte WAV spielen beide.
