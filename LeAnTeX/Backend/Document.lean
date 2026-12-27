/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Backend.Html
import LeAnTeX.Doc.Front
import LeAnTeX.Text.Output

/-!
# Documents in the back ends

A typeset document (`LeAnTeX.Doc.typesetDocument`) as pictures and pages:

* `pageDisplayList`: one page as a display list in sp from the top-left corner of the paper.
  It holds rules, formulas, images, the dotted leaders of the table of contents, and each box.
  Each item is placed as TeX places it when it ships out (`vlist_out`, `hlist_out`). The
  leaders are `\leaders` of a dot box `2 × 4.5 mu` wider than the dot. As LaTeX's
  `\@dottedtocline` sets them, they are aligned on the left edge of the line.
* `svgPages`: one SVG picture for each page, with the size of the paper.
* `svgCombined`: all pages in one picture, one below the other with a gap. Each page is on a
  white sheet with a thin border.
* `htmlPages`: an HTML page that holds each page as a sheet. Text is positioned runs in the web
  fonts, and formulas and rules are inline SVG, as the HTML back end sets a fragment. With
  `HtmlDocOptions.externalStyles`, the positions and sizes go into a generated style sheet
  (classes instead of `style` attributes). Thus the page can agree with a content policy
  without `'unsafe-inline'` styles. The default is inline styles in one self-contained file.
  The continuous "web" view is the same back end on a document typeset with
  `Settings.continuous` (one tall page, with floats where they are given).
-/

namespace LeAnTeX.Backend

open LeAnTeX.Text LeAnTeX.Doc

/-- A horizontal list with its leaders (glue of subtype 100) replaced by dots. Each leader keeps
its size under the glue setting of the box. The dot of the line font fills it, in boxes aligned
on the left edge `x0` of the list (the list starts at `cx`). The rest of the list keeps its glue
sizes: the result is the new list with each glue fixed at its size. -/
def expandLeaders (fonts : Array (FontInfo × Int)) (nodes : Array HNode) (g : GlueSet)
    (cx x0 : Int) : Array HNode := Id.run do
  if !nodes.any (fun n => match n with | .glue _ 100 => true | _ => false) then return nodes
  let fixed := Typeset.freezeGlue nodes g
  -- the font of the first glyph, for the dots
  let font := nodes.findSome? fun n => match n with
    | .glyph _ _ _ _ _ f => some f
    | _ => none
  let mut out := #[]
  let mut x := cx
  for h : i in [0:fixed.size] do
    let n := fixed[i]
    match nodes[i]?, n with
    | some (.glue _ 100), .glue gl _ =>
      match font.bind (fun f => (fonts[f]?).map (f, ·)) with
      | some (fi, (info, size)) =>
        let tf : TextFont := { info, size, index := fi }
        let dot := tf.shape #['.']
        let dw := listWidth dot
        let mu := size / 18
        let bw := dw + 9 * mu / 2 * 2
        if bw ≤ 0 then out := out.push n
        else
          let start := x0 + (x - x0 + bw - 1) / bw * bw
          let count := if x + gl.width ≥ start then (x + gl.width - start) / bw else 0
          let mut nodesOut : Array HNode := #[.kern (start - x) .explicit]
          for _ in [0:count.toNat] do
            nodesOut := nodesOut.push (.kern (9 * mu / 2) .explicit) ++ dot |>.push
              (.kern (9 * mu / 2) .explicit)
          nodesOut := nodesOut.push (.kern (x + gl.width - start - count * bw) .explicit)
          out := out ++ (if count > 0 then nodesOut else #[n])
      | none => out := out.push n
      x := x + gl.width
    | _, n =>
      out := out.push n
      x := x + n.width
  return out

/-- The items of a vertical list set with `g` whose top is at `(x, y)`, `fuel` levels deep. -/
def vItems (fonts : Array (FontInfo × Int)) (items : Array VNode) (g : GlueSet) (x y w : Int) :
    Nat → Array Item × Array Formula
  | 0 => (#[], #[])
  | fuel + 1 => Id.run do
    let tops := positions items g
    let mut acc : Array Item × Array Formula := (#[], #[])
    for h : i in [0:items.size] do
      let top := y + tops.getD i 0
      match items[i] with
      | .hbox _ bh _ s c gl =>
        let c' := expandLeaders fonts c gl (x + s) (x + s)
        let gl' := if c'.size != c.size then ({} : GlueSet) else gl
        acc := placeNodes fonts (listLevels c') c' gl' (x + s) (top + bh) 0 acc
      | .vbox bw _ _ s c gl =>
        let (its, fs) := vItems fonts c gl (x + s) top bw fuel
        let offset := acc.1.size
        let shifted := fs.map fun f => { f with start := offset + f.start, stop := offset + f.stop }
        acc := (acc.1 ++ its, acc.2 ++ shifted)
      | .rule rw rh rd =>
        acc := (acc.1.push (.rule ⟨x⟩ ⟨top⟩ ⟨rw.getD w⟩ ⟨rh + rd⟩ none none), acc.2)
      | _ => pure ()
    return acc

/-- One page as a display list (see the module docstring). Its width is the width of the paper,
its depth is the height of the paper, and one line holds all items. -/
def pageDisplayList (fonts : Array (FontInfo × Int)) (p : Page) : DisplayList :=
  let (items, forms) := vItems fonts p.body.content p.body.glue p.bodyX p.bodyY p.body.width
    (VNode.levels p.body.content)
  let (items, forms) := match p.foot with
    | some (.hbox _ _ _ _ c gl) =>
      placeNodes fonts (listLevels c) c gl p.footX p.footY 0 (items, forms)
    | _ => (items, forms)
  { width := ⟨p.width⟩, height := 0, depth := ⟨p.height⟩, items, formulas := forms,
    lines := #[{ start := 0, stop := items.size, width := ⟨p.width⟩, height := 0,
                 depth := ⟨p.height⟩ }] }

/-- Each page as an SVG picture. -/
def svgPages (fs : FontSet) (r : DocResult) (title : String := "") : Array String :=
  r.pages.map fun p =>
    svgDocument fs (pageDisplayList r.fonts p)
      { padding := 0, title := s!"{title} page {p.text}", desc := "Typeset by LeAnTeX" }

/-- The gap between pages in the combined views, in sp (18 pt). -/
def pageGap : Int := 18 * 65536

/-- All pages in one SVG picture, each on a white sheet with a thin border, one below the
other. -/
def svgCombined (fs : FontSet) (r : DocResult) (title : String := "") : String := Id.run do
  let w := r.pages.foldl (init := 0) fun m p => max m p.width
  let h := r.pages.foldl (init := 0) fun acc p => acc + p.height + pageGap
  let mut out := #[s!"<svg xmlns=\"http://www.w3.org/2000/svg\" \
    viewBox=\"0 0 {ptText w} {ptText (max 0 (h - pageGap))}\" width=\"{bpText w}pt\" \
    height=\"{bpText (max 0 (h - pageGap))}pt\">",
    s!"<title>{escape title}</title><desc>Typeset by LeAnTeX</desc>",
    -- every image once, however many pages use it
    imageDefs (r.pages.map (pageDisplayList r.fonts)) ({} : SvgOptions).imagePrefix]
  let mut y : Int := 0
  for h : k in [0:r.pages.size] do
    let p := r.pages[k]
    out := out.push s!"<rect x=\"0\" y=\"{ptText y}\" width=\"{ptText p.width}\" \
      height=\"{ptText p.height}\" fill=\"#fff\" stroke=\"#999\" stroke-width=\"0.5\"/>"
    let el := svgElement fs (pageDisplayList r.fonts p)
      { padding := 0, title := s!"page {p.text}", idPrefix := s!"p{k}g",
        writeImageDefs := false }
    out := out.push (el.replace "<svg xmlns=\"http://www.w3.org/2000/svg\""
      s!"<svg y=\"{ptText y}\" xmlns=\"http://www.w3.org/2000/svg\"")
    y := y + p.height + pageGap
  out := out.push "</svg>"
  return "\n".intercalate out.toList

/-- The warnings of a document and of the fonts that draw it: a character of a page, in text or in
a formula, that no font of `fs` has gets one warning. -/
def documentWarnings (fs : FontSet) (r : DocResult) : Array String :=
  r.warnings.filter (!Text.isMissingWarning ·) ++
    missingGlyphs fs (r.pages.map (pageDisplayList r.fonts))

/-- Options of the HTML views of a document. -/
structure HtmlDocOptions where
  /-- Where the page finds the fonts. -/
  fontUrl : String := "fonts/newcomputermodern"
  /-- The document's title. -/
  title : String := ""
  /-- Put positions and sizes into a generated style sheet instead of `style` attributes.
  `htmlPages` returns the sheet with the page, and the page links to it as `styleUrl`. -/
  externalStyles : Bool := false
  /-- Where the page finds the generated style sheet. -/
  styleUrl : String := "document.css"
  deriving Inhabited

/-- Render all pages with one shared index for repeated formulas and image definitions. -/
private def htmlPagesCore (run : Option (Sourced DocResult × String))
    (fs : FontSet) (r : DocResult) (o : HtmlDocOptions := {}) : String × String :=
  Id.run do
  let lists := r.pages.map (pageDisplayList r.fonts)
  let index : FormulaOriginIndex := match run with
    | some (doc, src) => formulaOriginIndex doc src lists
    | none => ⟨fun _ => .reconstructed⟩
  let mut body : Array String := #[]
  let mut sheets : Array String := #[]
  let mut extra : Array String := #[]
  for p in r.pages, dl in lists, k in [0:r.pages.size] do
    let opts : HtmlOptions :=
      { fontUrl := o.fontUrl, idPrefix := s!"ltx{k}", writeImageDefs := false,
        externalStyles := o.externalStyles }
    let (frag, fonts, rules) := htmlFragmentWithOrigins index.lookup fs dl opts
    extra := extra ++ rules
    sheets := sheets.push (htmlStyleSheet fonts opts)
    body := body.push s!"<section class=\"ltx-page\" aria-label=\"Page {escape p.text}\">\
      {frag}</section>"
  let base := ".ltx-page { background: #fff; color: #000; margin: 18pt auto; \
    box-shadow: 0 0 4pt #999; width: fit-content; }\n" ++ "\n".intercalate sheets.toList
  -- every image once for the whole page, however many sheets use it
  let defs := imageDefs lists ({} : HtmlOptions).imagePrefix
  if !defs.isEmpty then body := #[hiddenSvg defs] ++ body
  let bodyText := "\n".intercalate body.toList
  let extraText := "\n".intercalate extra.toList
  let head := if o.externalStyles then
      s!"<link rel=\"stylesheet\" href=\"{escape o.styleUrl}\">"
    else s!"<style>\n{base}\n</style>"
  let page := s!"<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n\
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n\
    <title>{escape o.title}</title>\n{head}\n</head>\n<body>\n{bodyText}\n</body>\n</html>\n"
  return (page, if o.externalStyles then base ++ "\n" ++ extraText ++ "\n" else "")

/-- Each page as a sheet of one HTML page. With `externalStyles`, also the generated style
sheet (if not, an empty string). -/
def htmlPages (fs : FontSet) (r : DocResult) (o : HtmlDocOptions := {}) : String × String :=
  htmlPagesCore none fs r o

/-- Render pages with exact TeX for unambiguous literal formulas. A source mismatch
disables literal attributes, preserving the same normalized alternatives as 'htmlPages'. -/
def htmlPagesWithSources (fs : FontSet) (doc : Sourced DocResult) (source : String)
    (o : HtmlDocOptions := {}) : String × String :=
  htmlPagesCore (some (doc, source)) fs doc.result o

end LeAnTeX.Backend
