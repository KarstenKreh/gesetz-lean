/-! BGB, Stand: „zuletzt geändert durch Art. 1 G v. 30.11.2026 I Nr. 361“ -/

namespace Gesetz.BGB

structure Person where
  alter : Nat
  dauerhafteStoerung : Bool
  deriving Repr

/-- § 2 BGB: „Die Volljährigkeit tritt mit der Vollendung des 18. Lebensjahres ein.“ -/
def volljaehrig (p : Person) : Prop := 18 ≤ p.alter

instance (p : Person) : Decidable (volljaehrig p) :=
  inferInstanceAs (Decidable (18 ≤ p.alter))

def minderjaehrig (p : Person) : Prop := ¬ volljaehrig p

instance (p : Person) : Decidable (minderjaehrig p) :=
  inferInstanceAs (Decidable (¬ volljaehrig p))

inductive Stufe where
  | unfaehig
  | beschraenkt
  | voll
  deriving DecidableEq, Repr

/-- §§ 104, 106 BGB: Stufe der Geschäftsfähigkeit. „Geschäftsunfähig ist“, wer unter § 104
fällt, „in der Geschäftsfähigkeit beschränkt“ der Minderjährige ab sieben Jahren. -/
def geschaeftsfaehigkeit (p : Person) : Stufe :=
  if p.alter < 7 ∨ p.dauerhafteStoerung = true then .unfaehig
  else if p.alter < 18 then .beschraenkt
  else .voll

/-- § 104 Nr. 1 BGB: Geschäftsunfähig ist, „wer nicht das siebente Lebensjahr vollendet hat“. -/
theorem p104_nr1 (p : Person) (h : p.alter < 7) :
    geschaeftsfaehigkeit p = .unfaehig := by
  simp [geschaeftsfaehigkeit, h]

/-- § 104 Nr. 2 BGB: Geschäftsunfähig ist, „wer sich in einem die freie Willensbestimmung
ausschließenden Zustand krankhafter Störung der Geistestätigkeit befindet, sofern nicht der
Zustand seiner Natur nach ein vorübergehender ist“. Annahme: Ob ein solcher Zustand vorliegt,
ist Eingabe (`dauerhafteStoerung`). -/
theorem p104_nr2 (p : Person) (h : p.dauerhafteStoerung = true) :
    geschaeftsfaehigkeit p = .unfaehig := by
  simp [geschaeftsfaehigkeit, h]

/-- § 106 BGB: „Ein Minderjähriger, der das siebente Lebensjahr vollendet hat, ist nach Maßgabe
der §§ 107 bis 113 in der Geschäftsfähigkeit beschränkt.“ -/
theorem p106 (p : Person) (h7 : 7 ≤ p.alter) (hm : minderjaehrig p)
    (hs : p.dauerhafteStoerung = false) :
    geschaeftsfaehigkeit p = .beschraenkt := by
  simp only [minderjaehrig, volljaehrig] at hm
  have h1 : ¬ p.alter < 7 := by omega
  have h2 : p.alter < 18 := by omega
  simp [geschaeftsfaehigkeit, h1, h2, hs]

theorem voll_iff (p : Person) :
    geschaeftsfaehigkeit p = .voll ↔ volljaehrig p ∧ p.dauerhafteStoerung = false := by
  unfold geschaeftsfaehigkeit volljaehrig
  by_cases h7 : p.alter < 7 <;> by_cases h18 : p.alter < 18 <;>
    cases hs : p.dauerhafteStoerung <;> simp [h7, h18] <;> omega

example : geschaeftsfaehigkeit ⟨6, false⟩ = .unfaehig := by decide
example : geschaeftsfaehigkeit ⟨12, false⟩ = .beschraenkt := by decide
example : geschaeftsfaehigkeit ⟨18, false⟩ = .voll := by decide
example : geschaeftsfaehigkeit ⟨40, true⟩ = .unfaehig := by decide

end Gesetz.BGB
