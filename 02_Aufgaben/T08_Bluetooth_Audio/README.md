# T08: Bluetooth-Audio
**Wer:** Claude + Nutzer · **Status:** in Arbeit

## Ziel
Ein Bluetooth-Gerät aus der App heraus wählen und verbinden.

## Technik
- Kopplung neuer Geräte geht nur in den iOS-Einstellungen. Darum einmalig vor dem Sperren koppeln (Nutzer).
- In der App: Ausgabe wählen über `AVRoutePickerView` (Systemdialog)
- Anzeige des aktuellen Ausgabegeräts in „Jetzt läuft“

## Fertig wenn
Ein Wechsel zwischen iPhone-Lautsprecher und BT-Kopfhörer klappt aus der App heraus.

## Log
- 13.12.2026, 13:20: Version 0.8.0 gebaut (grün, **am Gerät zu testen**). Einstellungen → **Ausgabe: <Gerät>** öffnet die Systemliste (iPhone, gekoppelte Bluetooth-Geräte, AirPlay); `UI/AudioOutput.swift`. Offen: Anzeige des Ausgabegeräts in „Jetzt läuft“, Test unter Geführtem Zugriff.
