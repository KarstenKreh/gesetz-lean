import csv
import io
import re
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
LISTE = WURZEL / "docs" / "FUNDE.md"
TABELLE = WURZEL / "docs" / "funde.csv"
ZEILE = re.compile(
    r"^\| \[(.+?)\]\(https://www\.gesetze-im-internet\.de/([^/]+)/\) \| § (\S+) \| § (\S+) \| (ja|nein) \|$"
)
ARTEN = {
    "Bußgeld- und Strafvorschriften": "sanktion",
    "Gewöhnliche Verweise": "verweis",
    "Bereichsangaben": "bereich",
    "Übergangsrecht": "uebergang",
    "Unsicher": "unsicher",
}
FEHLER = {"sanktion", "verweis"}


def tabelle():
    aus = io.StringIO()
    schreiber = csv.writer(aus, lineterminator="\n")
    schreiber.writerow(["art", "fehler", "kuerzel", "gesetz", "verweis_in", "ziel", "lexifina", "quelle"])
    art = None
    for zeile in LISTE.read_text(encoding="utf-8").splitlines():
        kopf = re.match(r"^#{2,3} (.+)$", zeile)
        if kopf:
            art = ARTEN.get(kopf.group(1), art)
        treffer = ZEILE.match(zeile)
        if treffer:
            titel, kuerzel, von, nach, lexifina = treffer.groups()
            schreiber.writerow([
                art,
                "ja" if art in FEHLER else "nein",
                kuerzel,
                titel,
                f"§ {von}",
                f"§ {nach}",
                lexifina,
                f"https://www.gesetze-im-internet.de/{kuerzel}/__{von}.html",
            ])
    return aus.getvalue()


def main():
    neu = tabelle()
    if "--pruefen" in sys.argv:
        alt = TABELLE.read_text(encoding="utf-8") if TABELLE.exists() else ""
        if alt != neu:
            print("docs/funde.csv passt nicht zu docs/FUNDE.md: python werkzeug/funde.py")
            sys.exit(1)
        print(f"{neu.count(chr(10)) - 1} Funde, Tabelle aktuell")
        return
    TABELLE.write_text(neu, encoding="utf-8", newline="\n")
    print(f"{neu.count(chr(10)) - 1} Funde geschrieben")


if __name__ == "__main__":
    main()
