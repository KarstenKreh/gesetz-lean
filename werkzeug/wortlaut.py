import re
import sys

from gii import WURZEL, Gesetz, glatt

DOC = re.compile(r"/--(.*?)-/", re.S)
MODUL = re.compile(r"/-!(.*?)-/", re.S)
KOPF = re.compile(r"^(§§?)\s*(.+?)\s+([A-Z][A-Za-z0-9]*)\s*:")
STAND = re.compile(r"^([A-Z][A-Za-z0-9]*), Stand:")
ZITAT = re.compile(r"„(.*?)“", re.S)
ZUSATZ = re.compile(r"\b(Abs\.|Nr\.|Satz|Buchstabe|Halbsatz)\s*\d+[a-z]?")
NUMMER = re.compile(r"\d+[a-z]?")


def nummern(zeichen, angabe):
    rest = ZUSATZ.sub("", angabe)
    alle = NUMMER.findall(rest)
    return alle if zeichen == "§§" else alle[:1]


def pruefen(frisch):
    gesetze = {}
    fehler = []
    geprueft = 0

    def gesetz(kuerzel):
        if kuerzel not in gesetze:
            gesetze[kuerzel] = Gesetz(kuerzel, frisch)
        return gesetze[kuerzel]

    for datei in sorted((WURZEL / "Gesetz").rglob("*.lean")):
        quelle = datei.read_text(encoding="utf-8")
        ort = datei.relative_to(WURZEL).as_posix()
        hat_norm = False
        for treffer in DOC.finditer(quelle):
            doc = glatt(treffer.group(1))
            kopf = KOPF.match(doc)
            if not kopf:
                continue
            hat_norm = True
            zeile = quelle.count("\n", 0, treffer.start()) + 1
            g = gesetz(kopf.group(3))
            texte = []
            for nr in nummern(kopf.group(1), kopf.group(2)):
                t = g.text(nr)
                if t is None:
                    fehler.append(f"{ort}:{zeile}: § {nr} {g.kuerzel} gibt es nicht")
                else:
                    texte.append(t)
            zitate = [glatt(z) for z in ZITAT.findall(doc)]
            if not zitate:
                fehler.append(f"{ort}:{zeile}: Docstring ohne Wortlaut in „…“")
            for z in zitate:
                geprueft += 1
                if not any(z in t for t in texte):
                    fehler.append(f"{ort}:{zeile}: Wortlaut weicht ab: „{z}“")
        staende = {}
        for treffer in MODUL.finditer(quelle):
            doc = glatt(treffer.group(1))
            kopf = STAND.match(doc)
            zitat = ZITAT.search(doc)
            if kopf and zitat:
                staende[kopf.group(1)] = glatt(zitat.group(1))
        if hat_norm and not staende:
            fehler.append(f"{ort}: Stand der Fassung fehlt")
        for kuerzel, angabe in staende.items():
            geprueft += 1
            if angabe != gesetz(kuerzel).stand:
                fehler.append(
                    f"{ort}: {kuerzel} hat einen neuen Stand: „{gesetz(kuerzel).stand}“"
                )
    return geprueft, fehler


def main():
    geprueft, fehler = pruefen("--frisch" in sys.argv)
    for f in fehler:
        print(f)
    print(f"{geprueft} Angaben geprüft, {len(fehler)} Fehler")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
