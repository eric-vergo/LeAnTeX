/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.TeXMath.Font
import LeAnTeX.TeXMath.Arith

/-!
# LaTeX's math fonts

The families that LaTeX prepares for a formula at a size. The setup is the one that was used to
record the document fixtures. It is LuaLaTeX, the `article` class, `fontspec` with New Computer
Modern for text, the default math fonts of TeX, and optionally `amssymb`. The families are these:

* Family 0: the text font, upright (`\mathrm`, `\operatorname`). Bold math version: its bold.
* Family 1: `cmmi` (letters). Bold math version: `cmmib`.
* Family 2: `cmsy` (symbols, `\mathcal`). Bold math version: `cmbsy`.
* Family 3: `cmex` (large symbols). Bold math version: `cmex`.
* Families 4 and 5: `msam`, `msbm` (`amssymb`; `\mathbb` is family 5). Bold math version: the
  same.
* Family 6: `cmr` (digits, `+`, `=`, delimiters, Greek capitals). Bold math version: `cmbx`.
* Families 7–10: the text font bold, italic, sans serif, typewriter (`\mathbf` … `\mathtt`).
* Family 11: `eufm` (`\mathfrak`). Bold math version: `eufb`.

The sizes come from LaTeX's `\DeclareMathSizes`. This command gives the text, script and
scriptscript size for each text size. For an undeclared text size, the script sizes are 0.7 and
0.5 of it.

The metric file of each family at a size is chosen as the LaTeX font definition files choose
it. These files are `ot1cmr.fd`, `omlcmm.fd`, `omscmsy.fd`, `omxcmex.fd` (or, with `amsmath`
or `amsfonts`, their `cmex` sizes), `umsa.fd`, `umsb.fd` and `ueuf.fd`. The result is a design
size, or the nearest design loaded at the size. If the definition does not list a size, the
nearest size that it lists replaces it, as LaTeX substitutes it.

The metric files are not part of this library. `MathFontSet.ofFiles` reads them from bytes
that the caller supplies (from a TeX installation).

## Main definitions

* `mathSizes`: the math sizes of LaTeX for a text size.
* `tfmFor`: the metric file and size of a family at a size.
* `MathFontSet`, `MathFontSet.families`.

## References

* LaTeX's `fontmath.ltx` (`\DeclareMathSizes`), the font definition files named above, and
  `amsfonts.sty`, read from TeX Live.
* Recordings of LuaLaTeX (`tools/math-box-reference.sh`).
-/

namespace LeAnTeX.TeXMath

open LeAnTeX.Text (FontKey TextFont)

/-- A length of `p` hundredths of a point, in sp, as TeX reads `p/100 pt` with its decimal
rounding. -/
def ptHundredths (p : Nat) : Int :=
  let whole := p / 100
  let frac := p % 100
  -- TeX's round_decimals on two digits d1 d2: ((d1·2¹⁷/10 + d2·2¹⁷/100) rounded) / 2
  let a := (frac % 10) * 131072
  let a := (a / 10 + (frac / 10) * 131072) / 10
  (whole * 65536 : Nat) + (a + 1) / 2

/-- The declared math sizes of LaTeX, in hundredths of a point: text size, script and
scriptscript. -/
def declaredMathSizes : List (Nat × Nat × Nat) :=
  [(500, 500, 500), (600, 500, 500), (700, 500, 500), (800, 600, 500), (900, 600, 500),
   (1000, 700, 500), (1095, 800, 600), (1200, 800, 600), (1440, 1000, 700),
   (1728, 1200, 1000), (2074, 1440, 1200), (2488, 2074, 1728)]

/-- The script and scriptscript sizes (sp) that LaTeX gives to a formula at text size `size`
(sp). These are the declared sizes, or 0.7 and 0.5 of `size`. -/
def mathSizes (size : Int) : Int × Int × Int :=
  match declaredMathSizes.find? (fun (t, _, _) => ptHundredths t == size) with
  | some (_, s, ss) => (size, ptHundredths s, ptHundredths ss)
  | none => (size, xnOverD size 45875 65536, xnOverD size 32768 65536)

/-- The sizes that a font definition lists, in hundredths of a point. -/
def fdSizes : List Nat := [500, 600, 700, 800, 900, 1000, 1095, 1200, 1440, 1728, 2074, 2488]

/-- The listed size nearest to `size` (sp), in hundredths of a point. If two sizes are equally
near, the result is the smaller one. -/
def nearestFdSize (size : Int) : Nat :=
  fdSizes.foldl (init := 1000) fun best s =>
    if (ptHundredths s - size).natAbs < (ptHundredths best - size).natAbs then s else best

/-- The kind of font of a family, as in the table in the module docstring. -/
inductive MathFace where
  /-- `cmr` (or `cmbx` in bold). -/
  | cmr
  /-- `cmmi` (`cmmib`). -/
  | cmmi
  /-- `cmsy` (`cmbsy`). -/
  | cmsy
  /-- `cmex`. -/
  | cmex
  /-- `msam`. -/
  | msam
  /-- `msbm`. -/
  | msbm
  /-- `eufm` (`eufb`). -/
  | eufm
  deriving BEq, Inhabited

/-- The metric file and the size (sp) that LaTeX loads for a face at size `size` (sp). The
font is from the bold math version when `bold` is true. `amsfonts` is true when `amsfonts.sty`
is loaded, which gives its own sizes of `cmex`. -/
def tfmFor (face : MathFace) (size : Int) (bold amsfonts : Bool) : String × Int :=
  -- a range font definition (cmex with amsfonts, the AMS fonts) takes any size
  let range := fun (cuts : List (Nat × String)) (last : String) =>
    let n := (cuts.find? (fun (c, _) => size < ptHundredths c)).map (·.2) |>.getD last
    (n, size)
  match face with
  | .cmex =>
    if amsfonts then range [(750, "cmex7"), (850, "cmex8"), (950, "cmex9")] "cmex10"
    else ("cmex10", 10 * 65536)
  | .msam => range [(600, "msam5"), (800, "msam7")] "msam10"
  | .msbm => range [(600, "msbm5"), (800, "msbm7")] "msbm10"
  | .eufm =>
    let b := if bold then "eufb" else "eufm"
    range [(600, b ++ "5"), (800, b ++ "7")] (b ++ "10")
  | _ =>
    let s := nearestFdSize size
    let at_ := ptHundredths s
    let gen := fun (p : String) => p ++ toString (s / 100)
    let n := match face, bold with
      | .cmr, false =>
        if s ≤ 1000 || s == 1200 then gen "cmr" else if s == 1095 then "cmr10"
        else if s == 1440 then "cmr12" else "cmr17"
      | .cmr, true => if s ≤ 900 then gen "cmbx" else if s ≤ 1095 then "cmbx10" else "cmbx12"
      | .cmmi, false => if s ≤ 900 then gen "cmmi" else if s ≤ 1095 then "cmmi10" else "cmmi12"
      | .cmmi, true => if s ≤ 900 then gen "cmmib" else "cmmib10"
      | .cmsy, false => if s ≤ 1000 then gen "cmsy" else "cmsy10"
      | .cmsy, true => if s ≤ 900 then gen "cmbsy" else "cmbsy10"
      | _, _ => "cmr10"
    (n, at_)

/-- The metric files that a setup can load. -/
def mathTfmNames : List String :=
  (["cmr", "cmbx", "cmmi", "cmmib", "cmsy", "cmbsy"].flatMap fun p =>
    ["5", "6", "7", "8", "9", "10"].map (p ++ ·)) ++
  ["cmr12", "cmr17", "cmbx12", "cmmi12", "cmex7", "cmex8", "cmex9", "cmex10"] ++
  (["msam", "msbm", "eufm", "eufb"].flatMap fun p => ["5", "7", "10"].map (p ++ ·))

/-- The fonts that the math setup of LaTeX uses, and the options. The fonts are the metric files
that were read, and the text fonts of the text layer. Each text font has a size and its index
in the table of fonts of the text layer. -/
structure MathFontSet where
  /-- The metric files that were read, by name. -/
  tfms : Std.HashMap String Tfm := {}
  /-- The font of the text layer for a key (`none` if the text layer has no font for it). -/
  text : FontKey → Option TextFont := fun _ => none
  /-- `true` if `cmex` comes in its sizes 7 to 10, not only at ten points. This is the case
  when `amsmath` or `amsfonts` is loaded. These two packages declare the same sizes for the
  sizes that LaTeX uses. -/
  amsfonts : Bool := true
  /-- The bold math version (`\boldmath`). -/
  bold : Bool := false

/-- Reads the metric files of `mathTfmNames` with `read` (by name, without extension). The
result is the set, or the first file that fails its checks. If `read` does not supply a file,
the set does not have it, and a formula that uses the file fails. -/
def MathFontSet.ofFiles (read : String → Option ByteArray) :
    Except String MathFontSet := do
  let mut tfms : Std.HashMap String Tfm := {}
  for n in mathTfmNames do
    if let some b := read n then
      match Tfm.read b with
      | .ok t => tfms := tfms.insert n t
      | .error e => throw s!"{n}.tfm: {e}"
  return { tfms := tfms }

/-- The skew character (`\skewchar`) that the LaTeX font families give to their fonts: 127
for `cmmi` and 48 for `cmsy`. -/
def skewOf : MathFace → Option Nat
  | .cmmi => some 127
  | .cmsy => some 48
  | _ => none

/-- The families of a formula at text size `size` (sp): each family of the table in the module
docstring at the three math sizes. If the set does not have a metric file of families 1, 2, 3
or 6, the result is an error. For families 4, 5 and 11, a missing metric file leaves the slot
empty. -/
def MathFontSet.families (m : MathFontSet) (size : Int) : Except String Families := do
  let (t, s, ss) := mathSizes size
  let sizes : Array Int := #[t, s, ss]
  let mut fs : Families := {}
  let tfmFaces : List (Nat × MathFace) :=
    [(1, .cmmi), (2, .cmsy), (3, .cmex), (4, .msam), (5, .msbm), (6, .cmr), (11, .eufm)]
  for (fam, face) in tfmFaces do
    for k in [0:3] do
      let sz := sizes.getD k t
      let (name, at_) := tfmFor face sz m.bold m.amsfonts
      match m.tfms.get? name with
      | none => if fam ≤ 3 || fam == 6 then throw s!"metric file {name}.tfm not available"
      | some tfm =>
        let f ← match tfm.at name (some at_) (skewOf face) with
          | .ok f => pure f
          | .error e => throw s!"{name}: {e}"
        let (fs', i) := fs.addFont (.tfm f)
        fs := fs'.set fam ⟨k % 3, Nat.mod_lt _ (by omega)⟩ i
  let textFaces : List (Nat × FontKey) :=
    [(0, { bold := m.bold }), (7, { bold := true }), (8, { shape := .italic, bold := m.bold }),
     (9, { family := .sans, bold := m.bold }), (10, { family := .mono, bold := m.bold })]
  for (fam, key) in textFaces do
    for k in [0:3] do
      let sz := sizes.getD k t
      if let some tf := m.text { key with size := sz } then
        let (fs', i) := fs.addFont (.otf tf)
        fs := fs'.set fam ⟨k % 3, Nat.mod_lt _ (by omega)⟩ i
  return fs

end LeAnTeX.TeXMath
