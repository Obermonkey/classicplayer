# T09: Kiosk-Sperre
**Wer:** Nutzer (Anleitung: Claude) · **Status:** offen · **Grundlage:** ADR-0003, R03

## Ziel
Das iPhone zeigt nur noch die App.

## Phase 1: Geführter Zugriff
1. [ ] Einstellungen → Bedienungshilfen → Geführter Zugriff → an, Code festlegen
2. [ ] Zeitlimits aus, Lautstärketasten erlauben
3. [ ] App öffnen → Seitentaste 3× drücken → Starten
4. [ ] Mitteilungen für alle Apps aus, Kontrollzentrum auf dem Sperrbildschirm aus

## Phase 2 (später): Single App Mode
Erst nach Klärung der Signatur-Laufzeit (ADR-0003).

## Fertig wenn
Man kommt ohne Code nicht aus der App heraus.

## Hinweis
Geführter Zugriff sorgt auch dafür, dass man nach dem Entsperren direkt im Player landet (Wunsch des Nutzers, siehe T12).
