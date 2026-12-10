import collections
import csv
import io
import sys

from gii import WURZEL, abrufen

ADRESSE = (
    "https://www.bundeswahlleiterin.de/bundestagswahlen/2025/ergebnisse/"
    "opendata/btw25/csv/kerg2.csv"
)
ABLAGE = WURZEL / ".cache" / "wahl" / "kerg2.csv"
ZIEL = WURZEL / "Gesetz" / "BWahlG" / "Wahl2025.lean"

PARTEIEN = [
    ("SPD", "spd", 68000),
    ("CDU", "cdu", 68100),
    ("GRÜNE", "gruene", 69400),
    ("AfD", "afd", 67500),
    ("CSU", "csu", 68000),
    ("Die Linke", "linke", 70000),
    ("SSW", "ssw", 100000),
]

AMTLICHE_SITZE = {
    "SPD": {1: 5, 13: 2, 2: 3, 3: 17, 4: 1, 12: 4, 15: 2, 11: 4, 5: 31, 14: 3, 6: 10,
            16: 2, 7: 7, 9: 14, 8: 13, 10: 2},
    "CDU": {1: 8, 13: 3, 2: 3, 3: 21, 4: 1, 12: 4, 15: 4, 11: 5, 5: 47, 14: 7, 6: 15,
            16: 4, 7: 11, 8: 29, 10: 2},
    "GRÜNE": {1: 4, 13: 1, 2: 3, 3: 8, 4: 1, 12: 2, 15: 1, 11: 5, 5: 19, 14: 2, 6: 7,
              16: 1, 7: 4, 9: 14, 8: 12, 10: 1},
    "AfD": {1: 5, 13: 5, 2: 2, 3: 13, 4: 1, 12: 8, 15: 7, 11: 4, 5: 26, 14: 14, 6: 9,
            16: 8, 7: 7, 9: 22, 8: 19, 10: 2},
    "CSU": {9: 44},
    "Die Linke": {1: 2, 13: 2, 2: 2, 3: 6, 4: 1, 12: 3, 15: 2, 11: 6, 5: 13, 14: 4, 6: 4,
                  16: 3, 7: 2, 9: 7, 8: 6, 10: 1},
    "SSW": {1: 1},
}

KOPF = """import Gesetz.BWahlG.Sitzzuteilung

/-! BWahlG, Stand: „{stand}“ -/

namespace Gesetz.BWahlG.Wahl2025

inductive Partei where
  | spd | cdu | gruene | afd | csu | linke | ssw
  deriving DecidableEq, Repr

/-- § 4 Abs. 3 BWahlG: Für jede Partei werden die Sitze „auf ihre Landeslisten im Verhältnis der
Zahl der Zweitstimmen der Landeslisten nach § 5 verteilt (Unterverteilung)“. `land` ist die
amtliche Nummer des Landes, `sitze` die amtlich festgestellte Sitzzahl. -/
structure Landesliste where
  land : Nat
  zweitstimmen : Nat
  sitze : Nat
  deriving DecidableEq, Repr

structure Unterverteilung where
  partei : Partei
  divisor : Divisor
  listen : List Landesliste
  deriving Repr

/-- § 6 Abs. 1 BWahlG: Bewerber, „die in den Wahlkreisen die meisten Erststimmen erhalten
haben“. `gewaehlt` ist das amtlich festgestellte Ergebnis. -/
structure Sieger where
  wahlkreis : Nat
  stimmen : Wahlkreissieger
  gewaehlt : Bool
  deriving DecidableEq, Repr

structure Gruppe where
  partei : Partei
  land : Nat
  sitze : Nat
  sieger : List Sieger
  deriving Repr

"""

FUSS = """
def Unterverteilung.stimmt (u : Unterverteilung) : Bool :=
  verteilung u.divisor (u.listen.map (·.zweitstimmen)) == u.listen.map (·.sitze)

def Gruppe.stimmt (g : Gruppe) : Bool :=
  g.sieger.all fun s =>
    decide (gedeckt g.sitze (g.sieger.map (·.stimmen)) s.stimmen) == s.gewaehlt

def Gruppe.passt (g : Gruppe) : Bool :=
  unterverteilungen.any fun u =>
    decide (u.partei = g.partei) &&
      u.listen.any fun l => l.land == g.land && l.sitze == g.sitze

def ohneSitz : Nat :=
  summe (gruppen.map fun g => (g.sieger.filter fun s => !s.gewaehlt).length)

theorem unterverteilung_2025 : unterverteilungen.all (·.stimmt) = true := by decide

theorem unterverteilung_summen_2025 :
    unterverteilungen.map (fun u => summe (u.listen.map (·.sitze))) = sitze2025 ∧
      unterverteilungen.map (fun u => summe (u.listen.map (·.zweitstimmen))) =
        zweitstimmen2025 := by decide

theorem gruppen_passen_2025 : gruppen.all (·.passt) = true := by decide

theorem zweitstimmendeckung_2025 : gruppen.all (·.stimmt) = true := by decide

theorem wahlkreise_2025 : summe (gruppen.map (·.sieger.length)) = 299 := by decide

theorem ohne_sitz_2025 : ohneSitz = 23 := by decide

end Gesetz.BWahlG.Wahl2025
"""


def laden():
    if not ABLAGE.exists():
        ABLAGE.parent.mkdir(parents=True, exist_ok=True)
        ABLAGE.write_bytes(abrufen(ADRESSE, 3))
    zeilen = list(csv.reader(io.StringIO(ABLAGE.read_text(encoding="utf-8-sig")), delimiter=";"))
    kopf = next(i for i, z in enumerate(zeilen) if z and z[0] == "Wahlart")
    return [dict(zip(zeilen[kopf], z)) for z in zeilen[kopf + 1:] if len(z) > 11]


def stand():
    import json
    return json.loads((WURZEL / "quelle" / "bwahlg.json").read_text(encoding="utf-8"))["stand"]


def main():
    daten = laden()
    namen = [p[0] for p in PARTEIEN]
    kurz = {p[0]: p[1] for p in PARTEIEN}
    zweit = collections.defaultdict(dict)
    kreise = collections.defaultdict(lambda: {"bewerber": []})
    for z in daten:
        if z["Gebietsart"] == "Land" and z["Gruppenart"] == "Partei" and z["Stimme"] == "2":
            if z["Gruppenname"] in namen and z["Anzahl"]:
                zweit[z["Gruppenname"]][int(z["Gebietsnummer"])] = int(z["Anzahl"])
        if z["Gebietsart"] == "Wahlkreis" and z["Stimme"] == "1":
            kreis = kreise[int(z["Gebietsnummer"])]
            kreis["land"] = int(z["UegGebietsnummer"])
            kreis["gewaehlt"] = z["Gewählt"]
            if z["Gruppenname"] == "Gültige":
                kreis["gueltige"] = int(z["Anzahl"])
            elif z["Gruppenart"] != "System-Gruppe" and z["Anzahl"]:
                kreis["bewerber"].append((int(z["Anzahl"]), z["Gruppenname"]))
    teile = [KOPF.format(stand=stand())]
    teile.append("def unterverteilungen : List Unterverteilung := [\n")
    bloecke = []
    for name, bezeichner, divisor in PARTEIEN:
        if set(zweit[name]) != set(AMTLICHE_SITZE[name]):
            sys.exit(f"{name}: Länder der Landeslisten weichen ab")
        listen = ",\n".join(
            f"      ⟨{land}, {zweit[name][land]}, {AMTLICHE_SITZE[name][land]}⟩"
            for land in sorted(zweit[name])
        )
        bloecke.append(f"  ⟨.{bezeichner}, ⟨{divisor}, 1⟩, [\n{listen}]⟩")
    teile.append(",\n".join(bloecke) + "]\n\n")
    gruppen = collections.defaultdict(list)
    for nummer in sorted(kreise):
        kreis = kreise[nummer]
        stimmen, partei = max(kreis["bewerber"])
        if partei not in namen:
            sys.exit(f"Wahlkreis {nummer}: Sieger {partei} gehört zu keiner Partei der Sitzverteilung")
        gewaehlt = "true" if kreis["gewaehlt"] == partei else "false"
        gruppen[(namen.index(partei), kreis["land"])].append(
            f"      ⟨{nummer}, ⟨{stimmen}, {kreis['gueltige']}⟩, {gewaehlt}⟩"
        )
    teile.append("def gruppen : List Gruppe := [\n")
    bloecke = []
    for (index, land), sieger in sorted(gruppen.items()):
        name, bezeichner, _ = PARTEIEN[index]
        sitze = AMTLICHE_SITZE[name][land]
        bloecke.append(f"  ⟨.{bezeichner}, {land}, {sitze}, [\n" + ",\n".join(sieger) + "]⟩")
    teile.append(",\n".join(bloecke) + "]\n")
    teile.append(FUSS)
    ZIEL.write_text("".join(teile), encoding="utf-8", newline="\n")
    print(f"{ZIEL.relative_to(WURZEL).as_posix()}: {len(kreise)} Wahlkreise, {len(gruppen)} Gruppen")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
