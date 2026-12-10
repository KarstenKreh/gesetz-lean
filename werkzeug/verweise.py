import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

from gii import WURZEL, glatt

SPIEGEL = WURZEL / ".cache" / "spiegel" / "data" / "items"
AUSGABE = WURZEL / "funde"

NUMMER = r"\d+[a-z]{0,2}\b"
ZUSATZ = (
    r"(?:\s*(?:Abs\.|Absatz|Absätze|Absatzes|Satz|Sätze|Satzes|Nr\.|Nummer|Nummern|"
    r"Buchstabe|Buchstaben|Halbsatz|Alternative|Doppelbuchstabe)\s*\d*[a-z]{0,2}"
    r"(?:\s*(?:,|und|oder|bis)\s*\d+[a-z]{0,2}\b)*)*"
)
ZITAT = re.compile(rf"(§§?)\s*({NUMMER})({ZUSATZ})")
FOLGE = re.compile(rf"\s*(,|und|oder|bis|sowie)\s*(?:§§?\s*)?({NUMMER})({ZUSATZ})")
FREMD = re.compile(
    r"^\s*(?:(?:des|der|dieses|dieser|jenes|jener|zum|zur|vom|im|in)\s+"
    r"(?!Absatz|Satz|Nummer|Buchstabe|Halbsatz|Paragraph)[A-ZÄÖÜ0-9]"
    r"|[A-ZÄÖÜ][\wäöüÄÖÜß-]*[A-ZÄÖÜ]|[A-ZÄÖÜ]{2,}|\()"
)
VERBUND = re.compile(
    r"\s*(?:(?:,|und|oder|sowie|bis|auch|jeweils|in Verbindung mit|die|den|der|des)\s*)*"
)
SATZ = re.compile(r"[.;]\s|\(\d+[a-z]?\)\s")
GRENZE = re.compile(r"§|[.;]\s")
FERN = re.compile(
    r"\b(?:des|der|zum|zur|vom|dem)\s+(?!Absatz|Satz|Nummer|Buchstabe|Halbsatz|Anlage|Länder|Bund)"
    r"[A-ZÄÖÜ0-9]|[A-ZÄÖÜ][\wäöüß-]*(?:gesetz\w*|ordnung|buch\w*)\b|[A-ZÄÖÜ][\wäöüß-]*[A-ZÄÖÜ]"
)
RECHT = re.compile(
    r"gesetz|ordnung|buch|vertrag|abkommen|übereinkommen|richtlinie|protokoll|statut|satzung",
    re.I,
)
EIGENWORT = re.compile(r"(?:dieses|dieser|diesem|diese)\s+(?:Gesetz\w*|Verordnung|Ordnung)")
EIGEN = re.compile(r"^\s*(?:dieses|dieser)\s+(?:Gesetzes|Gesetzbuchs|Gesetzbuches|Verordnung|Ordnung)")
ALT = re.compile(r"Fassung|a\.\s?F\.|geltend|aufgehoben|[Kk]raft|bisherigen|früheren")
BEREICH = re.compile(rf"^§§\s*({NUMMER})\s*(?:bis|und|,)\s*({NUMMER})$")
EINZELN = re.compile(rf"^§\s*({NUMMER})$")


def zahl(nummer):
    return int(re.match(r"\d+", nummer).group())


class Gesetz:
    def __init__(self, ordner):
        self.kuerzel = ordner.name
        self.titel = ""
        self.vorhanden = set()
        self.weggefallen = set()
        self.bereiche = []
        self.hoechste = 0
        self.texte = []
        datei = next(ordner.glob("*.xml"))
        for norm in ET.parse(datei).getroot().iter("norm"):
            if not self.titel:
                self.titel = glatt(norm.findtext("metadaten/langue") or "")
            bez = glatt(norm.findtext("metadaten/enbez") or "")
            titel = glatt(norm.findtext("metadaten/titel") or "")
            inhalt = norm.find("textdaten/text")
            text = glatt(" ".join(inhalt.itertext())) if inhalt is not None else ""
            weg = "weggefallen" in titel or text == "(weggefallen)"
            einzeln = EINZELN.match(bez)
            bereich = BEREICH.match(bez)
            if einzeln:
                self.vorhanden.add(einzeln.group(1))
                self.hoechste = max(self.hoechste, zahl(einzeln.group(1)))
                if weg:
                    self.weggefallen.add(einzeln.group(1))
                else:
                    self.texte.append((einzeln.group(1), text))
            elif bereich:
                self.bereiche.append((zahl(bereich.group(1)), zahl(bereich.group(2))))

    def im_bereich(self, nummer):
        return any(a <= zahl(nummer) <= b for a, b in self.bereiche)


def ziele(text):
    glieder = []
    for treffer in ZITAT.finditer(text):
        if glieder and treffer.start() < glieder[-1][2]:
            continue
        nummern = [treffer.group(2)]
        ende = treffer.end()
        if treffer.group(1) == "§§":
            while True:
                folge = FOLGE.match(text, ende)
                if not folge:
                    break
                nummern.append(folge.group(2))
                ende = folge.end()
        glieder.append((nummern, treffer.start(), ende))
    ketten = []
    for glied in glieder:
        if ketten and VERBUND.fullmatch(text, ketten[-1][-1][2], glied[1]):
            ketten[-1].append(glied)
        else:
            ketten.append([glied])
    for kette in ketten:
        anfang, ende = kette[0][1], kette[-1][2]
        rest = text[ende : ende + 160]
        if EIGEN.match(rest) is None and FREMD.match(rest):
            continue
        fenster = GRENZE.split(rest)[0]
        if FERN.search(EIGENWORT.sub("", fenster)):
            continue
        if ALT.search(text[max(0, anfang - 80) : ende + 120]):
            continue
        satz = SATZ.split(text[max(0, anfang - 4000) : anfang])[-1]
        if RECHT.search(EIGENWORT.sub("", satz)):
            continue
        for nummern, _, _ in kette:
            for nummer in nummern:
                yield nummer, text[max(0, anfang - 90) : ende + 90]


def pruefen():
    funde = []
    gezaehlt = {"gesetze": 0, "verweise": 0}
    for ordner in sorted(SPIEGEL.iterdir()):
        try:
            g = Gesetz(ordner)
        except (ET.ParseError, StopIteration):
            continue
        if not g.vorhanden:
            continue
        gezaehlt["gesetze"] += 1
        for quelle, text in g.texte:
            for nummer, umfeld in ziele(text):
                gezaehlt["verweise"] += 1
                if nummer in g.weggefallen or (nummer not in g.vorhanden and g.im_bereich(nummer)):
                    art = "weggefallen"
                elif nummer not in g.vorhanden and zahl(nummer) <= g.hoechste:
                    art = "fehlt"
                else:
                    continue
                funde.append(
                    {
                        "gesetz": g.kuerzel,
                        "titel": g.titel,
                        "von": quelle,
                        "nach": nummer,
                        "art": art,
                        "umfeld": umfeld,
                    }
                )
    return gezaehlt, funde


def main():
    gezaehlt, funde = pruefen()
    AUSGABE.mkdir(exist_ok=True)
    (AUSGABE / "kandidaten.json").write_text(
        json.dumps(funde, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n"
    )
    arten = {}
    for f in funde:
        arten[f["art"]] = arten.get(f["art"], 0) + 1
    print(f"{gezaehlt['gesetze']} Gesetze, {gezaehlt['verweise']} Verweise, Kandidaten: {arten}")
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
