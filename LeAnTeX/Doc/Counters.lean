/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Doc.State

/-!
# Counters

LaTeX's counters as values. This module has:

* the step operation (`\stepcounter`): the counter goes up by one, and the counters within it
  go to zero
* the set and add operations
* the number styles of `\arabic`, `\roman`, `\Roman`, `\alph`, `\Alph` and `\fnsymbol`, as
  LaTeX's documentation gives them.

`\alph` and `\Alph` are for 1 to 26, and `\fnsymbol` is for 1 to 9. Other values are errors in
LaTeX. Here, these values print as `?`, after a warning from the caller.

## Main definitions

* `Counters`: the table of counters, with `Counters.step`, `Counters.set`, `Counters.add` and
  `Counters.newCounter`.
* `romanLower`, `NumberStyle.format`.
-/

namespace LeAnTeX.Doc

namespace Counters

/-- The value of a counter (0 for one not defined). -/
def value (cs : Counters) (name : String) : Int := ((cs.table.get? name).map (·.value)).getD 0

/-- Defines a counter at 0. If `within` is given and defined, the counter `within` resets the
new counter. -/
def newCounter (cs : Counters) (name : String) (within : Option String := none) : Counters :=
  let cs : Counters := { table := cs.table.insert name {} }
  match within with
  | some w =>
    match cs.table.get? w with
    | some c => { table := cs.table.insert w { c with resets := c.resets.push name } }
    | none => cs
  | none => cs

/-- Sets a counter (LaTeX's `\setcounter`). The counters within it do not change. -/
def set (cs : Counters) (name : String) (v : Int) : Counters :=
  match cs.table.get? name with
  | some c => { table := cs.table.insert name { c with value := v } }
  | none => cs

/-- Adds to a counter (LaTeX's `\addtocounter`). -/
def add (cs : Counters) (name : String) (v : Int) : Counters :=
  match cs.table.get? name with
  | some c => { table := cs.table.insert name { c with value := c.value + v } }
  | none => cs

/-- The counters within `name`, the counters within those and so on, each of them once. -/
def allWithin (cs : Counters) (name : String) : Array String := Id.run do
  let mut out : Array String := #[]
  let mut seen : Std.HashSet String := {}
  let next := fun (n : String) => ((cs.table.get? n).map (·.resets)).getD #[]
  let mut todo := next name
  for _ in [0:cs.table.size + 1] do
    let mut new : Array String := #[]
    for r in todo do
      if seen.contains r then continue
      seen := seen.insert r
      out := out.push r
      new := new ++ next r
    if new.isEmpty then break
    todo := new
  return out

/-- Makes the counter `within` reset the counter `name` (LaTeX's `\@addtoreset`). -/
def addReset (cs : Counters) (name within : String) : Counters :=
  match cs.table.get? within with
  | some c =>
    if c.resets.contains name then cs
    else { table := cs.table.insert within { c with resets := c.resets.push name } }
  | none => cs

/-- Steps a counter (LaTeX's `\stepcounter`). The counter goes up by one, and every counter
within it (and within those) goes to zero. -/
def step (cs : Counters) (name : String) : Counters :=
  (cs.allWithin name).foldl (init := cs.add name 1) fun acc r => acc.set r 0

end Counters

/-- Lower-case Roman numerals (`\roman`). The result is empty for 0 or less, as with TeX's
`\romannumeral`. -/
def romanLower (n : Int) : String := Id.run do
  if n ≤ 0 then return ""
  let table : List (Nat × String) :=
    [(1000, "m"), (900, "cm"), (500, "d"), (400, "cd"), (100, "c"), (90, "xc"), (50, "l"),
     (40, "xl"), (10, "x"), (9, "ix"), (5, "v"), (4, "iv"), (1, "i")]
  -- at most 2^31 thousands are written, TeX's own limit
  let mut k := min n.toNat 2147483647
  let mut out := ""
  for (v, s) in table do
    let q := k / v
    out := out ++ String.join (List.replicate (min q 2147483) s)
    k := k % v
  return out

/-- The number styles of LaTeX's counters. -/
inductive NumberStyle where
  /-- `\arabic`. -/
  | arabic
  /-- `\roman`. -/
  | roman
  /-- `\Roman`. -/
  | romanUpper
  /-- `\alph`. -/
  | alph
  /-- `\Alph`. -/
  | alphUpper
  /-- `\fnsymbol`. -/
  | fnsymbol
  deriving BEq, Repr, Inhabited

/-- The style a command names (`arabic` …), if it is one. -/
def NumberStyle.ofName? : String → Option NumberStyle
  | "arabic" => some .arabic | "roman" => some .roman | "Roman" => some .romanUpper
  | "alph" => some .alph | "Alph" => some .alphUpper | "fnsymbol" => some .fnsymbol
  | _ => none

/-- `\fnsymbol`'s symbols for 1 to 9, as LaTeX prints them in text. -/
def fnSymbols : Array String := #["∗", "†", "‡", "§", "¶", "‖", "∗∗", "††", "‡‡"]

/-- A value in a style. The result is `none` when the style has no symbol for the value
(`\alph` outside 1–26, `\fnsymbol` outside 1–9). -/
def NumberStyle.format? (st : NumberStyle) (n : Int) : Option String :=
  match st with
  | .arabic => some (toString n)
  | .roman => some (romanLower n)
  | .romanUpper => some (romanLower n).toUpper
  | .alph => if 1 ≤ n && n ≤ 26 then some (Char.ofNat ('a'.toNat + n.toNat - 1)).toString
      else if n == 0 then some "" else none
  | .alphUpper => if 1 ≤ n && n ≤ 26 then some (Char.ofNat ('A'.toNat + n.toNat - 1)).toString
      else if n == 0 then some "" else none
  | .fnsymbol => if n == 0 then some "" else if n < 0 then none else fnSymbols[n.toNat - 1]?

/-- The answer of the previous pass for a reference, if there is a label with that key. The
answer is the text of the label, or its page when `page` is `true`. -/
def lookupRef (refs : Std.HashMap String (String × String)) (key : String) (page : Bool) :
    Option String :=
  refs[key]?.map fun (t, p) => if page then p else t

end LeAnTeX.Doc
