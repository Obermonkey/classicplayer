# R02: iPhone als USB-Stick am CDJ / Mischpult
**Datum:** 12.12.2026 · **Sicherheit:** Kernaussage bestätigt (iOS-Architektur), Alternativen sind am konkreten Gerät zu prüfen

## Frage
Lässt sich das iPhone wie ein USB-Stick an einen CDJ oder ein kleines Mischpult anschließen?

## Ergebnis
**Nein, auch nicht mit Jailbreak.** Ein iPhone meldet sich am USB nie als Massenspeicher (USB Mass Storage Class). Der CDJ erwartet einen Stick mit FAT32/exFAT/HFS+ und sieht das iPhone deshalb nicht als Laufwerk.

## Was geht stattdessen (in T10 prüfen)
| Idee | Wie | Haken |
|---|---|---|
| A: iPhone **befüllt** einen echten Stick | Der Stick hängt per Lightning-auf-USB-3-Adapter am iPhone. Unsere App bzw. die Dateien-App kopiert DJ-Dateien darauf. Danach kommt der Stick in den CDJ. | Adapter braucht oft Strom. Datenbankfunktionen von rekordbox (Beatgrids, Cues) fehlen, es gibt dann nur Ordner-Browsing am CDJ. |
| B: rekordbox für iOS | DJ-Apps einiger Hersteller können sich mit bestimmten Geräten verbinden | meist WLAN/LAN (PRO DJ LINK) oder nur bestimmte Controller. Modellabhängig, offen (F3). |
| C: iPhone als Audioquelle | Kopfhörerausgang (Adapter) in einen Line- oder Aux-Kanal des Mischpults | kein Auflegen im eigentlichen Sinn, nur Zuspielen |
| D: kleiner Stick am Schlüsselbund | Pragmatisch | kein Handy-Feature |

## Folgerung
Ein „USB-Stick-Modus“ kommt nicht ins Grundgerüst. In T10 wird Variante A ausgearbeitet, sobald die Gerätemodelle bekannt sind (F3).
