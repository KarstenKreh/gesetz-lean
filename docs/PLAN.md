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
[lexifina/germany-law](https://github.com/lexifina/germany-law) ein Git-Archiv
der Bundesgesetze und seit dem 15.11.2026 eine Liste von 15.737 mechanischen
Treffern (abgelaufene Fristen, Verweise auf weggefallene Paragrafen,
Sanktionsnormen ohne Bezugsnorm). Lean-Beweise dazu sind dort angekündigt.
[lexifina/lean-tax-models](https://github.com/lexifina/lean-tax-models) enthält
ein Modell der Einkommensteuer. Eine Formalisierung des Inhalts deutscher
Normen mit Sätzen über das Gesetz gibt es dort nicht.

Folge für dieses Projekt: Die Breite (Struktur) ist kein Alleinstellungsmerkmal
mehr. Der Abgleich vom 2026-12-10 zeigt: Von 93 hier von Hand geprüften
Verweisen auf weggefallene Paragrafen stehen 86 schon in Lexifinas Liste. Der
eigene Beitrag liegt in der Tiefe.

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
- [x] M4 Verweisprüfung Bund: Werkzeug `werkzeug/verweise.py`. Alle 189
      Kandidaten „weggefallen“ sind gelesen, 93 Verweise gegen das amtliche XML
      bestätigt, mit Lexifina abgeglichen. Nach Karstens Freigabe vom
      2026-12-10 veröffentlicht als `docs/FUNDE.md`: 75 Fehler, 18 weitere
      getrennt, rechtlich nicht bewertet
- [x] M5 Wahlrecht: `Gesetz/BWahlG/Sitzzuteilung.lean` und
      `Gesetz/BWahlG/Wahl2025.lean`. Ober- und Unterverteilung 2025 und die
      Zweitstimmendeckung aller 299 Wahlkreise stimmen mit dem amtlichen
      Ergebnis überein. Kein negatives Stimmgewicht in der Oberverteilung
      bewiesen
- [ ] M6 Ankündigung mit Fundliste, nach Freigabe
  - [x] Auffindbar: Themen und Beschreibung auf GitHub, englische Kurzfassung
        im README, `CITATION.cff`, Fundliste als `docs/funde.csv`
  - [x] Release `v0.1.0` mit DOI über Zenodo: 10.5281/zenodo.25047492 (alle
        Versionen), neue Releases archiviert Zenodo von selbst
  - [x] Software Heritage: Archivierung angestoßen
  - [x] Release `v0.2.0` (2026-12-10): Wohngeld und Folgen des Wegfalls
  - [ ] Reservoir: nimmt das Paket von selbst auf, sobald das Repo zwei
        Sterne hat
  - [x] Mail an Lexifina (2026-12-10): sieben Funde, die dort fehlen, Bitte
        um gegenseitige Verweise
  - [x] Meldung an das Kompetenzzentrum RIS beim Bundesamt für Justiz
        (2026-12-10), Liste als CSV
  - [x] Lean Zulip, Kanal „Project announcements“ (2026-12-10)
  - [ ] LinkedIn, Hacker News, Presse: zurückgestellt (Karsten, 2026-12-10).
        Erst wenn ein starker inhaltlicher Fund da ist, zum Beispiel aus M7.
        Die größte Bühne bekommt das stärkste Ergebnis
  - [ ] Rechtsinformatik (IRIS Salzburg): Frist prüfen
- [ ] M7 Sozialleistungen: Feinplan im Abschnitt „M7 im Einzelnen“

## M7 im Einzelnen

Ziel: ein bewiesener Fall, in dem mehr Brutto weniger verfügbares Einkommen
ergibt. Gezeigt wird nur, was aus dem Wortlaut folgt. Bewertet wird nicht.

Rechtsstand gelesen am 2026-12-10: WoGG, BKGG, SGB II und SGB VIII in der
Fassung von gesetze-im-internet.de. Das Bürgergeld heißt dort inzwischen
Grundsicherungsgeld.

### Zwei Arten von Fällen

- Sprung: Eine Leistung fällt an einer Grenze ganz weg. Beispiel: Wohngeld
  unter 10 Euro wird nicht gezahlt (§ 21 Nr. 1 WoGG). Ein Sprung braucht kein
  Steuerrecht. Es genügt die Annahme, dass das Netto höchstens um den
  Bruttozuwachs steigt.
- Gleitender Entzug: Steuer, Beiträge, Wohngeld und Kinderzuschlag nehmen
  zusammen mehr weg, als dazukommt. Das ist der Fall aus der Forschung
  (ifo/ZEW). Er braucht das Netto aus dem Brutto, also Lohnsteuer und
  Sozialbeiträge.

Vorrechnung vom 2026-12-10 (Python, noch nicht in Lean): eine Person, zu
berücksichtigende Miete 500 Euro. Bei 2.174 Euro Brutto beträgt das Wohngeld
10 Euro, bei 2.175 Euro entfällt es.

### Stufen

- [x] Stufe 0: § 11b SGB II, Absetzbeträge vom Erwerbseinkommen
      (`Gesetz/SGB2/Erwerbseinkommen.lean`). Bewiesen: Ab 1.200 Euro
      Erwerbseinkommen bleibt das verfügbare Einkommen im Leistungsbezug
      gleich.
- [x] Stufe 1: Wohngeld (`Gesetz/WoGG/Hoehe.lean`). § 19 mit Anlage 2 und 3
      als Festkommarechnung, § 21 Nr. 1, dazu § 13 Abs. 2, § 14 Abs. 1 und
      § 16 für den Weg vom Brutto zum Gesamteinkommen. Bewiesen: Wohngeld ist
      nie 1 bis 9 Euro. Eine Person, Miete 500 Euro: Bei 2.175 statt 2.174
      Euro Brutto sinkt das verfügbare Einkommen um mindestens 9 Euro, für
      jedes Netto, das höchstens um den Bruttozuwachs steigt. Geprüft: Die
      elf Rechenbeispiele des BMWSB (Stand 1.1.2025) und das Beispiel für
      zwölf Haushaltsmitglieder aus den BMWSB-Hinweisen zu Nr. 19.31 WoGVwV
      stehen als `example` in der Datei. Gegenprobe am Wohngeldrechner des BMWSB
      (2026-12-10, Mietenstufe VII, Miete so gewählt, dass mit der
      Heizkostenentlastung 500 und 700 Euro zu berücksichtigen sind,
      Werbungskosten 102,50 Euro): 2.174 Euro ergibt 10, 2.175 Euro ergibt 0;
      3.583 Euro ergibt 10, 3.584 Euro ergibt 0. Der Rechner rundet erst und
      prüft dann die 10-Euro-Grenze, wie das Modell.
- [x] Stufe 2: Folgen des Wegfalls (`Gesetz/BKGG/Teilhabe.lean`). § 6b BKGG
      knüpft Bildung und Teilhabe an den Bezug von Wohngeld oder
      Kinderzuschlag, § 90 Abs. 4 SGB VIII den Erlass des Kita-Beitrags.
      Bewiesen: Drei Personen mit einem Kind, Miete 700 Euro, ohne
      Kinderzuschlag: Bei 3.584 statt 3.583 Euro Brutto fallen 10 Euro
      Wohngeld und 15 Euro Teilhabe weg. Dass diese Familie keinen
      Kinderzuschlag bekommt, ist Annahme und wird erst mit Stufe 4 geprüft.
      Nach dem Wegfall des Erlasses bleibt die Einzelprüfung der
      Zumutbarkeit, sie ist nicht abgebildet.
- [ ] Stufe 3: Netto aus Brutto für Arbeitnehmer, Steuerklasse I und II:
      Beitragssätze, § 32a EStG, Lohnsteuer nur so weit, wie der Fall sie
      braucht. Prüfung gegen den Lohnsteuerrechner des BMF.
- [ ] Stufe 4: Kinderzuschlag (§ 6a BKGG) und gleitender Entzug. Suche per
      Skript über Brutto, Miete und Haushalt, Beweis der Treffer in Lean.
      Haushalte: Alleinerziehende mit einem Kind, Paar mit zwei Kindern.

### Einstieg für Stufe 3

Gelesen am 2026-12-10: § 32a Abs. 1 EStG (Tarif ab 2026, Grundfreibetrag
12.348 Euro) und § 39b Abs. 2 EStG (Hochrechnung mal zwölf, Abzug von
Arbeitnehmer-Pauschbetrag, Sonderausgaben-Pauschbetrag und Vorsorgepauschale,
Monatssteuer ein Zwölftel, Bruchteile eines Cents entfallen). Noch zu lesen:
Beitragssätze und Bemessungsgrenzen (SGB III, V, VI, XI und die Verordnungen
dazu), § 10c und § 24b EStG. Der Zusatzbeitrag der Krankenkasse hängt von der
Kasse ab und wird Eingabe. Prüfung gegen den Lohnsteuerrechner des BMF.

### Annahmen, die Eingaben bleiben

Zu berücksichtigende Miete (Höchstbetrag, Mietenstufe, Heizkosten- und
Klimakomponente), Zahl der Haushaltsmitglieder, Bedarf nach dem SGB II,
Kita-Beitrag, kein Vermögen, nur Lohn aus einer Beschäftigung, das ganze Jahr
gleich hoch.

### Beobachtungen zum Wortlaut

- Anlage 3 WoGG verlangt „Festkommazahlen mit zehn Nachkommastellen“, sagt
  aber nicht, ob die elfte Stelle gerundet oder abgeschnitten wird. Das
  Rechenbeispiel in Nr. 19.11 WoGVwV rundet. Das Modell rundet auch. In
  288.000 durchgerechneten Fällen ändert die Wahl keinen Betrag.
- Nr. 19.21 WoGVwV rundet ab, wenn das aufgerundete Wohngeld die Miete
  überstiege. Das steht nicht im Gesetz und ist nicht abgebildet.

### Abbruch

Stufe 1 und 2 stehen für sich. Findet die Suche in Stufe 4 für beide
Haushalte keinen Fall über 100 Prozent, wird das als Ergebnis festgehalten,
mit dem abgesuchten Bereich.

### Veröffentlichung

Jeder Fund aus M7 geht vor einer Ankündigung an Karsten: der Fall in Zahlen,
die Normen, die Annahmen, die Gegenprobe am amtlichen Rechner.

## Risiken

- „Recht ist keine Logik“: Annahmen offen ausweisen, rechnerische Gebiete
  wählen.
- Falscher Fund: Handprüfung und Freigabe vor Veröffentlichung.
- Gesetz ändert sich: wöchentliche Wortlautprüfung.

## Ergebnis des Prüfgangs vom 2026-12-10

- § 4 Abs. 2 Satz 2 Nr. 2 BWahlG: Das Modell kannte die Maßgabe des
  Bundesverfassungsgerichts nicht (drei Wahlkreise). Behoben. Die
  Wortlautprüfung liest jetzt auch die Fußnoten der Quelle.
- § 5 Abs. 3 BWahlG: Die Rundung bei genau 0,5 bleibt Modellannahme. Bewiesen
  ist: Ohne einen solchen Bruchteil ist die Annahme ohne Wirkung, und 2025 gab
  es in der Oberverteilung keinen (`rundung_2025_ohne_halbe`).
- § 190 BGB: Die herrschende Lesart bleibt unklar. Frei lesbar ist nur
  Prütting/Wegen/Weinreich, § 190 Rn. 1: Alte und neue Frist bilden eine
  Einheit, § 193 gilt für das alte Fristende nicht. Für Prozessfristen beginnt
  die Verlängerung nach BGH, 14.12.2005, IX ZB 198/04, erst nach dem nächsten
  Werktag. Zur Zählweise am Monatsende fand sich keine Entscheidung. Die
  Lesart bleibt Eingabe. Offen: MüKo, Staudinger oder Grüneberg in einer
  Bibliothek nachschlagen.
- Kalender: Bewiesen ist, dass die Tagesnummer je Tag um eins steigt
  (`tagNummer_naechsterTag`). Der Wochentag hängt damit nur noch an einem
  geprüften Ankertag.
- Docstrings: Alle Fundstellen mit Absatz, Satz und Nummer von Hand gegen das
  Abbild gelesen, keine Abweichung. Fehlende Normsätze zu § 188 Abs. 2, § 193
  BGB und § 11b Abs. 3 Nr. 2, 3 SGB II ergänzt.
- Grenzbelastung über 100 %: belegt für den Rechtsstand 2023 und 2025.
  ifo/ZEW, BMAS-Forschungsbericht 629 (12/2023): bei parallelem Entzug von
  Wohngeld und Kinderzuschlag „effektive Grenzbelastungen von zum Teil über
  100 %“. Wissenschaftlicher Beirat beim BMF, „Reform der Grundsicherung“
  (09/2023), und ifo für die IHK München (2025) sagen dasselbe. Ein
  durchgerechnetes Zahlenbeispiel mit sinkendem Einkommen steht in keiner
  gelesenen Quelle. Bester Kandidat für den Zielsatz: die Bagatellgrenze des
  Wohngelds (unter 10 Euro entfällt es ganz).

## Offen

- § 4 Abs. 4 BWahlG (Mehrheitsklausel) ist nicht modelliert. Der Wortlaut „ein
  Sitz mehr als die Hälfte der Sitze“ lässt offen, ob die alte oder die erhöhte
  Gesamtzahl gemeint ist. Kandidat für einen Satz über das Gesetz.
- § 4 Abs. 2 Satz 2 Nr. 1 BWahlG (Zweitstimmen der Wähler erfolgreicher
  Einzelbewerber) ist nicht modelliert. 2025 gab es keinen solchen Fall.
- Verweisprüfung: 394 Kandidaten der Art „fehlt“ sind nicht von Hand geprüft.
  Stichproben zeigen fast nur Verweise auf andere Gesetze.
- Fristen mit Dauer null sind nicht abgebildet (Annahme im Docstring).

## Offene Sätze

Noch keine.
