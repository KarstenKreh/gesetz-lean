import io
import json
import re
import time
import urllib.request
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
ABLAGE = WURZEL / ".cache" / "gii"
ABBILD = WURZEL / "quelle"
ADRESSE = "https://www.gesetze-im-internet.de/{}/xml.zip"
SPIEGEL = "https://api.github.com/repos/QuantLaw/gesetze-im-internet/contents/data/items/{}?ref=data"


def glatt(text):
    return re.sub(r"\s+", " ", text).strip()


def abrufen(adresse, versuche):
    anfrage = urllib.request.Request(adresse, headers={"User-Agent": "gesetz-lean"})
    for versuch in range(versuche):
        try:
            with urllib.request.urlopen(anfrage, timeout=30) as antwort:
                return antwort.read()
        except OSError:
            if versuch == versuche - 1:
                raise
            time.sleep(10 * (versuch + 1))


def amtlich(kuerzel):
    archiv = zipfile.ZipFile(io.BytesIO(abrufen(ADRESSE.format(kuerzel), 3)))
    name = next(n for n in archiv.namelist() if n.endswith(".xml"))
    return archiv.read(name)


def gespiegelt(kuerzel):
    eintraege = json.loads(abrufen(SPIEGEL.format(kuerzel), 3))
    ziel = next(e["download_url"] for e in eintraege if e["name"].endswith(".xml"))
    return abrufen(ziel, 3)


def holen(kuerzel, frisch=False):
    kuerzel = kuerzel.lower()
    ziel = ABLAGE / f"{kuerzel}.xml"
    if ziel.exists() and not frisch:
        return ziel
    ABLAGE.mkdir(parents=True, exist_ok=True)
    try:
        daten = amtlich(kuerzel)
        print(f"{kuerzel}: gesetze-im-internet.de")
    except OSError:
        daten = gespiegelt(kuerzel)
        print(f"{kuerzel}: Spiegel QuantLaw/gesetze-im-internet")
    ziel.write_bytes(daten)
    return ziel


class Gesetz:
    def __init__(self, kuerzel, stand, normen):
        self.kuerzel = kuerzel
        self.stand = stand
        self.normen = normen

    @classmethod
    def aus_quelle(cls, kuerzel, frisch=False):
        normen = {}
        stand = ""
        baum = ET.parse(holen(kuerzel, frisch))
        for norm in baum.getroot().iter("norm"):
            for angabe in norm.iter("standangabe"):
                if angabe.findtext("standtyp") == "Stand" and not stand:
                    stand = glatt(angabe.findtext("standkommentar") or "")
            bez = norm.findtext("metadaten/enbez")
            inhalt = norm.find("textdaten/text")
            if bez is None or inhalt is None:
                continue
            normen[glatt(bez)] = glatt(" ".join(inhalt.itertext()))
        return cls(kuerzel, stand, normen)

    @classmethod
    def aus_abbild(cls, kuerzel):
        datei = ABBILD / f"{kuerzel.lower()}.json"
        if not datei.exists():
            return cls(kuerzel, "", {})
        daten = json.loads(datei.read_text(encoding="utf-8"))
        return cls(kuerzel, daten["stand"], daten["normen"])

    def auszug(self, nummern):
        normen = {f"§ {n}": self.normen[f"§ {n}"] for n in nummern if f"§ {n}" in self.normen}
        return {"stand": self.stand, "normen": normen}

    def text(self, nummer):
        return self.normen.get(f"§ {nummer}")
