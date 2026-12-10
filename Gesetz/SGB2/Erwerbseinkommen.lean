/-! SGB II, Stand: „zuletzt geändert durch Art. 1a G v. 16.4.2026 I Nr. 107“ -/

namespace Gesetz.SGB2

/-- § 11b Abs. 2 SGB II: Bei Erwerbstätigen ist „ein Betrag von insgesamt 100 Euro monatlich
von dem Einkommen aus Erwerbstätigkeit abzusetzen“. Betrag in Cent. Annahme: Kein Nachweis
höherer Beträge nach Satz 2 und kein Fall des Absatzes 2b. -/
def grundabsetzbetrag : Nat := 10000

/-- § 11b Abs. 3 SGB II: Der weitere Absetzbetrag beläuft sich „für den Teil des monatlichen
Erwerbseinkommens, der 100 Euro übersteigt und nicht mehr als 520 Euro beträgt, auf 20
Prozent“, „für den Teil des monatlichen Erwerbseinkommens, der 520 Euro übersteigt und nicht
mehr als 1 000 Euro beträgt, auf 30 Prozent“ und „für den Teil des monatlichen
Erwerbseinkommens, der 1 000 Euro übersteigt und nicht mehr als 1 200 Euro beträgt, auf 10
Prozent“. Mit minderjährigem Kind tritt an die Stelle von 1 200 Euro „ein Betrag von 1 500
Euro“. Annahme: Erwerbseinkommen ist das Brutto in vollen Euro, Ergebnis in Cent. Kein Fall
des Absatzes 2b. -/
def weitererAbsetzbetrag (mitKind : Bool) (erwerbseinkommen : Nat) : Nat :=
  20 * (min erwerbseinkommen 520 - 100) + 30 * (min erwerbseinkommen 1000 - 520) +
    10 * (min erwerbseinkommen (if mitKind then 1500 else 1200) - 1000)

/-- § 11 Abs. 1 SGB II: „Als Einkommen zu berücksichtigen sind Einnahmen in Geld abzüglich der
nach § 11b abzusetzenden Beträge“. Annahme: `netto` ist das Erwerbseinkommen nach Steuern und
Pflichtbeiträgen in Cent und Eingabe. Es gibt kein anderes Einkommen. -/
def zuBeruecksichtigen (mitKind : Bool) (erwerbseinkommen netto : Nat) : Nat :=
  netto - (grundabsetzbetrag + weitererAbsetzbetrag mitKind erwerbseinkommen)

/-- § 19 Abs. 3 SGB II: „Die Leistungen zur Sicherung des Lebensunterhalts werden in Höhe der
Bedarfe nach den Absätzen 1 und 2 erbracht, soweit diese nicht durch das zu berücksichtigende
Einkommen und Vermögen gedeckt sind.“ Annahme: Der Bedarf in Cent ist Eingabe, Vermögen
bleibt außer Betracht. -/
def leistung (bedarf einkommen : Nat) : Nat := bedarf - einkommen

def verfuegbar (mitKind : Bool) (bedarf erwerbseinkommen netto : Nat) : Nat :=
  netto + leistung bedarf (zuBeruecksichtigen mitKind erwerbseinkommen netto)

def imLeistungsbezug (mitKind : Bool) (bedarf erwerbseinkommen netto : Nat) : Prop :=
  zuBeruecksichtigen mitKind erwerbseinkommen netto < bedarf

instance (mitKind : Bool) (bedarf erwerbseinkommen netto : Nat) :
    Decidable (imLeistungsbezug mitKind bedarf erwerbseinkommen netto) :=
  inferInstanceAs (Decidable (_ < _))

/-- § 11b Abs. 3 SGB II: Unterhalb von 100 Euro gibt es keinen weiteren Absetzbetrag, weil er
erst für den Teil entsteht, „der 100 Euro übersteigt“. -/
theorem p11b_abs3_bis_100 (mitKind : Bool) (e : Nat) (h : e ≤ 100) :
    weitererAbsetzbetrag mitKind e = 0 := by
  unfold weitererAbsetzbetrag
  split <;> omega

/-- § 11b Abs. 3 SGB II: Zwischen 100 und 520 Euro beläuft sich der Betrag „auf 20
Prozent“. -/
theorem p11b_abs3_nr1 (mitKind : Bool) (e : Nat) (h1 : 100 ≤ e) (h2 : e ≤ 520) :
    weitererAbsetzbetrag mitKind e = 20 * (e - 100) := by
  unfold weitererAbsetzbetrag
  split <;> omega

/-- § 11b Abs. 3 SGB II: Zwischen 520 und 1 000 Euro beläuft sich der Betrag für den
übersteigenden Teil „auf 30 Prozent“. -/
theorem p11b_abs3_nr2 (mitKind : Bool) (e : Nat) (h1 : 520 ≤ e) (h2 : e ≤ 1000) :
    weitererAbsetzbetrag mitKind e = 8400 + 30 * (e - 520) := by
  unfold weitererAbsetzbetrag
  split <;> omega

/-- § 11b Abs. 3 SGB II: Zwischen 1 000 und 1 200 Euro beläuft sich der Betrag für den
übersteigenden Teil „auf 10 Prozent“. -/
theorem p11b_abs3_nr3 (mitKind : Bool) (e : Nat) (h1 : 1000 ≤ e) (h2 : e ≤ 1200) :
    weitererAbsetzbetrag mitKind e = 22800 + 10 * (e - 1000) := by
  unfold weitererAbsetzbetrag
  split <;> omega

/-- § 11b Abs. 3 SGB II: Mit minderjährigem Kind tritt an die Stelle von 1 200 Euro „ein
Betrag von 1 500 Euro“. -/
theorem p11b_abs3_satz3 (e : Nat) (h1 : 1000 ≤ e) (h2 : e ≤ 1500) :
    weitererAbsetzbetrag true e = 22800 + 10 * (e - 1000) := by
  unfold weitererAbsetzbetrag
  simp only [ite_true]
  omega

theorem absetzbetrag_waechst (mitKind : Bool) (a b : Nat) (h : a ≤ b) :
    weitererAbsetzbetrag mitKind a ≤ weitererAbsetzbetrag mitKind b := by
  unfold weitererAbsetzbetrag
  split <;> omega

theorem absetzbetrag_hoechstens (e : Nat) :
    weitererAbsetzbetrag false e ≤ 24800 ∧ weitererAbsetzbetrag true e ≤ 27800 := by
  unfold weitererAbsetzbetrag
  constructor <;> simp only [Bool.false_eq_true, ite_false, ite_true] <;> omega

theorem absetzbetrag_ab_1200_fest (a b : Nat) (ha : 1200 ≤ a) (hb : 1200 ≤ b) :
    weitererAbsetzbetrag false a = weitererAbsetzbetrag false b := by
  unfold weitererAbsetzbetrag
  simp only [Bool.false_eq_true, ite_false]
  omega

theorem absetzbetrag_ab_1500_fest (a b : Nat) (ha : 1500 ≤ a) (hb : 1500 ≤ b) :
    weitererAbsetzbetrag true a = weitererAbsetzbetrag true b := by
  unfold weitererAbsetzbetrag
  simp only [ite_true]
  omega

theorem verfuegbar_im_bezug (mitKind : Bool) (bedarf e netto : Nat)
    (hb : imLeistungsbezug mitKind bedarf e netto)
    (hn : grundabsetzbetrag + weitererAbsetzbetrag mitKind e ≤ netto) :
    verfuegbar mitKind bedarf e netto =
      bedarf + grundabsetzbetrag + weitererAbsetzbetrag mitKind e := by
  unfold imLeistungsbezug at hb
  unfold verfuegbar leistung zuBeruecksichtigen at *
  omega

theorem mehr_brutto_kein_cent_mehr (bedarf e1 e2 netto1 netto2 : Nat)
    (h1 : 1200 ≤ e1) (h2 : 1200 ≤ e2)
    (b1 : imLeistungsbezug false bedarf e1 netto1)
    (b2 : imLeistungsbezug false bedarf e2 netto2)
    (n1 : grundabsetzbetrag + weitererAbsetzbetrag false e1 ≤ netto1)
    (n2 : grundabsetzbetrag + weitererAbsetzbetrag false e2 ≤ netto2) :
    verfuegbar false bedarf e1 netto1 = verfuegbar false bedarf e2 netto2 := by
  rw [verfuegbar_im_bezug false bedarf e1 netto1 b1 n1,
    verfuegbar_im_bezug false bedarf e2 netto2 b2 n2,
    absetzbetrag_ab_1200_fest e1 e2 h1 h2]

example : weitererAbsetzbetrag false 100 = 0 := by decide
example : weitererAbsetzbetrag false 520 = 8400 := by decide
example : weitererAbsetzbetrag false 1000 = 22800 := by decide
example : weitererAbsetzbetrag false 1200 = 24800 := by decide
example : weitererAbsetzbetrag false 1500 = 24800 := by decide
example : weitererAbsetzbetrag true 1500 = 27800 := by decide
example : verfuegbar false 100000 1200 96000 = 134800 := by decide
example : verfuegbar false 100000 1400 110000 = 134800 := by decide

end Gesetz.SGB2
