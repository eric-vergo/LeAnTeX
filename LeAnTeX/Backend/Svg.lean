/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Backend.Escape
import LeAnTeX.Backend.Fonts

/-!
# The SVG back end

A display list (a paragraph of the text layer, a formula, or both) as an SVG picture that uses
nothing else. Each glyph is drawn as its outline, read from the font with `LeAnTeX.OpenType`.
Thus the picture refers to no font file and looks the same everywhere.

* **Units.** One SVG user unit is one TeX point. `width` and `height` are in CSS `pt` (1/72
  inch, which is 72.27/72 of a TeX point), thus the picture has the TeX size. The em of a
  display list is `SvgOptions.em` scaled points. By default this is ten points, the em of the
  text layer. A formula laid out alone can have its own size. The picture has the width of the
  list and its padding; a list with a width below 0 (a label of negative natural width) gives
  a picture of the width of the padding. No size of the picture is below 0.
* **Glyphs.** Each glyph that is used is defined one time, in `<defs>`, as a `<path>` in the
  units of its font (`y` down). It is drawn with `<use>` and a transformation. The
  transformation scales the glyph to its size, places its origin, and slants it (`Face.slant`)
  or mirrors it (`DisplayList.mirrored`). The shadow copies of `\pmb` are offset by
  (0.02 em, 0.01 em) of their size. A character that no font of the `FontSet` has, and a glyph
  whose outline cannot be read, are drawn as the missing-glyph box (`notdefPath`). This box is
  defined one time, like a glyph. Thus a missing character is visible and never dropped.
* **Rules** are `<rect>`s. **Paths** are nested `<svg>` elements with the `viewBox` and
  `preserveAspectRatio` of the item. These elements clip to their rectangle, as the paths of
  the display list are drawn. When an item has its own clip rectangle, that clip is one more
  nested `<svg>`.
* **Lines.** Each line is placed at its `Line.x` and `Line.y` (the lines of the text layer).
  The lines of a formula broken with `\\` have no position. They are stacked with their height
  and depth and a gap of a fifth of an em.
* **Color.** If the color of an item is a color that CSS can read (`cssColor?`), it is the
  `fill` of the item. Other items take the color of the picture (`SvgOptions.color`, or if
  there is none, the SVG default, black).
* **Accessibility.** The picture has `role="img"`, a `<title>` (`SvgOptions.title`: the source
  text by default) and a `<desc>`.
* **Untrusted input.** Each string from TeX source or from the display list is escaped
  (`escape`). Colors are checked. The bytes are a function of the display list, the fonts and
  the options, and are the same on every machine.

`LeAnTeX.Backend.Proofs` proves that each glyph that the picture draws has its definition in
the picture (`exists_def_of_mem_picture_body`).

## Main definitions

* `SvgOptions`, `SvgUse`, `SvgPicture`.
* `picture`: the parts of the picture as values.
* `svgElement`, `svgDocument`: as an `<svg>` element and as a file.
* `glyphPathData`: a glyph outline as SVG path data.
-/

namespace LeAnTeX.Backend

open LeAnTeX.OpenType

/-- How a display list is drawn as SVG. -/
structure SvgOptions where
  /-- The length of the em of the display list, in sp (ten points). -/
  em : Int := 10 * 65536
  /-- The margin around the box of the display list, in sp. -/
  padding : Int := 2 * 65536
  /-- The accessible name of the picture, `<title>` (usually the source text). -/
  title : String := ""
  /-- The description of the picture, `<desc>`. -/
  desc : String := "Typeset by LeAnTeX"
  /-- The color of material without its own color. `none` keeps the SVG default. -/
  color : Option String := none
  /-- The prefix of the ids of the glyph definitions, for pictures that share a page. -/
  idPrefix : String := "g"
  /-- The prefix of the ids of the images (`imageDefs`). Pictures that share a page use the same
  prefix. Thus an image that more than one of them uses is written one time. -/
  imagePrefix : String := "leantex-"
  /-- `true` if the element writes the definitions of the images that it uses. It is `false`
  when the page writes them one time for all its pictures (`imageDefs`). -/
  writeImageDefs : Bool := true
  deriving Inhabited

/-- A drawn glyph: the id of its definition, its transformation (`a b c d e f` of the SVG
`matrix`) and its color. -/
structure SvgUse where
  /-- The id of the definition of the glyph. -/
  ref : String
  /-- The six numbers of the transformation, as text. -/
  matrix : String
  /-- The `fill`, if there is one. -/
  fill : Option String
  deriving Inhabited, BEq

/-- The parts of a picture:

* its box (in sp: left, top, width, height)
* the glyph definitions (id and path data)
* the body, in painting order: drawn glyphs (`Sum.inl`) and other elements, as text
  (`Sum.inr`). -/
structure SvgPicture where
  /-- The left edge of the box, in sp. -/
  left : Int
  /-- The top edge of the box, in sp. -/
  top : Int
  /-- The width, in sp. -/
  width : Int
  /-- The height, in sp. -/
  height : Int
  /-- The glyph definitions: ids and path data. -/
  defs : Array (String × String)
  /-- The body. -/
  body : Array (SvgUse ⊕ String)
  deriving Inhabited

/-- A number of 1/65536 font units in font units with at most two decimals. -/
private def fu (v : Int) : String := fixed v 65536 2

/-- A glyph outline (in 1/65536 font units, `y` up) as SVG path data in font units with `y`
down. -/
def glyphPathData (p : Path Int) : String := Id.run do
  let pt := fun (q : Point Int) => s!"{fu q.x} {fu (-q.y)}"
  let mut out : Array String := #[]
  for c in p.cmds do
    out := out.push <| match c with
      | .move q => "M" ++ pt q
      | .line q => "L" ++ pt q
      | .quad a q => s!"Q{pt a} {pt q}"
      | .cubic a b q => s!"C{pt a} {pt b} {pt q}"
      | .close => "Z"
  return String.join out.toList

/-- The position of the origin of each line, in sp, with the lines themselves. The display list
has an em of `em` sp (see the module docstring). If the list has no lines, the result has one
line that covers all items. -/
def linePlacement (dl : DisplayList) (em : Int) : Array (LeAnTeX.Line × Int × Int) := Id.run do
  let lines := if dl.lines.isEmpty then
      #[{ start := 0, stop := dl.items.size, width := dl.width, height := dl.height,
          depth := dl.depth }]
    else dl.lines
  let stacked := lines.size > 1 && lines.all fun l => l.x.raw == 0 && l.y.raw == 0
  let mut out := #[]
  let mut y : Int := 0
  for h : i in [0:lines.size] do
    let l := lines[i]
    if stacked then
      if i > 0 then
        y := y + (lines[i - 1]?.map fun p => spOf em p.depth).getD 0 + spOf em l.height +
          em / 5
      out := out.push (l, 0, y)
    else out := out.push (l, spOf em l.x, spOf em l.y)
  return out

/-- Whether item `i` is drawn mirrored. -/
private def mirroredAt (dl : DisplayList) (i : Nat) : Bool :=
  dl.mirrored.any fun (a, b) => a ≤ i && i < b

/-- An attribute ` name="value"` with the value escaped. -/
private def attr (name value : String) : String := s!" {name}=\"{escape value}\""

/-- An attribute whose value is written unescaped if it has only characters that need no escape.
These are ASCII letters, digits and `+ / = : ; , . -`, as a `data:` URL in base64 has.
Otherwise the value is escaped. The text equals `attr` in both cases. No escaped copy of a
large value (many megabytes) is built. -/
private def plainAttr (name value : String) : String :=
  let plain := value.foldl (init := true) fun ok (c : Char) =>
    ok && ((c.isAlphanum && c.toNat < 128) || "+/=:;,.-".contains c)
  if plain then
    s!" {name}=\"{value}\""
  else attr name value

/-- The `fill` attribute of an item's colour, if CSS can read it. -/
private def fillAttr (c : Option String) : String :=
  match c.bind cssColor? with
  | some c => attr "fill" c
  | none => ""

/-- `true` if a body element can be written next to `defs`: a glyph whose definition is in
`defs`, or any other element. -/
def keepElement (defs : Array (String × String)) : SvgUse ⊕ String → Bool
  | .inl u => (defs.map (·.1)).contains u.ref
  | .inr _ => true

/-- A picture from its box (left, top, width, height), its glyph definitions and its body. The
glyphs without a definition are dropped from the body (`keepElement`). -/
def SvgPicture.ofParts (box : Int × Int × Int × Int) (defs : Array (String × String))
    (body : Array (SvgUse ⊕ String)) : SvgPicture :=
  { left := box.1, top := box.2.1, width := box.2.2.1, height := box.2.2.2, defs,
    body := body.filter (keepElement defs) }

/-- The id of the missing-glyph box of a picture. -/
def notdefId (opts : SvgOptions) : String := cssIdent opts.idPrefix ++ "notdef"

/-- The missing-glyph box, in units of a 1000-unit em with `y` down. It is an outlined
rectangle, 500 wide and 700 high, on the baseline. It is drawn where a character has no glyph
in any font, or where the outline of a glyph cannot be read. Thus a missing character is
visible, and it is never silently left out. -/
def notdefPath : String :=
  "M50 0V-700H550V0ZM110 -60H490V-640H110Z"

/-- The parts of the picture of a display list drawn with the fonts of `fs` (see the module
docstring). These are its box, its glyph definitions and its body before
`SvgPicture.ofParts`. -/
def pictureParts (fs : FontSet) (dl : DisplayList) (opts : SvgOptions) :
    (Int × Int × Int × Int) × Array (String × String) × Array (SvgUse ⊕ String) := Id.run do
  let em := opts.em
  let sp := spOf em
  let placed := linePlacement dl em
  -- the glyphs used, in order of first use, each with its id
  let mut index : Std.HashMap GlyphRef String := {}
  let mut order : Array GlyphRef := #[]
  let mut fontIds : Std.HashMap String Nat := {}
  let mut body : Array (SvgUse ⊕ String) := #[]
  let mut bottom : Int := 0
  for (line, lx, ly) in placed do
    bottom := max bottom (ly + sp line.depth)
    for i in [line.start:line.stop] do
      let some it := dl.items[i]? | continue
      match it with
      | .glyph face c x y size _ shadow col _ =>
        let glyphs := fs.drawn face c
        let s := sp size
        if glyphs.isEmpty then
          -- a character no font has: the missing-glyph box, never nothing
          let k := fixed s (65536 * 1000) 6
          let m := s!"{k} 0 0 {k} {ptText (lx + sp x)} {ptText (ly + sp y)}"
          body := body.push (.inl { ref := notdefId opts, matrix := m, fill := col })
        for (r, pl) in glyphs do
          let id ← match index[r]? with
            | some id => pure id
            | none =>
              let fi := (fontIds[r.font]?).getD fontIds.size
              fontIds := fontIds.insert r.font fi
              let id := s!"{cssIdent opts.idPrefix}{fi}-{r.glyph}"
              index := index.insert r id
              order := order.push r
              pure id
          let upem : Int := ((fs.fonts[r.font]?).map (·.unitsPerEm)).getD 1000
          let (dx, dy) := if shadow then (Em.roundDiv (s * 2) 100, Em.roundDiv s 100) else (0, 0)
          let mirrored := mirroredAt dl i
          let across := Em.roundDiv (pl.dx * s) (65536 * upem)
          let dx := dx + (if mirrored then -across else across)
          let dy := dy - Em.roundDiv (pl.dy * s) (65536 * upem)
          let kx := fixed (s * pl.xScale) (65536 * upem * 1000000) 6
          let ky := fixed (s * pl.yScale) (65536 * upem * 1000000) 6
          let a := if mirrored then "-" ++ kx else kx
          let c := fixed (-(face.slant * s)) (1000 * 65536 * upem) 6
          let m := s!"{a} 0 {c} {ky} {ptText (lx + sp x + dx)} {ptText (ly + sp y + dy)}"
          body := body.push (.inl { ref := id, matrix := m, fill := col })
      | .rule x y w h col _ =>
        -- TeX draws nothing for a rule without a positive size, and SVG permits no negative one
        if sp w ≤ 0 || sp h ≤ 0 then continue
        body := body.push (.inr s!"<rect{attr "x" (ptText (lx + sp x))}\
          {attr "y" (ptText (ly + sp y))}{attr "width" (ptText (sp w))}\
          {attr "height" (ptText (sp h))}{fillAttr col}/>")
      | .path data vb par x y w h clip col _ =>
        if sp w ≤ 0 || sp h ≤ 0 then continue
        let (px, py) := (lx + sp x, ly + sp y)
        let inner := fun (ox oy : Int) =>
          s!"<svg{attr "x" (ptText (px - ox))}{attr "y" (ptText (py - oy))}\
            {attr "width" (ptText (sp w))}{attr "height" (ptText (sp h))}{attr "viewBox" vb}\
            {if par.trimAscii.isEmpty then "" else attr "preserveAspectRatio" par}>\
            <path{attr "d" data}/></svg>"
        let el := match clip with
          | some (cx, cy, cw, ch) =>
            s!"<svg{attr "x" (ptText (lx + sp cx))}{attr "y" (ptText (ly + sp cy))}\
              {attr "width" (ptText (sp cw))}{attr "height" (ptText (sp ch))}>\
              {inner (lx + sp cx) (ly + sp cy)}</svg>"
          | none => inner 0 0
        let el := if mirroredAt dl i then
            s!"<g{attr "transform" s!"matrix(-1 0 0 1 {ptText (2 * px + sp w)} 0)"}>{el}</g>"
          else el
        let el := match col.bind cssColor? with
          | some c => s!"<g{attr "fill" c}>{el}</g>"
          | none => el
        body := body.push (.inr el)
      | .image id _ x y w h =>
        let m := s!"matrix({ptText (sp w)} 0 0 {ptText (sp h)} {ptText (lx + sp x)} \
          {ptText (ly + sp y)})"
        body := body.push (.inr s!"<use{attr "xlink:href" ("#" ++ cssIdent opts.imagePrefix ++ id)}\
          {attr "transform" m}/>")
  -- the definitions of the glyphs that have outlines
  let mut defs : Array (String × String) := #[]
  let mut broken : Std.HashSet String := {}
  for r in order do
    let some f := fs.fonts[r.font]? | continue
    let some id := index[r]? | continue
    match f.outline r.glyph with
    | .ok p => if p.cmds.size > 0 then defs := defs.push (id, glyphPathData p)
    | .error _ => broken := broken.insert id
  -- a glyph whose outline cannot be read is drawn as the missing-glyph box too
  body := body.map fun
    | .inl u => if broken.contains u.ref then .inl { u with ref := notdefId opts } else .inl u
    | e => e
  if body.any (fun | .inl u => u.ref == notdefId opts | _ => false) then
    defs := defs.push (notdefId opts, notdefPath)
  let pad := opts.padding
  let top := -(sp dl.height) - pad
  -- a list can have a width or a height below 0 (a label of negative natural width); the
  -- picture then has the size 0 in that direction, and never a negative size
  return ((-pad, top, max 0 (sp dl.width) + 2 * pad, max 0 (bottom - top + pad)), defs, body)

/-- The picture of a display list drawn with the fonts of `fs` (see the module docstring). Only
glyphs with a definition are drawn. -/
def picture (fs : FontSet) (dl : DisplayList) (opts : SvgOptions := {}) : SvgPicture :=
  let (box, defs, body) := pictureParts fs dl opts
  SvgPicture.ofParts box defs body

/-- The definitions of the images that the display lists use, each one time (by its id). They
are a `<defs>` element of unit-size `<image>`s that `<use>` scales into place. The result is
empty if there are no images. -/
def imageDefs (dls : Array DisplayList) (imagePrefix : String := "leantex-") : String :=
  Id.run do
  let mut seen : Std.HashSet String := {}
  let mut out : Array String := #[]
  for dl in dls do
    for it in dl.items do
      if let .image id href .. := it then
        if !seen.contains id then
          seen := seen.insert id
          out := out.push s!"<image{attr "id" (imagePrefix ++ id)} width=\"1\" height=\"1\" \
            preserveAspectRatio=\"none\"{plainAttr "href" href}/>"
  return if out.isEmpty then "" else "<defs>" ++ String.join out.toList ++ "</defs>"

/-- The picture as an `<svg>` element. For a page that holds more than one picture, give each
picture its own `SvgOptions.idPrefix`. -/
def svgElement (fs : FontSet) (dl : DisplayList) (opts : SvgOptions := {}) : String := Id.run do
  let p := picture fs dl opts
  let mut out : Array String := #[]
  out := out.push s!"<svg xmlns=\"http://www.w3.org/2000/svg\" \
    xmlns:xlink=\"http://www.w3.org/1999/xlink\"{attr "width" (bpText p.width ++ "pt")}\
    {attr "height" (bpText p.height ++ "pt")}\
    {attr "viewBox" s!"{ptText p.left} {ptText p.top} {ptText p.width} {ptText p.height}"}\
    {match opts.color.bind cssColor? with | some c => attr "fill" c | none => ""} role=\"img\">"
  out := out.push s!"<title>{escape opts.title}</title><desc>{escape opts.desc}</desc>"
  if !p.defs.isEmpty then
    out := out.push "<defs>"
    for (id, d) in p.defs do out := out.push s!"<path{attr "id" id}{attr "d" d}/>"
    out := out.push "</defs>"
  if opts.writeImageDefs then
    let d := imageDefs #[dl] (cssIdent opts.imagePrefix)
    if !d.isEmpty then out := out.push d
  for e in p.body do
    out := out.push <| match e with
      | .inl u => s!"<use{attr "xlink:href" ("#" ++ u.ref)}\
          {attr "transform" s!"matrix({u.matrix})"}{fillAttr u.fill}/>"
      | .inr s => s
  out := out.push "</svg>"
  return "\n".intercalate out.toList

/-- The picture as an SVG file: an XML declaration and the element. -/
def svgDocument (fs : FontSet) (dl : DisplayList) (opts : SvgOptions := {}) : String :=
  "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" ++ svgElement fs dl opts ++ "\n"

end LeAnTeX.Backend
