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
8. [x] Überblenden, Lautstärkeausgleich, EQ, Akzentfarbe aus Cover (0.4.0)
9. [x] Testmusik aufbereitet: Namen, Tags, Genres, Cover → `musik_aufbereitung.md`

## Fertig wenn
Der Testordner aus `00_Eingang/` und eine FLAC-Datei spielen lückenlos, auch bei gesperrtem Bildschirm, und lassen sich vom Sperrbildschirm aus weiterschalten.

## Log
- 12.12.2026, 11:27: Version 0.2.0 gebaut (Cloud-Build grün, **auf dem Gerät noch nicht getestet**). Schritte 1–6 im Code umgesetzt: `Core/Library/` (Scan, Tags, Cover, Cache, Import), `Core/Playback/` (AVAudioEngine, lückenlos, Sperrbildschirm-Steuerung), `Core/AppModel.swift` (Menübaum wie R07), `Features/Musik/NowPlayingView.swift` (Rad = Systemlautstärke, Mitte = Spulen), Halten-Gesten im Rad. Wiedergabelisten = oberste Ordner.
- 12.12.2026, 12:09: Version 0.3.0 gebaut (grün, **am Gerät zu testen**): Cover Flow, Suchen (Rad wählt Buchstaben, Mitte = eingeben, Vor = Leerzeichen, Zurück = löschen, MENU = Ergebnisliste), On-The-Go (Mitte halten auf Titel oder in „Jetzt läuft“), Bewertung (in „Jetzt läuft“ Mitte drücken: Lautstärke → Spulen → Sterne), Schnellsprung mit Buchstaben bei schnellem Drehen in Listen ab 25 Einträgen. Neues Design laut Rückmeldung (T05-Log).
- 12.12.2026, 12:25: Version 0.4.0 gebaut (grün, **am Gerät zu testen**): Klang-Block aus ADR-0006. Unter Einstellungen: **Equalizer** (16 eigene Voreinstellungen, 10 Bänder, automatische Vorabsenkung gegen Übersteuern), **Überblenden** (Aus = lückenlos, 2/4/6/8/12 s; zwei Player im Wechsel), **Lautstärkeausgleich** (misst jeden Titel einmal beim ersten Abspielen, Ziel −16 dBFS, max. ±9 dB, Ergebnis in `loudness.json` gespeichert), **Farben vom Cover** (Markierungsfarbe aus dem kräftigsten Farbton des Covers; graue Cover behalten Blau). Code: `Core/Playback/EQPreset.swift`, `LoudnessCache.swift`, `UI/CoverColor.swift`.
- 13.12.2026, 12:41: Version 0.7.0 gebaut (grün, **am Gerät zu testen**). Fehler behoben: Beim Ein-/Ausschalten des Geführten Zugriffs startete pausierte Musik (Unterbrechung endete mit „weiterspielen“, egal ob vorher gespielt wurde). Jetzt wird nur fortgesetzt, wenn vorher Musik lief; kurze Unterbrechungen ohne Ende werden beim Zurückkehren in die App aufgelöst. Neu: **Wiedergabe merken** – Warteschlange, Titel und Position werden gespeichert (alle 5 s beim Abspielen, bei jedem Wechsel und beim Verlassen der App) und nach dem Neustart pausiert an derselben Stelle geladen.
- 13.12.2026, 13:20: Version 0.8.0 gebaut (grün, **am Gerät zu testen**). Aus R08: **Lesezeichen** für Titel ab 10 Minuten (DJ-Mixe, Sets): Position wird gemerkt und beim nächsten Start dort fortgesetzt, am Ende gelöscht; Einstellung „Position merken: Lange Titel / Aus“. **.m3u/.m3u8-Wiedergabelisten**: werden aus dem App-Ordner gelesen und unter Wiedergabelisten vor den Ordnern gezeigt; Pfade von anderen Rechnern werden über Ordner+Dateiname, Dateiname oder „Interpret - Titel“ zugeordnet (`Core/Library/M3UPlaylist.swift`). Import über Dateien-App/USB-Stick nimmt .m3u mit.
- 13.12.2026, 13:55: Version 0.9.0 – Akku-Durchsicht des ganzen Codes, umgesetzt ohne Funktionsänderung: Audio-Engine wird nach 60 s Pause angehalten (vorher lief die Audio-Hardware im Pausenzustand und nach dem Start dauerhaft weiter); Zeit-Takt im Hintergrund 1 s statt 0,25 s; Bibliothek wird beim Entsperren nur neu eingelesen, wenn sich der Musikordner oder seine direkten Unterordner geändert haben (sonst höchstens alle 30 min); Cover-Diashow pausiert bei aus­geschaltetem Bildschirm; Stoppuhr- und Aufnahme-Anzeige ticken nur, wenn sie laufen; Lautheitsmessung mit niedriger Priorität.
- 13.12.2026, 14:53: Version 0.10.0 gebaut (grün, **am Gerät zu testen**). Neu: **Als Nächstes abspielen**. Mitte halten auf einem Titel öffnet die Auswahl „Als Nächstes abspielen / Zu On-The-Go hinzufügen / Abbrechen“ (Entscheidung Nutzer: wie beim späteren Original; On-The-Go braucht damit einen Druck mehr, in „Jetzt läuft“ fügt Mitte halten weiter direkt zu On-The-Go hinzu). Mehrere vorgemerkte Titel reihen sich in Reihenfolge hinter dem aktuellen ein; wird eine neue Liste gestartet, bleiben sie erhalten und laufen direkt nach dem gewählten Titel (Entscheidung Nutzer). Technisch: lückenlose Vorbereitung des Folgetitels erst 15 s vor Titelende, damit Vormerken bis dahin ohne Unterbrechung wirkt; danach wird einmal kurz neu geplant.
- 13.12.2026: 0.10.0 am Gerät getestet (Nutzer): Als Nächstes, Reihenfolge, lückenlose Übergänge und neue Liste funktionieren.
- 14.12.2026: Gesamte Mediathek aus dem iPhone-Backup neu geordnet (618 Dateien, iTunes-Schema, 10 .m3u8-Wiedergabelisten), Details in musik_aufbereitung.md, Entscheidung ADR-0007. Version 0.12.0: Wiedergabelisten zeigt nur noch On-The-Go und .m3u-Dateien, keine Ordner mehr (**zu bauen und am Gerät zu testen**).
- 15.12.2026, 06:29: Version 0.12.0 (enthält 0.11.0) gebaut (grün, Lauf #39, **am Gerät zu testen**). Vorher sechs Läufe ohne zugeteilten Mac-Runner abgebrochen (#33–#38).
- 29.12.2026: Version 0.13.2 (Wunsch Nutzer: Code vollständig aufräumen, **am Gerät zu testen**). **Altlasten entfernt:** ungenutzte Funktionen und Farbwerte, doppelte Codestellen zusammengelegt (Speicherorte, Titelsuche per ID, Playlist-Index nur noch einmal statt je Liste), altes Skript `apply.ps1` (Schema vor ADR-0007), Trigger-Datei. **Behobene Fehler (Durchsicht des Codes):**
  - Wiedergabe: Startet der Ton nicht (z. B. während eines Anrufs), bleibt der Titel stehen; vorher sprang die App bis ans Ende der Liste.
  - „Als Nächstes“: nach Zurückspringen werden keine bereits gespielten oder normalen Titel mehr in die neue Liste übernommen.
  - Wiederholen/Überblenden in den letzten 15 s eines Titels umgestellt: wirkt sofort. Pause mitten im Überblenden: kein Lautstärkesprung mehr.
  - Lange Titel mit gemerkter Position behalten sie auch, wenn sie automatisch als nächster Titel starten.
  - Spulen am Titelende springt nicht mehr im folgenden Titel.
  - Import während des Einlesens: neue Titel erscheinen sofort.
- 30.12.2026, 09:29: Version 0.13.2 erstmals gebaut (grün auf macos-26-intel, Lauf #59, **am Gerät zu testen**), keine Fehler. Einzige Code-Warnung: `appWasSuspended` in `PlaybackEngine.handleInterruption` ist seit iOS 16 wirkungslos; beim nächsten Codestand samt Parameter `reason` entfernen (ebenso `.github/workflows/build-trigger.txt`).
