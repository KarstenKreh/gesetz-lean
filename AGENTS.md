# Agenten

- Lean 4 ohne Mathlib. Neue Abhängigkeiten nur nach Rückfrage.
- Ein Gesetz je Ordner (`Gesetz/BGB/`, `Gesetz/StGB/` …), ein Thema je Datei.
- Jede Definition und jeder Satz, der eine Norm abbildet, trägt einen
  Docstring mit Fundstelle und Wortlaut, z. B. `/-- § 2 BGB: „…“ -/`.
  Wörtliche Zitate stehen in „…“ und müssen im genannten Paragrafen
  vorkommen. Sonst keine Kommentare.
- Wortlaut prüfen mit `python werkzeug/wortlaut.py` (Quelle:
  gesetze-im-internet.de, Python nur mit Standardbibliothek).
- Bezeichner deutsch ohne Umlaute, Sätze nach Norm: `p104_nr1`.
- Kein `sorry` auf `main`. Prüfen mit `lake build`.
- Beispiele als `example … := by decide` in derselben Datei.

## Modellierung

- Normen direkt abbilden: Tatbestand als Eingabe, Rechtsfolge als Funktion,
  je Norm ein Satz. Ausnahmen als Wenn-Kette in der Reihenfolge des Gesetzes.
- Unbestimmte Rechtsbegriffe sind Eingaben (Feld oder Hypothese), nie
  Ergebnis. Der Docstring nennt die Annahme.
- Zwei Arten von Sätzen: Normsätze bilden den Wortlaut ab (`p104_nr1`). Sätze
  über das Gesetz prüfen Eigenschaften wie Lückenlosigkeit (`voll_iff`).
- Jede Datei nennt im Moduldocstring den Stand je Gesetz, wie ihn die Quelle
  angibt: `/-! BGB, Stand: „zuletzt geändert durch …“ -/`.
- Funde nie ohne Handprüfung gegen die amtliche Quelle und nie ohne Karstens
  Freigabe veröffentlichen.
- Plan und Stand stehen in `docs/PLAN.md`.
