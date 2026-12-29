# R06: Automatisch neu signieren ohne PC (SideStore + Kurzbefehle)
**Datum:** 12.12.2026 · **Sicherheit:** 7-Tage-Grenze bestätigt (Apple); Automation unter iOS 26 **unsicher**, muss auf dem Gerät getestet werden

## Frage
Lässt sich die 7-Tage-Laufzeit der kostenlosen Apple-ID so automatisieren, dass das iPhone nicht regelmäßig an den PC muss?

## Ergebnis
**Wahrscheinlich ja**, mit SideStore auf dem iPhone und einer Automation in der Kurzbefehle-App.

### Bestätigte Grundlagen
- Kostenlose Apple-ID: Die Erlaubnis zum Installieren läuft **7 Tage** nach Ausstellung ab. Höchstens **3 eigene Apps** pro Gerät, höchstens 10 App-IDs, die ebenfalls nach 7 Tagen ablaufen (Apple, „Choosing a Membership“).
- Ein bezahlter Developer-Account verlängert die Laufzeit auf 1 Jahr.
- Eine normale App darf **weder WLAN noch VPN schalten**. Die Idee „unsere App schaltet WLAN frei“ geht also nicht. Die Kurzbefehle-App kann es aber („WLAN festlegen“, „VPN festlegen“ ab iOS 16.4).

### Wie SideStore funktioniert
- SideStore ist eine App auf dem iPhone, die sich selbst und andere Apps mit der kostenlosen Apple-ID **auf dem Gerät** neu signiert.
- Dafür braucht es die App **LocalDevVPN** (App Store). Die VPN bleibt auf dem Gerät, es geht kein Verkehr nach außen.
- **Einmal** braucht man den PC: um SideStore zu installieren und eine **Kopplungsdatei** (Pairing File) zu erzeugen.
- Zum Neusignieren braucht das iPhone **Internet** (Apples Server). Ohne SIM heißt das: kurz WLAN.
- SideStore kann nur Apps erneuern, **die es selbst installiert hat**. Unsere `.ipa` muss also über SideStore installiert werden, nicht über Sideloadly.
- SideStore bietet in Kurzbefehle die Aktion **„Alle Apps aktualisieren“** (Refresh All Apps).

### Geplante Automation
1. Auslöser: täglich zu einer festen Uhrzeit, „Sofort ausführen“ (ohne Rückfrage)
2. WLAN ein → LocalDevVPN verbinden → SideStore „Alle Apps aktualisieren“
3. Zweite Automation (etwas später): VPN trennen → WLAN aus

Täglich statt alle 7 Tage, damit eine Woche Puffer bleibt, wenn ein Lauf scheitert.

### App-Kontingent
| App | zählt zu den 3 Apps? |
|---|---|
| SideStore | ja |
| unsere App | ja |
| LocalDevVPN | nein (App Store) |

## Unsicherheiten / zu testen
- Unter iOS 26 laufen laut Berichten nur die **Nightly-Versionen** von SideStore zuverlässig.
- Erfahrungsberichte aus älteren iOS-Versionen: Die Automation meldet „hat zu lange gedauert“, obwohl die Erneuerung geklappt hat (prüfbar in SideStore → Einstellungen → Refresh-Versuche). Teils bleibt die VPN danach an. Lösung: zweite Automation zum Trennen; in den iOS-Einstellungen bei der VPN „Bei Bedarf verbinden“ prüfen.
- Unklar: Laufen Automationen, während **Geführter Zugriff** (ADR-0003) aktiv ist? Falls nicht, muss die Erneuerung in eine Zeit fallen, in der die Sperre aus ist.
- Unklar: Ob die Automation bei gesperrtem Bildschirm vollständig durchläuft.
- Neue App-Versionen: Entweder `.ipa` auf dem iPhone herunterladen und in SideStore öffnen, oder eine eigene SideStore-Quelle (JSON-Datei, z. B. über GitHub Releases) anlegen. Das wird in T02 entschieden.

## Folgerung
→ ADR-0005 (vorgeschlagen). Umsetzung und Test in T02.

## Quellen
- https://developer.apple.com/support/compare-memberships
- https://expo.dev/blog/apple-developer-program-explained-free-vs-paid
- https://www.gigazine.net/gsc_news/en/20260628-sidestore-sideloading-ios
- https://fr0stb1rd.is-a.dev/posts/ios-26-unlimited-sideload-sidestore-livecontainer/
- https://ipswdl.com/blog/post/how-to-install-sidestore-livecontainer-on-ios-26
- https://cagecellag.github.io/sideloading-docs/side/pc-free
- https://reddit.birdcat.cafe/r/sideloaded/comments/1bxyx9j/guide_how_to_automate_sidestore_refreshes
- https://redlib.ssps.io/r/sideloaded/comments/1izpwo2/automatic_sidestore_refresh
- https://github.com/SideStore/SideStore/issues/1237
- https://www.idownloadblog.com/?p=899674

## Nachtrag 12.12.2026: LocalDevVPN im deutschen App Store nicht auffindbar
- Test des Nutzers: Die Suche nach „LocalDevVPN“ findet die App weder am PC noch am iPhone (deutscher Store). Eine Store-Seite existiert in anderen Ländern (z. B. Vietnam, id6755608044).
- Ersatz: **WireGuard** (offizielle App, im deutschen Store vorhanden) mit der WireGuard-Konfigurationsdatei von **sidestore.io**. Das war der frühere offizielle Weg von SideStore. Einschränkung: funktioniert nur im WLAN (für uns kein Problem, siehe ADR-0005). **Unsicher:** ob aktuelle SideStore-Versionen unter iOS 26 damit noch erneuern → testen.
- Selbst signiertes LocalDevVPN geht nicht: VPN-Apps brauchen eine Berechtigung (Network Extension), die eine kostenlose Apple-ID nicht bekommt.
- Weitere Rückfälle: Land der Wegwerf-Apple-ID ändern (Nutzerentscheidung) oder bezahlter Developer-Account (ADR-0005, Folgen).
- Quellen: https://www.idownloadblog.com/?p=1004890 · https://github.com/Spidy123222/SideStore/blob/develop/README.md · https://sspai.com/post/103368 · https://apps.apple.com/us/app/wireguard/id1441195209

## Nachtrag 29.12.2026: App läuft über die 7 Tage hinaus, solange sie nicht beendet wird
- Beobachtung (Nutzer): Am 19.12. per Sideloadly installiert, seitdem nie beendet, nur im Geführten Zugriff und dauerhaft im Flugmodus. Am 29.12. (Tag 10) läuft MyPod weiter einwandfrei.
- Vermutung, **nicht geprüft**: iOS prüft die Signatur vor allem beim App-Start. Der Flugmodus ist eher nicht die Ursache, weil das Ablaufdatum in der Signatur auf dem Gerät steht.
- Risiko: Nach Neustart, leerem Akku, Absturz oder Beenden durch iOS startet die App voraussichtlich erst nach neuem Signieren wieder. Kein Ersatz für die Erneuerung (ADR-0005), nur ein Puffer.
- **Test 29.12.2026 (Nutzer), Vermutung bestätigt:** MyPod an Tag 10 beendet und neu geöffnet → iOS meldet „MyPod ist nicht mehr verfügbar“. Eine laufende App bleibt also über den Ablauf hinaus nutzbar, ein Neustart der App geht erst nach erneutem Signieren.
