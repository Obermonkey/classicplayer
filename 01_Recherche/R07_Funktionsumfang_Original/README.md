# R07: Funktionsumfang des Originals und was die Community daran ändert
**Datum:** 12.12.2026 · **Sicherheit:** Funktionsliste bestätigt (Benutzerhandbuch des Originals, lokal in `00_Eingang/`, nicht im Repo); Community-Meinungen unsicher (vor allem ältere Forenbeiträge)

## Frage
Was kann das Original laut Handbuch, was davon geht auf dem iPhone, und was loben, kritisieren und verändern Nutzer typischerweise?

## Grundsatz (CLAUDE.md Regel 6)
Nachgebaut werden **Menüstruktur, Bedienlogik und Funktionen**. Grafiken, Symbole, Töne, Schrift und Name sind **eigene Gestaltung**. Kein Apple-Logo, kein „iPod“ in der App.

## Bedienung laut Handbuch
| Aktion | Wirkung |
|---|---|
| Rad drehen | Markierung bewegen; in „Jetzt läuft“: Lautstärke |
| Schnell drehen in langen Listen | Buchstabe wird eingeblendet, Sprung nach Anfangsbuchstabe |
| Mitte | Auswählen |
| Mitte halten | Kontextmenü (Interpret suchen, Album suchen, zu On-The-Go hinzufügen) |
| MENU | Zurück; **halten** = zurück ins Hauptmenü |
| Play/Pause | Start/Pause; **halten** = Ausschalten |
| Vor | nächster Titel; **halten** = vorspulen |
| Zurück | Titelanfang, **zweimal** = vorheriger Titel; **halten** = zurückspulen |
| „Jetzt läuft“: Mitte mehrfach | wechselt Rad-Modus: Lautstärke → Zeitleiste (spulen) → Bewertung (Sterne) → Zufall → Liedtext |
| Kopfzeile | Menütitel, Wiedergabe-/Pause-Symbol, Akku (Laden/voll), Schloss bei Sperre, optional Uhrzeit |
| Pfeil rechts in der Zeile | führt in ein Untermenü |

## Menübaum laut Handbuch
- **Hauptmenü** (anpassbar): Musik · Videos · Fotos · Podcasts · Extras · Einstellungen · Zufällige Titel · Jetzt läuft
- **Musik** (anpassbar): Cover Flow · Wiedergabelisten (inkl. On-The-Go) · Interpreten · Alben · Titel · Genres · Komponisten · Hörbücher · Suchen
- **Jetzt läuft:** Cover, Titel/Interpret/Album, „3 von 12“, Zeitleiste mit vergangener/verbleibender Zeit, Sterne, Symbole für Zufall/Wiederholen
- **Extras:** Wecker (Wecker stellen, Ruhezustand/Sleep-Timer) · Uhr + Weltuhr · Stoppuhr mit Runden und Verlauf · Spiele · Anzeigensperre (Zahlencode) · Kontakte · Kalender · Notizen · Sprachmemos
- **Fotos:** Alben, Diashow mit Musik, Übergängen, Wiederholung
- **Einstellungen:** Über · Zufall (Titel/Alben/Aus) · Wiederholen (Ein/Alle/Aus) · Hauptmenü anpassen · Musikmenü anpassen · Beleuchtung (Timer, Standard 10 s) · Helligkeit · EQ (Voreinstellungen) · Lautstärke anpassen · Maximale Lautstärke (mit Code) · Klicken (Klickton ein/aus) · Datum & Uhrzeit (24 h, Uhr im Titel) · Sprache · Einstellungen zurücksetzen

## Umsetzbarkeit auf dem iPhone
| Funktion | Machbar | Wie / Einschränkung |
|---|---|---|
| Menüs, Rad, Schnellsprung mit Buchstaben | ja | eigener Code (T05) |
| Musik aus eigenen Dateien, Tags, Cover | ja | Dateien im App-Ordner, Import vom USB-Stick über die Dateien-App |
| Cover Flow | ja | eigene 3D-Ansicht |
| On-The-Go, Bewertung, Suchen, Zufall, Wiederholen | ja | in der App gespeichert |
| Genius | nein | Apple-Dienst |
| Podcasts | eingeschränkt | nur als Dateien (kein Store) |
| Hörbücher | ja | Ordner, Position merken, Geschwindigkeit |
| EQ | ja | AVAudioEngine mit EQ-Einheit |
| Lautstärke anpassen | ja | Lautheit messen oder ReplayGain-Tags |
| Lautstärke über das Rad | ja | Systemlautstärke nur über einen Umweg (MPVolumeView), sonst nur App-intern |
| Maximale Lautstärke | teilweise | App-intern; die iOS-Einstellung „Kopfhörerschutz“ gibt es zusätzlich |
| Beleuchtung (Timer) und Helligkeit | ja | App dimmt den Bildschirm selbst; Sperrbildschirm-Zeit regelt iOS |
| Klickton | ja | eigener Ton (kein Originalton) plus Haptik |
| Wecker, Ruhezustand | ja | AlarmKit (ADR-0004), Sleep-Timer in der App |
| Uhr, Weltuhr, Stoppuhr | ja | eigener Code |
| Sprachmemos | ja | Mikrofon |
| Kontakte, Kalender | ja (nur lesen) | Contacts, EventKit |
| Notizen | ja | Textdateien |
| Fotos, Diashow, Videos | ja | Photos-Framework, T06 |
| Spiele | später | T11 |
| Hold-Schalter, Anzeigensperre | nicht nötig | iPhone-Sperre und Geführter Zugriff (T09) |
| Sperrbildschirm | teilweise | „Jetzt läuft“ von iOS plus eigene Live-Aktivität mit Vor/Zurück-Tasten (T12) |

## Was die Community lobt
- Das Rad mit spürbarem Klick, Einfachheit, keine Ablenkung
- Cover Flow, On-The-Go, lückenlose Wiedergabe (gapless)
- Bei den iPhone-Nachbauten (Rewound 2019): die Haptik wurde gelobt

## Was die Community kritisiert
- Abhängigkeit von iTunes beim Synchronisieren, **kein Ordner-Browser**
- Kein FLAC; EU-Lautstärkebegrenzung
- Nachbau-Apps: nur Apple-Music-Bibliothek nutzbar (Rewound); Rad reagiert manchmal nach Menüwechsel nicht (RetroPod, laut Entwickler)

## Was die Community typischerweise umbaut
- **Rockbox** (alternative Firmware): Ordner-Browser, FLAC/WAV, Themes, umfangreicher EQ, Überblenden, ReplayGain; Kritik: Stabilität, Akku
- **Rockpod** (Rockbox-Fork): neues Cover Flow, Farben der Oberfläche passend zum Cover
- Hardware: SD/SSD statt Festplatte (iFlash), größere Akkus, Bluetooth-Sender, Gehäuse- und Farbwechsel
- Nachbau-Apps: **einstellbare Empfindlichkeit des Rads**

## Folgerung
Auswahl des Nutzers festgehalten in ADR-0006.

## Quellen
- Benutzerhandbuch des Originals (PDF, lokal in `00_Eingang/`)
- https://www.head-fi.org/threads/ipod-classic-rockbox-its-happening.532426/page-186
- https://github.com/nuxcodes/rockpod
- https://jvgomg.github.io/podkit/devices/rockbox
- https://apps.apple.com/app/id6450168785
- https://www.idownloadblog.com/2019/12/11/rewound-ios-ipod-app/
- https://www.iculture.nl/apps/rewound-ipod-app-iphone-click-wheel/
- https://www.macrumors.com/2019/12/16/rewound-app-pulled-from-app-store
