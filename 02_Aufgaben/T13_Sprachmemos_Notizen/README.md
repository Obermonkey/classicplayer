# T13: Sprachmemos und Notizen
**Wer:** Claude · **Status:** in Arbeit · **Grundlage:** ADR-0006, R07 · **Hängt ab von:** T05

## Ziel
Unter Extras: Sprachmemos aufnehmen und abspielen, Textnotizen lesen (wie im Original).

## Schritte
1. [ ] Sprachmemos: Aufnahme über das Mikrofon (Start/Pause mit Play/Pause), Liste der Aufnahmen, Abspielen, Löschen
2. [ ] Berechtigungstext für das Mikrofon in der Info.plist
3. [ ] Notizen: `.txt`-Dateien aus dem App-Ordner `Notizen/` anzeigen, mit dem Rad blättern

## Fertig wenn
Ein Sprachmemo lässt sich nur mit dem Rad aufnehmen und abspielen, eine importierte Textdatei ist lesbar.

## Log
- 12.12.2026, 13:27: Version 0.6.0 gebaut (grün, **am Gerät zu testen**). Extras › …
  - **Sprachmemos:** „Aufnahme starten“; Play/Pause oder Mitte startet bzw. pausiert, MENU stoppt und sichert. Musik wird dabei pausiert. Dateien als `.m4a` im Ordner `Sprachmemos/` (am PC über die Dateifreigabe erreichbar, nicht Teil der Musikbibliothek). Gespeicherte Memos stehen darunter, neueste zuerst, und spielen über den Player.
  - **Notizen:** Textdateien (`.txt`) im Ordner `Notizen/`, nur lesen wie beim Original; Rad scrollt. Der Ordner wird beim ersten Start mit „Willkommen.txt“ angelegt.
  - Code: `03_App/Features/Extras/`
