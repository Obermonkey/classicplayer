# ADR-0002: Build ohne Mac über GitHub Actions
**Status:** angenommen · **Datum:** 12.12.2026

## Kontext
iOS-Apps lassen sich nur mit Xcode unter macOS kompilieren. Der Nutzer hat nur Windows.

## Entscheidung
1. Der Code liegt in einem GitHub-Repository.
2. Ein GitHub-Actions-Workflow auf einem `macos`-Runner baut eine **unsignierte `.ipa`** (`.github/workflows/build-ipa.yml`).
3. Unter Windows wird die `.ipa` mit **Sideloadly** und der kostenlosen Apple-ID signiert und per USB installiert.

## Folgen
- Ein GitHub-Account ist nötig. Ist das Repository öffentlich, sind die macOS-Minuten kostenlos. Bei einem privaten Repository gibt es ein begrenztes Freikontingent.
- Alle 7 Tage muss neu signiert werden (Sideloadly kann das automatisch, wenn der PC läuft).
- Alternative für später: Mac mieten (z. B. Cloud-Mac) oder bezahlter Developer-Account (1 Jahr Laufzeit).
