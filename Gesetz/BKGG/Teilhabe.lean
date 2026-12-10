import Gesetz.WoGG.Hoehe

/-! BKGG, Stand: „zuletzt geändert durch Art. 10 G v. 16.4.2026 I Nr. 107“ -/

/-! SGB II, Stand: „zuletzt geändert durch Art. 1a G v. 16.4.2026 I Nr. 107“ -/

/-! SGB VIII, Stand: „zuletzt geändert durch Art. 9 G v. 23.4.2026 I Nr. 111“ -/

/-! Stand der Prüfung: Kein Fachjurist hat dieses Modell geprüft. Die Sätze folgen aus dem
Wortlaut unter den Annahmen, die an den Definitionen stehen. -/

namespace Gesetz.BKGG

open Gesetz.WoGG

/-- § 6b Abs. 1 BKGG: Personen erhalten Leistungen für Bildung und Teilhabe für ein Kind, wenn
„sie für ein Kind Kinderzuschlag nach § 6a beziehen oder“ wenn „im Falle der Bewilligung von
Wohngeld sie und das Kind, für das sie Kindergeld beziehen, zu berücksichtigende
Haushaltsmitglieder sind“. Annahme: Anspruch auf Kindergeld besteht, das Kind lebt im Haushalt,
Eltern und Kind sind zu berücksichtigende Haushaltsmitglieder. Niemand bezieht Leistungen nach
dem SGB II oder SGB XII. Wohngeld ist bewilligt, wenn der Betrag über 0 liegt. -/
def teilhabeAnspruch (kinderzuschlag : Bool) (wohngeldEuro : Nat) : Bool :=
  kinderzuschlag || decide (0 < wohngeldEuro)

/-- § 28 Abs. 7 SGB II: „Für die Teilhabe am sozialen und kulturellen Leben in der
Gemeinschaft werden pauschal 15 Euro monatlich berücksichtigt“. Betrag in Cent. Annahme: Das
Kind ist unter 18 Jahre alt und es entstehen tatsächliche Aufwendungen. -/
def teilhabePauschale : Nat := 1500

/-- § 90 Abs. 4 SGB VIII: „Nicht zuzumuten sind Kostenbeiträge immer dann, wenn“ die Eltern
„Kinderzuschlag gemäß § 6a des Bundeskindergeldgesetzes oder Wohngeld nach dem Wohngeldgesetz
erhalten“. Annahme: Niemand bezieht Leistungen nach dem SGB II, dem SGB XII oder dem
Asylbewerberleistungsgesetz. Fällt der Erlass von Amts wegen fort, bleibt die Prüfung der
Zumutbarkeit im Einzelfall. Sie ist hier nicht abgebildet. -/
def kitaBeitragStetsErlassen (kinderzuschlag : Bool) (wohngeldEuro : Nat) : Bool :=
  kinderzuschlag || decide (0 < wohngeldEuro)

def verfuegbar (nettoCent wohngeldEuro kinder : Nat) (kinderzuschlag : Bool) : Nat :=
  nettoCent + 100 * wohngeldEuro +
    if teilhabeAnspruch kinderzuschlag wohngeldEuro then teilhabePauschale * kinder else 0

/-- § 6b Abs. 1 BKGG: Ohne Kinderzuschlag hängt der Anspruch allein an der „Bewilligung von
Wohngeld“. -/
theorem p6b_abs1_ohne_kinderzuschlag (wohngeldEuro : Nat) :
    teilhabeAnspruch false wohngeldEuro = decide (0 < wohngeldEuro) := by
  simp [teilhabeAnspruch]

theorem ohne_wohngeld_kein_erlass_von_amts_wegen :
    kitaBeitragStetsErlassen false 0 = false := by decide

theorem wegfall_kostet_auch_teilhabe (w : Werte) (miete y1 y2 netto1 netto2 zuwachs kinder : Nat)
    (h1 : 10 ≤ wohngeldBei w miete y1) (h2 : wohngeldBei w miete y2 = 0)
    (hn : netto2 ≤ netto1 + zuwachs) :
    verfuegbar netto2 (wohngeldBei w miete y2) kinder false + 1000 + 1500 * kinder ≤
      verfuegbar netto1 (wohngeldBei w miete y1) kinder false + zuwachs := by
  have a1 : teilhabeAnspruch false (wohngeldBei w miete y1) = true := by
    simp [teilhabeAnspruch]; omega
  have a2 : teilhabeAnspruch false (wohngeldBei w miete y2) = false := by
    simp [teilhabeAnspruch, h2]
  unfold verfuegbar
  simp only [a1, a2, teilhabePauschale, ite_true, Bool.false_eq_true, ite_false]
  omega

def dreiPersonenHaushalt : Werte := ⟨2000, 2917, 2450, 79, 906⟩

example : werte 3 = some dreiPersonenHaushalt := by decide

theorem sprung_bei_3584 :
    wohngeldBei dreiPersonenHaushalt 70000 (gesamteinkommenAusLohn 3583) = 10 ∧
    wohngeldBei dreiPersonenHaushalt 70000 (gesamteinkommenAusLohn 3584) = 0 := by decide

theorem ein_euro_mehr_brutto_24_euro_weniger (netto1 netto2 : Nat)
    (h : netto2 ≤ netto1 + 100) :
    verfuegbar netto2
        (wohngeldBei dreiPersonenHaushalt 70000 (gesamteinkommenAusLohn 3584)) 1 false
        + 2400 ≤
      verfuegbar netto1
        (wohngeldBei dreiPersonenHaushalt 70000 (gesamteinkommenAusLohn 3583)) 1 false := by
  have s := sprung_bei_3584
  have k := wegfall_kostet_auch_teilhabe dreiPersonenHaushalt 70000
    (gesamteinkommenAusLohn 3583) (gesamteinkommenAusLohn 3584) netto1 netto2 100 1
    (by omega) s.2 h
  omega

end Gesetz.BKGG
