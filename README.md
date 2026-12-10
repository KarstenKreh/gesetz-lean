# gesetz-lean

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25047492.svg)](https://doi.org/10.5281/zenodo.25047492)

Deutsches Recht in Lean 4 formalisiert. Normen werden zu Definitionen,
Rechtsfolgen zu Sätzen, die Lean prüft.

Das Ziel: den Inhalt von Normen so genau fassen, dass sich Eigenschaften des
Gesetzes beweisen lassen. Ist eine Regelung lückenlos? Widerspricht sie sich?
Führt sie zu Ergebnissen, die niemand wollte?

## English summary

German federal law formalised in Lean 4, without Mathlib. Provisions become
definitions, legal consequences become theorems that Lean checks. Every
docstring quotes the statute, and a script compares each quote with the
official text on [gesetze-im-internet.de](https://www.gesetze-im-internet.de)
every week.

- Deadlines under §§ 187–193 BGB on a verified calendar.
- Bundestag election 2025: apportionment, distribution to state lists and the
  new second-vote coverage rule, recomputed for all 299 constituencies from
  the official data. Includes a proof that the statutory text of the 5 %
  threshold and the law in force since the Federal Constitutional Court's
  ruling of 30 July 2024 diverge.
- Basic income support (SGB II): earned-income deductions, with a proof that
  for a person without children earning more than 1,200 euros gross per
  month, additional gross income adds nothing to disposable income while
  benefits continue.
- Housing benefit (WoGG): the statutory formula with its rounding rules,
  checked against twelve worked examples of the federal ministry, and a
  proof that one euro of additional gross pay can remove the whole benefit,
  because amounts below 10 euros are not paid. Not yet reviewed by a legal
  expert.
- 75 cross-references in federal law that point to repealed sections, 14 of
  them in fine or penalty provisions: [docs/FUNDE.md](docs/FUNDE.md),
  machine-readable as [docs/funde.csv](docs/funde.csv). Found by software,
  confirmed against the official text, not legally assessed.

Not legal advice. Code and documentation are in German; issues in English
are welcome.

## Was bewiesen ist und was nicht

- Bewiesen ist, was aus dem Wortlaut logisch folgt.
- Unbestimmte Rechtsbegriffe wie „krankhafte Störung der Geistestätigkeit“
  entscheidet kein Beweiser. Sie gehen als Annahme in das Modell ein und sind
  im Code als solche benannt.
- Die Modelle hat noch kein Fachjurist geprüft. Das gilt besonders für die
  Sozialleistungen (SGB II, Wohngeld, Bildung und Teilhabe): Die Ergebnisse
  dort sind Rechenergebnisse aus dem Wortlaut unter den genannten Annahmen
  und brauchen eine fachliche Prüfung, bevor jemand sich auf sie stützt.
- Das Projekt ist keine Rechtsberatung und ersetzt keine Auslegung.

## Stand

- Kalender: Datum, Schaltjahr, Wochentag (`Gesetz/Kalender.lean`)
- BGB §§ 187–193: Fristen, Lebensalter (`Gesetz/BGB/Fristen.lean`)
- BGB §§ 2, 104, 106: Volljährigkeit und Geschäftsfähigkeit zum Stichtag
  (`Gesetz/BGB/Geschaeftsfaehigkeit.lean`)
- BWahlG §§ 1, 4, 5, 6: Sitzzuteilung, Sperrklausel, Zweitstimmendeckung
  (`Gesetz/BWahlG/Sitzzuteilung.lean`)
- Bundestagswahl 2025: amtliche Zahlen aller Länder und Wahlkreise
  (`Gesetz/BWahlG/Wahl2025.lean`, erzeugt von `werkzeug/wahl2025.py`)
- SGB II §§ 11, 11b, 19: Absetzbeträge vom Erwerbseinkommen
  (`Gesetz/SGB2/Erwerbseinkommen.lean`)
- WoGG §§ 13, 14, 16, 19, 21 mit Anlagen 2 und 3: Höhe des Wohngeldes,
  geprüft an zwölf Rechenbeispielen des Bundesbauministeriums
  (`Gesetz/WoGG/Hoehe.lean`). Fachlich noch nicht geprüft
- BKGG § 6b, SGB II § 28, SGB VIII § 90: Was am Bezug von Wohngeld hängt
  (`Gesetz/BKGG/Teilhabe.lean`). Fachlich noch nicht geprüft

Beispiele für bewiesene Sätze über das Gesetz:

- Wer Grundsicherungsgeld bezieht und mehr als 1.200 Euro im Monat verdient,
  behält von jedem weiteren Euro nichts: Das verfügbare Einkommen bleibt
  gleich, solange der Leistungsbezug andauert (`mehr_brutto_kein_cent_mehr`).
- Ein Euro mehr Lohn kann das ganze Wohngeld kosten: Wohngeld unter 10 Euro
  wird nicht gezahlt (§ 21 Nr. 1 WoGG). Eine Person mit 500 Euro zu
  berücksichtigender Miete bekommt bei 2.174 Euro Brutto 10 Euro Wohngeld,
  bei 2.175 Euro keines, und hat mindestens 9 Euro weniger im Monat
  (`ein_euro_mehr_brutto_neun_euro_weniger`). In einer Familie mit einem Kind
  und ohne Kinderzuschlag fällt mit dem Wohngeld auch die Pauschale für
  Teilhabe weg, zusammen mindestens 24 Euro
  (`ein_euro_mehr_brutto_24_euro_weniger`). Beide Sprünge zeigt auch der
  Wohngeldrechner des Bundesbauministeriums. Fachlich noch nicht geprüft.

- Kein negatives Stimmgewicht in der Oberverteilung: Bekommt eine Partei mehr
  Zweitstimmen und bleiben alle anderen Stimmen gleich, verliert sie keinen
  Sitz (`kein_negatives_stimmgewicht`).
- Die Oberverteilung der Bundestagswahl 2025 ist nachgerechnet: Der Divisor
  68.100 ergibt aus dem endgültigen Ergebnis der Bundeswahlleiterin genau die
  amtlichen 630 Sitze (`oberverteilung_2025`). Zahlen aus
  [Heft 3, Kapitel 6](https://bundeswahlleiterin.de/dam/jcr/7f69d540-a0cd-4bb4-a8ab-86edaa6f1258/btw25_sitzberechnung.pdf).
- Auch die Unterverteilung auf die Landeslisten und die
  Zweitstimmendeckung sind nachgerechnet, aus den
  [offenen Daten der Bundeswahlleiterin](https://www.bundeswahlleiterin.de/bundestagswahlen/2025/ergebnisse/opendata/btw25/csv/)
  für alle 299 Wahlkreise. Das Modell trifft jede amtliche Entscheidung:
  Genau 23 Wahlkreissieger bleiben ohne Sitz (`zweitstimmendeckung_2025`,
  `ohne_sitz_2025`).
- Die Sitzzahl hängt nicht davon ab, welchen der zulässigen Divisoren man
  wählt (`zuteilung_haengt_nicht_vom_divisor_ab`).
- Der Wortlaut der Sperrklausel und das geltende Recht fallen auseinander:
  Nach der Entscheidung des Bundesverfassungsgerichts vom 30.7.2024 zählen
  auch Parteien mit drei gewonnenen Wahlkreisen
  (`sperrklausel_wortlaut_weicht_ab`).
- Ein Wahlkreissieger kann ohne Sitz bleiben (`wahlkreissieger_ohne_sitz`).

- Wer am 29. Februar 2008 geboren ist, wird am 1. März 2026 volljährig.
- Monatsfristen addieren sich nicht: Zweimal ein Monat ab dem 31. Januar
  endet am 28. März, zwei Monate enden am 31. März (`monate_nicht_additiv`).
- § 190 BGB lässt zwei Lesarten zu, die zu verschiedenen Fristenden führen
  (`p190_lesarten_weichen_ab`).

Der Plan steht in [docs/PLAN.md](docs/PLAN.md).

## Funde im Bundesrecht

Ein Werkzeug prüft die Verweise in 4.239 Gesetzen und Verordnungen des
Bundes. 75 Verweise zeigen auf einen Paragrafen, der weggefallen ist, 14 davon
in Bußgeld- und Strafvorschriften. Die Liste steht in
[docs/FUNDE.md](docs/FUNDE.md): maschinell gefunden, am amtlichen Text
bestätigt, rechtlich nicht bewertet.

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

## Verwandte Projekte

- [lexifina/germany-law](https://github.com/lexifina/germany-law): das deutsche Recht als Git-Historie, jede Fassung als Commit, mit einer eigenen Trefferliste möglicher Fehler. 86 unserer 93 Funde stehen auch dort.

## Zitieren

DOI für alle Versionen: [10.5281/zenodo.25047492](https://doi.org/10.5281/zenodo.25047492).
GitHub zeigt die Angaben aus `CITATION.cff` unter „Cite this repository“.

## Lizenz

Code: [Apache-2.0](LICENSE). Die zitierten Gesetzestexte sind amtliche Werke
und gemeinfrei (§ 5 UrhG).
