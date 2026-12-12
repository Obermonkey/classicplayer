# R01: Jailbreak-Status für iPhone 13 mini (A15)
**Datum:** 12.12.2026 · **Sicherheit:** für iOS 26 bestätigt, für iOS 17 unsicher

## Frage
Gibt es einen Jailbreak oder TrollStore für A15 auf iOS 26.6.1?

## Ergebnis
**Nein.**
| iOS | Dopamine (Jailbreak) | TrollStore |
|---|---|---|
| 15.0 – 16.6.1 | ja | ja |
| 16.7 RC, 17.0 | unklar | ja |
| 17.0.1 – 17.3.1 | widersprüchliche Angaben (iClarified sagt ja, andere nein) | nein |
| 17.4+ / 18 / 26 | nein | nein (laut Entwickler „nie“, außer es findet sich eine neue CoreTrust-Lücke) |

## Folgerung
→ ADR-0001. Das Gerät **nicht updaten**, falls später doch etwas erscheint.

## Quellen
- https://github.com/opa334/TrollStore
- https://www.iclarified.com/jailbreak
- https://jailbreakly.com/device/iphone-13-mini
- https://myiosjailbreak.com/dopamine-jailbreak-guide/

## Nachtrag 12.12.2026: Downgrade auf eine ältere iOS-Version?
**Nicht möglich.** Apple signiert für das iPhone 13 mini (iPhone14,4) laut AppleDB nur noch **iOS 26.7.3 und 27.2.1** (Stand 9.11.2026). Beide sind *neuer* als 26.6.1, also auch nicht jailbreakbar.
Ein Downgrade an Apples Signierung vorbei (futurerestore mit SHSH-Blobs) setzt beim A15 voraus, dass für die Zielversion früher Blobs gesichert wurden, **und** dass ein bereits laufender Jailbreak die Nonce setzen kann. Beides fehlt. Einen Hardware-Bootrom-Exploit (wie checkm8 bis A11) gibt es für A15 nicht.
→ ADR-0001 bleibt. 26.6.1 halten: Sie ist die älteste Version, die dieses Gerät je wieder haben wird.

Quellen: https://appledb.dev/device/iPhone-13-series.html · https://www.iclarified.com/ipsw/iphone-13-mini
