# T02: Build-Pipeline ohne Mac
**Wer:** Claude (Workflow), Nutzer (Accounts, Gerät) · **Status:** in Arbeit · **Grundlage:** ADR-0002, ADR-0005, R04, R06

## Ziel
Jeder Push nach GitHub erzeugt automatisch eine `.ipa`. Sie wird auf dem iPhone mit SideStore installiert und danach täglich automatisch neu signiert, ohne PC.

## Schritte
### Bauen
1. [x] Nutzer: GitHub-Account anlegen bzw. vorhandenen nennen (F1) → github.com/Obermonkey/classicplayer, öffentlich
2. [x] Nutzer: Git für Windows installieren (vorhanden)
3. [x] Repository anlegen, Ordner `C:\Claude_IPod_Classic` pushen
4. [x] Claude: `.github/workflows/build-ipa.yml` fertigstellen (XcodeGen → xcodebuild → `.ipa` packen) — erster Build am 12.12.2026 erfolgreich

### Einmalige Einrichtung am PC
5. [ ] Nutzer: SideStore (Nightly, wegen iOS 26) per Kabel installieren (Anleitung: Claude)
6. [ ] Nutzer: iPhone → Einstellungen → Datenschutz & Sicherheit → Entwicklermodus einschalten (erscheint erst nach Schritt 5), danach unter Allgemein → VPN & Geräteverwaltung dem Entwicklerprofil vertrauen
7. [ ] Nutzer: Kopplungsdatei (Pairing File) erzeugen und in SideStore importieren
8. [ ] Nutzer: LocalDevVPN aus dem App Store installieren

### Auf dem iPhone
9. [ ] Testweise eine leere App über SideStore installieren
10. [ ] Claude: Entscheiden, wie neue Versionen aufs iPhone kommen (`.ipa` herunterladen oder eigene SideStore-Quelle über GitHub Releases)
11. [ ] Nutzer: Kurzbefehle-Automation 1 anlegen (täglich, sofort ausführen): WLAN ein → VPN verbinden → SideStore „Alle Apps aktualisieren“
12. [ ] Nutzer: Kurzbefehle-Automation 2 anlegen (etwas später): VPN trennen → WLAN aus
13. [ ] Test: mehrere Tage beobachten, in SideStore die Refresh-Versuche prüfen
14. [ ] Test: Läuft die Automation, während Geführter Zugriff aktiv ist? (wichtig für T09)
15. [ ] Ablauf in `04_Build/README.md` festhalten, ADR-0005 auf „angenommen“ setzen

## Fertig wenn
Eine leere Test-App aus der Cloud läuft auf dem iPhone und wird über mindestens 8 Tage automatisch erneuert, ohne das iPhone an den PC anzuschließen.

## Rückfall
Klappt die Automation unter iOS 26 nicht: bezahlter Developer-Account (siehe ADR-0005, Folgen).

## Log
- 12.12.2026, 10:43: Erster Cloud-Build erfolgreich (Run 48959120695, ca. 1 Minute).
- 12.12.2026: Erste Test-App per **Sideloadly** (Kabel, neue Apple-ID nur für dieses Gerät) installiert, läuft. Signatur läuft ca. am **19.12.2026** ab → bis dahin SideStore einrichten (Schritte 5–14).
- 12.12.2026: **SideStore/VPN pausiert** auf Wunsch des Nutzers, bis die App „final“ ist. Bis dahin: alle 7 Tage per Kabel mit Sideloadly neu installieren (gleiche `.ipa`, gleiche Apple-ID; Daten bleiben erhalten). Ablaufdatum steht unter Einstellungen › Allgemein › VPN & Geräteverwaltung.
