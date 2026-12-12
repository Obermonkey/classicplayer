# Rahmenbedingungen (Stand: 12.12.2026)

## Gerät
| | |
|---|---|
| Modell | iPhone 13 mini (A15 Bionic, arm64e) |
| Modellnummer | MNFF3ZD/A (in T01 gegenprüfen) |
| iOS | **26.6.1** |
| Daten | dürfen komplett gelöscht werden |
| SIM | wird nicht gebraucht |
| WLAN | nur kurz täglich für das automatische Neusignieren (ADR-0005) |
| Bluetooth | wird gebraucht |
| Anschluss | Lightning, keine Klinke |

## Werkzeuge beim Nutzer
| | |
|---|---|
| Rechner | **nur Windows, kein Mac** |
| Apple-Developer-Account | **nein**, nur kostenlose Apple-ID |

## Folgen daraus
- **Kein Jailbreak und kein TrollStore** auf iOS 26.6.1. Siehe `01_Recherche/R01_Jailbreak_Status/`.
- **Kein Xcode und kein Apple Configurator** lokal verfügbar. Gebaut wird in der Cloud auf einem macOS-Runner, siehe ADR-0002.
- **Kostenlose Apple-ID**: Eine selbst signierte App läuft nur **7 Tage**. Höchstens 3 eigene Apps gleichzeitig. Neu signiert wird automatisch auf dem iPhone mit SideStore und einer Kurzbefehle-Automation, siehe ADR-0005 und `01_Recherche/R06_Auto_Refresh_SideStore/`.
- **Das iPhone kann nicht als USB-Stick auftreten.** Siehe `01_Recherche/R02_USB_Massenspeicher_CDJ/`.

## Zubehör
- Lightning-auf-USB-Adapter. Empfehlung: Apple „Lightning auf USB 3 Kamera-Adapter“ (mit Stromeingang). Wofür genau er nützt, siehe T10.
- Bluetooth-Kopfhörer
