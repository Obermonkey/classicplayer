# ADR-0005: Signieren mit SideStore + Kurzbefehle-Automation
**Status:** vorgeschlagen (wird „angenommen“, sobald der Test in T02 klappt) · **Datum:** 12.12.2026 · **Ersetzt:** ADR-0002 Punkt 3

## Kontext
Mit der kostenlosen Apple-ID läuft die App nach 7 Tagen ab (ADR-0002, R04). Der Nutzer will das iPhone nicht jede Woche an den PC anschließen. Bastelei ist in Ordnung. Der Nutzer hat sich gegen den bezahlten Developer-Account und für die kostenlose Variante mit Automation entschieden.

## Entscheidung
1. Gebaut wird weiter in der Cloud (ADR-0002 Punkt 1 und 2 bleiben).
2. Signiert und installiert wird **auf dem iPhone mit SideStore** statt mit Sideloadly. Sideloadly bzw. der PC wird nur einmal zur Einrichtung gebraucht (SideStore installieren, Kopplungsdatei erzeugen).
3. Eine **Automation in der Kurzbefehle-App** erneuert täglich: WLAN ein → LocalDevVPN verbinden → SideStore „Alle Apps aktualisieren“ → VPN trennen → WLAN aus.
4. Das iPhone braucht dafür kurz **WLAN mit Internet** (z. B. das WLAN zu Hause).

Details und Quellen: `01_Recherche/R06_Auto_Refresh_SideStore/`.

## Folgen
- Von den 3 erlaubten eigenen Apps sind 2 belegt (SideStore, unsere App).
- WLAN ist nicht mehr „nicht gebraucht“, sondern wird kurz für die Erneuerung gebraucht.
- Es ist ungeklärt, ob die Automation während „Geführter Zugriff“ (ADR-0003) läuft. Muss in T02/T09 getestet werden.
- Scheitert die Automation unter iOS 26 dauerhaft, ist der Rückfall: bezahlter Developer-Account (1 Jahr Laufzeit). Dann würde auch Phase 2 aus ADR-0003 (Single App Mode) einfacher.
