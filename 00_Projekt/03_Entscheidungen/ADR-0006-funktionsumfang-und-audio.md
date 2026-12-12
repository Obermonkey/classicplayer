# ADR-0006: Funktionsumfang wie das Original, Musik aus eigenen Dateien, Audio über AVAudioEngine
**Status:** angenommen · **Datum:** 12.12.2026 · **Grundlage:** R07, Rückfragen an den Nutzer vom 12.12.2026

## Kontext
Der Nutzer möchte die App so aufbauen wie das Original (Benutzerhandbuch, R07), dazu ausgewählte Verbesserungen aus der Community. Die Musik liegt als MP3-Ordner auf einem USB-Stick.

## Entscheidung
1. **Bedienung und Menübaum** folgen dem Original (R07). Aussehen, Symbole, Töne und Name bleiben eigene Gestaltung (CLAUDE.md Regel 6).
2. **Musikquelle:** nur eigene Dateien im App-Ordner. Import über die Dateien-App (vom USB-Stick über den Adapter oder per PC) oder direkt in der App. Zusätzlich zu Interpreten/Alben/Titeln/Genres gibt es ein Menü **„Ordner“**. Die iOS-Musikmediathek wird **nicht** angebunden (ersetzt Quelle A aus T04).
3. **Lautstärke:** In der App regelt das Rad in „Jetzt läuft“ die **Systemlautstärke** (wie die Tasten). Auf dem Sperrbildschirm gelten die Tasten des iPhones.
4. **Audio-Technik:** `AVAudioEngine` mit `AVAudioPlayerNode` statt `AVQueuePlayer`, damit lückenlose Wiedergabe, EQ, Überblenden und Lautstärkeausgleich möglich sind. Formate: MP3, AAC/M4A, ALAC, WAV, AIFF, FLAC.
5. **Extras:** Uhr, Weltuhr, Wecker, Sleep-Timer, Stoppuhr (bereits in T07), Sprachmemos, Notizen. **Nicht:** Kontakte, Kalender, Genius, Podcast-Store, Anzeigensperre (übernimmt die iPhone-Sperre).
6. **Community-Verbesserungen:** FLAC/WAV, lückenlose Wiedergabe, einstellbare Rad-Empfindlichkeit, eigener Klickton (abschaltbar), Akzentfarbe passend zum Cover, Überblenden, Lautstärkeausgleich, EQ.
7. **Sperrbildschirm:** iOS-Steuerung „Jetzt läuft“ (Vor/Zurück/Pause, Cover) ab T04; eigene Live-Aktivität im Player-Look mit Vor/Zurück in T12.

## Folgen
- Kein Zugriff auf Apple-Music-Titel. Alles, was laufen soll, muss als Datei importiert werden.
- Die Systemlautstärke lässt sich nur über einen bekannten Umweg (`MPVolumeView`) setzen. Muss unter iOS 26 getestet werden.
- Lückenlose Wiedergabe klappt zwischen Titeln mit gleichem Audioformat (Abtastrate, Kanäle). Wechselt das Format, entsteht eine kurze Pause.
