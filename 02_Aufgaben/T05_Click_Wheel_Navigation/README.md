# T05: Click-Wheel-Navigation
**Wer:** Claude · **Status:** in Arbeit

## Ziel
Untere Bildschirmhälfte = Click Wheel, obere = Display. Die Bedienung erfolgt vollständig über das Rad.

## Verhalten
| Geste | Wirkung |
|---|---|
| Kreisbewegung | Auswahl hoch/runter; in „Jetzt läuft“ Lautstärke |
| Mitteltaste | Auswählen |
| Oben (MENU) | Zurück |
| Unten | Play/Pause |
| Links / Rechts | Titel zurück/vor (halten = spulen) |
| Haptik | leichter Klick-Ticker pro Schritt (UIImpactFeedbackGenerator) |

## Schritte
1. [ ] Winkelberechnung aus Touchposition, Schwelle pro Schritt
2. [ ] Ereignisse an das Navigationsmodell (T03)
3. [ ] Eigene Gestaltung des Rads (keine Apple-Grafiken), Farbvarianten

## Fertig wenn
Alle Menüs und Wiedergabe lassen sich ohne Tippen ins Display bedienen.

## Log
- 12.12.2026: Erste Fassung: `Core/MenuNavigator.swift` (Menü-Stapel, Auswahl), `UI/ClickWheel/WheelGeometry.swift` (Winkel, 15° pro Schritt, Tastenzonen), `UI/ClickWheel/ClickWheelView.swift` (Drehen, Tippen, Haptik), `UI/Menue/ScreenView.swift` (Display mit Kopfzeile, Akku, Markierung), `UI/PlayerView.swift`, Farbschemata Graphit und Silber (`UI/PlayerTheme.swift`). Statusleiste und Home-Balken ausgeblendet. Offen: Halten = Spulen, Lautstärke in „Jetzt läuft“ (beides mit T04), Feinabstimmung am Gerät.
- 12.12.2026: Ergänzt laut ADR-0006: einstellbare Empfindlichkeit, eigener Klickton (abschaltbar), Halten-Gesten (MENU halten = Hauptmenü, Vor/Zurück halten = spulen, Mitte halten = Kontextmenü).
- 12.12.2026: Rückmeldung des Nutzers zur Optik (F2): Haptik ca. 10 % stärker; Schrift deutlich eckiger, keine Rundungen, etwas mehr Laufweite; keine abgerundeten Ecken; Vor/Zurück als zwei Dreiecke, die sich an der Spitze leicht berühren, plus senkrechter Strich; Play/Pause-Symbol im selben Stil; Kontraste umdrehen: Rad dunkel, Gehäuse grau-metallisch (Vorbild: schwarze Variante).
