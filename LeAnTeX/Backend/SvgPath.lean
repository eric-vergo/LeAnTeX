/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Path
import LeAnTeX.Layout.Em

/-!
# SVG path data as exact paths

The path items of a display list carry SVG path data with a `viewBox` (the radical signs,
stretchy arrows, braces and wide accents of KaTeX). This module reads that data into a
`Path Int` and maps it into the rectangle of the item. It uses whole-number arithmetic only.

* **Numbers.** A number of the data is read as a whole number of thousandths of a user unit.
  The paths of KaTeX have at most three decimals, so they are read without loss. More decimals
  are rounded to the nearest thousandth.
* **Commands.** `M`, `L`, `H`, `V`, `C`, `S`, `Q`, `T`, `Z` and their relative forms. The
  result is `none` for data with another command (an arc) or with a number in exponent form.
  KaTeX has no such data.
* **The view box.** `fit` maps a path from its `viewBox` into a rectangle as
  `preserveAspectRatio` says, rounded to the nearest unit of the rectangle.

## Main definitions

* `SvgPath.parse`: path data as a path in thousandths of a user unit.
* `SvgPath.numbers`: the numbers of a text, in thousandths (for a `viewBox`).
* `SvgPath.fit`: the path in the rectangle of its item.
-/

namespace LeAnTeX.Backend.SvgPath

/-- A token of path data: a command letter or a number in thousandths. -/
inductive Tok where
  /-- A command. -/
  | cmd (c : Char)
  /-- A number, in thousandths. -/
  | num (v : Int)
  deriving Inhabited

/-- The tokens of path data, or `none` if the text is not path data that this module reads. -/
def tokens (data : String) : Option (Array Tok) := Id.run do
  let cs := data.toList.toArray
  let mut out : Array Tok := #[]
  let mut i := 0
  for _ in [0:cs.size + 1] do
    if i ≥ cs.size then break
    let c := cs[i]?.getD ' '
    if c == ' ' || c == ',' || c == '\n' || c == '\t' || c == '\r' then i := i + 1
    else if c.isAlpha then
      if c == 'e' || c == 'E' then return none
      out := out.push (.cmd c); i := i + 1
    else if c.isDigit || c == '-' || c == '+' || c == '.' then
      let neg := c == '-'
      if c == '-' || c == '+' then i := i + 1
      let mut whole : Nat := 0
      let mut frac : Nat := 0
      let mut places : Nat := 0
      let mut digits := 0
      for _ in [0:cs.size] do
        let d := cs[i]?.getD ' '
        if d.isDigit then
          whole := whole * 10 + (d.toNat - '0'.toNat); i := i + 1; digits := digits + 1
        else break
      if cs[i]?.getD ' ' == '.' then
        i := i + 1
        for _ in [0:cs.size] do
          let d := cs[i]?.getD ' '
          if d.isDigit then
            frac := frac * 10 + (d.toNat - '0'.toNat); places := places + 1; i := i + 1
            digits := digits + 1
          else break
      if digits == 0 then return none
      if (cs[i]?.getD ' ') == 'e' || (cs[i]?.getD ' ') == 'E' then return none
      let v : Int := whole * 1000 + Em.roundDiv (frac * 1000) (10 ^ places)
      out := out.push (.num (if neg then -v else v))
    else return none
  return some out

/-- The numbers of a text (a `viewBox`), in thousandths, or `none` if the text has anything
else. -/
def numbers (text : String) : Option (Array Int) := do
  let ts ← tokens text
  ts.mapM fun
    | .num v => some v
    | .cmd _ => none

/-- The number of arguments of a command, or `none` for a command that this module does not
read. -/
def arity (c : Char) : Option Nat :=
  match c.toUpper with
  | 'M' | 'L' | 'T' => some 2
  | 'H' | 'V' => some 1
  | 'C' => some 6
  | 'S' | 'Q' => some 4
  | 'Z' => some 0
  | _ => none

/-- Path data as a path with absolute commands, in thousandths of a user unit. The result is
`none` if the data is not well formed or has a command that this module does not read. -/
def parse (data : String) : Option (Path Int) := Id.run do
  let some ts := tokens data | return none
  let mut out : Array (PathCmd Int) := #[]
  let mut cur : Point Int := ⟨0, 0⟩
  let mut start : Point Int := ⟨0, 0⟩
  -- the last control point, for `S` after a cubic and `T` after a quadratic
  let mut lastCubic : Option (Point Int) := none
  let mut lastQuad : Option (Point Int) := none
  let mut cmd : Char := ' '
  let mut i := 0
  for _ in [0:ts.size + 1] do
    if i ≥ ts.size then break
    match ts[i]? with
    | some (.cmd c) => cmd := c; i := i + 1
    | _ =>
      -- more arguments repeat the command; after a move they are lines
      if cmd == ' ' || cmd.toUpper == 'Z' then return none
      if cmd == 'M' then cmd := 'L' else if cmd == 'm' then cmd := 'l'
    let some n := arity cmd | return none
    let mut a : Array Int := #[]
    for k in [0:n] do
      match ts[i + k]? with
      | some (.num v) => a := a.push v
      | _ => return none
    i := i + n
    let rel := cmd.isLower
    let pt := fun (k : Nat) => (⟨a[k]?.getD 0 + (if rel then cur.x else 0),
      a[k + 1]?.getD 0 + (if rel then cur.y else 0)⟩ : Point Int)
    match cmd.toUpper with
    | 'M' =>
      cur := pt 0; start := cur; out := out.push (.move cur)
      lastCubic := none; lastQuad := none
    | 'L' =>
      cur := pt 0; out := out.push (.line cur); lastCubic := none; lastQuad := none
    | 'H' =>
      cur := ⟨a[0]?.getD 0 + (if rel then cur.x else 0), cur.y⟩
      out := out.push (.line cur); lastCubic := none; lastQuad := none
    | 'V' =>
      cur := ⟨cur.x, a[0]?.getD 0 + (if rel then cur.y else 0)⟩
      out := out.push (.line cur); lastCubic := none; lastQuad := none
    | 'C' =>
      let (c1, c2, p) := (pt 0, pt 2, pt 4)
      out := out.push (.cubic c1 c2 p); cur := p; lastCubic := some c2; lastQuad := none
    | 'S' =>
      let c1 : Point Int := match lastCubic with
        | some c => ⟨2 * cur.x - c.x, 2 * cur.y - c.y⟩
        | none => cur
      let (c2, p) := (pt 0, pt 2)
      out := out.push (.cubic c1 c2 p); cur := p; lastCubic := some c2; lastQuad := none
    | 'Q' =>
      let (c, p) := (pt 0, pt 2)
      out := out.push (.quad c p); cur := p; lastQuad := some c; lastCubic := none
    | 'T' =>
      let c : Point Int := match lastQuad with
        | some c => ⟨2 * cur.x - c.x, 2 * cur.y - c.y⟩
        | none => cur
      let p := pt 0
      out := out.push (.quad c p); cur := p; lastQuad := some c; lastCubic := none
    | _ =>
      out := out.push .close; cur := start; lastCubic := none; lastQuad := none
  return some ⟨out⟩

/-- A path in thousandths of a user unit, mapped from its view box `(vx, vy, vw, vh)` (in
thousandths) into the rectangle with corner `(x, y)`, width `w` and height `h`, as
`preserveAspectRatio` says: `none` scales each axis by itself; `meet` (the default) and `slice`
scale both axes by one factor and align the box (`xMin`, `xMid`, `xMax`, `YMin`, `YMid`,
`YMax`; the default is the middle). Each coordinate is rounded to the nearest unit of the
rectangle. With `mirror`, the path is reflected in the vertical line through the middle of the
rectangle. The result is the path itself if the view box is empty. -/
def fit (p : Path Int) (vb : Int × Int × Int × Int) (par : String) (x y w h : Int)
    (mirror : Bool := false) : Path Int :=
  let (vx, vy, vw, vh) := vb
  if vw ≤ 0 || vh ≤ 0 then p
  else
    let has := fun (t : String) => (par.splitOn t).length > 1
    let place := fun (q : Point Int) =>
      if par.trimAscii.toString == "none" then
        (⟨x + Em.roundDiv ((q.x - vx) * w) vw, y + Em.roundDiv ((q.y - vy) * h) vh⟩ : Point Int)
      else
        -- one factor `sn / sd`: the smaller for `meet`, the larger for `slice`
        let byWidth := if has "slice" then w * vh ≥ h * vw else w * vh ≤ h * vw
        let (sn, sd) := if byWidth then (w, vw) else (h, vh)
        let ax : Int := if has "xMin" then 0 else if has "xMax" then 2 else 1
        let ay : Int := if has "YMin" then 0 else if has "YMax" then 2 else 1
        let ox := Em.roundDiv ((w * sd - vw * sn) * ax) (2 * sd)
        let oy := Em.roundDiv ((h * sd - vh * sn) * ay) (2 * sd)
        ⟨x + ox + Em.roundDiv ((q.x - vx) * sn) sd, y + oy + Em.roundDiv ((q.y - vy) * sn) sd⟩
    let place := fun (q : Point Int) =>
      let r := place q
      if mirror then (⟨2 * x + w - r.x, r.y⟩ : Point Int) else r
    ⟨p.cmds.map fun
      | .move q => .move (place q)
      | .line q => .line (place q)
      | .quad c q => .quad (place c) (place q)
      | .cubic c1 c2 q => .cubic (place c1) (place c2) (place q)
      | .close => .close⟩

end LeAnTeX.Backend.SvgPath
