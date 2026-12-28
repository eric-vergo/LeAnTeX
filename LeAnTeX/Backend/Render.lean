/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Backend.Html
import LeAnTeX.Backend.Setup
import LeAnTeX.Text.Output
import LeAnTeX.Doc.Front

/-!
# From source to SVG or HTML

`render` typesets LaTeX source with the text layer, or lays it out as one formula. Then it
writes the result with the SVG or the HTML back end. The title omits comments and private
definitions.

## Main definitions

* `RenderOptions`, `renderWithWarnings`, `render`.
* `readSource`: the text of a source file. If the file is too large to typeset, `readSource`
  refuses it and does not read it.
-/

namespace LeAnTeX.Backend

/-- What to render and how. -/
structure RenderOptions where
  /-- Write an HTML page instead of an SVG picture. -/
  html : Bool := false
  /-- Take the source as one formula in display mode instead of text. -/
  math : Bool := false
  /-- Where an HTML page finds the fonts. -/
  fontUrl : String := "fonts/newcomputermodern"
  /-- The size of the em of a formula, in sp, when `math` is `true` (ten points). -/
  mathEm : Int := 10 * 65536
  deriving Inhabited

/-- The source as SVG or HTML (see the module docstring) with the warnings, or the position and the
message of the error. With `math`, the position is the KaTeX position: a UTF-16 offset in the
source (`KError.position`). A character outside the Basic Multilingual Plane counts as two. Without
`math`, the position is a character offset. For an error inside a formula, it is the offset of the
start of the formula. -/
def renderWithWarnings (fonts : Fonts) (src : String) (opts : RenderOptions := {}) :
    Except (Nat × String) (String × Array String) := do
  let (dl, origin, warnings) ← if opts.math then
      let settings : LeAnTeX.Settings := { displayMode := true }
      let (layout, tree) := LeAnTeX.layoutWithTree src settings
      match layout.result with
      | .ok b =>
        let dl := DisplayList.ofBox b { fallbackAdvance := fonts.set.fallbackAdvance }
        pure ({ dl with formulas := #[⟨0, dl.items.size, 0, 0, dl.width, dl.height, dl.depth,
          MathAlternative.spelling src settings (tree.getD #[]), true⟩] },
          fun (_ : Formula) => FormulaOrigin.literal src, #[])
      | .error (.katex e) => throw (((e.position.map (·.1)).getD 0), e.message)
      | .error (.unsupported w) => throw (0, s!"unsupported: {w}")
    else if opts.html then
      match Text.typesetWithSources src fonts.resolver with
      | .ok run =>
        let dl := run.result.toDisplayList
        pure (dl, (formulaOriginIndex run src #[dl]).lookup, run.result.warnings)
      | .error e => throw (e.pos, e.message)
    else
      match Text.typeset src fonts.resolver with
      | .ok d =>
        pure (d.toDisplayList, fun (_ : Formula) => FormulaOrigin.reconstructed, d.warnings)
      | .error e => throw (e.pos, e.message)
  let visible := if opts.math then visibleTeX src else fragmentTitle? src
  let title := (visible.getD "Typeset fragment").trimAscii.toString
  let warnings := warnings.filter (!Text.isMissingWarning ·) ++ missingGlyphs fonts.set #[dl]
  if opts.html then
    let em := if opts.math then opts.mathEm else 10 * 65536
    return (htmlDocumentWithOrigins origin fonts.set dl { em, fontUrl := opts.fontUrl, title },
      warnings)
  else
    let em := if opts.math then opts.mathEm else 10 * 65536
    return (svgDocument fonts.set dl { em, title }, warnings)

/-- The source as SVG or HTML, without the warnings (`renderWithWarnings`). -/
def render (fonts : Fonts) (src : String) (opts : RenderOptions := {}) :
    Except (Nat × String) String :=
  (·.1) <$> renderWithWarnings fonts src opts

/-- The text of a source file, or the reason that it is not read. `readSource` refuses a file
before it reads it if the file has more bytes than `Settings.maxSource` characters can have
(four bytes each). Thus a program that gets a file from a stranger holds no more of it than the
typesetter will take. -/
def readSource (path : System.FilePath) (cfg : Text.Settings := {}) :
    IO (Except String String) := do
  let size := (← path.metadata).byteSize.toNat
  if size > 4 * cfg.maxSource then
    return .error s!"source too long: {size} bytes, more than {4 * cfg.maxSource}"
  return .ok (← IO.FS.readFile path)

end LeAnTeX.Backend
