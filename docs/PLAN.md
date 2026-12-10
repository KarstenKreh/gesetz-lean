# Plan

Stand: 2026-12-10

## Ziel

Deutsches Recht in Lean 4 formalisieren und veröffentlichen. Fehler im Gesetz
finden und transparent machen.

Anspruch: das erste Projekt, das den Inhalt deutscher Normen (Tatbestand und
Rechtsfolge) in Lean beweist.

## Umfeld

Für USA, Kanada, Indien, die Schweiz, Ungarn, Brasilien und Japan gibt es
Lean-Projekte. Fast alle prüfen die Struktur: tote Verweise, Dubletten,
unmögliche Daten. Für Deutschland hält
[lexifina/global-law](https://github.com/lexifina/global-law) ein Git-Archiv
der Bundesgesetze, zwei Lean-Beweise zu Verweisfehlern und ein Modell der
Einkommensteuer 2025. Eine Formalisierung des Inhalts deutscher Normen gibt es
dort nicht.

Vorbilder für den Inhalt: [Catala](https://catala-lang.org) und die Arbeiten
von Sarah Lawsky zum Steuerrecht.

## Entscheidungen

1. Zwei Stufen. Breite: Struktur aller Bundesgesetze. Tiefe: Inhalt einzelner
   Gebiete.
2. Gebiete in dieser Reihenfolge: Fristen (§§ 187–193 BGB), Wahlrecht
   (Sitzzuteilung BWahlG), Sozialleistungen (Bürgergeld, Wohngeld,
   Kinderzuschlag).
3. Normen werden direkt modelliert: je Norm eine Definition und ein Satz. Ein
   Gerüst für Regel und Ausnahme entsteht erst, wenn dieselbe Ausnahme-Form
   dreimal auftaucht.
4. Keine Abhängigkeit, kein Mathlib. Ist ein allgemeiner Beweis so nicht
   machbar, werden konkrete Fälle bewiesen und der offene Satz steht unter
   „Offene Sätze“.
5. Textquelle ist [gesetze-im-internet.de](https://www.gesetze-im-internet.de)
   als XML. Der Wortlaut in jedem Docstring wird automatisch gegen die Quelle
   geprüft, bei jedem Push und wöchentlich.
6. Lizenz Apache-2.0. Gesetzestexte sind gemeinfrei (§ 5 UrhG).
7. Funde werden von Hand gegen die amtliche Quelle geprüft und erst nach
   Freigabe durch Karsten veröffentlicht.

## Meilensteine

- [x] M1 Plan, Konventionen, Lizenz, Repo öffentlich
- [x] M2 Textpipeline: Gesetze holen (`werkzeug/`), Wortlaut der Docstrings
      prüfen, wöchentlicher Lauf
- [x] M3 Fristen: `Gesetz/BGB/Fristen.lean` mit Datumstyp, §§ 187–193 BGB,
      Geschäftsfähigkeit auf Geburtsdatum und Stichtag umstellen
- [ ] M4 Verweisprüfung Bund: Werkzeug `werkzeug/verweise.py` steht und
      findet Verweise auf weggefallene oder fehlende Paragrafen im selben
      Gesetz. Offen: Kandidaten von Hand prüfen, Freigabe, Funde als
      Lean-Sätze
- [x] M5 Wahlrecht: `Gesetz/BWahlG/Sitzzuteilung.lean`. Oberverteilung 2025
      nachgerechnet, kein negatives Stimmgewicht in der Oberverteilung
      bewiesen. Offen: Unterverteilung und Zweitstimmendeckung mit den
      amtlichen Zahlen aller Länder und Wahlkreise
- [ ] M6 Ankündigung mit Fundliste, nach Freigabe
- [ ] M7 Sozialleistungen, in Bausteinen:
  - [x] § 11b SGB II: Absetzbeträge vom Erwerbseinkommen
        (`Gesetz/SGB2/Erwerbseinkommen.lean`). Bewiesen: Ab 1.200 Euro
        Erwerbseinkommen bleibt das verfügbare Einkommen im Leistungsbezug
        gleich.
  - [ ] Netto aus Brutto: Lohnsteuer und Sozialbeiträge statt Eingabe
  - [ ] Wohngeld (WoGG) und Kinderzuschlag (§ 6a BKGG)
  - [ ] Zielsatz: ein Fall, in dem mehr Brutto weniger verfügbares Einkommen
        ergibt, über mehrere Gesetze hinweg

## Risiken

- „Recht ist keine Logik“: Annahmen offen ausweisen, rechnerische Gebiete
  wählen.
- Falscher Fund: Handprüfung und Freigabe vor Veröffentlichung.
- Gesetz ändert sich: wöchentliche Wortlautprüfung.

## Offen für den Prüfgang

- § 190 BGB: Welche der zwei Lesarten herrscht? Kommentar prüfen.
- § 5 Abs. 3 BWahlG: Bruchteil von genau 0,5 wird im Modell aufgerundet.
  Das Gesetz lässt ihn offen.
- BWahlG: Unterverteilung und Zweitstimmendeckung mit den amtlichen Zahlen
  aller Länder und Wahlkreise nachrechnen.
- Verweisprüfung: restliche Kandidaten von Hand prüfen, mit
  lexifina/global-law abgleichen, Straf- und Bußgeldfälle rechtlich einordnen.
- Sozialleistungen: Belege von ifo und ZEW zur Grenzbelastung prüfen.
- Alle Docstrings und Annahmen noch einmal gegen den Wortlaut lesen.

## Offene Sätze

Noch keine.
