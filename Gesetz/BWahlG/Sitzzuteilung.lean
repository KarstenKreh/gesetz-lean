/-! BWahlG, Stand: „zuletzt geändert durch Art. 8 G v. 3.7.2026 I Nr. 199“ -/

namespace Gesetz.BWahlG

/-- § 1 Abs. 1 BWahlG: „Der Deutsche Bundestag besteht aus 630 Abgeordneten.“ -/
def gesamtzahlDerSitze : Nat := 630

/-- § 4 Abs. 1 Satz 2 BWahlG: „Von der Gesamtzahl der Sitze wird die Zahl der nach § 6 Absatz 2
erfolgreichen Wahlkreisbewerber abgezogen.“ Annahme: Die Mehrheitsklausel des Absatzes 4 greift
nicht. -/
def verfuegbareSitze (erfolgreicheEinzelbewerber : Nat) : Nat :=
  gesamtzahlDerSitze - erfolgreicheEinzelbewerber

/-- § 5 Abs. 2 BWahlG: Der Zuteilungsdivisor als Bruch `zaehler / nenner`. „Der
Zuteilungsdivisor wird so bestimmt, dass alle verfügbaren Sitze verteilt werden.“ -/
structure Divisor where
  zaehler : Nat
  nenner : Nat
  deriving DecidableEq, Repr

namespace Divisor

def gueltig (d : Divisor) : Prop := 0 < d.zaehler ∧ 0 < d.nenner

instance (d : Divisor) : Decidable d.gueltig := inferInstanceAs (Decidable (_ ∧ _))

instance : LE Divisor := ⟨fun a b => a.zaehler * b.nenner ≤ b.zaehler * a.nenner⟩

instance (a b : Divisor) : Decidable (a ≤ b) :=
  inferInstanceAs (Decidable (a.zaehler * b.nenner ≤ b.zaehler * a.nenner))

theorem le_def (a b : Divisor) : a ≤ b ↔ a.zaehler * b.nenner ≤ b.zaehler * a.nenner :=
  Iff.rfl

theorem le_total (a b : Divisor) : a ≤ b ∨ b ≤ a := by
  rw [le_def, le_def]
  omega

end Divisor

/-- § 5 Abs. 1, 3 BWahlG: Die Stimmenzahl wird „durch den nach Absatz 2 zu bestimmenden
Zuteilungsdivisor geteilt“, und die Teilungsergebnisse „werden gerundet, indem Zahlenbruchteile
unter 0,5 zur darunterliegenden ganzen Zahl abgerundet und solche über 0,5 zur darüber liegenden
ganzen Zahl aufgerundet werden“. Annahme: Ein Bruchteil von genau 0,5 wird hier aufgerundet.
Das Gesetz lässt ihn offen und im Zweifel das Los entscheiden. -/
def sitze (d : Divisor) (stimmen : Nat) : Nat :=
  (2 * stimmen * d.nenner + d.zaehler) / (2 * d.zaehler)

/-- § 5 Abs. 3 BWahlG: Dieselbe Rundung, nur wird ein Bruchteil von genau 0,5 abgerundet.
Zahlenbruchteile „unter 0,5“ werden abgerundet, solche „über 0,5“ aufgerundet. -/
def sitzeAb (d : Divisor) (stimmen : Nat) : Nat :=
  (2 * stimmen * d.nenner + d.zaehler - 1) / (2 * d.zaehler)

/-- § 5 Abs. 3 BWahlG: „Zahlenbruchteile, die gleich 0,5 sind, werden so ab- oder aufgerundet,
dass die Anzahl der verfügbaren Sitze eingehalten wird; ergeben sich dabei mehrere mögliche
Sitzzuteilungen, so entscheidet das vom Bundeswahlleiter zu ziehende Los.“ -/
def genauHalb (d : Divisor) (stimmen : Nat) : Prop :=
  (2 * stimmen * d.nenner + d.zaehler) % (2 * d.zaehler) = 0

instance (d : Divisor) (stimmen : Nat) : Decidable (genauHalb d stimmen) :=
  inferInstanceAs (Decidable (_ = _))

def summe : List Nat → Nat
  | [] => 0
  | a :: l => a + summe l

/-- § 5 Abs. 1 BWahlG: Jede Stimmenzahl wird „durch den nach Absatz 2 zu bestimmenden
Zuteilungsdivisor geteilt und das Teilungsergebnis gemäß Absatz 3 gerundet“. -/
def verteilung (d : Divisor) (stimmen : List Nat) : List Nat := stimmen.map (sitze d)

/-- § 5 Abs. 2 BWahlG: „Der Zuteilungsdivisor wird so bestimmt, dass alle verfügbaren Sitze
verteilt werden.“ -/
def istZuteilungsdivisor (d : Divisor) (stimmen : List Nat) (verfuegbar : Nat) : Prop :=
  d.gueltig ∧ summe (verteilung d stimmen) = verfuegbar

instance (d : Divisor) (stimmen : List Nat) (verfuegbar : Nat) :
    Decidable (istZuteilungsdivisor d stimmen verfuegbar) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- § 5 Abs. 2 BWahlG: „Zur Bestimmung des Zuteilungsdivisors wird die Summe der jeweils
zugrunde liegenden Stimmenzahlen durch die Anzahl der verfügbaren Sitze geteilt.“ -/
def anfangsdivisor (stimmen : List Nat) (verfuegbar : Nat) : Divisor :=
  ⟨summe stimmen, verfuegbar⟩

/-- § 4 Abs. 2 Satz 2 Nr. 2 BWahlG: Nicht berücksichtigt werden „Parteien, die weniger als
5 Prozent der im Wahlgebiet abgegebenen gültigen Zweitstimmen erhalten haben“. Nach der
Entscheidung des Bundesverfassungsgerichts vom 30.7.2024 gilt die Vorschrift nur mit der
Maßgabe fort, dass solche Parteien „nur dann nicht berücksichtigt werden, wenn ihre Bewerber in
weniger als drei Wahlkreisen die meisten Erststimmen auf sich vereinigt haben“. Annahme: Die
Ausnahme für „Parteien nationaler Minderheiten“ ist Eingabe. -/
def ueberSperrklausel (zweitstimmen gueltige wahlkreissiege : Nat)
    (nationaleMinderheit : Bool) : Prop :=
  nationaleMinderheit = true ∨ 5 * gueltige ≤ 100 * zweitstimmen ∨ 3 ≤ wahlkreissiege

instance (zweitstimmen gueltige wahlkreissiege : Nat) (nationaleMinderheit : Bool) :
    Decidable (ueberSperrklausel zweitstimmen gueltige wahlkreissiege nationaleMinderheit) :=
  inferInstanceAs (Decidable (_ ∨ _ ∨ _))

/-- § 4 Abs. 2 Satz 2 Nr. 2 BWahlG: Der Wortlaut allein, ohne die Maßgabe des
Bundesverfassungsgerichts. „Parteien, die weniger als 5 Prozent der im Wahlgebiet abgegebenen
gültigen Zweitstimmen erhalten haben“, bleiben unberücksichtigt. -/
def ueberSperrklauselNachWortlaut (zweitstimmen gueltige : Nat)
    (nationaleMinderheit : Bool) : Prop :=
  nationaleMinderheit = true ∨ 5 * gueltige ≤ 100 * zweitstimmen

instance (zweitstimmen gueltige : Nat) (nationaleMinderheit : Bool) :
    Decidable (ueberSperrklauselNachWortlaut zweitstimmen gueltige nationaleMinderheit) :=
  inferInstanceAs (Decidable (_ ∨ _))

/-- § 6 Abs. 1 Satz 3 BWahlG: „Der Erststimmenanteil ergibt sich aus der Teilung der Zahl der
Erststimmen des Bewerbers durch die Gesamtzahl der gültigen Erststimmen in diesem Wahlkreis.“ -/
structure Wahlkreissieger where
  erststimmen : Nat
  gueltige : Nat
  deriving DecidableEq, Repr

def Wahlkreissieger.anteilGroesser (a b : Wahlkreissieger) : Prop :=
  b.erststimmen * a.gueltige < a.erststimmen * b.gueltige

instance (a b : Wahlkreissieger) : Decidable (a.anteilGroesser b) :=
  inferInstanceAs (Decidable (_ < _))

/-- § 6 Abs. 1 BWahlG: Die Wahlkreissieger einer Partei in einem Land werden „nach fallendem
Erststimmenanteil gereiht“. „Die nach § 4 Absatz 3 für die Landesliste einer Partei ermittelten
Sitze werden in der nach Satz 2 gebildeten Reihenfolge an die Wahlkreisbewerber vergeben
(Verfahren der Zweitstimmendeckung).“ Ein Sieger erhält einen Sitz, wenn weniger Sieger mit
größerem Anteil vor ihm stehen, als Sitze vorhanden sind. Annahme: Bei gleichen Anteilen
entscheidet nach § 6 Abs. 3 das Los, das hier nicht abgebildet ist. -/
def gedeckt (sitzeDerLandesliste : Nat) (sieger : List Wahlkreissieger)
    (w : Wahlkreissieger) : Prop :=
  (sieger.filter (fun v => v.anteilGroesser w)).length < sitzeDerLandesliste

instance (n : Nat) (sieger : List Wahlkreissieger) (w : Wahlkreissieger) :
    Decidable (gedeckt n sieger w) :=
  inferInstanceAs (Decidable (_ < _))

theorem div_le_div_kreuz (a b c d : Nat) (hb : 0 < b) (hd : 0 < d) (h : a * d ≤ c * b) :
    a / b ≤ c / d := by
  rw [Nat.le_div_iff_mul_le hd]
  have h1 : a / b * b ≤ a := Nat.div_mul_le_self a b
  have h2 : a / b * b * d ≤ a * d := Nat.mul_le_mul_right d h1
  have h3 : a / b * d * b ≤ c * b := by
    calc a / b * d * b = a / b * b * d := by rw [Nat.mul_assoc, Nat.mul_comm d b, ← Nat.mul_assoc]
      _ ≤ a * d := h2
      _ ≤ c * b := h
  exact Nat.le_of_mul_le_mul_right h3 hb

theorem sitze_waechst_mit_stimmen (d : Divisor) (s t : Nat) (h : s ≤ t) :
    sitze d s ≤ sitze d t := by
  unfold sitze
  apply Nat.div_le_div_right
  have : 2 * s * d.nenner ≤ 2 * t * d.nenner :=
    Nat.mul_le_mul_right _ (Nat.mul_le_mul_left 2 h)
  omega

theorem sitze_faellt_mit_divisor (d e : Divisor) (hd : d.gueltig) (he : e.gueltig)
    (h : d ≤ e) (s : Nat) : sitze e s ≤ sitze d s := by
  unfold sitze
  rw [Divisor.le_def] at h
  apply div_le_div_kreuz _ _ _ _ (by have := he.1; omega) (by have := hd.1; omega)
  have h1 : 2 * s * e.nenner * (2 * d.zaehler) ≤ 2 * s * d.nenner * (2 * e.zaehler) := by
    have : s * (d.zaehler * e.nenner) ≤ s * (e.zaehler * d.nenner) := Nat.mul_le_mul_left s h
    calc 2 * s * e.nenner * (2 * d.zaehler)
        = 4 * (s * (d.zaehler * e.nenner)) := by
          simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
      _ ≤ 4 * (s * (e.zaehler * d.nenner)) := Nat.mul_le_mul_left 4 this
      _ = 2 * s * d.nenner * (2 * e.zaehler) := by
          simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
  have h2 : e.zaehler * (2 * d.zaehler) = d.zaehler * (2 * e.zaehler) := by
    simp only [Nat.mul_comm, Nat.mul_left_comm]
  rw [Nat.add_mul, Nat.add_mul, h2]
  exact Nat.add_le_add_right h1 _

theorem summe_faellt_mit_divisor (d e : Divisor) (hd : d.gueltig) (he : e.gueltig)
    (h : d ≤ e) (l : List Nat) : summe (verteilung e l) ≤ summe (verteilung d l) := by
  induction l with
  | nil => exact Nat.le_refl _
  | cons a l ih =>
    have := sitze_faellt_mit_divisor d e hd he h a
    simp only [verteilung, List.map, summe] at *
    omega

theorem summe_verteilung_anhang (d : Divisor) (vor : List Nat) (s : Nat) (nach : List Nat) :
    summe (verteilung d (vor ++ s :: nach)) =
      summe (verteilung d vor) + sitze d s + summe (verteilung d nach) := by
  induction vor with
  | nil => simp [verteilung, summe]
  | cons a l ih =>
    simp only [verteilung, List.map, summe, List.cons_append] at *
    omega

theorem kein_negatives_stimmgewicht (vor nach : List Nat) (s t : Nat) (h : s ≤ t)
    (verfuegbar : Nat) (d e : Divisor)
    (hd : istZuteilungsdivisor d (vor ++ s :: nach) verfuegbar)
    (he : istZuteilungsdivisor e (vor ++ t :: nach) verfuegbar) :
    sitze d s ≤ sitze e t := by
  apply Nat.le_of_not_lt
  intro hlt
  have hde : d ≤ e := by
    cases Divisor.le_total d e with
    | inl h1 => exact h1
    | inr h1 =>
      have a1 := sitze_faellt_mit_divisor e d he.1 hd.1 h1 s
      have a2 := sitze_waechst_mit_stimmen e s t h
      omega
  have v := summe_faellt_mit_divisor d e hd.1 he.1 hde vor
  have n := summe_faellt_mit_divisor d e hd.1 he.1 hde nach
  have sd := hd.2
  have se := he.2
  rw [summe_verteilung_anhang] at sd se
  omega

theorem zuteilung_haengt_nicht_vom_divisor_ab (vor nach : List Nat) (s verfuegbar : Nat)
    (d e : Divisor)
    (hd : istZuteilungsdivisor d (vor ++ s :: nach) verfuegbar)
    (he : istZuteilungsdivisor e (vor ++ s :: nach) verfuegbar) :
    sitze d s = sitze e s :=
  Nat.le_antisymm
    (kein_negatives_stimmgewicht vor nach s s (Nat.le_refl s) verfuegbar d e hd he)
    (kein_negatives_stimmgewicht vor nach s s (Nat.le_refl s) verfuegbar e d he hd)

theorem div_vorgaenger (x z : Nat) (hz : 0 < z) (h : x % z ≠ 0) : (x - 1) / z = x / z := by
  have h1 := Nat.div_add_mod x z
  have h2 := Nat.mod_lt x hz
  apply Nat.div_eq_of_lt_le
  · rw [Nat.mul_comm]; omega
  · rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm]; omega

theorem rundung_ohne_halbe_gleich (d : Divisor) (hd : d.gueltig) (s : Nat)
    (h : ¬ genauHalb d s) : sitze d s = sitzeAb d s := by
  unfold sitze sitzeAb
  unfold genauHalb at h
  exact (div_vorgaenger _ _ (by have := hd.1; omega) h).symm

theorem sperrklausel_wortlaut_weicht_ab :
    ∃ zweitstimmen gueltige wahlkreissiege : Nat,
      ueberSperrklausel zweitstimmen gueltige wahlkreissiege false ∧
        ¬ ueberSperrklauselNachWortlaut zweitstimmen gueltige false :=
  ⟨4, 100, 3, by decide, by decide⟩

theorem sperrklausel_wortlaut_strenger (zweitstimmen gueltige wahlkreissiege : Nat)
    (minderheit : Bool) (h : ueberSperrklauselNachWortlaut zweitstimmen gueltige minderheit) :
    ueberSperrklausel zweitstimmen gueltige wahlkreissiege minderheit := by
  unfold ueberSperrklauselNachWortlaut at h
  unfold ueberSperrklausel
  cases h with
  | inl h => exact Or.inl h
  | inr h => exact Or.inr (Or.inl h)

theorem wahlkreissieger_ohne_sitz :
    ∃ (n : Nat) (sieger : List Wahlkreissieger) (w : Wahlkreissieger),
      w ∈ sieger ∧ ¬ gedeckt n sieger w :=
  ⟨1, [⟨40000, 100000⟩, ⟨30000, 100000⟩], ⟨30000, 100000⟩, by decide, by decide⟩

theorem hoechster_anteil_gedeckt (n : Nat) (hn : 0 < n) (sieger : List Wahlkreissieger)
    (w : Wahlkreissieger) (h : ∀ v ∈ sieger, ¬ v.anteilGroesser w) : gedeckt n sieger w := by
  unfold gedeckt
  have : sieger.filter (fun v => v.anteilGroesser w) = [] := by
    rw [List.filter_eq_nil_iff]
    intro v hv
    simpa using h v hv
  rw [this]
  exact hn

def zweitstimmen2025 : List Nat :=
  [8149124, 11196374, 5762380, 10328780, 2964028, 4356532, 76138]

def sitze2025 : List Nat := [120, 164, 85, 152, 44, 64, 1]

theorem oberverteilung_2025 : verteilung ⟨68100, 1⟩ zweitstimmen2025 = sitze2025 := by decide

theorem divisor_2025 :
    istZuteilungsdivisor ⟨68100, 1⟩ zweitstimmen2025 (verfuegbareSitze 0) := by decide

theorem divisorspanne_2025 :
    istZuteilungsdivisor ⟨68064, 1⟩ zweitstimmen2025 630 ∧
      istZuteilungsdivisor ⟨68138, 1⟩ zweitstimmen2025 630 ∧
      summe (verteilung ⟨68063, 1⟩ zweitstimmen2025) = 631 ∧
      summe (verteilung ⟨68139, 1⟩ zweitstimmen2025) = 629 := by decide

theorem rundung_2025_ohne_halbe :
    ∀ s ∈ zweitstimmen2025, ¬ genauHalb ⟨68100, 1⟩ s := by decide

theorem anfangsdivisor_2025_vergibt_631 :
    summe (verteilung (anfangsdivisor zweitstimmen2025 gesamtzahlDerSitze) zweitstimmen2025) =
      631 := by decide

theorem ssw_2025_nur_als_minderheit :
    ueberSperrklausel 76138 49649512 0 true ∧ ¬ ueberSperrklausel 76138 49649512 0 false := by
  decide

example : sitze ⟨1000, 1⟩ 2499 = 2 := by decide
example : sitze ⟨1000, 1⟩ 2501 = 3 := by decide
example : genauHalb ⟨1000, 1⟩ 2500 := by decide
example : ueberSperrklausel 5 100 0 false := by decide
example : ¬ ueberSperrklausel 499 10000 2 false := by decide
example : ueberSperrklausel 499 10000 3 false := by decide
example : ueberSperrklausel 1 10000 0 true := by decide
example : sitzeAb ⟨1000, 1⟩ 2500 = 2 := by decide
example : sitze ⟨1000, 1⟩ 2500 = 3 := by decide
example : verfuegbareSitze 2 = 628 := by decide
example : gedeckt 1 [⟨40000, 100000⟩, ⟨30000, 100000⟩] ⟨40000, 100000⟩ := by decide

end Gesetz.BWahlG
