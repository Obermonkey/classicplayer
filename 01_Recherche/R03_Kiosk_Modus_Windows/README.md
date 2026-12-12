# R03: Kiosk-Modus ohne Mac
**Datum:** 12.12.2026 · **Sicherheit:** bestätigt (Apple-Doku); iMazing-Lizenzbedingungen vor Nutzung prüfen

## Optionen
| Option | Betreuung nötig | Windows | Aus der App herauskommen | Nach Neustart |
|---|---|---|---|---|
| **Geführter Zugriff** (Einstellungen → Bedienungshilfen) | nein | n/a | mit Code / Face ID | App manuell öffnen |
| **Single App Mode** über Apple Configurator | ja | **nein** (nur macOS) | nicht möglich | startet automatisch |
| **Single App Mode** über iMazing Configurator | ja | ja | nicht möglich | startet automatisch |
| Autonomous Single App Mode (API in der App) | ja + MDM-Profil | – | App entscheidet selbst | – |

## Risiko
Single App Mode zusammen mit einer App, die nach 7 Tagen abläuft (kostenlose Apple-ID), kann das Gerät aussperren. → ADR-0003

## Quellen
- https://support.apple.com/guide/apple-configurator-mac/cadbf9c172
- https://imazing.com/guides/how-to-put-iphone-ipad-in-single-app-mode-multiple-devices
