namespace Gesetz

structure Datum where
  jahr : Nat
  monat : Nat
  tag : Nat
  deriving DecidableEq, Repr

inductive Wochentag where
  | montag | dienstag | mittwoch | donnerstag | freitag | sonnabend | sonntag
  deriving DecidableEq, Repr

namespace Datum

def schaltjahr (j : Nat) : Prop := (j % 4 = 0 ∧ j % 100 ≠ 0) ∨ j % 400 = 0

instance (j : Nat) : Decidable (schaltjahr j) :=
  inferInstanceAs (Decidable ((j % 4 = 0 ∧ j % 100 ≠ 0) ∨ j % 400 = 0))

def tageImMonat (j m : Nat) : Nat :=
  if m = 2 then (if schaltjahr j then 29 else 28)
  else if m = 4 ∨ m = 6 ∨ m = 9 ∨ m = 11 then 30
  else 31

theorem tageImMonat_grenzen (j m : Nat) :
    28 ≤ tageImMonat j m ∧ tageImMonat j m ≤ 31 := by
  unfold tageImMonat
  repeat' split
  all_goals omega

def gueltig (d : Datum) : Prop :=
  1 ≤ d.monat ∧ d.monat ≤ 12 ∧ 1 ≤ d.tag ∧ d.tag ≤ tageImMonat d.jahr d.monat

instance (d : Datum) : Decidable (gueltig d) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))

def schluessel (d : Datum) : Nat := d.jahr * 10000 + d.monat * 100 + d.tag

instance : LE Datum := ⟨fun a b => a.schluessel ≤ b.schluessel⟩
instance : LT Datum := ⟨fun a b => a.schluessel < b.schluessel⟩

instance (a b : Datum) : Decidable (a ≤ b) :=
  inferInstanceAs (Decidable (a.schluessel ≤ b.schluessel))

instance (a b : Datum) : Decidable (a < b) :=
  inferInstanceAs (Decidable (a.schluessel < b.schluessel))

theorem le_def (a b : Datum) : a ≤ b ↔ a.schluessel ≤ b.schluessel := Iff.rfl
theorem lt_def (a b : Datum) : a < b ↔ a.schluessel < b.schluessel := Iff.rfl

def monatsende (j m : Nat) : Datum := ⟨j, m, tageImMonat j m⟩

def naechsterTag (d : Datum) : Datum :=
  if d.tag < tageImMonat d.jahr d.monat then ⟨d.jahr, d.monat, d.tag + 1⟩
  else if d.monat < 12 then ⟨d.jahr, d.monat + 1, 1⟩
  else ⟨d.jahr + 1, 1, 1⟩

def plusTage (d : Datum) : Nat → Datum
  | 0 => d
  | n + 1 => naechsterTag (plusTage d n)

def plusMonate (d : Datum) (n : Nat) : Datum :=
  let z := d.jahr * 12 + (d.monat - 1) + n
  ⟨z / 12, z % 12 + 1, min d.tag (tageImMonat (z / 12) (z % 12 + 1))⟩

def tagNummer (d : Datum) : Nat :=
  let j := if d.monat ≤ 2 then d.jahr - 1 else d.jahr
  let m := if d.monat ≤ 2 then d.monat + 9 else d.monat - 3
  365 * j + j / 4 - j / 100 + j / 400 + (153 * m + 2) / 5 + d.tag - 1

def wochentag (d : Datum) : Wochentag :=
  match (d.tagNummer + 2) % 7 with
  | 0 => .montag
  | 1 => .dienstag
  | 2 => .mittwoch
  | 3 => .donnerstag
  | 4 => .freitag
  | 5 => .sonnabend
  | _ => .sonntag

theorem naechsterTag_gueltig (d : Datum) (h : d.gueltig) : d.naechsterTag.gueltig := by
  have g := tageImMonat_grenzen d.jahr d.monat
  have g1 := tageImMonat_grenzen d.jahr (d.monat + 1)
  have g2 := tageImMonat_grenzen (d.jahr + 1) 1
  unfold gueltig at *
  unfold naechsterTag
  split
  · simp only; omega
  · split
    · simp only; omega
    · simp only; omega

theorem naechsterTag_spaeter (d : Datum) (h : d.gueltig) : d < d.naechsterTag := by
  have g := tageImMonat_grenzen d.jahr d.monat
  unfold gueltig at h
  rw [lt_def]
  unfold naechsterTag schluessel
  split
  · simp only; omega
  · split
    · simp only; omega
    · simp only; omega

def tageBis (j : Nat) : Nat := 365 * j + j / 4 - j / 100 + j / 400

theorem tageBis_folge (j : Nat) :
    tageBis (j + 1) = tageBis j + 365 + (if schaltjahr (j + 1) then 1 else 0) := by
  have e4 : (j + 1) / 4 = j / 4 + (if (j + 1) % 4 = 0 then 1 else 0) := by split <;> omega
  have e100 : (j + 1) / 100 = j / 100 + (if (j + 1) % 100 = 0 then 1 else 0) := by
    split <;> omega
  have e400 : (j + 1) / 400 = j / 400 + (if (j + 1) % 400 = 0 then 1 else 0) := by
    split <;> omega
  have a : j / 100 ≤ j / 4 := by omega
  unfold tageBis
  rw [e4, e100, e400]
  generalize j / 4 = x at a ⊢
  generalize j / 100 = y at a ⊢
  generalize j / 400 = z
  by_cases hs : schaltjahr (j + 1)
  · have hs' : ((j + 1) % 4 = 0 ∧ (j + 1) % 100 ≠ 0) ∨ (j + 1) % 400 = 0 := hs
    simp only [hs, ↓reduceIte]
    repeat' split
    all_goals omega
  · have hs' : ¬ (((j + 1) % 4 = 0 ∧ (j + 1) % 100 ≠ 0) ∨ (j + 1) % 400 = 0) := hs
    simp only [hs, ↓reduceIte]
    repeat' split
    all_goals omega

theorem tagNummer_eq (j m t : Nat) : tagNummer ⟨j, m, t⟩ =
    tageBis (if m ≤ 2 then j - 1 else j)
      + (153 * (if m ≤ 2 then m + 9 else m - 3) + 2) / 5 + t - 1 := rfl

theorem tagNummer_naechsterTag (d : Datum) (h : d.gueltig) (hj : 1 ≤ d.jahr) :
    d.naechsterTag.tagNummer = d.tagNummer + 1 := by
  obtain ⟨j, m, t⟩ := d
  have h : 1 ≤ m ∧ m ≤ 12 ∧ 1 ≤ t ∧ t ≤ tageImMonat j m := h
  have hj : 1 ≤ j := hj
  have hn : naechsterTag ⟨j, m, t⟩ =
      if t < tageImMonat j m then ⟨j, m, t + 1⟩
      else if m < 12 then ⟨j, m + 1, 1⟩ else ⟨j + 1, 1, 1⟩ := rfl
  rw [hn]
  by_cases h1 : t < tageImMonat j m
  · simp only [h1, ↓reduceIte, tagNummer_eq]
    generalize tageBis _ = x
    generalize (153 * _ + 2) / 5 = y
    omega
  · have ht : t = tageImMonat j m := by omega
    subst ht
    simp only [h1, ↓reduceIte]
    by_cases h2 : m < 12
    · simp only [h2, ↓reduceIte, tagNummer_eq]
      have f := tageBis_folge (j - 1)
      have fj : j - 1 + 1 = j := by omega
      rw [fj] at f
      have hm : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨
          m = 10 ∨ m = 11 := by omega
      by_cases hs : schaltjahr j <;>
        rcases hm with hm | hm | hm | hm | hm | hm | hm | hm | hm | hm | hm <;> subst hm <;>
        simp [tageImMonat, hs] at f ⊢ <;> omega
    · have hm : m = 12 := by omega
      subst hm
      simp [tageImMonat, tagNummer_eq]
theorem wochentag_folgt (d : Datum) (h : d.gueltig) (hj : 1 ≤ d.jahr) :
    (d.naechsterTag.tagNummer + 2) % 7 = ((d.tagNummer + 2) % 7 + 1) % 7 := by
  rw [tagNummer_naechsterTag d h hj]
  omega

theorem plusTage_gueltig (d : Datum) (h : d.gueltig) (n : Nat) : (d.plusTage n).gueltig := by
  induction n with
  | zero => exact h
  | succ n ih => exact naechsterTag_gueltig _ ih

theorem plusTage_nicht_frueher (d : Datum) (h : d.gueltig) (n : Nat) : d ≤ d.plusTage n := by
  induction n with
  | zero => rw [le_def]; exact Nat.le_refl _
  | succ n ih =>
    have s := naechsterTag_spaeter _ (plusTage_gueltig d h n)
    rw [le_def] at *
    rw [lt_def] at s
    exact Nat.le_of_lt (Nat.lt_of_le_of_lt ih s)

theorem plusMonate_gueltig (d : Datum) (h : d.gueltig) (n : Nat) : (d.plusMonate n).gueltig := by
  have g := tageImMonat_grenzen ((d.jahr * 12 + (d.monat - 1) + n) / 12)
    ((d.jahr * 12 + (d.monat - 1) + n) % 12 + 1)
  unfold gueltig at *
  unfold plusMonate
  simp only
  omega

theorem plusMonate_nicht_frueher (d : Datum) (h : d.gueltig) (n : Nat) :
    d ≤ d.plusMonate n := by
  have g0 := tageImMonat_grenzen d.jahr d.monat
  have g := tageImMonat_grenzen ((d.jahr * 12 + (d.monat - 1) + n) / 12)
    ((d.jahr * 12 + (d.monat - 1) + n) % 12 + 1)
  unfold gueltig at h
  rw [le_def]
  unfold plusMonate schluessel
  simp only
  by_cases hn : n = 0
  · subst hn
    have e1 : (d.jahr * 12 + (d.monat - 1) + 0) / 12 = d.jahr := by omega
    have e2 : (d.jahr * 12 + (d.monat - 1) + 0) % 12 + 1 = d.monat := by omega
    rw [e1, e2]
    omega
  · omega

example : (⟨2026, 12, 10⟩ : Datum).wochentag = .donnerstag := by decide
example : (⟨2000, 2, 29⟩ : Datum).wochentag = .dienstag := by decide
example : (⟨2024, 2, 28⟩ : Datum).naechsterTag = ⟨2024, 2, 29⟩ := by decide
example : (⟨2026, 2, 28⟩ : Datum).naechsterTag = ⟨2026, 3, 1⟩ := by decide
example : (⟨2026, 12, 31⟩ : Datum).naechsterTag = ⟨2027, 1, 1⟩ := by decide
example : (⟨2026, 1, 31⟩ : Datum).plusMonate 1 = ⟨2026, 2, 28⟩ := by decide
example : (⟨2026, 11, 30⟩ : Datum).plusMonate 3 = ⟨2027, 2, 28⟩ := by decide
example : ¬ (⟨2026, 2, 29⟩ : Datum).gueltig := by decide

end Datum

end Gesetz
