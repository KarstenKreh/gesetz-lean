# Agenten

- Lean 4 ohne Mathlib. Neue Abhängigkeiten nur nach Rückfrage.
- Ein Gesetz je Ordner (`Gesetz/BGB/`, `Gesetz/StGB/` …), ein Thema je Datei.
- Jede Definition und jeder Satz, der eine Norm abbildet, trägt einen
  Docstring mit Fundstelle und Wortlaut, z. B. `/-- § 2 BGB: … -/`.
  Sonst keine Kommentare.
- Bezeichner deutsch ohne Umlaute, Sätze nach Norm: `p104_nr1`.
- Kein `sorry` auf `main`. Prüfen mit `lake build`.
- Beispiele als `example … := by decide` in derselben Datei.
