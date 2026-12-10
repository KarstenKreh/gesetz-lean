# Funde der Verweisprüfung

Stand: 10. Dezember 2026.

**Maschinell gefunden, am amtlichen Text bestätigt, rechtlich nicht bewertet.**

Ein Programm hat 4.239 Gesetze und Verordnungen des Bundes gelesen und 89.281
Verweise innerhalb desselben Gesetzes geprüft. Gesucht war ein einfacher
Fehler: Ein Paragraf verweist auf einen anderen Paragrafen desselben Gesetzes,
der dort nur noch „(weggefallen)“ lautet.

Das Ergebnis sind 75 Fehler: 14 in Bußgeld- und Strafvorschriften und 61 in
gewöhnlichen Verweisen. 18 weitere Verweise stehen getrennt weiter unten. Bei
ihnen ist offen, ob ein Fehler vorliegt.

Maschinenlesbar: [funde.csv](funde.csv), erzeugt mit `python werkzeug/funde.py`.

## Was geprüft ist und was nicht

- Geprüft: Jeder Eintrag ist am amtlichen Text von
  [gesetze-im-internet.de](https://www.gesetze-im-internet.de/) nachgelesen,
  Abruf am 10. Dezember 2026. Der Verweis steht dort, und das Ziel lautet
  dort „(weggefallen)“.
- Nicht geprüft: die rechtliche Bedeutung. Ein Verweis kann bewusst auf eine
  alte Fassung zeigen, zum Beispiel für Altfälle. Das Bundesgesetzblatt und
  Kommentare wurden nicht gelesen. Ob der Gesetzgeber einen Fall schon kennt,
  ist offen.
- Gefunden und nachgelesen hat ein KI-Agent. Eine Durchsicht jedes Eintrags
  durch einen Menschen steht aus.
- Die Liste ist nicht vollständig. 394 weitere Kandidaten, bei denen das Ziel
  im Gesetz ganz fehlt, sind nicht geprüft und stehen hier nicht.
- Keine Rechtsberatung.

Gemeldet am 10. Dezember 2026 an das Kompetenzzentrum Rechtsinformationssystem
des Bundes beim Bundesamt für Justiz, das gesetze-im-internet.de betreut.

Ein Eintrag falsch? Bitte ein
[Issue](https://github.com/KarstenKreh/gesetz-lean/issues) öffnen.

## Verhältnis zu Lexifina

86 der 93 Verweise stehen auch in der Trefferliste von
[lexifina/germany-law](https://github.com/lexifina/germany-law) vom November
2026. Die Spalte „Auch bei Lexifina“ zeigt das je Eintrag.

## Bußgeld- und Strafvorschriften

14 Fehler. Die Vorschrift droht eine Sanktion für den Verstoß gegen
einen Paragrafen an, der weggefallen ist.

| Gesetz | Verweis in | Ziel (weggefallen) | Auch bei Lexifina |
|---|---|---|---|
| [Allgemeine Waffengesetz-Verordnung](https://www.gesetze-im-internet.de/awaffv/) | § 34 | § 12 | ja |
| [Börsengesetz](https://www.gesetze-im-internet.de/b_rsg_2007/) | § 50 | § 26e | ja |
| [Verordnung über die Erteilung von Inbetriebnahmegenehmigungen für das Eisenbahnsystem](https://www.gesetze-im-internet.de/eigv/) | § 41 | § 38 | ja |
| [Verordnung zur Durchführung des Energiesteuergesetzes](https://www.gesetze-im-internet.de/energiestv/) | § 111 | § 101 | ja |
| [Gesetz über die Elektrizitäts- und Gasversorgung](https://www.gesetze-im-internet.de/enwg_2005/) | § 95 | § 50f | ja |
| [Futtermittelverordnung](https://www.gesetze-im-internet.de/futtmv_1981/) | § 40 | § 4 | ja |
| [Preisangabenverordnung](https://www.gesetze-im-internet.de/pangv_2022/) | § 20 | § 18 | nein |
| [Verordnung über die Schutz- und Sicherheitshäfen, die Häfen der Deutschen Marine und der Bundespolizei der Bundesrepublik Deutschland an Seeschifffahrtsstraßen](https://www.gesetze-im-internet.de/schsihafv/) | § 42 | § 26 | ja |
| [Verordnung über die Schutz- und Sicherheitshäfen, die Häfen der Deutschen Marine und der Bundespolizei der Bundesrepublik Deutschland an Seeschifffahrtsstraßen](https://www.gesetze-im-internet.de/schsihafv/) | § 42 | § 27 | ja |
| [Verordnung über die Schutz- und Sicherheitshäfen, die Häfen der Deutschen Marine und der Bundespolizei der Bundesrepublik Deutschland an Seeschifffahrtsstraßen](https://www.gesetze-im-internet.de/schsihafv/) | § 42 | § 28 | ja |
| [Verordnung über die Schutz- und Sicherheitshäfen, die Häfen der Deutschen Marine und der Bundespolizei der Bundesrepublik Deutschland an Seeschifffahrtsstraßen](https://www.gesetze-im-internet.de/schsihafv/) | § 42 | § 29 | ja |
| [Verordnung über die Schutz- und Sicherheitshäfen, die Häfen der Deutschen Marine und der Bundespolizei der Bundesrepublik Deutschland an Seeschifffahrtsstraßen](https://www.gesetze-im-internet.de/schsihafv/) | § 42 | § 30 | ja |
| [Sozialgesetzbuch (SGB) Viertes Buch (IV) - Gemeinsame Vorschriften für die Sozialversicherung - (Artikel I des Gesetzes vom 23. Dezember 1976, BGBl. I S. 3845)](https://www.gesetze-im-internet.de/sgb_4/) | § 111 | § 124 | ja |
| [Weinverordnung](https://www.gesetze-im-internet.de/weinv_1995/) | § 52 | § 47 | ja |

## Gewöhnliche Verweise

61 Fehler. Der Paragraf verweist auf einen weggefallenen Paragrafen.

| Gesetz | Verweis in | Ziel (weggefallen) | Auch bei Lexifina |
|---|---|---|---|
| [Gesetz über den Verkehr mit Arzneimitteln](https://www.gesetze-im-internet.de/amg_1976/) | § 105 | § 23 | ja |
| [Gesetz über den Verkehr mit Arzneimitteln](https://www.gesetze-im-internet.de/amg_1976/) | § 128 | § 49 | ja |
| [Asylbewerberleistungsgesetz](https://www.gesetze-im-internet.de/asylblg/) | § 7 | § 5a | ja |
| [Gesetz über die friedliche Verwendung der Kernenergie und den Schutz gegen ihre Gefahren](https://www.gesetze-im-internet.de/atg/) | § 25a | § 36 | ja |
| [Verordnung über die Zulassung von Wertpapieren zum regulierten Markt einer Wertpapierbörse](https://www.gesetze-im-internet.de/b_rszulv/) | § 48 | § 3 | ja |
| [Verordnung über die Anerkennung als Prüf-, Überwachungs- und Zertifizierungsstelle nach dem Bauproduktengesetz](https://www.gesetze-im-internet.de/baupgp_zanerkv/) | § 11 | § 1 | ja |
| [Gesetz zur Zusammenführung und Neugliederung der Bundeseisenbahnen](https://www.gesetze-im-internet.de/bezng/) | § 9 | § 8 | ja |
| [Gesetz über die Errichtung der Bundesversicherungsanstalt für Angestellte](https://www.gesetze-im-internet.de/bfag/) | § 9 | § 15 | ja |
| [Gesetz zur Errichtung der Bundesknappschaft](https://www.gesetze-im-internet.de/bkneg/) | § 12 | § 11 | nein |
| [Bundesleistungsgesetz](https://www.gesetze-im-internet.de/blg/) | § 81 | § 46 | ja |
| [Gesetz für den Ausbau erneuerbarer Energien](https://www.gesetze-im-internet.de/eeg_2014/) | § 70 | § 62 | ja |
| [Gesetz für den Ausbau erneuerbarer Energien](https://www.gesetze-im-internet.de/eeg_2014/) | § 77 | § 59 | ja |
| [Verordnung über die Erteilung von Inbetriebnahmegenehmigungen für das Eisenbahnsystem](https://www.gesetze-im-internet.de/eigv/) | § 42 | § 38 | ja |
| [Energiesteuergesetz](https://www.gesetze-im-internet.de/energiestg/) | § 24 | § 29 | nein |
| [Gesetz über die Elektrizitäts- und Gasversorgung](https://www.gesetze-im-internet.de/enwg_2005/) | § 59 | § 17a | ja |
| [Gesetz über die Elektrizitäts- und Gasversorgung](https://www.gesetze-im-internet.de/enwg_2005/) | § 59 | § 17c | ja |
| [Gesetz über die Elektrizitäts- und Gasversorgung](https://www.gesetze-im-internet.de/enwg_2005/) | § 59 | § 50b | ja |
| [Gesetz über den Zivildienst der Kriegsdienstverweigerer](https://www.gesetze-im-internet.de/ersdig/) | § 35 | § 50 | ja |
| [Einkommensteuergesetz](https://www.gesetze-im-internet.de/estg/) | § 10f | § 10i | ja |
| [Einkommensteuergesetz](https://www.gesetze-im-internet.de/estg/) | § 10g | § 10h | ja |
| [Einkommensteuergesetz](https://www.gesetze-im-internet.de/estg/) | § 10g | § 10i | ja |
| [Einkommensteuergesetz](https://www.gesetze-im-internet.de/estg/) | § 37 | § 10h | ja |
| [Einkommensteuergesetz](https://www.gesetze-im-internet.de/estg/) | § 39a | § 10h | ja |
| [Einkommensteuergesetz](https://www.gesetze-im-internet.de/estg/) | § 39a | § 10i | ja |
| [Gesetz zur Verhütung und Bekämpfung von Infektionskrankheiten beim Menschen](https://www.gesetze-im-internet.de/ifsg/) | § 69 | § 20a | ja |
| [Verordnung zu den Innovationsausschreibungen](https://www.gesetze-im-internet.de/innausv/) | § 14 | § 5 | ja |
| [Verordnung zu den Innovationsausschreibungen](https://www.gesetze-im-internet.de/innausv/) | § 14 | § 7 | ja |
| [Kapitalanlagegesetzbuch](https://www.gesetze-im-internet.de/kagb/) | § 299 | § 270 | ja |
| [Kapitalanlagegesetzbuch](https://www.gesetze-im-internet.de/kagb/) | § 314 | § 301 | ja |
| [Kapitalanlagegesetzbuch](https://www.gesetze-im-internet.de/kagb/) | § 317 | § 301 | ja |
| [Kapitalanlagegesetzbuch](https://www.gesetze-im-internet.de/kagb/) | § 51 | § 301 | ja |
| [Kapitalanlagegesetzbuch](https://www.gesetze-im-internet.de/kagb/) | § 52 | § 301 | ja |
| [Gesetz zur wirtschaftlichen Sicherung der Krankenhäuser und zur Regelung der Krankenhauspflegesätze](https://www.gesetze-im-internet.de/khg/) | § 21 | § 26 | ja |
| [Körperschaftsteuergesetz](https://www.gesetze-im-internet.de/kstg_1977/) | § 38 | § 40 | ja |
| [Gesetz über den Lastenausgleich](https://www.gesetze-im-internet.de/lag/) | § 232 | § 304 | ja |
| [Gesetz über den Lastenausgleich](https://www.gesetze-im-internet.de/lag/) | § 233 | § 303 | ja |
| [Gesetz über den Lastenausgleich](https://www.gesetze-im-internet.de/lag/) | § 323 | § 303 | ja |
| [Gesetz über den Lastenausgleich](https://www.gesetze-im-internet.de/lag/) | § 375 | § 314 | ja |
| [Gesetz über den Lastenausgleich](https://www.gesetze-im-internet.de/lag/) | § 375 | § 316 | ja |
| [Gesetz über den Lastenausgleich](https://www.gesetze-im-internet.de/lag/) | § 4 | § 303 | ja |
| [Gesetz über den Lastenausgleich](https://www.gesetze-im-internet.de/lag/) | § 4 | § 304 | ja |
| [Gesetz über die Eingetragene Lebenspartnerschaft](https://www.gesetze-im-internet.de/lpartg/) | § 20a | § 3 | ja |
| [Verordnung über Luftfahrtpersonal](https://www.gesetze-im-internet.de/luftpersv/) | § 84a | § 122 | ja |
| [Luftverkehrsgesetz](https://www.gesetze-im-internet.de/luftvg/) | § 32 | § 29d | ja |
| [Gesetz über die Verminderung der Personalstärke der Streitkräfte](https://www.gesetze-im-internet.de/persst_rkeg/) | § 8 | § 4 | ja |
| [Verordnung zur Durchführung der Schiffsregisterordnung](https://www.gesetze-im-internet.de/schregdv/) | § 73f | § 70 | nein |
| [Schwerbehindertenausweisverordnung](https://www.gesetze-im-internet.de/schwbawv/) | § 8 | § 7 | ja |
| [Sozialgesetzbuch (SGB) Fünftes Buch (V) - Gesetzliche Krankenversicherung - (Artikel 1 des Gesetzes v. 20. Dezember 1988, BGBl. I S. 2477)](https://www.gesetze-im-internet.de/sgb_5/) | § 401 | § 30 | ja |
| [Sozialgesetzbuch (SGB) Sechstes Buch (VI) - Gesetzliche Rentenversicherung - (Artikel 1 des Gesetzes v. 18. Dezember 1989, BGBl. I S. 2261, 1990 I S. 1337)](https://www.gesetze-im-internet.de/sgb_6/) | § 256a | § 279b | ja |
| [Gesetz zur Neuordnung der Sozialversicherungsträger im Saarland](https://www.gesetze-im-internet.de/svorgsaarg/) | § 32 | § 30 | ja |
| [Gesetz zur Kennzeichnung von Lebensmitteln mit der Haltungsform der Tiere, von denen die Lebensmittel gewonnen wurden](https://www.gesetze-im-internet.de/tierhaltkennzg/) | § 22 | § 15 | ja |
| [Gesetz zur Privatisierung und Reorganisation des volkseigenen Vermögens](https://www.gesetze-im-internet.de/treuhg/) | § 10 | § 4 | ja |
| [Umwandlungsgesetz](https://www.gesetze-im-internet.de/umwg_1995/) | § 251 | § 229 | ja |
| [Umwandlungsgesetz](https://www.gesetze-im-internet.de/umwg_1995/) | § 274 | § 229 | ja |
| [Umwandlungsgesetz](https://www.gesetze-im-internet.de/umwg_1995/) | § 283 | § 229 | ja |
| [Umwandlungsgesetz](https://www.gesetze-im-internet.de/umwg_1995/) | § 292 | § 229 | ja |
| [Umwandlungssteuergesetz](https://www.gesetze-im-internet.de/umwstg_2006/) | § 16 | § 10 | ja |
| [Umwandlungssteuergesetz](https://www.gesetze-im-internet.de/umwstg_2006/) | § 27 | § 10 | ja |
| [Umwandlungssteuergesetz](https://www.gesetze-im-internet.de/umwstg_2006/) | § 9 | § 10 | ja |
| [Gesetz über die weitere Sicherung des Einsatzes von Gemeinschaftskohle in der Elektrizitätswirtschaft](https://www.gesetze-im-internet.de/verstromg_3/) | § 2 | § 16 | ja |
| [Weinverordnung](https://www.gesetze-im-internet.de/weinv_1995/) | § 18 | § 47 | ja |

## Weitere Verweise, nicht als Fehler gezählt

### Bereichsangaben

7 Verweise. Eine Angabe wie „§§ 5 bis 9“ schließt einen weggefallenen
Paragrafen ein.

| Gesetz | Verweis in | Ziel (weggefallen) | Auch bei Lexifina |
|---|---|---|---|
| [Einkommensteuergesetz](https://www.gesetze-im-internet.de/estg/) | § 2 | § 7k | ja |
| [Gesetz zur Regelung der Gentechnik](https://www.gesetze-im-internet.de/gentg/) | § 41 | § 5a | ja |
| [Gesetz über den Ladenschluss](https://www.gesetze-im-internet.de/ladschlg/) | § 17 | § 16 | ja |
| [Sozialgesetzbuch (SGB) - Achtes Buch (VIII) - Kinder- und Jugendhilfe - (Artikel 1 des Gesetzes v. 26. Juni 1990, BGBl. I S. 1163)](https://www.gesetze-im-internet.de/sgb_8/) | § 10 | § 97b | nein |
| [Gesetz über die Rehabilitierung und Entschädigung von Opfern rechtsstaatswidriger Strafverfolgungsmaßnahmen im Beitrittsgebiet](https://www.gesetze-im-internet.de/strrehag/) | § 16 | § 24 | ja |
| [Gesetz über die Beaufsichtigung der Versicherungsunternehmen](https://www.gesetze-im-internet.de/vag_2016/) | § 234 | § 56 | ja |
| [Vertrauensdienstegesetz](https://www.gesetze-im-internet.de/vdg/) | § 20 | § 18 | nein |

### Übergangsrecht

5 Verweise. Die Vorschrift regelt Altfälle oder nennt die alte Fassung.
Der Verweis ist vermutlich gewollt.

| Gesetz | Verweis in | Ziel (weggefallen) | Auch bei Lexifina |
|---|---|---|---|
| [Verordnung zum Anspruch auf Testung in Bezug auf einen direkten Erregernachweis des Coronavirus SARS-CoV-2](https://www.gesetze-im-internet.de/coronatestv_2021-10/) | § 7 | § 6 | ja |
| [Einkommensteuergesetz](https://www.gesetze-im-internet.de/estg/) | § 57 | § 7f | ja |
| [Einkommensteuergesetz](https://www.gesetze-im-internet.de/estg/) | § 57 | § 7k | ja |
| [Lebensmittel-, Bedarfsgegenstände- und Futtermittelgesetzbuch](https://www.gesetze-im-internet.de/lfgb/) | § 75 | § 6 | ja |
| [Bundeswasserstraßengesetz](https://www.gesetze-im-internet.de/wastrg/) | § 56 | § 57 | ja |

### Unsicher

6 Verweise. Das Ziel des Verweises ist nicht eindeutig.

| Gesetz | Verweis in | Ziel (weggefallen) | Auch bei Lexifina |
|---|---|---|---|
| [Verordnung zur grenzüberschreitenden Ausschreibung für Strom aus erneuerbaren Energien](https://www.gesetze-im-internet.de/geev_2017/) | § 39 | § 17 | nein |
| [Zweites Gesetz über den rechtlichen Status der Main-Donau-Wasserstraße](https://www.gesetze-im-internet.de/maindonwasstrg_2/) | § 3 | § 1 | ja |
| [Zweites Gesetz über den rechtlichen Status der Main-Donau-Wasserstraße](https://www.gesetze-im-internet.de/maindonwasstrg_2/) | § 4 | § 1 | ja |
| [Gesetz über den rechtlichen Status der Rhein-Main-Donau-Großschiffahrtsstraße zwischen dem Main und Nürnberg und über die damit zusammenhängenden Eigentumsverhältnisse](https://www.gesetze-im-internet.de/rheinmaindonschstrg/) | § 4 | § 1 | ja |
| [Gesetz über den rechtlichen Status der Rhein-Main-Donau-Großschiffahrtsstraße zwischen dem Main und Nürnberg und über die damit zusammenhängenden Eigentumsverhältnisse](https://www.gesetze-im-internet.de/rheinmaindonschstrg/) | § 4 | § 2 | ja |
| [Weingesetz](https://www.gesetze-im-internet.de/weing_1994/) | § 57 | § 55 | ja |

## Wie die Liste entsteht

`python werkzeug/verweise.py` holt die Gesetze von gesetze-im-internet.de und
erzeugt die Kandidaten. Die Einträge dieser Liste sind daraus einzeln
ausgewählt und am amtlichen Text nachgelesen.
