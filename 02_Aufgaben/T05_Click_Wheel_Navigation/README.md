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
- 12.12.2026, 12:53: Version 0.5.0 (grün, **am Gerät zu testen**). Vorlage: Fotos der 7. Generation vom Nutzer (`00_Eingang/Beispiel Bilder/`, nicht im Repo). Ziel laut Nutzer: so nah wie möglich am Original, Echtheit im Vordergrund, Schwächen verbessern. Umgesetzt (eigene Zeichnung, keine Original-Grafiken):
  - Display im Seitenverhältnis 4:3 mit schwarzem Rahmen, Rad dadurch größer
  - Kopfzeile: hellgrauer Verlauf, Titel links, blaues Play/Pause-Symbol und gezeichneter Akku rechts (grün, gelb unter 30 %, rot unter 15 %, Blitz beim Laden)
  - Hauptmenü und Musik-Menü geteilt: Liste links, rechts langsam zoomende Cover, die alle 7 s überblenden
  - Listen: fette schwarze Zeilen, blaue Markierung mit Glanz, Pfeil, schmale Bildlaufleiste bei langen Listen
  - Jetzt läuft: Cover mit Spiegelung links, Titel/Interpret/Album/Sterne/„N von M“ rechts, glänzende Leiste mit Zeiten links und rechts
  - Spulen durch Halten: erst 2 s pro Schritt, nach 2 s 5 s, nach 5 s 10 s (wie das Original beschleunigend; kurze Klangschnipsel beim Spulen sind gewollt wie beim Original)
- Rückmeldung Nutzer zu 0.4.0: alle Funktionen in Ordnung, Rad-Optik „super“.
- Rückmeldung zu 0.5.0: Richtung sehr gut, Spulen super, Schrift gut lesbar, Spiegelung gelungen. Wünsche: Cover-Vorschau höchstens halbe Breite, leere Sterne ohne Bewertung, Display etwas größer bei gleicher Rad-Position.
- 12.12.2026, 13:04: Version 0.5.2 (grün, **am Gerät zu testen**):
  - Cover-Vorschau im Hauptmenü auf 45 % der Breite begrenzt
  - Sterne immer sichtbar, ohne Bewertung als leere Sterne
  - Display seitlich 16 statt 26 pt Rand (größer), Rad an derselben Position wie in 0.5.0
  - Neue Einstellungen: **Rad-Tempo** (Normal 15° / Schnell 11,25° / Langsam 20° pro Schritt), **Haptik** (Normal / Stark / Aus), **Klickton** (Aus / Leise / Laut; eigener, im Code erzeugter Ton, `UI/ClickWheel/ClickSound.swift`)
- Rückmeldung zu 0.5.2: Display-Größe passt, Klickton passt.
- 12.12.2026, 13:14: Version 0.5.3 (grün, **am Gerät zu testen**): Cover-Vorschau im Hauptmenü 52 % der Breite; Cover in „Jetzt läuft“ samt Spiegelung um 9° um die senkrechte Achse gekippt (rechte Kante nach hinten, `NowPlayingView.coverTilt`).
- Rückmeldung zu 0.5.3: Kipprichtung und 9° passen. Spiegelung soll wie auf einer ebenen, waagerechten Spiegelfläche wirken, Cover nach unten minimal ausbleichen.
- 12.12.2026, 13:27 (0.6.0): Cover und Spiegelung werden jetzt mit einer gemeinsamen perspektivischen Projektion gezeichnet (Augenhöhe bei 30 % der Coverhöhe). Die Spiegelung hängt an der schrägen Unterkante und läuft zum selben Fluchtpunkt zusammen wie das Cover. Cover blasst im unteren Drittel leicht aus.
- 13.12.2026, 12:41: Version 0.7.0 gebaut (grün, **am Gerät zu testen**). Display eingesetzt (`UI/DisplayWindow.swift`): leicht abgerundete Ecken, Fase vom Gehäuse in die Tiefe (oben dunkel, unten hell, Licht von oben), schwarzer Glasrand, Innenschatten, leichter Glanz. Rad mit schmalem Spalt zum Gehäuse und zur Mitteltaste, Kante fängt oben Licht. Neue Einstellung **Gehäuse: Graphit / Silber / Schwarz** (`PlayerTheme.Variant`).
- 13.12.2026, 13:05: Version 0.7.1 gebaut (grün, **am Gerät zu testen**). Rückmeldung zu 0.7.0 mit Referenzfoto: Display passt. Neu: gewölbter Gehäuserand (`UI/BodyEdge.swift`, zum Rand hin dunkler, Lichtkante oben links, äußerste Kante im Schatten, folgt den Bildschirmecken). Pfeil `>` nur noch auf der markierten Zeile, in Weiß. Hauptmenü und Musik-Menü: Kopfzeile (Titel, Play/Pause, Akku) nur über der Liste, Cover-Vorschau reicht bis ganz nach oben.
- 13.12.2026, 13:13: Version 0.7.2 gebaut (grün, **am Gerät zu testen**). Rückmeldung zu 0.7.1: Wölbung gut, Radius wirkte zu spitz. Gehäuserand jetzt breiter und weicher (Abfall über ca. 70 pt, breiter weicher Glanz, nur die letzte Kante im Schatten).
- 13.12.2026, 13:40: Version 0.8.1 gebaut (grün, **am Gerät zu testen**). Rückmeldung zu 0.8.0 mit Referenzfoto (graue Front): Wölbung sanfter (Kontrast etwa halbiert, Verlauf über ca. 110 pt, weichere Ecken), Spalten am Rad außen und an der Mitteltaste schmaler und heller. Fehler behoben: „Jetzt läuft“ springt nach 4 s ohne Eingabe von Spulen bzw. Sternen zurück zur Lautstärke (wie beim Original).
- 13.12.2026, 13:55: Version 0.9.0 gebaut (grün, **am Gerät zu testen**). **Lichteffekt** (`UI/LightSource.swift`): Bewegungssensor (30 Hz) verschiebt beim Neigen den Glanz auf Display-Glas, Gehäuserand, Radkante und Mitteltaste leicht; Grundlage folgt der Haltung, im Ruhezustand keine Neuzeichnung (Werte nur in 1-%-Schritten). Stärke folgt der Bildschirmhelligkeit (0,85–1,15). Sensor nur aktiv bei sichtbarer App, Effekt an, Stromsparmodus aus, „Bewegung reduzieren“ aus. Einstellung „Lichteffekt: Ein/Aus“.
- 13.12.2026, 14:06: Version 0.9.1 gebaut (grün, **am Gerät zu testen**). Rückmeldung zu 0.9.0: beim Kippen keine Veränderung erkennbar. Lichteffekt deutlicher: Grundlage passt sich in ca. 10 s statt 3 s an (auch langsames Kippen wirkt), volle Verschiebung schon bei ca. 15°, Lichter wandern weiter, Glanz wird beim Kippen heller. Einstellung jetzt **Lichteffekt: Aus / Ein / Stark** („Stark“ zum Testen, ob der Sensor reagiert).
- 13.12.2026, 14:12: Version 0.9.2 gebaut (grün). Rückmeldung zu 0.9.1: Effekt sichtbar, wirkt aber nicht überzeugend → **Lichteffekt verworfen** und vollständig entfernt (`UI/LightSource.swift` gelöscht, Einstellung entfernt, Glanzflächen wieder fest wie in 0.8.1). Die Akku-Optimierungen aus 0.9.0 bleiben.
- 13.12.2026, 14:18: Version 0.9.3 gebaut (grün). Gehäusewölbung bei gleicher Struktur 5 % kräftiger (Schatten, Glanz und äußere Kante).
- 14.12.2026: Version 0.11.0 (Wunsch Nutzer). **Suche:** Leerzeichen „␣“ als eigenes Zeichen auf dem Rad (zusätzlich weiter über Vor). **Laufender Titel** in allen Listen klar markiert: hellblaues Band mit dunkelblauem Streifen links, dunkelblaue, dickere Schrift, Play-Symbol rechts (auch auf der blauen Markierung). **Buchstabenleiste** links in allen Musiklisten (ab Ebene unter „Musik“): # und A–Z, Anfangsbuchstabe der markierten Zeile fett, Rest blass; Breite zum Testen unter Einstellungen „Buchstabenleiste: 5 % / 8 % / 2 %“ (Standard 5 %, finale Breite folgt nach Test). **Fortschrittsbalken** in „Jetzt läuft“ gewölbt (Röhre mit Lichtreflex) mit schwachem Schatten unter der ganzen Leiste und stärkerem Schatten unter dem bereits gespielten Teil, der mit der Position wächst und beim Zurückspulen schrumpft; gilt auch für die Lautstärkeleiste.
- 15.12.2026, 06:29: 0.11.0-Funktionen erstmals gebaut, als Teil von 0.12.0 (Lauf #39, grün, **am Gerät zu testen**).
- 19.12.2026, 13:33: Version 0.13.0 gebaut (grün, Lauf #40, **am Gerät zu testen**). **Laufschrift** (`UI/MarqueeText.swift`): zu lange Texte laufen nach 1,5 s Pause langsam durch – in Listen nur in der markierten Zeile (Akku, Ruhe), in „Jetzt läuft“ Titel/Interpret/Album (Titel jetzt einzeilig), dazu Cover Flow, Suchtreffer und Kopfzeilentitel. **Uhrzeit** klein und grau mittig in der Kopfzeile (24 h); im Haupt- und Musik-Menü mittig über der linken Hälfte.
- 19.12.2026: Version 0.13.1. **Buchstabenleiste endgültig 5 %** (Entscheidung Nutzer nach Test), Testeinstellung entfernt.
- 29.12.2026: Version 0.13.2 (**am Gerät zu testen**), Fehler aus der Durchsicht des Codes: Taste bleibt nicht mehr „gedrückt“, wenn iOS die Berührung abbricht; schnelles Drehen in nicht alphabetischen Listen springt nicht mehr rückwärts; Interpret in Cover Flow war schwarz auf schwarz; MENU halten sichert Sprachmemo und Weckzeit; Menü wird nicht mehr vom Wecker-Menü überschrieben, wenn man schnell zurückgeht; einmaliger Wecker steht nach dem Klingeln wieder auf „Aus“ (gilt für neu gestellte Wecker); „New York“ hieß in der Weltuhr „Miami“.
- 30.12.2026: 0.13.2 gebaut (Lauf #59), Gerätetest offen.
