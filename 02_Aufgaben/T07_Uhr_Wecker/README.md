# T07: Uhr, Stoppuhr und Wecker
**Wer:** Claude · **Status:** in Arbeit

## Ziel
Uhrzeit, Stoppuhr und ein Wecker, der zuverlässig klingelt.

## Technik
- Wecker über **AlarmKit** (ab iOS 26): Systemwecker für Drittanbieter-Apps, klingelt auch bei geschlossener App und im Lautlos-Modus. API in T07 an der aktuellen Apple-Doku prüfen.
- Optional: Weckton aus der eigenen Musik

## Schritte
1. [ ] Uhr-Ansicht
2. [ ] Stoppuhr
3. [ ] Wecker anlegen, bearbeiten, löschen (AlarmKit-Berechtigung)

## Fertig wenn
Ein Wecker klingelt, obwohl die App beendet ist.

## Ergänzung 12.12.2026 (ADR-0006)
Zusätzlich: **Weltuhr** (Städte hinzufügen/löschen) und **Sleep-Timer** (Musik nach X Minuten stoppen), Stoppuhr mit Runden und Verlauf (kürzeste, längste, durchschnittliche Runde) wie im Original (R07).

## Log
- 12.12.2026, 13:27: Version 0.6.0 gebaut (grün, **am Gerät zu testen**). Extras › …
  - **Wecker:** Ein/Aus, Zeit (Rad dreht, Mitte wechselt Stunde/Minute, MENU sichert), Wiederholen (Einmal / Täglich / Mo–Fr). Gestellt als Systemwecker über AlarmKit, klingelt also auch bei geschlossener App. Beim ersten Einschalten fragt iOS nach der Erlaubnis. Klingelton ist der Systemton (eigene Musik als Weckton: später prüfen).
  - **Schlaf-Timer** (im Wecker-Menü wie beim Original): Aus / 15–120 Min., pausiert danach die Musik.
  - **Uhren:** Ortszeit plus Weltuhren, „Uhr hinzufügen“ über Region › Stadt (eigene Liste mit 41 Städten). Mitte öffnet die große Uhr (analog, hell am Tag, dunkel nachts), Mitte halten auf einer Weltuhr entfernt sie.
  - **Stoppuhr:** Play/Pause startet/stoppt, Mitte = Runde (läuft) bzw. Zurücksetzen (gestoppt); schnellste und langsamste Runde markiert.
  - Code: `03_App/Features/Uhr/`
