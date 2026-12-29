# Werkzeug: Musik aufbereiten (Windows)
Hilfsskripte, um eigene MP3-Sammlungen vor dem Kopieren auf das iPhone aufzuräumen: Tags setzen, Dateinamen bereinigen, nach iTunes-Schema ordnen. Läuft mit Bordmitteln von Windows (PowerShell 7 + .NET), ohne Python, ffmpeg oder Zusatzprogramme. Gehört nicht zur App und wird nicht mitgebaut.

| Datei | Zweck |
|---|---|
| `Id3.cs` | Eigener ID3v2-Leser/-Schreiber. Lässt alle nicht angefassten Frames unverändert (Cover, BPM, Tonart, DJ-Daten wie GEOB). v2.3 bleibt v2.3 (UTF-16), v2.4 bleibt v2.4 (UTF-8), v2.2 wird zu v2.3, der alte ID3v1-Block wird entfernt. Die Audiodaten werden Byte für Byte übernommen. |
| `dump.ps1` | Liest alle MP3s eines Ordners und schreibt die Tags als Tabelle (TSV). `-Root <Ordner> -Out <datei.tsv>` |
| `mediathek.ps1`, `mediathek_alben.ps1` | Baut die ganze Mediathek nach ADR-0007, siehe unten. |
| `zusatz.ps1`, `zusatz_alben.ps1` | Ordnet einen Nachschub ganzer Alben (ein Ordner je Album) nach ADR-0007, siehe unten. |
| `cover.ps1` | Erzeugt schlichte, eigene Sammlungs-Cover (Farbverlauf + Genre-Name) für Titel ohne Bild. |

## Ganze Mediathek neu ordnen (`mediathek.ps1`)
Baut aus einer Kopie der MyPod-Dokumente eine Mediathek nach iTunes-Schema (ADR-0007): `Interpret/Album/NN Titel.mp3`, Sampler unter `Compilations/`, Einzeltitel als Singles, `.m3u8`-Wiedergabelisten für Genres und Sets. Entfernt Dubletten (gleiche Audiodaten), Artefakte in Titeln und Download-Kommentare, ergänzt fehlende Cover.
- `mediathek.ps1 [-In <Kopie>] [-Out <Ziel>]` → Probelauf, schreibt `_Mediathek_Plan.csv` neben den Eingang.
- `mediathek.ps1 -Apply` → schreibt die neue Mediathek. Die Quelle bleibt unverändert, das Ziel darf noch nicht existieren.
- Alben mit Titellisten und Sonderfälle stehen in `mediathek_alben.ps1`.

## Nachschub ganzer Alben (`zusatz.ps1`)
Für neue Alben, ohne die bestehende Mediathek anzufassen: Titellisten in `zusatz_alben.ps1` eintragen, dann
- `zusatz.ps1 [-In <Eingang>] [-Out <Ziel>]` → Probelauf, meldet fehlende und nicht zuordenbare Titel, schreibt `<Eingang>_Plan.csv`.
- `zusatz.ps1 -Covers <Ordner mit <Kürzel>.jpg> -Apply` → schreibt Titel, Tags, ein Album-Cover je Titel und Wiedergabelisten.
