# ADR-0003: Sperrmodus zuerst über „Geführter Zugriff“
**Status:** angenommen · **Datum:** 12.12.2026

## Kontext
Der echte Kiosk-Modus (Single App Mode) braucht ein **betreutes (supervised) Gerät**. Apple Configurator gibt es nur für macOS. Unter Windows kann iMazing Configurator Geräte betreuen.
Problem: Eine mit kostenloser Apple-ID signierte App läuft nach 7 Tagen ab. Ist das Gerät dann im Single App Mode auf eine App gesperrt, die nicht mehr startet, kommt man nur durch Zurücksetzen wieder heraus.

## Entscheidung
Phase 1 nutzt **Geführter Zugriff** (Bedienungshilfen, eingebaut, kostenlos, ohne Betreuung).
Phase 2, also Single App Mode über iMazing, kommt erst, wenn die Signatur länger hält (Developer-Account) oder das Risiko geklärt ist.

## Folgen
- Mit dem Code für Geführter Zugriff kann man die Sperre verlassen. Bei einem eigenen Gerät ist das eher ein Vorteil.
- Nach einem Neustart muss die App einmal von Hand geöffnet werden.
