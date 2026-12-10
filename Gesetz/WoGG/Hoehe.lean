/-! WoGG, Stand: „Zuletzt geändert durch Art. 11 Abs. 8 G v. 16.4.2026 I Nr. 107“ -/

/-! EStG, Stand: „zuletzt geändert durch Art. 1 G v. 15.10.2026 I Nr. 307“ -/

/-! Stand der Prüfung: Kein Fachjurist hat dieses Modell geprüft. Die Sätze folgen aus dem
Wortlaut unter den Annahmen, die an den Definitionen stehen. -/

namespace Gesetz.WoGG

structure Werte where
  a : Int
  b : Int
  c : Int
  mindestM : Int
  mindestY : Int
  deriving DecidableEq

/-- Anlage 2 WoGG: „Die in die Formel nach § 19 Absatz 1 Satz 1 einzusetzenden, nach der
Anzahl der zu berücksichtigenden Haushaltsmitglieder unterschiedenen Werte“. Anlage 3 Nr. 1
nennt dazu die Tabellenwerte, die M und Y mindestens haben. Je Eintrag: a in Hunderttausendsteln,
b in Zehnmillionsteln, c in Hundertmillionsteln, Mindestwerte in Euro. Der Eintrag an Stelle n
gilt für n + 1 Haushaltsmitglieder. -/
def tabelle : List Werte := [
  ⟨4000, 4797, 4080, 54, 396⟩,
  ⟨3000, 3571, 3040, 67, 679⟩,
  ⟨2000, 2917, 2450, 79, 906⟩,
  ⟨1000, 2163, 1760, 92, 1132⟩,
  ⟨0, 1907, 1720, 103, 1358⟩,
  ⟨-1000, 1722, 1660, 103, 1585⟩,
  ⟨-2000, 1592, 1650, 115, 1811⟩,
  ⟨-3000, 1583, 1650, 128, 2037⟩,
  ⟨-4000, 1376, 1660, 140, 2264⟩,
  ⟨-6000, 1249, 1660, 152, 2490⟩,
  ⟨-9000, 1141, 1960, 187, 2717⟩,
  ⟨-12000, 1107, 2210, 298, 2943⟩]

def werte (haushaltsmitglieder : Nat) : Option Werte :=
  if haushaltsmitglieder = 0 then none else tabelle[haushaltsmitglieder - 1]?

/-- Anlage 3 WoGG: Die Rechenschritte sind „z1 = a + b · M + c ∙ Y, z2 = z1 ∙ Y, z3 = M – z2,
z4 = 1,15 ∙ z3“. „Hierbei sind die Dezimalzahlen als Festkommazahlen mit zehn Nachkommastellen
zu berechnen.“ Werte unterhalb der Tabellenwerte „werden durch diese ersetzt“. Miete und
Einkommen in Cent, Ergebnis in Zehnmilliardsteln Euro. Annahme: Die elfte
Nachkommastelle wird kaufmännisch gerundet. Die Anlage sagt dazu nichts. -/
def ungerundet (w : Werte) (miete einkommen : Int) : Int :=
  let m := max miete (100 * w.mindestM)
  let y := max einkommen (100 * w.mindestY)
  let z1 := 100000 * w.a + 10 * w.b * m + w.c * y
  let z2 := (z1 * y + 50) / 100
  let z3 := 100000000 * m - z2
  (115 * z3 + 50) / 100

/-- Anlage 3 WoGG: „Dieses ungerundete monatliche Wohngeld ist bis unter 0,50 Euro auf den
nächsten vollen Euro-Betrag abzurunden sowie von 0,50 Euro an auf den nächsten vollen
Euro-Betrag aufzurunden.“ Ergebnis in Euro. -/
def gerundet (z4 : Int) : Int := (z4 + 5000000000) / 10000000000

/-- § 21 WoGG: „Ein Wohngeldanspruch besteht nicht, 1. wenn das Wohngeld weniger als 10 Euro
monatlich betragen würde“. Miete und Einkommen in Cent, Ergebnis in Euro. Annahme: Die zu
berücksichtigende Miete nach den §§ 9 bis 12 ist Eingabe. Kein Ausschluss nach den §§ 7, 8
und kein Missbrauch nach Nr. 3. -/
def wohngeldBei (w : Werte) (miete einkommen : Nat) : Nat :=
  let r := (gerundet (ungerundet w miete einkommen)).toNat
  if r < 10 then 0 else r

/-- § 19 Abs. 1 WoGG: Die Formel gilt „für bis zu zwölf zu berücksichtigende
Haushaltsmitglieder“. Absatz 3 für größere Haushalte ist nicht abgebildet. -/
def wohngeld (haushaltsmitglieder miete einkommen : Nat) : Option Nat :=
  (werte haushaltsmitglieder).map (wohngeldBei · miete einkommen)

/-- § 9a EStG: Von den Einnahmen aus nichtselbständiger Arbeit ist abzuziehen „ein
Arbeitnehmer-Pauschbetrag von 1 230 Euro“. Betrag in Cent. Annahme: Es werden keine höheren
Werbungskosten nachgewiesen. -/
def arbeitnehmerPauschbetrag : Nat := 123000

/-- § 2 Abs. 2 EStG: Einkünfte sind bei nichtselbständiger Arbeit „der Überschuss der
Einnahmen über die Werbungskosten“. Beträge im Jahr in Cent. -/
def einkuenfte (einnahmen : Nat) : Nat := einnahmen - arbeitnehmerPauschbetrag

/-- §§ 14, 16 WoGG: Das Jahreseinkommen ist „die Summe der positiven Einkünfte im Sinne des
§ 2 Abs. 1 und 2 des Einkommensteuergesetzes“ abzüglich der Abzugsbeträge. Es „sind von dem
Betrag, der sich nach den §§ 14 und 15 ergibt, jeweils 10 Prozent abzuziehen“ für Steuern vom
Einkommen, für Kranken- und Pflegeversicherung und für Rentenversicherung. Annahme: Wie viele
der drei Abzüge greifen, ist Eingabe. Es gibt keine Einnahmen nach § 14 Abs. 2. -/
def jahreseinkommen (abzuege einkuenfte : Nat) : Nat := einkuenfte * (10 - abzuege) / 10

/-- § 13 Abs. 2 WoGG: „Das monatliche Gesamteinkommen ist ein Zwölftel des
Gesamteinkommens.“ Annahme: Ein Haushaltsmitglied hat Einkommen. Es gibt keine Freibeträge
nach den §§ 17, 17a und keine Abzüge nach § 18. -/
def monatlich (gesamteinkommen : Nat) : Nat := gesamteinkommen / 12

def gesamteinkommenAusLohn (bruttoMonatEuro : Nat) : Nat :=
  monatlich (jahreseinkommen 3 (einkuenfte (12 * (100 * bruttoMonatEuro))))

def verfuegbar (nettoCent wohngeldEuro : Nat) : Nat := nettoCent + 100 * wohngeldEuro

/-- § 21 WoGG: Weil kein Anspruch besteht, „wenn das Wohngeld weniger als 10 Euro monatlich
betragen würde“, gibt es kein Wohngeld von 1 bis 9 Euro. -/
theorem p21_nr1 (w : Werte) (miete einkommen : Nat) :
    wohngeldBei w miete einkommen = 0 ∨ 10 ≤ wohngeldBei w miete einkommen := by
  unfold wohngeldBei
  simp only
  split <;> omega

theorem lohn_ohne_rest (brutto : Nat) (h : 103 ≤ brutto) :
    gesamteinkommenAusLohn brutto = 70 * brutto - 7175 := by
  unfold gesamteinkommenAusLohn monatlich jahreseinkommen einkuenfte arbeitnehmerPauschbetrag
  omega

theorem wegfall_kostet (w : Werte) (miete y1 y2 netto1 netto2 zuwachs : Nat)
    (h1 : 10 ≤ wohngeldBei w miete y1) (h2 : wohngeldBei w miete y2 = 0)
    (hn : netto2 ≤ netto1 + zuwachs) :
    verfuegbar netto2 (wohngeldBei w miete y2) + 1000 ≤
      verfuegbar netto1 (wohngeldBei w miete y1) + zuwachs := by
  unfold verfuegbar
  omega

def einPersonenHaushalt : Werte := ⟨4000, 4797, 4080, 54, 396⟩

example : werte 1 = some einPersonenHaushalt := by decide
example : gesamteinkommenAusLohn 2174 = 145005 := by decide
example : gesamteinkommenAusLohn 2175 = 145075 := by decide
example : wohngeld 1 50000 (gesamteinkommenAusLohn 2000) = some 65 := by decide
example : wohngeld 1 50000 (gesamteinkommenAusLohn 2174) = some 10 := by decide
example : wohngeld 1 50000 (gesamteinkommenAusLohn 2175) = some 0 := by decide
example : wohngeld 1 44540 116235 = some 110 := by decide
example : wohngeld 1 58040 135000 = some 88 := by decide
example : wohngeld 2 62260 158970 = some 166 := by decide
example : wohngeld 3 72080 163800 = some 320 := by decide
example : wohngeld 3 87020 172800 = some 372 := by decide
example : wohngeld 4 137120 222725 = some 691 := by decide
example : wohngeld 4 77780 171000 = some 485 := by decide
example : wohngeld 5 109540 185325 = some 747 := by decide
example : wohngeld 6 103300 330110 = some 343 := by decide
example : wohngeld 1 35630 78435 = some 191 := by decide
example : wohngeld 1 45540 56135 = some 342 := by decide
example : wohngeld 12 201860 468825 = some 1205 := by decide
example : wohngeld 0 50000 100000 = none := by decide
example : wohngeld 13 50000 100000 = none := by decide

theorem sprung_bei_2175 :
    wohngeldBei einPersonenHaushalt 50000 (gesamteinkommenAusLohn 2174) = 10 ∧
    wohngeldBei einPersonenHaushalt 50000 (gesamteinkommenAusLohn 2175) = 0 := by decide

theorem ein_euro_mehr_brutto_neun_euro_weniger (netto1 netto2 : Nat)
    (h : netto2 ≤ netto1 + 100) :
    verfuegbar netto2 (wohngeldBei einPersonenHaushalt 50000 (gesamteinkommenAusLohn 2175))
        + 900 ≤
      verfuegbar netto1
        (wohngeldBei einPersonenHaushalt 50000 (gesamteinkommenAusLohn 2174)) := by
  have s := sprung_bei_2175
  have k := wegfall_kostet einPersonenHaushalt 50000 (gesamteinkommenAusLohn 2174)
    (gesamteinkommenAusLohn 2175) netto1 netto2 100 (by omega) s.2 h
  omega

end Gesetz.WoGG
