# 04_Build: Bauen und Installieren ohne Mac
Grundlage: ADR-0002, ADR-0005, R04, R06. Wird in T02 Schritt für Schritt ausgefüllt.

## Kurzablauf
1. Änderungen nach GitHub pushen
2. GitHub → Actions → „Build IPA“ → Artefakt `ClassicPlayer.ipa`
3. `.ipa` auf dem iPhone mit SideStore installieren (genauer Weg wird in T02 festgelegt)
4. Neu signiert wird täglich automatisch per Kurzbefehle-Automation (ADR-0005)

## Benötigte Programme (Windows)
| Programm | Zweck |
|---|---|
| Apple Geräte (Microsoft Store) | USB-Treiber, Musik-Sync |
| Git für Windows | Code nach GitHub pushen |
| Sideloadly | nur einmalig: SideStore aufs iPhone bringen |

## Bekannte Probleme
(werden hier gesammelt)
