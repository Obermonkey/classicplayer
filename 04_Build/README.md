# 04_Build: Bauen und Installieren ohne Mac
Grundlage: ADR-0002, ADR-0005, R04, R06.

## Kurzablauf
1. Änderungen nach GitHub pushen, der Build startet von selbst.
2. GitHub → Actions → „Build IPA“ → oberster grüner Lauf → Artefakt `ClassicPlayer-ipa` herunterladen und entpacken.
3. `.ipa` mit Sideloadly per Kabel installieren, immer mit derselben Apple-ID. Die App vorher nicht löschen.
4. Die Signatur gilt 7 Tage. Eine laufende App bleibt danach nutzbar, startet aber nicht mehr neu (R06, Test 29.12.2026). SideStore mit automatischer Erneuerung (ADR-0005) ist zurückgestellt.

## Benötigte Programme (Windows)
| Programm | Zweck |
|---|---|
| iTunes | USB-Treiber, Musik über die Dateifreigabe |
| Git für Windows | Code nach GitHub pushen |
| Sideloadly | App signieren und installieren |

## Bekannte Probleme
- Lauf bricht nach ca. 15 Minuten ohne Runner-Namen ab: kein Mac frei, kein Codefehler. Später erneut starten.
- Seit 30.12.2026 laufen vier Mac-Sorten parallel. Der Lauf kann insgesamt rot sein, obwohl eine Sorte fertig wurde: Entscheidend ist, ob unten das Artefakt `ClassicPlayer-ipa` steht.
- Compiler-Fehler und -Warnungen stehen als Anmerkungen auf der Seite des Laufs.
