import io
import re
import time
import urllib.request
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
ABLAGE = WURZEL / ".cache" / "gii"
ADRESSE = "https://www.gesetze-im-internet.de/{}/xml.zip"


def glatt(text):
    return re.sub(r"\s+", " ", text).strip()


def holen(kuerzel, frisch=False):
    ziel = ABLAGE / f"{kuerzel.lower()}.xml"
    if ziel.exists() and not frisch:
        return ziel
    ABLAGE.mkdir(parents=True, exist_ok=True)
    anfrage = urllib.request.Request(
        ADRESSE.format(kuerzel.lower()), headers={"User-Agent": "gesetz-lean"}
    )
    for versuch in range(5):
        try:
            with urllib.request.urlopen(anfrage, timeout=60) as antwort:
                daten = antwort.read()
            break
        except OSError:
            if versuch == 4:
                raise
            time.sleep(20 * (versuch + 1))
    archiv = zipfile.ZipFile(io.BytesIO(daten))
    name = next(n for n in archiv.namelist() if n.endswith(".xml"))
    ziel.write_bytes(archiv.read(name))
    return ziel


class Gesetz:
    def __init__(self, kuerzel, frisch=False):
        self.kuerzel = kuerzel
        self.normen = {}
        self.stand = ""
        baum = ET.parse(holen(kuerzel, frisch))
        for norm in baum.getroot().iter("norm"):
            for angabe in norm.iter("standangabe"):
                if angabe.findtext("standtyp") == "Stand" and not self.stand:
                    self.stand = glatt(angabe.findtext("standkommentar") or "")
            bez = norm.findtext("metadaten/enbez")
            inhalt = norm.find("textdaten/text")
            if bez is None or inhalt is None:
                continue
            self.normen[glatt(bez)] = glatt(" ".join(inhalt.itertext()))

    def text(self, nummer):
        return self.normen.get(f"§ {nummer}")
