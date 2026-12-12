# T12: Sperrbildschirm im Player-Look und direkt in den Player
**Wer:** Claude + Nutzer · **Status:** offen · **Grundlage:** ADR-0001, ADR-0003 · **Hängt ab von:** T04 (Wiedergabe)

## Ziel
1. Nach dem Entsperren ist man sofort im Player.
2. Der Sperrbildschirm sieht aus wie unser Player (eigene Gestaltung, keine Apple-Grafiken).

## Was geht und was nicht (ADR-0001: kein Jailbreak)
- Den Sperrbildschirm selbst **ersetzen** kann keine App. Wir können ihn nur **gestalten**:
  | Baustein | Was es bringt | Aufwand |
  |---|---|---|
  | Hintergrundbild | Die App erzeugt ein Bild im Player-Look (Gehäuse + Rad) und speichert es in Fotos; der Nutzer legt es einmal als Sperrbildschirm fest | klein |
  | Live-Aktivität (ActivityKit) | Eigener Bereich auf dem Sperrbildschirm mit Titel, Interpret, Fortschritt im Display-Stil unseres Players | mittel, braucht eine Widget-Erweiterung (zweite App-ID, zählt zu den 10 App-IDs pro Woche) |
  | „Jetzt läuft“ des Systems | Erscheint automatisch, sobald wir Musik abspielen (Steuerung + Cover); Aussehen bestimmt iOS | gratis mit T04 |
  | Sperrbildschirm-Widgets | kleine Anzeigen (z. B. Akku, nächster Titel) | mittel, gleiche Erweiterung wie Live-Aktivität |
- **Direkt im Player landen:** iOS öffnet nach dem Entsperren die App, die zuletzt im Vordergrund war. Mit **Geführter Zugriff** (T09) ist das garantiert, weil man die App gar nicht verlassen kann.

## Schritte
1. [ ] T09 Phase 1 einrichten (Geführter Zugriff) → Entsperren landet im Player
2. [ ] Funktion „Hintergrundbild erzeugen“ in Einstellungen (Bild im aktuellen Farbschema in Fotos sichern)
3. [ ] Nach T04: Live-Aktivität für „Jetzt läuft“ im Display-Stil
4. [ ] Prüfen, ob SideStore die Widget-Erweiterung sauber mitsigniert
5. [ ] Sperrbildschirm aufräumen: Mitteilungen aus, Kontrollzentrum auf dem Sperrbildschirm aus (siehe T09)

## Fertig wenn
Entsperren führt direkt in den Player, und auf dem Sperrbildschirm sind Hintergrund und „Jetzt läuft“ im Player-Look.

## Log
- 12.12.2026: Test des Nutzers: Die iOS-Anzeige „Jetzt läuft“ zeigt mit Cover ein großes Bild und verdeckt das Hintergrundbild (Nutzer hat ein eigenes Hintergrundbild im Player-Look mit Display oben gesetzt). Wunsch: nur Titel + Vor/Zurück im Display-Bereich des Hintergrunds, sonst Anzeige ganz aus.
- Einschätzung: **Keine App kann eine Anzeige frei auf dem Sperrbildschirm platzieren.** Widgets sitzen in festen Plätzen (unter der Uhr), Live-Aktivitäten unten, beide werden von iOS angeordnet. Passgenau über dem gemalten Display geht nicht.
- Umgesetzt (Build 11:43, **am Gerät zu testen**): Einstellungen › „Sperrbildschirm“ mit drei Stufen:
  - **Kompakt** (Standard): iOS-Steuerung ohne Cover → Titel, Interpret, Zurück/Play/Vor, wenig Fläche
  - **Cover**: wie bisher mit großem Cover
  - **Aus**: nichts auf dem Sperrbildschirm, nur das Hintergrundbild. Dann reagieren auch Kopfhörer-/Bluetooth-Tasten nicht.
- Entscheidung über die Variante nach dem Test durch den Nutzer. Eigene Live-Aktivität nur, falls „Kompakt“ nicht reicht.
- 12.12.2026: Test: „Aus“ zeigt trotzdem einen leeren Player (iOS blendet ihn für jede spielende App ein) → Stufe „Aus“ entfernt. Entscheidung des Nutzers: **Kompakt**. Verschieben nach oben ist durch iOS nicht möglich.
