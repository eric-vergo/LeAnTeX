/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import Std.Data.HashMap

/-!
# Colors of the packages `color` and `xcolor`

A color is a value of the RGB model with components in units of 1/10000. The names are the base
names of `xcolor` (`baseColors`), with those that `\definecolor` adds.

## Main definitions

* `Color.ofModel?`: a color of the models `gray`, `rgb`, `RGB`, `HTML` and `cmyk`.
* `Color.eval?`: a color expression of `xcolor`, for example `red`, `-red` or `blue!30!white`.
* `Color.toHex`: the form `#rrggbb` of the display list.
-/

namespace LeAnTeX.Doc

/-- A color of the RGB model. Each component is in units of 1/10000, from 0 to 10000. -/
structure Color where
  /-- Red. -/
  r : Nat
  /-- Green. -/
  g : Nat
  /-- Blue. -/
  b : Nat
  deriving Inhabited, BEq, Repr

namespace Color

/-- A decimal number from 0 to `max` in units of 1/10000. The fifth and later decimals are
dropped. The result is `none` for other text. -/
def unit? (s : String) (max : Nat := 1) : Option Nat := do
  let parts := s.trimAscii.toString.splitOn "."
  let whole := parts[0]?.getD ""
  let frac := parts[1]?.getD ""
  let digits := whole ++ frac
  guard (parts.length ≤ 2 && !digits.isEmpty && digits.all Char.isDigit && whole.length ≤ 4)
  let f := (frac.take 4).toString
  let v := (whole.toNat?).getD 0 * 10000 +
    ((f ++ String.ofList (List.replicate (4 - f.length) '0')).toNat?).getD 0
  guard (v ≤ max * 10000)
  return v

/-- The value of a hexadecimal digit. -/
def hexValue? (c : Char) : Option Nat :=
  if c.isDigit then some (c.toNat - '0'.toNat)
  else if 'a' ≤ c && c ≤ 'f' then some (c.toNat - 'a'.toNat + 10)
  else if 'A' ≤ c && c ≤ 'F' then some (c.toNat - 'A'.toNat + 10)
  else none

/-- A component from 0 to 255 in units of 1/10000. -/
def ofByte (n : Nat) : Nat := (n * 10000 + 127) / 255

/-- A color of a model. The result is `none` for a model that is not known and for values out of
the range of the model. -/
def ofModel? (model value : String) : Option Color := do
  let parts := value.splitOn ","
  match model, parts with
  | "gray", [v] => let v ← unit? v; return ⟨v, v, v⟩
  | "rgb", [r, g, b] => return ⟨← unit? r, ← unit? g, ← unit? b⟩
  | "RGB", [r, g, b] =>
    let byte := fun (s : String) => do
      let n ← s.trimAscii.toString.toNat?
      guard (n ≤ 255)
      return ofByte n
    return ⟨← byte r, ← byte g, ← byte b⟩
  | "HTML", [v] =>
    let [a, b, c, d, e, f] := v.trimAscii.toString.toList | none
    let pair := fun (x y : Char) => return ofByte (16 * (← hexValue? x) + (← hexValue? y))
    return ⟨← pair a b, ← pair c d, ← pair e f⟩
  | "cmyk", [c, m, y, k] =>
    let k ← unit? k
    let part := fun (s : String) => return 10000 - min 10000 ((← unit? s) + k)
    return ⟨← part c, ← part m, ← part y⟩
  | _, _ => none

/-- The base colors of `xcolor`, which include those of `color`. -/
def base : List (String × Color) :=
  [("red", ⟨10000, 0, 0⟩), ("green", ⟨0, 10000, 0⟩), ("blue", ⟨0, 0, 10000⟩),
    ("brown", ⟨7500, 5000, 2500⟩), ("lime", ⟨7500, 10000, 0⟩), ("orange", ⟨10000, 5000, 0⟩),
    ("pink", ⟨10000, 7500, 7500⟩), ("purple", ⟨7500, 0, 2500⟩), ("teal", ⟨0, 5000, 5000⟩),
    ("violet", ⟨5000, 0, 5000⟩), ("cyan", ⟨0, 10000, 10000⟩), ("magenta", ⟨10000, 0, 10000⟩),
    ("yellow", ⟨10000, 10000, 0⟩), ("olive", ⟨5000, 5000, 0⟩), ("black", ⟨0, 0, 0⟩),
    ("darkgray", ⟨2500, 2500, 2500⟩), ("gray", ⟨5000, 5000, 5000⟩),
    ("lightgray", ⟨7500, 7500, 7500⟩), ("white", ⟨10000, 10000, 10000⟩)]

/-- `p` hundredths of `a` with the rest of `b`, where `p` is in units of 1/10000 and at most
1000000. -/
def mix (p : Nat) (a b : Color) : Color :=
  let part := fun (x y : Nat) => (x * p + y * (1000000 - p) + 500000) / 1000000
  ⟨part a.r b.r, part a.g b.g, part a.b b.b⟩

/-- The value of a color expression of `xcolor`: names with percentages between them, as in
`red!30!blue`. The last percentage mixes with white, and `-` before the expression takes the
complement. -/
def eval? (names : Std.HashMap String Color) (s : String) : Option Color := do
  let s := s.trimAscii.toString
  let minus := s.startsWith "-"
  let parts := ((if minus then (s.drop 1).toString else s).splitOn "!").toArray
  let find := fun (n : String) =>
    let n := n.trimAscii.toString
    names[n]? <|> base.lookup n
  let mut c ← find (parts[0]?.getD "")
  for h : i in [1:parts.size] do
    if i % 2 == 1 then
      let p ← unit? parts[i] 100
      let other ← match parts[i + 1]? with
        | some n => find n
        | none => some ⟨10000, 10000, 10000⟩
      c := mix p c other
  return if minus then ⟨10000 - c.r, 10000 - c.g, 10000 - c.b⟩ else c

/-- The form `#rrggbb`. -/
def toHex (c : Color) : String :=
  let digits := "0123456789abcdef".toList.toArray
  let byte := fun (v : Nat) =>
    let n := min 255 ((v * 255 + 5000) / 10000)
    String.ofList [digits[n / 16]?.getD '0', digits[n % 16]?.getD '0']
  "#" ++ byte c.r ++ byte c.g ++ byte c.b

end Color

end LeAnTeX.Doc
