# ADR-0001: Kein Jailbreak, stattdessen eigene App + Sperrmodus
**Status:** angenommen · **Datum:** 12.12.2026

## Kontext
Auf dem Gerät läuft iOS 26.6.1. Für A15 gibt es dafür weder einen öffentlichen Jailbreak noch TrollStore (Details: `01_Recherche/R01_Jailbreak_Status/`). Ein Downgrade ist nicht möglich, weil Apple keine alten Versionen mehr signiert.

## Entscheidung
Die iPod-Funktionen kommen aus einer **eigenen App**, auf die das Gerät gesperrt wird. Tiefer ins System greifen wir nicht ein.

## Folgen
- Statusleiste, Sperrbildschirm, Mitteilungen und Kontrollzentrum bleiben iOS-Standard. Wir können sie nur über Einstellungen reduzieren.
- Hardware-Tasten lassen sich nicht frei umbelegen. Lautstärketasten funktionieren normal.
- Erscheint ein Jailbreak für iOS 26.6.1 auf A15, wird diese ADR neu bewertet. **Darum das Gerät nicht updaten.**
