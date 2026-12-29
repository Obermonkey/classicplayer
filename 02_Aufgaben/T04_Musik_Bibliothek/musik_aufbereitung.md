# Testmusik aufbereitet (12.12.2026)

Werkzeug: `03_App/Tools/MusikAufbereiten/`. Die Musik selbst liegt nur lokal in `00_Eingang/Musik/` (nicht im Repo). Protokoll alt → neu: `00_Eingang/Musik/_Umbenennung.csv`.

## Entscheidungen (Rückfragen vom 12.12.)
- Fehlende Interpreten online recherchiert, Unsicheres = „Unbekannt“ bzw. unten markiert.
- Genres fein nach Stil statt nach den alten Ordnern.
- Alben: vorhandenes echtes Album bleibt, sonst Sammlung pro Genre („Italo Disco Sammlung“, Albuminterpret „Verschiedene Interpreten“).
- Originale direkt umbenannt (keine Kopie).

## Ergebnis
218 Dateien, Schema `Musik/<Genre>/Interpret - Titel.mp3`:

| Ordner | Titel |
|---|---|
| Bassstelze WarmUP (DJ-Set, Reihenfolge 01–51, Genres Dub Techno/Dubstep in den Tags) | 51 |
| Techno | 45 |
| Italo Disco | 30 |
| Nu Disco | 25 |
| House | 21 |
| Tech House | 18 |
| Disco | 16 |
| Deep House | 7 |
| Trance | 5 |

- Entfernt aus Namen: Katalognummern ([MLKL015], (LIES-057), Yippiee 001), Labels in Klammern, „Free Download“, „- Various Artists“, doppelte Endung, Plattenseiten (A1/B1/…), Uploader-Präfixe, `_` statt `?`.
- Behalten: Remix-/Edit-Angaben und „feat.“ im Titel.
- Tippfehler korrigiert: Klakbrenner → Kalkbrenner, Silvester → Sylvester, Woody Bogie → Woody Boogie, doctors cat → Doctor's Cat, sounf → Sound.
- Kommentare mit Download-Links gelöscht; 127 Titel ohne Bild haben ein eigenes Sammlungs-Cover bekommen.
- Alle Dateien geprüft: Audiodaten unverändert, jede Datei hat Cover, Dateiname = Tags.

## Bitte prüfen
**Interpret unbekannt (12):** BLK Mashup, Sturm und Drang (Pulsar Mix), Time to Die (Seraque Remix), GOD DOESN'T CARE, GOOD 4 ME, RUFFNECK BROTHER, Walk By, Blood Moon, Sound of Rimini (Edit), Streetlife (feat. Staples Brown), Summer Time, Walkman.

**Recherchiert, aber nicht sicher:**
- Body Moving → Eliza Rose & Calvin Harris
- Visitors → Koto
- Happy Song → Baby's Gang
- Disco Hi-Life → Orlando Julius
- Santa Catarina → Lazywax
- TOO COOL TO BE CARELESS, DOUBLE C → PAWSA
- Lamborginy Disco → „Lamborginy Light“ (nichts gefunden, aus dem Dateinamen übernommen)

**Bassstelze WarmUP:** Bei rund 20 Dateien passten Dateiname und Titel-Tag nicht zusammen (z. B. „05 - Kercha - New World“ enthielt laut Tag „A Strange Story“). Übernommen wurde der Tag, weil er aus der Datei selbst stammt; die Reihenfolge 01–51 blieb. Wenn sich beim Hören herausstellt, dass der Dateiname stimmte, in der Zuordnungsliste tauschen.

## 13.12.2026: Paul Kalkbrenner (33 Dateien)
Eingang `00_Eingang/Paul klakbrenner/` (keine Tags, keine Cover) → `00_Eingang/Musik/Paul Kalkbrenner/<Album>/NN Titel.mp3`, iTunes-Schema: Albuminterpret immer „Paul Kalkbrenner“, Jahr, Tracknummer wo bekannt, eigenes schlichtes Cover pro Album. Artefakte entfernt: Plattenseiten (A1/B1 …), „(Original Mix)“, „TECHNO“, „[Balaton Sounds]“, Tippfehler „Klakbrenner“. Frühe Platten unter den Pseudonymen Paul dB+ / Grenade sind als „Paul Kalkbrenner“ getaggt, damit alles unter einem Interpreten steht.

| Album / EP | Jahr | Titel | Sicherheit |
|---|---|---|---|
| Berlin 2.000 (Sampler, als Paul dB+) | 1999 | Le Troubadour | sicher |
| Largesse EP / Largesse Plus EP (Paul dB+) | 1999 | Trois / Six, Cinq | **unsicher** (nur YouTube-Angaben; Cinq geschätzt) |
| Superimpose | 2000 | 05 Accès Rapide | sicher |
| dB+ EP (BPC 012) | 2000 | 01 Eins, 03 Drei | sicher |
| Gigahertz EP (Cadeaux CAD-001) | 2000 | 01 Untitled 1, 03 Untitled 3 | wahrscheinlich |
| Zeit | 2001 | Schminke, Streichelzoo, Branntware | wahrscheinlich (Discogs-Vinyl; offizielle Liste weicht ab) |
| Chrono EP (BPC 022) | 2001 | 01 Guardia, 03 Glacier, 04 Precision | wahrscheinlich |
| Performance Mode EP (Cadeaux CAD-003, als Grenade) | 2001 | 01 Performance Mode 1 | wahrscheinlich |
| F.FWD EP (BPC 062) | 2003 | 02 Miles Away | sicher (A/B digital oft vertauscht) |
| Steinbeisser EP (BPC 072) | 2003 | 01 Steinbeisser, 02 Mundgucci | sicher |
| Self | 2004 | 03 Castanets, 09 The Grouch | sicher (Castanets auch als Edit auf Berlin Calling) |
| Berlin Calling | 2008 | 06 Altes Kamuffel, 13 Train, 14 Gebrünn Gebrünn, Revolte | sicher; Revolte nur in manchen Ausgaben |
| No Goodbye – Single | 2019 | 02 No Goodbye (Extended Version) | sicher |
| Remixe & Edits | – | Chordian – Closed Eyes (PK Remix), Error Error – Your Everlasting Breath (PK Remix), Lexy & Autotune – Shibuya Love (PK Mix), Florian Appl – Rave Europa (PK Remix), Feed Your Head (Broken Robot Remix), Gigahertz (Simon Wolter Edit), Wir werden sehen (Remix) | Originalinterpret von „Wir werden sehen“ **unbekannt** |

## 14.12.2026: Gesamte Mediathek neu geordnet (618 Dateien)
**Quelle:** iPhone-Backup vom 14.12.2026 (unverschlüsselt), daraus die 651 MP3s aus den MyPod-Dokumenten kopiert nach `00_Eingang/_Aus_Backup/` (Backup selbst unverändert). **Ergebnis:** `00_Eingang/Mediathek/` (nicht im Repo). Entscheidungen siehe ADR-0007.

| Schritt | Ergebnis |
|---|---|
| Dubletten (gleiche Audiodaten) | 33 entfernt: die Kalkbrenner-Titel lagen zusätzlich im Ordner „Techno“; sie bleiben in der Wiedergabeliste „Techno“ |
| Alben mit Original-Titelliste | 23 Alben mit Tracknummer n/gesamt, Jahr der Erstveröffentlichung und Genre (z. B. Abbey Road 1969, Californication 1999 statt 2004, By the Way 2002, Led Zeppelin IV statt Ordner „VI“, No Other 1974) |
| Artefakte entfernt | „(Remastered 2009)“, „(Remaster)“, „(2005 Remaster)“, „[HD]“, „(HQ) Lyrics“, „[Audio HQ] HD“, „(Audio)“, „(Original Mix)“, „- 2012 Remastered Version“, „-1“; „(mit …)“ → „(feat. …)“; „feat.“ aus dem Interpreten in den Titel |
| Vertauschte/falsche Tags | Face Value (Titel und Interpret vertauscht), ABBA (Interpret enthielt die Nummer), „Divde“, „Fay Freddy's Drop“, „Apache Rose Peacock“ von Californication zu Blood Sugar Sex Magik |
| ABBA | 1–19 „ABBA Gold - Greatest Hits“ (1992), 20–39 „More ABBA Gold - More ABBA Hits“ (1993), 40–59 auf Studioalben (Ring Ring, Waterloo, ABBA, Arrival, The Album, Voulez-Vous, Super Trouper, The Visitors) bzw. als Single (B-Seiten) |
| Einzeltitel (Genre-Ordner, DJ-Sets) | als Single unter dem Interpreten, Genre bleibt |
| Sampler | Italo Disco History 1983 und The Best of Italo Disco Vol. 1 unter `Compilations/` |
| Wiedergabelisten | 18 `.m3u8`: Bassstelze WarmUP (51), Techno (45), Italo Disco (30), Nu Disco (25), House (21), Tech House (18), Disco (16), DJ-Sets (8), Deep House (7), Trance (5); auf Wunsch zusätzlich ABBA Gold (59), Red Hot Chili Peppers (48), Phil Collins (35), Hip-Hop Klassiker (61), Rock Klassiker (56), Hits zum Mitsingen (83), Italo komplett (62), Chill (26) |
| Prüfung | alle 618 Dateien mit Titel, Interpret, Albuminterpret, Album, Genre und Cover; keine Artefakte mehr gefunden; Stichprobe 40 Dateien: Audiodaten unverändert |

**Bitte prüfen:**
- Ed Sheeran „I'm a Mess (Version 2)“: zweite, längere Fassung ohne Album-Angabe, Herkunft unklar. Löschen, wenn doppelt.
- „Everything You Are“, „Friends“, „Touch and Go“ (Ed Sheeran) als Singles 2014, da nicht auf der Deluxe-Ausgabe.
- Mind Enterprises – Negroni Love: keine Titelliste gefunden, daher ohne Tracknummern.
- Ready to Die: Titel 1 und 8 fehlen in der Sammlung.
- Weiterhin 12 Titel mit Interpret „Unbekannt“ (siehe oben).
- Protokoll: `00_Eingang/_Mediathek_Plan.csv` (alte → neue Pfade).

## 14.12.2026: Platzhalter-Cover durch Original-Cover ersetzt
127 Dateien (109 Alben/Singles) trugen noch ein selbst erzeugtes Platzhalter-Cover (600×600, Kreise + „Sammlung“). Gesucht wurde über die öffentliche iTunes-Suche (Land DE), Bild 600×600 JPEG, eingebettet als Frontcover (APIC). Tags und Audio blieben unverändert (Vergleich vorher/nachher).

| Ergebnis | Dateien |
|---|---|
| Cover genau dieser Version | 53 |
| Cover des Original-Titels (Remix/Edit nicht im Katalog) | 30 (davon 7 von Hand gewählt: Ricchi e Poveri, Röyksopp, Nu Genea, Punkin' Machine, Divine, ELO, Purple Disco Machine) |
| Album-Cover Paul Kalkbrenner (Berlin Calling, Self, Steinbeisser, Superimpose, Zeit) | 12 |
| ohne Treffer, Platzhalter bleibt | 32: 8 × Interpret „Unbekannt“, 16 × Kalkbrenner (Vinyl-EPs dB+, Chrono, F.FWD, Gigahertz, Largesse, Largesse Plus, Performance Mode, Berlin 2.000, Remixe & Edits), Da Hool (nur die neue Version von 2017 im Katalog), David Keno & Casper, Gay Marvine, Harry Berry, Joris Delacroix, Lamborginy Light, Takagi & Ketra vs. Righeira |

Liste aller Zuordnungen: `00_Eingang/_Cover_Ergebnis.csv`. Fehlende Cover können als `cover.jpg` in den Album-Ordner gelegt oder in iTunes über „Informationen → Cover“ ergänzt werden.

## 29.12.2026: Nachschub „Musik 2.0“ (276 Dateien, 19 Alben)
**Quelle:** `00_Eingang/Musik2.0/` (unverändert). **Ergebnis:** `00_Eingang/Mediathek 2.0/` (nicht im Repo), eigener Ordner, damit nur das Neue aufs iPhone muss. Werkzeug: `zusatz.ps1`. Protokoll: `00_Eingang/Musik2.0_Plan.csv`.

| Interpret | Alben |
|---|---|
| Cypress Hill (126) | Cypress Hill (Expanded Edition) 1991, Black Sunday 1993, III (Temples of Boom) 1995, IV 1998, Skull & Bones 2000, Stoned Raiders 2001, Till Death Do Us Part 2004, Rise Up 2010 |
| Yung Hurn (71) | 22 2015, Krocha Tape 2016, In Memory of Yung Hurn - Classic Compilation 2016, 1220 2018, Y 2019 |
| Jimi Hendrix (33) | Are You Experienced 1967, Electric Ladyland 1968 |
| Dire Straits (18) | Dire Straits 1978, Brothers in Arms 1985 |
| Derek & The Dominos (14) | Layla and Other Assorted Love Songs 1970 |
| Eric Clapton & J.J. Cale (14) | The Road to Escondido 2006 |

- Titelnummern, Schreibweise und Gäste aus dem iTunes-Katalog, bei „22“ und „Krocha Tape“ von der Bandcamp-Seite des Künstlers. Original-Cover für jeden Titel statt der Video-Vorschaubilder.
- Skull & Bones hat zwei CDs; Titel sind durchgezählt (1–17), weil MyPod nur nach Titelnummer sortiert. „The Jimi Hendrix Experience“ und „Jimi Hendrix“ stehen beide unter „Jimi Hendrix“.
- Neue Listen: Cypress Hill (126), Yung Hurn (71), Hip-Hop komplett (258) und Rock komplett (135); die letzten beiden enthalten auch die „Klassiker“-Titel aus der ersten Mediathek.
- Geprüft: alle 276 Dateien mit richtigen Tags und einem Cover, Audiodaten unverändert, alle Listeneinträge vorhanden.
- **Fehlende Titel:** Black Sunday 06 Cock the Hammer; Cypress Hill 19 The Phuncky Feel One (Extended Version); III 15 Everybody Must Get Stoned; IV 18 Case Closed; 22: 01 Intro, 10 Stoli, 15 Christus & Blitz (die letzten zwei sind auf „In Memory of Yung Hurn“); Krocha Tape 01 Intro.
- **Andere Fassung als auf dem Album (Länge weicht deutlich ab):** Dr. Greenthumb (196 statt 264 s), Tequila Sunrise (237 statt 283 s), (Rap) Superstar (256 statt 293 s), When the Ship Goes Down (244 statt 188 s), Christus & Blitz, Grauer Rauch, Hellwach, I Ain't Goin' Out Like That, FDP.
- „Rise Like Smoke“ steht nicht in der Titelliste von Rise Up im Katalog; als Titel 17 ans Ende gesetzt.
