# ADR-0007: Mediathek im iTunes-Schema, Wiedergabelisten nur aus .m3u-Dateien
**Status:** angenommen · **Datum:** 14.12.2026 · **Grundlage:** Rückfragen an den Nutzer vom 14.12.2026, T04

## Kontext
Die Musik auf dem iPhone lag gemischt vor: nach Genre sortierte Einzeltitel in „<Genre> Sammlung“-Alben, ganze Alben in frei benannten Ordnern mit Artefakten in Titeln und lückenhaften Tags. Der Nutzer möchte eine durchgehend geordnete Bibliothek nach iTunes-Logik, die sich in einem Schritt auf das iPhone ziehen lässt. MyPod machte bisher aus jedem obersten Ordner eine Wiedergabeliste.

## Entscheidung
1. **Ablage:** `Interpret/Album/NN Titel.mp3` wie iTunes. Sampler mit verschiedenen Interpreten unter `Compilations/<Album>/Interpret - Titel.mp3` (Kompilation = ja, Albuminterpret „Verschiedene Interpreten“).
2. **Einzeltitel ohne Album** werden **Singles**: Album „<Titel> - Single“, Albuminterpret = Interpret, Tracknummer 1/1. Das Genre bleibt im Genre-Tag erhalten. Die bisherigen „<Genre> Sammlung“-Alben entfallen.
3. **Titel, die nicht auf dem gesammelten Album sind** (Live-Versionen, Remixe, Bonustitel), werden ebenfalls Singles. Seltene ABBA-Titel kommen auf ihr Original-Studioalbum, B-Seiten werden Singles.
4. **Wiedergabelisten** sind `.m3u8`-Dateien neben der Musik (Genres, DJ-Set „Bassstelze WarmUP“, „DJ-Sets“). MyPod zeigt unter „Wiedergabelisten“ nur noch On-The-Go und diese Dateien; Ordner werden dort nicht mehr gelistet. Ordner bleiben unter Musik → Ordner durchsuchbar.

## Folgen
- Die Albenliste wird länger (jede Single ist ein eigenes Album), dafür steht alles korrekt beim Interpreten und in Cover Flow.
- Wer Ordner als Wiedergabeliste nutzen will, legt eine `.m3u8` an (z. B. aus iTunes, rekordbox oder Serato exportiert).
- Werkzeug: `03_App/Tools/MusikAufbereiten/mediathek.ps1` mit den Zuordnungen in `mediathek_alben.ps1`.
