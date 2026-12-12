# T09: Kiosk-Sperre
**Wer:** Nutzer (Anleitung: Claude) · **Status:** in Arbeit · **Grundlage:** ADR-0003, R03

## Ziel
Das iPhone zeigt nur noch die App. Nach dem Entsperren landet man direkt im Player (Wunsch aus T12).

## Phase 1: Geführter Zugriff (Test ab 12.12.2026)
### Einmal einrichten
1. [ ] Einstellungen › Bedienungshilfen › Geführter Zugriff → **ein**
2. [ ] Dort › Codeeinstellungen › „Code für geführten Zugriff festlegen“ (eigener Code, nicht der Sperrcode) und **Face ID** einschalten (zum Beenden)
3. [ ] Dort › Zeitlimits: Ton/Ansage nach Wunsch
4. [ ] Dort › **Automatische Sperre**: z. B. 1 Minute (sonst bleibt der Bildschirm während des Geführten Zugriffs an)
5. [ ] Dort › **Bedienungshilfenkurzbefehl** → ein (Seitentaste 3× startet/beendet)

### Starten
6. [ ] MyPod öffnen → **Seitentaste 3×** drücken → „Geführter Zugriff“
7. [ ] Unten links „Optionen“: **Seitentaste an** (sonst lässt sich das Gerät nicht sperren), **Lautstärketasten an**, **Berühren an**, Bewegung nach Wunsch, Tastaturen aus, Zeitlimit aus
8. [ ] Oben rechts „Starten“

### Beenden / wieder an alles heran
- Seitentaste 3× → Face ID oder Code → oben links „Beenden“
- Code vergessen: Neustart erzwingen (Lauter kurz, Leiser kurz, Seitentaste halten bis zum Logo) beendet den Geführten Zugriff
- Nach jedem Neustart ist er aus und muss in MyPod neu gestartet werden (Schritt 6–8)

### Testen
9. [ ] Sperren und Entsperren → MyPod erscheint direkt
10. [ ] Musik läuft bei gesperrtem Bildschirm weiter, Vor/Zurück im Sperrbildschirm geht
11. [ ] Wischen von unten/oben öffnet nichts (Homescreen, Kontrollzentrum, Mitteilungen gesperrt)
12. [ ] Beenden mit Face ID klappt

## Hinweis zur 7-Tage-Signatur
Läuft die Signatur ab, startet MyPod nicht mehr (App und Musik bleiben aber auf dem Gerät). Der Geführte Zugriff lässt sich trotzdem mit Seitentaste 3× + Face ID/Code beenden. Danach per Kabel mit Sideloadly neu installieren.

## Phase 2 (später): Single App Mode
Erst nach Klärung der Signatur-Laufzeit (ADR-0003).

## Fertig wenn
Man kommt ohne Code/Face ID nicht aus der App heraus, und Entsperren führt direkt in MyPod.
