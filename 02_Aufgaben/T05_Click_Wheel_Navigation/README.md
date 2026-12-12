# T05: Click-Wheel-Navigation
**Wer:** Claude · **Status:** offen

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
