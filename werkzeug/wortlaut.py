import json
import re
import sys

from gii import ABBILD, WURZEL, Gesetz, glatt, ordner

DOC = re.compile(r"/--(.*?)-/", re.S)
MODUL = re.compile(r"/-!(.*?)-/", re.S)
NAME = r"(SGB [IVX]+|[A-Z][A-Za-z0-9]*)"
KOPF = re.compile(rf"^(§§?|Anlage)\s*(.+?)\s+{NAME}\s*:")
STAND = re.compile(rf"^{NAME}, Stand:")
ZITAT = re.compile(r"„(.*?)“", re.S)
ZUSATZ = re.compile(r"\b(Abs\.|Nr\.|Satz|Buchstabe|Halbsatz)\s*\d+[a-z]?")
NUMMER = re.compile(r"\d+[a-z]?")


def nummern(zeichen, angabe):
    rest = ZUSATZ.sub("", angabe)
    alle = NUMMER.findall(rest)
    return alle if zeichen == "§§" else alle[:1]


def schluessel(bez):
    return (bez.startswith("Anlage"), int(re.search(r"\d+", bez).group()), bez)


def pruefen(laden):
    gesetze = {}
    benutzt = {}
    fehler = []
    geprueft = 0

    def gesetz(kuerzel):
        if kuerzel not in gesetze:
            gesetze[kuerzel] = laden(kuerzel)
            benutzt[kuerzel] = set()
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
            art = "Anlage" if kopf.group(1) == "Anlage" else "§"
            for nr in nummern(kopf.group(1), kopf.group(2)):
                bez = f"{art} {nr}"
                benutzt[g.kuerzel].add(bez)
                t = g.text(bez)
                if t is None:
                    fehler.append(f"{ort}:{zeile}: {bez} {g.kuerzel} fehlt in der Quelle")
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
                    f"{ort}: {kuerzel} hat den Stand „{gesetz(kuerzel).stand}“"
                )
    auszuege = {
        k: gesetze[k].auszug(sorted(benutzt[k], key=schluessel)) for k in gesetze
    }
    return geprueft, fehler, auszuege


def main():
    if "--aktualisieren" in sys.argv:
        _, _, auszuege = pruefen(lambda k: Gesetz.aus_quelle(k, True))
        ABBILD.mkdir(exist_ok=True)
        for kuerzel, auszug in auszuege.items():
            datei = ABBILD / f"{ordner(kuerzel)}.json"
            datei.write_text(
                json.dumps(auszug, ensure_ascii=False, indent=2) + "\n",
                encoding="utf-8",
                newline="\n",
            )
    geprueft, fehler, _ = pruefen(Gesetz.aus_abbild)
    if "--frisch" in sys.argv:
        _, _, auszuege = pruefen(lambda k: Gesetz.aus_quelle(k, True))
        for kuerzel, auszug in auszuege.items():
            alt = Gesetz.aus_abbild(kuerzel)
            if auszug["stand"] != alt.stand:
                fehler.append(f"{kuerzel}: neuer Stand in der Quelle: „{auszug['stand']}“")
            for bez, text in auszug["normen"].items():
                if alt.normen.get(bez) != text:
                    fehler.append(f"{kuerzel}: {bez} hat in der Quelle einen neuen Wortlaut")
    for f in fehler:
        print(f)
    print(f"{geprueft} Angaben geprüft, {len(fehler)} Fehler")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main())
