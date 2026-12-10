import Gesetz.Kalender

/-! BGB, Stand: „zuletzt geändert durch Art. 1 G v. 30.11.2026 I Nr. 361“ -/

namespace Gesetz.BGB

open Datum

/-- § 187 BGB: Abs. 1 „Ist für den Anfang einer Frist ein Ereignis oder ein in den Lauf eines
Tages fallender Zeitpunkt maßgebend“ (`ereignis`), Abs. 2 „Ist der Beginn eines Tages der für
den Anfang einer Frist maßgebende Zeitpunkt“ (`tagesbeginn`). -/
inductive Anfang where
  | ereignis (tag : Datum)
  | tagesbeginn (tag : Datum)
  deriving DecidableEq, Repr

/-- § 188 BGB: „Eine nach Tagen bestimmte Frist“ und „Eine Frist, die nach Wochen, nach Monaten
oder nach einem mehrere Monate umfassenden Zeitraum - Jahr, halbes Jahr, Vierteljahr - bestimmt
ist“. -/
inductive Dauer where
  | tage (n : Nat)
  | wochen (n : Nat)
  | monate (n : Nat)
  | jahre (n : Nat)
  deriving DecidableEq, Repr

/-- § 189 Abs. 1 BGB: „Unter einem halben Jahr wird eine Frist von sechs Monaten“ verstanden. -/
def Dauer.halbesJahr : Dauer := .monate 6

/-- § 189 Abs. 1 BGB: „unter einem Vierteljahr eine Frist von drei Monaten“. -/
def Dauer.vierteljahr : Dauer := .monate 3

/-- § 189 Abs. 1 BGB: „unter einem halben Monat eine Frist von 15 Tagen“. -/
def Dauer.halberMonat : Dauer := .tage 15

/-- § 188 Abs. 2, 3 BGB: Die Frist endet „im Falle des § 187 Abs. 1 mit dem Ablauf desjenigen
Tages der letzten Woche oder des letzten Monats, welcher durch seine Benennung oder seine Zahl
dem Tage entspricht, in den das Ereignis oder der Zeitpunkt fällt, im Falle des § 187 Abs. 2
mit dem Ablauf desjenigen Tages der letzten Woche oder des letzten Monats, welcher dem Tage
vorhergeht, der durch seine Benennung oder seine Zahl dem Anfangstag der Frist entspricht“.
„Fehlt bei einer nach Monaten bestimmten Frist in dem letzten Monat der für ihren Ablauf
maßgebende Tag, so endigt die Frist mit dem Ablauf des letzten Tages dieses Monats.“ -/
def endeNachMonaten : Anfang → Nat → Datum
  | .ereignis e, n => e.plusMonate n
  | .tagesbeginn b, n =>
    let z := b.jahr * 12 + (b.monat - 1) + n
    if b.tag = 1 then monatsende ((z - 1) / 12) ((z - 1) % 12 + 1)
    else ⟨z / 12, z % 12 + 1, min (b.tag - 1) (tageImMonat (z / 12) (z % 12 + 1))⟩

/-- §§ 187, 188 BGB: Letzter Tag der Frist. Bei einem Ereignis „wird bei der Berechnung der
Frist der Tag nicht mitgerechnet, in welchen das Ereignis oder der Zeitpunkt fällt“, beim
Tagesbeginn „wird dieser Tag bei der Berechnung der Frist mitgerechnet“. „Eine nach Tagen
bestimmte Frist endigt mit dem Ablauf des letzten Tages der Frist.“ Annahme: Die Frist dauert
mindestens einen Tag oder eine Woche. -/
def fristende : Anfang → Dauer → Datum
  | .ereignis e, .tage n => e.plusTage n
  | .tagesbeginn b, .tage n => b.plusTage (n - 1)
  | .ereignis e, .wochen n => e.plusTage (7 * n)
  | .tagesbeginn b, .wochen n => b.plusTage (7 * n - 1)
  | a, .monate n => endeNachMonaten a n
  | a, .jahre n => endeNachMonaten a (12 * n)

/-- § 189 Abs. 2 BGB: „Ist eine Frist auf einen oder mehrere ganze Monate und einen halben
Monat gestellt, so sind die 15 Tage zuletzt zu zählen.“ -/
def fristendeMitHalbemMonat (a : Anfang) (monate : Nat) : Datum :=
  (fristende a (.monate monate)).plusTage 15

/-- § 190 BGB: Der Wortlaut „von dem Ablauf der vorigen Frist an“ lässt offen, ob der Ablauf
als Ereignis nach § 187 Abs. 1 oder der Folgetag als Tagesbeginn nach § 187 Abs. 2 zählt.
Annahme: Die Lesart ist Eingabe. -/
inductive Lesart190 where
  | ablaufAlsEreignis
  | folgetagAlsBeginn
  deriving DecidableEq, Repr

/-- § 190 BGB: „Im Falle der Verlängerung einer Frist wird die neue Frist von dem Ablauf der
vorigen Frist an berechnet.“ -/
def verlaengert (lesart : Lesart190) (altesEnde : Datum) (d : Dauer) : Datum :=
  match lesart with
  | .ablaufAlsEreignis => fristende (.ereignis altesEnde) d
  | .folgetagAlsBeginn => fristende (.tagesbeginn altesEnde.naechsterTag) d

/-- § 191 BGB: „Ist ein Zeitraum nach Monaten oder nach Jahren in dem Sinne bestimmt, dass er
nicht zusammenhängend zu verlaufen braucht, so wird der Monat zu 30, das Jahr zu 365 Tagen
gerechnet.“ -/
def tageNichtZusammenhaengend (jahre monate : Nat) : Nat := 365 * jahre + 30 * monate

/-- § 192 BGB: „Unter Anfang des Monats wird der erste“ Tag des Monats verstanden. -/
def anfangDesMonats (jahr monat : Nat) : Datum := ⟨jahr, monat, 1⟩

/-- § 192 BGB: „unter Mitte des Monats der 15.“ -/
def mitteDesMonats (jahr monat : Nat) : Datum := ⟨jahr, monat, 15⟩

/-- § 192 BGB: „unter Ende des Monats der letzte Tag des Monats“. -/
def endeDesMonats (jahr monat : Nat) : Datum := monatsende jahr monat

/-- § 193 BGB: Tage, an deren Stelle der nächste Werktag tritt: „einen Sonntag, einen am
Erklärungs- oder Leistungsort staatlich anerkannten allgemeinen Feiertag oder einen
Sonnabend“. Annahme: Welche Tage Feiertage sind, ist Eingabe (`feiertag`). -/
def keinWerktag (feiertag : Datum → Bool) (d : Datum) : Bool :=
  d.wochentag = .sonntag || feiertag d || d.wochentag = .sonnabend

def naechsterWerktag (feiertag : Datum → Bool) : Nat → Datum → Datum
  | 0, d => d
  | k + 1, d =>
    if keinWerktag feiertag d then naechsterWerktag feiertag k d.naechsterTag else d

/-- § 193 BGB: Fällt „der bestimmte Tag oder der letzte Tag der Frist“ auf einen solchen Tag,
„so tritt an die Stelle eines solchen Tages der nächste Werktag“. Annahme: Es ist „eine
Willenserklärung abzugeben oder eine Leistung zu bewirken“, und es folgen höchstens 14 Tage
ohne Werktag aufeinander. -/
def p193 (feiertag : Datum → Bool) (d : Datum) : Datum := naechsterWerktag feiertag 14 d

/-- § 187 Abs. 2 Satz 2 BGB: „Das Gleiche gilt von dem Tage der Geburt bei der Berechnung des
Lebensalters.“ Das n-te Lebensjahr ist am Stichtag vollendet, wenn die Frist von n Jahren ab
Beginn des Geburtstags vor dem Stichtag abgelaufen ist. -/
def lebensjahrVollendet (geburt : Datum) (n : Nat) (stichtag : Datum) : Prop :=
  fristende (.tagesbeginn geburt) (.jahre n) < stichtag

instance (geburt : Datum) (n : Nat) (stichtag : Datum) :
    Decidable (lebensjahrVollendet geburt n stichtag) :=
  inferInstanceAs (Decidable (_ < _))

/-- § 187 Abs. 1 BGB: Bei einem Ereignis „wird bei der Berechnung der Frist der Tag nicht
mitgerechnet, in welchen das Ereignis oder der Zeitpunkt fällt“. -/
theorem p187_abs1 (e : Datum) : fristende (.ereignis e) (.tage 1) = e.naechsterTag := rfl

/-- § 187 Abs. 2 BGB: Beim Tagesbeginn „wird dieser Tag bei der Berechnung der Frist
mitgerechnet“. -/
theorem p187_abs2 (b : Datum) : fristende (.tagesbeginn b) (.tage 1) = b := rfl

/-- § 188 Abs. 2 BGB: Bei einem Ereignis endet die Monatsfrist an dem Tag, „welcher durch seine
Benennung oder seine Zahl dem Tage entspricht, in den das Ereignis oder der Zeitpunkt fällt“. -/
theorem p188_abs2_ereignis (e : Datum) (n : Nat)
    (h : e.tag ≤ (monatsende (e.plusMonate n).jahr (e.plusMonate n).monat).tag) :
    (fristende (.ereignis e) (.monate n)).tag = e.tag := by
  simp only [fristende, endeNachMonaten, plusMonate, monatsende] at *
  omega

/-- § 188 Abs. 3 BGB: „Fehlt bei einer nach Monaten bestimmten Frist in dem letzten Monat der
für ihren Ablauf maßgebende Tag, so endigt die Frist mit dem Ablauf des letzten Tages dieses
Monats.“ -/
theorem p188_abs3 (e : Datum) (n : Nat)
    (h : (monatsende (e.plusMonate n).jahr (e.plusMonate n).monat).tag < e.tag) :
    fristende (.ereignis e) (.monate n) =
      monatsende (e.plusMonate n).jahr (e.plusMonate n).monat := by
  simp only [fristende, endeNachMonaten, plusMonate, monatsende] at *
  congr 1
  omega

/-- § 188 Abs. 2 BGB: Beim Tagesbeginn endet die Monatsfrist an dem Tag, „welcher dem Tage
vorhergeht, der durch seine Benennung oder seine Zahl dem Anfangstag der Frist entspricht“. -/
theorem p188_abs2_tagesbeginn (b : Datum) (n : Nat) (h1 : 1 < b.tag)
    (h : b.tag - 1 ≤ (monatsende (b.plusMonate n).jahr (b.plusMonate n).monat).tag) :
    (fristende (.tagesbeginn b) (.monate n)).tag = b.tag - 1 := by
  simp only [fristende, endeNachMonaten, plusMonate, monatsende] at *
  split <;> simp only <;> omega

/-- § 188 Abs. 2 BGB: Beginnt die Monatsfrist mit dem Ersten, so ist der Tag, „welcher dem
Tage vorhergeht“, der Letzte des Vormonats. -/
theorem p188_abs2_monatserster (b : Datum) (n : Nat) (h1 : b.tag = 1) :
    (fristende (.tagesbeginn b) (.monate (n + 1))).naechsterTag =
      ⟨(b.plusMonate (n + 1)).jahr, (b.plusMonate (n + 1)).monat, 1⟩ := by
  simp only [fristende, endeNachMonaten, plusMonate, monatsende, naechsterTag, h1]
  simp only [ite_true, Nat.lt_irrefl, ite_false]
  split
  · congr 1 <;> omega
  · congr 1 <;> omega

/-- § 193 BGB: Ist der Tag ein Werktag, bleibt es bei ihm. Verschoben wird nur, wenn er „auf
einen Sonntag, einen am Erklärungs- oder Leistungsort staatlich anerkannten allgemeinen
Feiertag oder einen Sonnabend“ fällt. -/
theorem p193_werktag_bleibt (feiertag : Datum → Bool) (d : Datum)
    (h : keinWerktag feiertag d = false) : p193 feiertag d = d := by
  simp [p193, naechsterWerktag, h]

theorem naechsterWerktag_nicht_frueher (feiertag : Datum → Bool) (k : Nat) (d : Datum)
    (h : d.gueltig) : d ≤ naechsterWerktag feiertag k d := by
  induction k generalizing d with
  | zero => rw [le_def]; exact Nat.le_refl _
  | succ k ih =>
    unfold naechsterWerktag
    split
    · have s := naechsterTag_spaeter d h
      have w := ih d.naechsterTag (naechsterTag_gueltig d h)
      rw [le_def] at *
      rw [lt_def] at s
      omega
    · rw [le_def]; exact Nat.le_refl _

theorem p193_nicht_frueher (feiertag : Datum → Bool) (d : Datum) (h : d.gueltig) :
    d ≤ p193 feiertag d :=
  naechsterWerktag_nicht_frueher feiertag 14 d h

theorem ende_nicht_vor_ereignis (e : Datum) (h : e.gueltig) (d : Dauer) :
    e ≤ fristende (.ereignis e) d := by
  cases d with
  | tage n => exact plusTage_nicht_frueher e h n
  | wochen n => exact plusTage_nicht_frueher e h (7 * n)
  | monate n => exact plusMonate_nicht_frueher e h n
  | jahre n => exact plusMonate_nicht_frueher e h (12 * n)

theorem ende_gueltig_ereignis (e : Datum) (h : e.gueltig) (d : Dauer) :
    (fristende (.ereignis e) d).gueltig := by
  cases d with
  | tage n => exact plusTage_gueltig e h n
  | wochen n => exact plusTage_gueltig e h (7 * n)
  | monate n => exact plusMonate_gueltig e h n
  | jahre n => exact plusMonate_gueltig e h (12 * n)

theorem jahresfrist_waechst (b : Datum) (h : b.gueltig) (m n : Nat) (hmn : m ≤ n) :
    fristende (.tagesbeginn b) (.jahre m) ≤ fristende (.tagesbeginn b) (.jahre n) := by
  have g1 := tageImMonat_grenzen ((b.jahr * 12 + (b.monat - 1) + 12 * m - 1) / 12)
    ((b.jahr * 12 + (b.monat - 1) + 12 * m - 1) % 12 + 1)
  have g2 := tageImMonat_grenzen ((b.jahr * 12 + (b.monat - 1) + 12 * n - 1) / 12)
    ((b.jahr * 12 + (b.monat - 1) + 12 * n - 1) % 12 + 1)
  have g3 := tageImMonat_grenzen ((b.jahr * 12 + (b.monat - 1) + 12 * m) / 12)
    ((b.jahr * 12 + (b.monat - 1) + 12 * m) % 12 + 1)
  have g4 := tageImMonat_grenzen ((b.jahr * 12 + (b.monat - 1) + 12 * n) / 12)
    ((b.jahr * 12 + (b.monat - 1) + 12 * n) % 12 + 1)
  unfold gueltig at h
  rw [le_def]
  by_cases hmn' : m = n
  · subst hmn'; exact Nat.le_refl _
  · simp only [fristende, endeNachMonaten, monatsende, schluessel]
    split <;> simp only <;> omega

theorem lebensjahr_frueher_vollendet (geburt : Datum) (h : geburt.gueltig) (m n : Nat)
    (hmn : m ≤ n) (stichtag : Datum) (hn : lebensjahrVollendet geburt n stichtag) :
    lebensjahrVollendet geburt m stichtag := by
  have w := jahresfrist_waechst geburt h m n hmn
  unfold lebensjahrVollendet at *
  rw [le_def] at w
  rw [lt_def] at *
  omega

theorem monate_nicht_additiv :
    ∃ e : Datum, e.gueltig ∧
      fristende (.ereignis (fristende (.ereignis e) (.monate 1))) (.monate 1) ≠
        fristende (.ereignis e) (.monate 2) :=
  ⟨⟨2026, 1, 31⟩, by decide, by decide⟩

theorem verschiedene_ereignisse_gleiches_ende :
    ∃ a b : Datum, a.gueltig ∧ b.gueltig ∧ a ≠ b ∧
      fristende (.ereignis a) (.monate 1) = fristende (.ereignis b) (.monate 1) :=
  ⟨⟨2026, 1, 28⟩, ⟨2026, 1, 31⟩, by decide, by decide, by decide, by decide⟩

theorem p190_lesarten_weichen_ab :
    ∃ ende : Datum, ende.gueltig ∧
      verlaengert .ablaufAlsEreignis ende (.monate 1) ≠
        verlaengert .folgetagAlsBeginn ende (.monate 1) :=
  ⟨⟨2026, 2, 28⟩, by decide, by decide⟩

example : fristende (.ereignis ⟨2026, 12, 10⟩) (.tage 14) = ⟨2026, 12, 24⟩ := by decide
example : fristende (.ereignis ⟨2026, 12, 10⟩) (.wochen 2) = ⟨2026, 12, 24⟩ := by decide
example : fristende (.ereignis ⟨2026, 12, 10⟩) (.monate 1) = ⟨2027, 1, 10⟩ := by decide
example : fristende (.ereignis ⟨2026, 1, 31⟩) (.monate 1) = ⟨2026, 2, 28⟩ := by decide
example : fristende (.ereignis ⟨2024, 1, 31⟩) (.monate 1) = ⟨2024, 2, 29⟩ := by decide
example : fristende (.tagesbeginn ⟨2026, 1, 1⟩) (.monate 1) = ⟨2026, 1, 31⟩ := by decide
example : fristende (.tagesbeginn ⟨2026, 1, 31⟩) (.monate 1) = ⟨2026, 2, 28⟩ := by decide
example : fristende (.tagesbeginn ⟨2026, 3, 31⟩) (.monate 1) = ⟨2026, 4, 30⟩ := by decide
example : fristende (.tagesbeginn ⟨2026, 1, 1⟩) (.jahre 1) = ⟨2026, 12, 31⟩ := by decide
example : fristende (.ereignis ⟨2026, 8, 31⟩) Dauer.halbesJahr = ⟨2027, 2, 28⟩ := by decide
example : fristendeMitHalbemMonat (.ereignis ⟨2026, 1, 31⟩) 1 = ⟨2026, 3, 15⟩ := by decide
example : verlaengert .ablaufAlsEreignis ⟨2026, 2, 28⟩ (.monate 1) = ⟨2026, 3, 28⟩ := by decide
example : verlaengert .folgetagAlsBeginn ⟨2026, 2, 28⟩ (.monate 1) = ⟨2026, 3, 31⟩ := by decide
example : tageNichtZusammenhaengend 1 2 = 425 := by decide
example : endeDesMonats 2028 2 = ⟨2028, 2, 29⟩ := by decide
example : p193 (fun _ => false) ⟨2026, 12, 12⟩ = ⟨2026, 12, 14⟩ := by decide
example : p193 (fun _ => false) ⟨2026, 12, 10⟩ = ⟨2026, 12, 10⟩ := by decide
example : p193 (fun d => d == ⟨2026, 12, 25⟩) ⟨2026, 12, 25⟩ = ⟨2026, 12, 28⟩ := by decide
example : lebensjahrVollendet ⟨2008, 12, 10⟩ 18 ⟨2026, 12, 10⟩ := by decide
example : ¬ lebensjahrVollendet ⟨2008, 12, 10⟩ 18 ⟨2026, 12, 9⟩ := by decide
example : lebensjahrVollendet ⟨2008, 1, 1⟩ 18 ⟨2026, 1, 1⟩ := by decide
example : ¬ lebensjahrVollendet ⟨2008, 1, 1⟩ 18 ⟨2025, 12, 31⟩ := by decide
example : ¬ lebensjahrVollendet ⟨2008, 2, 29⟩ 18 ⟨2026, 2, 28⟩ := by decide
example : lebensjahrVollendet ⟨2008, 2, 29⟩ 18 ⟨2026, 3, 1⟩ := by decide

end Gesetz.BGB
