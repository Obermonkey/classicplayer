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
