# T07: Uhr, Stoppuhr und Wecker
**Wer:** Claude · **Status:** offen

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
