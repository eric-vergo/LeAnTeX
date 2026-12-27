/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Doc.Commands

/-!
# Graphics

`\includegraphics[keys]{path}` (with the `graphicx` package): a PNG or SVG file as a box in
the paragraph, with its bottom on the baseline.

* **Paths are untrusted.** A path must obey these rules:
  * It is relative.
  * It has no `..`, `.` or empty segments, so each file has one spelling.
  * It contains only letters, digits, `.`, `_`, `-` and `/`.
  * It has at most 255 characters.

  The caller's `Settings.images` decides which files exist. The renderer reads these files in
  one directory and refuses links that go out of it. Files larger than `Settings.maxImage` are
  refused. A document is also refused if its distinct images together have more than
  `Settings.maxImagesTotal` bytes.
* **Natural size**:
  * For a PNG, each pixel is one big point (72 per inch), as LuaTeX takes a PNG without a
    resolution. A `pHYs` resolution is not read.
  * For an SVG, the size is the `width` and `height` on its root element. The units are `px`
    (96 per inch), `pt`, `bp`, `mm`, `cm` or `in`. A value with no unit is in `px`. If the
    root element does not have these attributes, the size comes from its `viewBox`.
* **Keys**: `width`, `height`, `scale` and `keepaspectratio`. One of `width` and `height` keeps
  the aspect ratio. Both together stretch the image or, with `keepaspectratio`, make it as large
  as both permit. `scale` is a positive decimal number, used when there is no `width` or `height`.
  Other keys are an error.
* **Output**: an image item (`Item.image`) with the id of the image in the document and the
  file as a `data:` URL (`image/png` or `image/svg+xml`, base64). Each file is read and encoded
  one time in each document. Every use shares the id and the string. The SVG and HTML back ends
  write the data one time in each output file, as an `<image>` in `<defs>`. They draw each use
  with `<use>`. The SVG file is drawn as an image, so its scripts never run in the document.
-/

namespace LeAnTeX.Text.Typeset

open LeAnTeX.Doc

/-- `true` if a request for the path is permitted (see the module docstring). -/
def safeImagePath (p : String) : Bool :=
  p.length > 0 && p.length ≤ 255 && !p.startsWith "/" &&
    p.all (fun c => c.isAlphanum || c == '.' || c == '_' || c == '-' || c == '/') &&
    !((p.splitOn "/").any fun seg => seg == ".." || seg == "." || seg == "")

/-- Base64 of bytes (RFC 4648, with padding). -/
def base64 (b : ByteArray) : String := Id.run do
  let tbl := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".toList.toArray
  let ch := fun (n : Nat) => tbl[n % 64]?.getD 'A'
  let mut out := ""
  let n := b.size
  for k in [0:(n + 2) / 3] do
    let i := 3 * k
    let a := (b[i]?).map (·.toNat) |>.getD 0
    let c := (b[i + 1]?).map (·.toNat) |>.getD 0
    let d := (b[i + 2]?).map (·.toNat) |>.getD 0
    let v := a * 65536 + c * 256 + d
    out := out.push (ch (v / 262144)) |>.push (ch (v / 4096))
    out := out.push (if i + 1 < n then ch (v / 64) else '=')
    out := out.push (if i + 2 < n then ch v else '=')
  return out

/-- A PNG's size in pixels, from its `IHDR` chunk. -/
def pngSize (b : ByteArray) : Option (Nat × Nat) := do
  let sig : List UInt8 := [137, 80, 78, 71, 13, 10, 26, 10]
  if b.size < 24 || (List.range 8).any (fun i => b[i]? != sig[i]?) then none
  let be := fun (i : Nat) => (List.range 4).foldl (init := 0) fun acc k =>
    acc * 256 + ((b[i + k]?).map (·.toNat)).getD 0
  let w := be 16
  let h := be 20
  if w == 0 || h == 0 || w > 100000 || h > 100000 then none
  return (w, h)

/-- A length in an SVG attribute as sp (see the module docstring). -/
def svgLength (s : String) : Option Int := do
  let s := s.trimAscii.toString
  let num := s.takeWhile (fun c => c.isDigit || c == '.')
  let unit := (s.drop num.toString.length).toString.trimAscii.toString
  let parts := num.toString.splitOn "."
  let whole ← (parts[0]?.getD "0").toNat?
  let fracDigits := (parts[1]?.getD "").toList.take 6
  let frac := fracDigits.foldl (fun a c => a * 10 + (c.toNat - '0'.toNat)) 0
  let scale := 10 ^ fracDigits.length
  -- sp per unit, as a fraction num/den of sp
  let (n, d) : Nat × Nat := match unit with
    | "" | "px" => (7227 * 65536, 9600)
    | "pt" => (7227 * 65536, 7200)
    | "bp" => (7227 * 65536, 7200)
    | "in" => (7227 * 65536, 100)
    | "cm" => (7227 * 65536, 254)
    | "mm" => (7227 * 65536, 2540)
    | _ => (0, 1)
  if n == 0 || whole > 100000 then none
  return ((whole * scale + frac) * n / (d * scale) : Nat)

/-- The value of an attribute in the first `<svg` tag of a text (bounded scan). -/
def svgAttr (txt : String) (name : String) : Option String := do
  let parts := txt.splitOn "<svg"
  let tag ← parts[1]?
  let tag := (tag.splitOn ">")[0]?.getD ""
  let afterName ← (tag.splitOn (" " ++ name ++ "=\""))[1]?
  (afterName.splitOn "\"")[0]?

/-- An SVG's natural size (see the module docstring). -/
def svgSize (b : ByteArray) : Option (Int × Int) := do
  let txt ← String.fromUTF8? b
  let txt := txt.take 65536 |>.toString
  match (svgAttr txt "width").bind svgLength, (svgAttr txt "height").bind svgLength with
  | some w, some h => return (w, h)
  | _, _ =>
    let vb ← svgAttr txt "viewBox"
    let ns := (vb.splitOn " ").filter (· ≠ "")
    let w ← (ns[2]?).bind svgLength
    let h ← (ns[3]?).bind svgLength
    return (w, h)

/-- The natural size of `n` pixels of a PNG without a resolution, as LuaLaTeX's graphics driver
gives it. The calculation has three steps:

1. LuaTeX's size: one big point for each pixel, rounded to the sp.
2. This size is changed into big points as a decimal (`\Gin@defaultbp`: times 0.99626, rounded
   down).
3. The decimal is read back in `bp`, as TeX reads a dimension. -/
def pngNatural (n : Nat) : Int :=
  let native := (2 * n * 7227 * 65536 + 7200) / 14400
  let x := native * 65291 / 65536
  scaleUnit (x / 65536) (x % 65536) 7227 7200

/-- The graphics package's `\Gscale@div`: the ratio `num / den` of two positive lengths, as a
length in sp (a factor of `ratio * 65536`). The calculation is the same as in the package. The
numerator is doubled (and a count is halved from 65536) until it reaches 8192 pt. Then the
numerator is divided by the denominator divided by that count. Both divisions are truncated.
The result is 0 if the denominator divided by the count is 0. -/
def gscaleDiv (num den : Int) : Int := Id.run do
  if num ≤ 0 || den ≤ 0 then return 0
  let mut d := num
  let mut c : Int := 65536
  for _ in [0:17] do
    if c < 2 || d ≥ 8192 * 65536 then break
    d := 2 * d
    c := c / 2
  let dii := den / c
  if dii == 0 then return 0
  return d / dii

/-- A length `v` scaled by a factor given as a length in sp (`f / 65536`), as TeX scans
`<factor>\dimen`. The result is the whole part times `v`, plus `v` times the fraction, rounded
down. -/
def scaleBy (f v : Int) : Int := (f / 65536) * v + v * (f % 65536) / 65536

/-- A positive decimal number of the source (digits with at most one point) as a factor in units
of 2⁻¹⁶, as TeX reads it before a dimension. `none` for other text, for 0 and for a number above
10000. -/
def decimalFactor (s : String) : Option Int := do
  let parts := s.splitOn "."
  let whole := parts[0]?.getD ""
  let frac := parts[1]?.getD ""
  let digits := whole ++ frac
  guard (parts.length ≤ 2 && !digits.isEmpty && digits.all Char.isDigit && whole.length ≤ 5)
  let w := (whole.toNat?).getD 0
  let f := roundDecimals (frac.toList.map fun c => c.toNat - '0'.toNat)
  let v : Int := w * 65536 + f
  guard (0 < v && v ≤ 10000 * 65536)
  return v

/-- `\includegraphics[keys]{path}` (see the module docstring). -/
def includeGraphics (at_ : Tok) : M Unit := do
  if !(← docSt).packages.any (fun p => p == "graphicx" || p == "graphics") then
    failAt at_ "Undefined control sequence \\includegraphics (load graphicx)"
  let keys ← readOptional?
  let path ← readWord at_
  if !safeImagePath path then failAt at_ s!"Image path not allowed: {path.take 80}"
  let (cfg, _) ← read
  let (id, href, nat) ← match (← docSt).images[path]? with
    | some (id, href, w, h) => pure (id, href, w, h)
    | none =>
      let some bytes := cfg.images path | failAt at_ s!"File '{path}' not found"
      if bytes.size > cfg.maxImage then failAt at_ s!"Image '{path}' too large"
      let total := (← docSt).imageBytes + bytes.size
      if total > cfg.maxImagesTotal then
        failAt at_ s!"Images too large: the document's images have more than \
          {cfg.maxImagesTotal} bytes"
      let (kind, nat) ← match pngSize bytes with
        | some (w, h) =>
          let bp := fun (n : Nat) => pngNatural n
          pure ("image/png", bp w, bp h)
        | none => match svgSize bytes with
          | some (w, h) => pure ("image/svg+xml", w, h)
          | none => failAt at_ s!"Image '{path}' is neither a PNG nor an SVG with a size"
      let id := s!"img{(← docSt).images.size + 1}"
      let href := s!"data:{kind};base64," ++ base64 bytes
      modifyDoc fun d => { d with images := d.images.insert path (id, href, nat.1, nat.2),
                                  imageBytes := total }
      pure (id, href, nat)
  let (nw, nh) := nat
  let mut w : Option Int := none
  let mut h : Option Int := none
  let mut scale : Option Int := none
  let mut keep := false
  for kv in ((keys.map tokText).getD "").splitOn "," do
    let kv := kv.trimAscii.toString
    if kv.isEmpty then continue
    match kv.splitOn "=" with
    | [k, v] =>
      let k := k.trimAscii.toString
      let v := v.trimAscii.toString
      if k == "width" || k == "height" then
        let saved := (← get).input
        modify fun s => { s with input := (textToks at_ v).reverse }
        let (d, _) ← readDimen at_
        modify fun s => { s with input := saved }
        if d ≤ 0 || d > 1073741823 then failAt at_ "Bad image size"
        if k == "width" then w := some d else h := some d
      else if k == "scale" then
        let some f := decimalFactor v | failAt at_ s!"Bad image scale '{v}'"
        scale := some f
      else if k == "keepaspectratio" && (v == "true" || v == "false") then keep := v == "true"
      else failAt at_ s!"Unknown graphics key '{k}'"
    | _ =>
      if kv != "keepaspectratio" then failAt at_ s!"Bad graphics option '{kv}'"
      keep := true
  let (fw, fh) := match w, h, scale with
    | some w, some h, _ =>
      if !keep then (w, h) else
      -- the smaller of the two factors, for both sides
      let f := min (gscaleDiv w nw) (gscaleDiv h nh)
      (scaleBy f nw, scaleBy f nh)
    -- graphicx scales the other side by the factor `\Gscale@div` gives, as a decimal
    | some w, none, _ => (w, scaleBy (gscaleDiv w nw) nh)
    | none, some h, _ => (scaleBy (gscaleDiv h nh) nw, h)
    | none, none, some f => (scaleBy f nw, scaleBy f nh)
    | none, none, none => (nw, nh)
  if fw > 1073741823 || fh > 1073741823 then failAt at_ "Image too large"
  let dl : DisplayList :=
    { width := ⟨fw⟩, height := ⟨fh⟩, depth := 0,
      items := #[.image id href 0 ⟨-fh⟩ ⟨fw⟩ ⟨fh⟩] }
  startParagraph
  push (.math fw fh 0 dl (Em.unit : Int))

end LeAnTeX.Text.Typeset
