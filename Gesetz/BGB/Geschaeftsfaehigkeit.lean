import Gesetz.BGB.Fristen

/-! BGB, Stand: „zuletzt geändert durch Art. 1 G v. 30.11.2026 I Nr. 361“ -/

namespace Gesetz.BGB

structure Person where
  geburt : Datum
  dauerhafteStoerung : Bool
  deriving Repr

/-- § 2 BGB: „Die Volljährigkeit tritt mit der Vollendung des 18. Lebensjahres ein.“ -/
def volljaehrig (p : Person) (stichtag : Datum) : Prop :=
  lebensjahrVollendet p.geburt 18 stichtag

instance (p : Person) (stichtag : Datum) : Decidable (volljaehrig p stichtag) :=
  inferInstanceAs (Decidable (lebensjahrVollendet p.geburt 18 stichtag))

def minderjaehrig (p : Person) (stichtag : Datum) : Prop := ¬ volljaehrig p stichtag

instance (p : Person) (stichtag : Datum) : Decidable (minderjaehrig p stichtag) :=
  inferInstanceAs (Decidable (¬ volljaehrig p stichtag))

inductive Stufe where
  | unfaehig
  | beschraenkt
  | voll
  deriving DecidableEq, Repr

/-- §§ 104, 106 BGB: Stufe der Geschäftsfähigkeit. „Geschäftsunfähig ist“, wer unter § 104
fällt, „in der Geschäftsfähigkeit beschränkt“ der Minderjährige ab sieben Jahren. -/
def geschaeftsfaehigkeit (p : Person) (stichtag : Datum) : Stufe :=
  if ¬ lebensjahrVollendet p.geburt 7 stichtag ∨ p.dauerhafteStoerung = true then .unfaehig
  else if ¬ volljaehrig p stichtag then .beschraenkt
  else .voll

/-- § 104 Nr. 1 BGB: Geschäftsunfähig ist, „wer nicht das siebente Lebensjahr vollendet hat“. -/
theorem p104_nr1 (p : Person) (stichtag : Datum)
    (h : ¬ lebensjahrVollendet p.geburt 7 stichtag) :
    geschaeftsfaehigkeit p stichtag = .unfaehig := by
  simp [geschaeftsfaehigkeit, h]

/-- § 104 Nr. 2 BGB: Geschäftsunfähig ist, „wer sich in einem die freie Willensbestimmung
ausschließenden Zustand krankhafter Störung der Geistestätigkeit befindet, sofern nicht der
Zustand seiner Natur nach ein vorübergehender ist“. Annahme: Ob ein solcher Zustand vorliegt,
ist Eingabe (`dauerhafteStoerung`). -/
theorem p104_nr2 (p : Person) (stichtag : Datum) (h : p.dauerhafteStoerung = true) :
    geschaeftsfaehigkeit p stichtag = .unfaehig := by
  simp [geschaeftsfaehigkeit, h]

/-- § 106 BGB: „Ein Minderjähriger, der das siebente Lebensjahr vollendet hat, ist nach Maßgabe
der §§ 107 bis 113 in der Geschäftsfähigkeit beschränkt.“ -/
theorem p106 (p : Person) (stichtag : Datum)
    (h7 : lebensjahrVollendet p.geburt 7 stichtag) (hm : minderjaehrig p stichtag)
    (hs : p.dauerhafteStoerung = false) :
    geschaeftsfaehigkeit p stichtag = .beschraenkt := by
  unfold minderjaehrig at hm
  simp [geschaeftsfaehigkeit, h7, hm, hs]

theorem voll_iff (p : Person) (hg : p.geburt.gueltig) (stichtag : Datum) :
    geschaeftsfaehigkeit p stichtag = .voll ↔
      volljaehrig p stichtag ∧ p.dauerhafteStoerung = false := by
  have mono := lebensjahr_frueher_vollendet p.geburt hg 7 18 (by decide) stichtag
  unfold geschaeftsfaehigkeit volljaehrig at *
  by_cases h7 : lebensjahrVollendet p.geburt 7 stichtag <;>
    by_cases h18 : lebensjahrVollendet p.geburt 18 stichtag <;>
    cases hs : p.dauerhafteStoerung <;> simp [h7, h18]
  exact h7 (mono h18)

example : geschaeftsfaehigkeit ⟨⟨2020, 6, 1⟩, false⟩ ⟨2026, 12, 10⟩ = .unfaehig := by decide
example : geschaeftsfaehigkeit ⟨⟨2014, 6, 1⟩, false⟩ ⟨2026, 12, 10⟩ = .beschraenkt := by decide
example : geschaeftsfaehigkeit ⟨⟨2008, 12, 10⟩, false⟩ ⟨2026, 12, 10⟩ = .voll := by decide
example : geschaeftsfaehigkeit ⟨⟨2008, 12, 11⟩, false⟩ ⟨2026, 12, 10⟩ = .beschraenkt := by decide
example : geschaeftsfaehigkeit ⟨⟨1986, 1, 1⟩, true⟩ ⟨2026, 12, 10⟩ = .unfaehig := by decide

end Gesetz.BGB
