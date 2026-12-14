# Werkzeug: Musik aufbereiten (Windows)
Hilfsskripte, um eigene MP3-Sammlungen vor dem Kopieren auf das iPhone aufzuräumen: Tags setzen, Dateinamen bereinigen, nach Genre sortieren. Läuft mit Bordmitteln von Windows (PowerShell 7 + .NET), ohne Python, ffmpeg oder Zusatzprogramme. Gehört nicht zur App und wird nicht mitgebaut.

| Datei | Zweck |
|---|---|
| `Id3.cs` | Eigener ID3v2-Leser/-Schreiber. Lässt alle nicht angefassten Frames unverändert (Cover, BPM, Tonart, DJ-Daten wie GEOB). v2.3 bleibt v2.3 (UTF-16), v2.4 bleibt v2.4 (UTF-8), v2.2 wird zu v2.3, der alte ID3v1-Block wird entfernt. Die Audiodaten werden Byte für Byte übernommen. |
| `dump.ps1` | Liest alle MP3s eines Ordners und schreibt die Tags als Tabelle (TSV). `-Root <Ordner> -Out <datei.tsv>` |
| `apply.ps1` | Wendet eine Zuordnungsliste an. `-Root <Eingang> -Mapping <liste.txt> [-DryRun]` |
| `cover.ps1` | Erzeugt schlichte, eigene Sammlungs-Cover (Farbverlauf + Genre-Name) für Titel ohne Bild. |

## Zuordnungsliste
Eine Zeile pro Datei, Trennzeichen `|`:
```
relativer/Pfad.mp3|Interpret|Titel|Genre|Album|Tracknummer
```
- **Album leer** → Titel kommt in die Sammlung „<Genre> Sammlung“, Albuminterpret „Verschiedene Interpreten“, Kompilation = ja. So zeigen iTunes und MyPod wenige volle Alben statt vieler Einzel-Alben.
- **Album gesetzt, keine Tracknummer** → echtes Album, Albuminterpret = Interpret.
- **Tracknummer gesetzt** → DJ-Set: Ordner `Musik/<Album>/`, Dateiname `NN - Interpret - Titel.mp3`, Reihenfolge bleibt.
- Ergebnis: `<Root>/Musik/<Genre>/Interpret - Titel.mp3`. Kommentare mit Download-Links werden entfernt, fehlende Cover ergänzt.

## Ablauf
1. `dump.ps1` → Tabelle ansehen.
2. Zuordnungsliste schreiben.
3. `apply.ps1 -DryRun` → zeigt die neuen Namen, ändert nichts.
4. `apply.ps1` → schreibt Tags, benennt um, verschiebt. Protokoll `Musik/_Umbenennung_<Datum>.csv`.
5. Leere alte Ordner löschen, `dump.ps1` erneut zur Kontrolle.

**Achtung:** Ohne `-DryRun` werden die Originale direkt geändert. Vorher eine Kopie anlegen, wenn kein Rückweg gewünscht ist.

## Ganze Mediathek neu ordnen (`mediathek.ps1`)
Baut aus einer Kopie der MyPod-Dokumente eine Mediathek nach iTunes-Schema (ADR-0007): `Interpret/Album/NN Titel.mp3`, Sampler unter `Compilations/`, Einzeltitel als Singles, `.m3u8`-Wiedergabelisten für Genres und Sets. Entfernt Dubletten (gleiche Audiodaten), Artefakte in Titeln und Download-Kommentare, ergänzt fehlende Cover.
- `mediathek.ps1 [-In <Kopie>] [-Out <Ziel>]` → Probelauf, schreibt `_Mediathek_Plan.csv` neben den Eingang.
- `mediathek.ps1 -Apply` → schreibt die neue Mediathek. Die Quelle bleibt unverändert, das Ziel darf noch nicht existieren.
- Alben mit Titellisten und Sonderfälle stehen in `mediathek_alben.ps1`.
