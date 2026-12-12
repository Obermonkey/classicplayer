# Arbeitsregeln für Claude in diesem Projekt

1. **Quelle der Wahrheit sind die Ordner und ihre `.md`-Dateien**, keine zusammengefassten Gesamtdokumente.
   Vor jeder Aufgabe zuerst lesen:
   - `00_Projekt/02_Rahmenbedingungen/README.md`
   - `00_Projekt/03_Entscheidungen/` (alle ADRs)
   - die `README.md` des jeweiligen Aufgabenordners in `02_Aufgaben/`
2. **Eine Aufgabe = ein Ordner** in `02_Aufgaben/` (`Txx_Name/`). Darin liegen nur Dateien, die zu dieser Aufgabe gehören:
   `README.md` (Ziel, Schritte, Status, Ergebnis), dazu bei Bedarf `notizen.md` und `log.md`.
3. **Neue Erkenntnisse kommen dorthin, wo sie hingehören**: Recherche nach `01_Recherche/Rxx_.../`, Entscheidungen als neue ADR nach `00_Projekt/03_Entscheidungen/`.
4. **Code liegt nur in `03_App/`**, getrennt nach Feature. Jeder Feature-Ordner hat eine `README.md`, die erklärt, was hinein gehört.
5. **Status-Werte**: `offen`, `in Arbeit`, `blockiert`, `erledigt`. Gepflegt in der Aufgaben-README **und** in `02_Aufgaben/README.md`.
6. **Keine Apple-Grafiken, -Sounds oder -Markennamen** in der App. Optik und Name sind eigenständig.
7. Sprache der Doku: Deutsch. Code und Bezeichner: Englisch.
