# gesetz-lean

Deutsches Recht in Lean 4 formalisiert. Normen werden zu Definitionen,
Rechtsfolgen zu Sätzen, die Lean prüft.

Das Ziel: den Inhalt von Normen so genau fassen, dass sich Eigenschaften des
Gesetzes beweisen lassen. Ist eine Regelung lückenlos? Widerspricht sie sich?
Führt sie zu Ergebnissen, die niemand wollte?

## Was bewiesen ist und was nicht

- Bewiesen ist, was aus dem Wortlaut logisch folgt.
- Unbestimmte Rechtsbegriffe wie „krankhafte Störung der Geistestätigkeit“
  entscheidet kein Beweiser. Sie gehen als Annahme in das Modell ein und sind
  im Code als solche benannt.
- Das Projekt ist keine Rechtsberatung und ersetzt keine Auslegung.

## Stand

- Kalender: Datum, Schaltjahr, Wochentag (`Gesetz/Kalender.lean`)
- BGB §§ 187–193: Fristen, Lebensalter (`Gesetz/BGB/Fristen.lean`)
- BGB §§ 2, 104, 106: Volljährigkeit und Geschäftsfähigkeit zum Stichtag
  (`Gesetz/BGB/Geschaeftsfaehigkeit.lean`)

Beispiele für bewiesene Sätze über das Gesetz:

- Wer am 29. Februar 2008 geboren ist, wird am 1. März 2026 volljährig.
- Monatsfristen addieren sich nicht: Zweimal ein Monat ab dem 31. Januar
  endet am 28. März, zwei Monate enden am 31. März (`monate_nicht_additiv`).
- § 190 BGB lässt zwei Lesarten zu, die zu verschiedenen Fristenden führen
  (`p190_lesarten_weichen_ab`).

Der Plan steht in [docs/PLAN.md](docs/PLAN.md).

## Bauen

```sh
lake build
```

Braucht [elan](https://github.com/leanprover/elan). Die Lean-Version steht in
`lean-toolchain`. Keine Abhängigkeiten, kein Mathlib.

## Wortlaut prüfen

```sh
python werkzeug/wortlaut.py
```

Jedes wörtliche Zitat in einem Docstring wird mit dem Gesetzestext
verglichen. Die zitierten Paragrafen liegen als Abbild in `quelle/`, geholt
von [gesetze-im-internet.de](https://www.gesetze-im-internet.de). Einmal pro
Woche vergleicht ein Lauf das Abbild mit der Quelle und schlägt fehl, sobald
sich ein formalisiertes Gesetz ändert. Ist die amtliche Seite nicht
erreichbar, dient der tägliche Spiegel
[QuantLaw/gesetze-im-internet](https://github.com/QuantLaw/gesetze-im-internet)
als Ausweichquelle.

## Lizenz

Code: [Apache-2.0](LICENSE). Die zitierten Gesetzestexte sind amtliche Werke
und gemeinfrei (§ 5 UrhG).
