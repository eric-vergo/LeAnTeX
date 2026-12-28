/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Doc.Environments
import LeAnTeX.Doc.Output

/-!
# The front end and documents

The dispatcher of the front end and its two entry points. For every token, the dispatcher
tries the macros first, then the commands of the document layer, then the commands of the text
layer. The entry points are:

* `typeset`: a fragment of LaTeX (with no `\documentclass`) to a `Document` of lines, as the
  text layer always did.
* `typesetDocument`: a whole LaTeX document (`\documentclass{article}` … `\end{document}`) to
  pages. The front end runs until the labels, the uses of the page counter and the table of
  contents do not change, at most `maxPasses` times. If they still change in the last pass, the
  result says so (`DocResult.stable` and a warning). These passes are LaTeX's repeated runs,
  without files: each pass gets the answers of the previous pass. Each pass builds the pages with
  TeX's page builder and LaTeX's output routine (`LeAnTeX.Doc.PageBuilder`,
  `LeAnTeX.Doc.Output`).

## Main definitions

* `typeset`, `typesetDocument`, `DocResult`.
-/

namespace LeAnTeX.Text

/-- A formula body in the original input. Offsets count Unicode characters from zero and
exclude the opening and closing delimiters. A token spelling can differ from the excerpt. -/
structure FormulaSpan where
  /-- First character of the body. -/
  start : Nat
  /-- First character after the body. -/
  stop : Nat
  /-- The spelling used by the layout engine. -/
  normalized : String
  /-- Whether the math is displayed. -/
  display : Bool
  /-- A user control occurs in the body or a definition can shadow a built-in alias. -/
  custom : Bool

/-- The result and the direct formula spans observed in the same run. Keep this value local.
The input can contain comments or definitions that are absent from the printed document. -/
structure Sourced (α : Type) where
  private mk ::
  /-- The normal typesetter result. -/
  result : α
  /-- In execution order, including repeated visits. -/
  spans : Array FormulaSpan
  /-- Names introduced by macro definitions. Their expansion can depend on local scope. -/
  masked : Std.HashSet String
  private original : String

/-- Recover exact formula bodies locally, including comments. A different revision of the
source cannot be paired with these offsets. -/
def Sourced.excerpts? {α : Type} (s : Sourced α) (src : String) : Option (Array String) :=
  if s.original != src then none else
    let cs := src.toList.toArray
    some (s.spans.map fun f => String.ofList (cs.extract f.start f.stop).toList)

namespace Typeset

open LeAnTeX.Doc

/-- Executes a control sequence: a macro, then the commands of the document layer, then the
commands of the text layer. -/
def command (t : Tok) (name : String) : M Unit := do
  let v ← vars
  if let some m := v.macros[name]? then expandMacro t m; return
  if ← docCommand t name then return
  if name == "def" || name == "renewcommand" then
    -- a new `\thepage` is also the text of the feet
    let before := (← vars).pageFormat
    textCommand t name
    notePageFormat before
    return
  let basic := (fontDecl name v.key).isSome || (textFontCommand name).isSome ||
    isIntParam name || isGlueParam name || isDimenParam name || basicNames.contains name ||
    (textSymbol? name).isSome
  if basic then textCommand t name
  else undefinedName t s!"Undefined control sequence \\{name}"

/-- Executes one token. -/
def step (t : Tok) : M Unit :=
  match t with
  | .cs name _ => command t name
  | .char c cat _ =>
    match cat with
    | 1 => beginGroup t
    | 2 => closeGroup t
    | 3 => do
      match ← next? with
      | some u@(.char '$' 3 _) =>
        let _ := u
        let (src, here) ← takeQedHere (← readFormula t (·.isChar '$' 3) true)
        displayFormula t src (after := ← if here then qedInFormula else pure #[])
      | some u =>
        unread #[u]
        startParagraph
        let (src, here) ← takeQedHere (← readFormula t (·.isChar '$' 3) false)
        inlineFormula t src
        if here then for n in ← qedInFormula do push n
      | none => failAt t "Missing $ inserted (formula not closed)"
    | 10 => addSpace
    | 13 => do
      startParagraph
      push (.penalty 10000)
      addSpace (some 1000)
    | 4 => alignTab t
    | 6 => failAt t "You can't use the macro parameter character # here"
    | 7 | 8 => failAt t s!"Missing $ inserted ({c} is for formulas)"
    | _ => do
      if (← docSt).documentMode && !(← docSt).inDocument then
        if !c.isWhitespace then failAt t "Missing \\begin{document}"
      else addChar c
  | .param _ => fail "internal: a parameter outside a macro body"

/-- Match the tokens consumed by a formula to a contiguous interval in the original stream.
Synthetic tokens and command expansions can change the input stack size, so also check the
position of the opener. Only simple equation environments have a single unmodified body. -/
private def formulaSpan? (ts : Array Tok) (t : Tok) (before after : Nat)
    (macros : Std.HashMap String Macro) (extra : Array (String × String)) :
    Option FormulaSpan := do
  guard (before ≤ ts.size && before ≥ after + 2)
  let i := ts.size - before
  guard (ts[i]? == some t)
  let mut j := ts.size - after - 1
  if ts[j]?.any Tok.isSpace then j := j - 1
  let mut a := i + 1
  let mut start := t.pos + 2
  let mut display := false
  if t.isChar '$' 3 then
    guard (ts[j]?.any (·.isChar '$' 3))
    if ts[a]?.any (·.isChar '$' 3) then
      display := true
      a := a + 1
      j := j - 1
      guard (ts[j]?.any (·.isChar '$' 3))
    else start := t.pos + 1
  else if t.isCs "[" || t.isCs "(" then
    display := t.isCs "["
    guard (ts[j]?.any (·.isCs (if display then "]" else ")")))
  else if t.isCs "begin" then
    let name ← ["equation", "equation*", "displaymath"].find? fun n =>
      tokText (ts.extract a (a + n.length + 2)) == "{" ++ n ++ "}"
    a := a + name.length + 2
    let brace ← ts[a - 1]?
    start := brace.pos + 1
    j := j - name.length - 2
    guard (ts[j]?.any (·.isCs "end") &&
      tokText (ts.extract (j + 1) (j + name.length + 3)) == "{" ++ name ++ "}")
    display := true
  else failure
  let close ← ts[j]?
  guard (a ≤ j && start ≤ close.pos)
  let body := ts.extract a j
  let normalized := tokText body
  let custom := extra.any (fun m => !m.1.startsWith "\\") ||
    (!MathAlternative.inert normalized &&
      (macros.toArray.any (fun m => MathAlternative.shadowsControl ("\\" ++ m.1)) ||
       extra.any (fun m => MathAlternative.shadowsControl m.1) || body.any fun
         | .cs n _ => macros.contains n || extra.any (·.1 == "\\" ++ n)
         | _ => false))
  return ⟨start, close.pos, normalized, display, custom⟩

/-- The first control sequence after a macro definition command is the defined name. -/
private def definedName? (input : Array Tok) : Option String := Id.run do
  for i in [0:input.size] do
    if let some (.cs name _) := input[input.size - i - 1]? then return some name
  return none

/-- The error of a source with undefined names, which takes the place of any later error `e`. It
is the message and position of the first of the names `names`, and it lists the others. With no
undefined name, it is `e`. -/
private def afterUndefined (names : Array (String × Nat)) (e : TypesetError) : TypesetError :=
  match names[0]? with
  | none => e
  | some (msg, pos) =>
    let others := (names.extract 1 names.size).toList.map fun (m, p) => s!"{m} at character {p}"
    if others.isEmpty then { message := msg, pos }
    else { message := s!"{msg} (also: {"; ".intercalate others})", pos }

/-- The undefined names up to now. It is not inlined, so its caller holds the names only and not the
document state. -/
@[noinline] private def undefinedNamesNow : M (Array (String × Nat)) :=
  return (← docSt).undefinedNames

/-- Executes a token (`step`). An error becomes the error of the undefined names before it. The
handler gets those names only: with the whole state in it, each list of the state would have two
owners, and every token would copy the lists that it changes. -/
private def stepOrUndefined (t : Tok) : M Unit := do
  let names ← undefinedNamesNow
  fun env st => match step t env st with
    | .ok r => .ok r
    | .error e => .error (afterUndefined names e)

/-- Information from one pass. Retain no macro bodies. -/
private structure Trace where
  spans : Array FormulaSpan
  masked : Std.HashSet String

/-- Execute the input, optionally tracking the matching tokens of the original source. -/
private def processCore (tokens : Array Tok) : M Trace := do
  let mut spans := #[]
  let (cfg, _) ← read
  let mut masked : Std.HashSet String := {}
  if !tokens.isEmpty then
    for (name, _) in cfg.math.macros do
      masked := masked.insert (name.dropPrefix "\\").toString
    for (name, _) in (← vars).macros do masked := masked.insert name
  let fuel := (← get).input.size + cfg.maxTokens + 2
  for _ in [0:fuel] do
    match ← next? with
    | none => break
    | some t =>
      if !tokens.isEmpty && (t.isCs "def" || t.isCs "newcommand" ||
          t.isCs "renewcommand" || t.isCs "providecommand") then
        let name? := definedName? (← get).input
        stepOrUndefined t
        if let some name := name? then
          masked := masked.insert name
      else if tokens.isEmpty || !(t.isChar '$' 3 || t.isCs "[" || t.isCs "(" || t.isCs "begin") then
        stepOrUndefined t
      else
        let before := (← get).input.size + 1
        let macros := (← vars).macros
        stepOrUndefined t
        let after := (← get).input.size
        if let some span := formulaSpan? tokens t before after macros cfg.math.macros then
          spans := spans.push span
  let names := (← docSt).undefinedNames
  if !names.isEmpty then throw (afterUndefined names { message := "" })
  if !(← get).input.isEmpty then fail "internal: the token budget ran out"
  if !(← get).boxes.isEmpty then fail "Missing } inserted (a box is not closed)"
  if !(← get).nest.isEmpty then fail "Missing } inserted (a footnote or float is not closed)"
  endParagraph
  if (← get).groups.size > 1 then fail "Missing } inserted (a group is not closed)"
  let d ← docSt
  if d.documentMode then
    if !d.inDocument then fail "Missing \\begin{document}"
    if !d.ended then fail "Missing \\end{document}"
  return ⟨spans, masked⟩

/-- Reads and executes every token, then ends the last paragraph. -/
def process : M Unit := discard (processCore #[])

end Typeset

open Typeset in
/-- Typeset a fragment with optional collection of direct formula spans. -/
private def typesetCore (collect : Bool) (src : String) (resolve : FontResolver)
    (cfg : Settings := {}) (init : Vars := {}) : Except TypesetError (Sourced Document) := do
  if src.length > cfg.maxSource then
    throw { message := s!"source too long: more than {cfg.maxSource} characters" }
  let ts := tokenize src
  let st : St := { input := ts.reverse, groups := #[init] }
  let (trace, s) ← ((processCore (if collect then ts else #[])).run (cfg, resolve)).run st
  return ⟨{ fonts := s.fonts, lines := s.lines, width := s.width,
            warnings := s.warnings ++ (fallbackWarning s.mathFallbacks).toArray
            paragraphs := s.paragraphs, mathFallbacks := s.mathFallbacks },
          trace.spans, trace.masked, src⟩

open Typeset in
/-- Typesets LaTeX source (see the module docstring of `LeAnTeX.Text.Typeset`). The result has
the lines of its paragraphs and formulas with their positions, and the fonts that `resolve`
names. `init` holds the starting parameters (by default, LaTeX's ten-point article class). The
result is an error if the front end does not understand the source, or if the source goes past
a cap of `cfg`. -/
def typeset (src : String) (resolve : FontResolver) (cfg : Settings := {})
    (init : Vars := {}) : Except TypesetError Document :=
  (typesetCore false src resolve cfg init).map Sourced.result

open Typeset in
/-- Typeset a fragment and record the direct formula bodies for a source-aware export. -/
def typesetWithSources (src : String) (resolve : FontResolver) (cfg : Settings := {})
    (init : Vars := {}) : Except TypesetError (Sourced Document) :=
  typesetCore true src resolve cfg init

end LeAnTeX.Text

namespace LeAnTeX.Doc

open LeAnTeX.Text LeAnTeX.Text.Typeset

/-- A typeset document. It has:

* its pages, and if the references on them are final
* the fonts that the glyphs index
* the labels (key, text, page)
* the table of contents (level, number, title as source text, page)
* the counter steps (counter and printed value)
* the passes that the front end ran
* the warnings, which include undefined references. -/
structure DocResult where
  /-- The pages. -/
  pages : Array Page
  /-- `true` if the last pass gave the references and contents that it was given. If not, the
  passes ran out, some numbers can be wrong, and the warnings say so. -/
  stable : Bool := true
  /-- The fonts, as glyph nodes index them. -/
  fonts : Array (FontInfo × Int)
  /-- The labels: key, text, page. -/
  labels : Array (String × String × String)
  /-- The table of contents: level, number, title, page. -/
  toc : Array (Nat × String × String × String)
  /-- The counter steps. -/
  steps : Array (String × String)
  /-- The passes the front end ran. -/
  passes : Nat
  /-- Warnings. -/
  warnings : Array String
  /-- With `Text.Settings.probes`, explicit `\leantexprobe` records and the glyph boxes of
  displayed TeX formulas (`MATH`), in order. -/
  probes : Array String := #[]
  /-- The formulas that the TeX-rule layout refused, although its fonts were present. The
  KaTeX-compatible layout set these formulas instead. Each entry has the offset in the source
  and the reason. The entries are from the last pass, and the warnings also count them. -/
  mathFallbacks : Array (Nat × String) := #[]
  deriving Inhabited

/-- `true` for a page number that is only the number in a style, as the class and `\pagenumbering`
define it. -/
def isPlainFormat (format : Array Tok) : Bool :=
  match (format[0]? : Option Tok) with
  | some (.cs style _) => (NumberStyle.ofName? style).isSome &&
      tokText (format.extract 1 format.size) == "{page}"
  | _ => false

/-- The pages of a pass. The main vertical list goes through the page builder and the output
routine. The result has the page numbers, the foot lines and the anchors of each page.

* The page numbers of all pages together have at most `Settings.maxPageText` characters and tokens.
  A page number that has only the number in a style (`\arabic{page}`) does not count, up to 64
  characters.
* A float higher than the page gives LaTeX's warning. It has a page of its own.
* A float or a footnote that is not on the main vertical list is an error, because no page would
  have it. -/
def makePages (vlist : Array VNode) : Typeset.M (Array Page) := do
  let d ← docSt
  let cp := classParams d.options
  let (cfg, _) ← read
  let given := vlist.foldl (init := Array.replicate d.floats.size false) fun g n => match n with
    | .float i => g.setIfInBounds i true
    | _ => g
  for h : i in [0:d.floats.size] do
    let f := d.floats[i]
    if !given[i]?.getD false then
      fail s!"internal: {f.name} is in no page"
    let excess := f.box.height + f.box.depth - cp.textHeight
    let tenths := excess * 10 / 65536
    if excess > 0 && !cfg.continuous then
      let msg := s!"Float too large for page by {tenths / 10}.{tenths % 10}pt: {f.name}"
      modifyDoc fun d => { d with warnings := d.warnings.push msg }
  if (vlist.filter (· matches .ins ..)).size != d.notes then
    fail "internal: a footnote is in no page"
  let fn : InsertClass :=
    { skip := cp.footinsSkip, dimen := if cfg.continuous then 536870911 else 37890286 }
  -- a float higher than the page counts as high as the page (LaTeX's `\@largefloatcheck`)
  let boxes := d.floats.map fun f =>
    if cfg.continuous then f.box.toNode
    else ({ f.box with height := min f.box.height cp.textHeight } : VBox).toNode
  let specs := (d.floats.zip boxes).map fun (f, b) =>
    let has := fun (c : Char) => f.placement.contains c
    ({ box := b, here := has 'h', top := has 't', bottom := has 'b', page := has 'p',
       force := has '!', exactly := f.inText, kind := f.kind, name := f.name, penalty := f.penalty,
       unskip := f.unskip } : FloatSpec)
  let fparams : FloatParams :=
    { floatSep := cp.floatSep, textFloatSep := cp.textFloatSep, inTextSep := cp.inTextSep,
      fpSep := cp.fpSep }
  let vsize := if cfg.continuous then 536870911 else cp.textHeight
  let pp : PageParams :=
    { vsize, maxDepth := cp.maxDepth, topSkip := { width := cp.topSkip },
      inserts := fun n => if n == 254 then some fn else none, floats := specs, fp := fparams,
      floatsHere := cfg.continuous }
  let outs ← match buildPages vlist pp with
    | .ok o => pure o
    | .error e => fail e
  let mut pages := #[]
  let mut number : Int := 1
  let mut style := "plain"
  let mut format : Array Tok := tokenize "\\arabic{page}"
  -- the characters and tokens of the page numbers up to now
  let mut textSize := 0
  let mut told := false
  for o in outs do
    let body := if cfg.continuous then
        let b := makeColumn cp o cp.textWidth boxes
        vpack b.content
      else makeColumn cp o cp.textWidth boxes
    let fl := (o.top ++ o.bottom ++ o.floatPage).filterMap fun i => boxes[i]?
    let anchorsIn := fun (l : Array VNode) => anchorsOf l (VNode.levels l)
    let anchors := anchorsIn o.items ++ anchorsIn fl ++
      (o.inserts.foldl (init := #[]) fun acc (_, m) => acc ++ anchorsIn m)
    -- what the source says about this page, in order
    let mut only : Option String := none
    let mut numbers := #[]
    for i in o.top ++ o.bottom ++ o.floatPage do
      if (d.floats[i]?).any (·.endsHeading) then numbers := numbers.push (movedFloatKey i, 1)
    for a in anchors do
      match d.pageOps[a]? with
      | some (.set v) => number := v
      | some (.add v) => number := number + v
      | some (.format f) => format := f
      | some (.style s) => style := s
      | some (.thisStyle s) => only := some s
      | some .read => numbers := numbers.push (a, number)
      | none => pure ()
    let bodyX := inch + cp.oddSideMargin
    let bodyY := inch + cp.topMargin + cp.headHeight + cp.headSep
    let text ← pageText format number
    -- a page number of the class or of `\pagenumbering` does not count, unless it is long
    if !isPlainFormat format || text.length > 64 then
      textSize := textSize + max format.size text.length
    if textSize > cfg.maxPageText then
      fail s!"\\thepage too long: the page numbers of all pages have more than {cfg.maxPageText} \
        characters or tokens (maxPageText)"
    if !told && text.contains '\\' then
      told := true
      let msg := s!"\\thepage has a command that a page number cannot have: {text}"
      modifyDoc fun d => { d with warnings := d.warnings.push msg }
    let foot ← if only.getD style == "empty" then pure none else some <$> footLine text cp.textWidth
    let textHeight := if cfg.continuous then body.height + body.depth else cp.textHeight
    let footY := bodyY + textHeight + cp.footSkip
    let pg : Page :=
      { number, text, width := cp.paperWidth,
          height := if cfg.continuous then footY + inch else cp.paperHeight, body,
        bodyX, bodyY, foot, footX := bodyX, footY, anchors, numbers }
    pages := pages.push pg
    number := number + 1
  return pages
where
  /-- The page number `v` as `\thepage` prints it, with `format` as its body. A command that is
  not a macro or a number style is in it as its source text. -/
  pageText (format : Array Tok) (v : Int) : Typeset.M String := do
    modifyDoc fun d => { d with pageValue := some v }
    let text := (← expandText (.cs "thepage" 0) format).trimAscii.toString
    modifyDoc fun d => { d with pageValue := none }
    return text
  /-- The foot of the `plain` style: the page number, centered, in the normal font. -/
  footLine (text : String) (width : Int) : Typeset.M VNode := do
    let cp ← classP
    let size := ((cp.sizes.find? (·.name == "normalsize")).map (·.size)).getD 655360
    let tf ← fontFor { size := size }
    let words := (text.splitOn " ").map fun w => tf.shape (tf.info.textChars w.toList.toArray)
    let glyphs := (words.intersperse #[HNode.glue (tf.space 1000) 13]).toArray.flatten
    let fil : HNode := .glue { stretch := 65536, stretchOrder := 1 } 0
    let nodes := #[fil] ++ glyphs ++ #[fil]
    let (nat, st, sh, h, dp) := measure nodes
    return .hbox width h dp 0 nodes (hpackGlue nat width st sh)

/-- One pass with an optional stream for matching source offsets. -/
private def passCore (refs : Std.HashMap String (String × String))
    (prevToc : Array (TocEntry × String)) (ts : Array Tok) :
    Typeset.M (Array Page × Trace) := do
  modifyDoc fun d => { d with refs, prevToc }
  let trace ← processCore ts
  return (← makePages (← get).vlist, trace)

/-- One pass over a document: the front end with the references and contents of the previous
pass, then the pages. -/
def pass (refs : Std.HashMap String (String × String)) (prevToc : Array (TocEntry × String)) :
    Typeset.M (Array Page) :=
  Prod.fst <$> passCore refs prevToc #[]

/-- `true` if two passes gave the same references. -/
def typesetDocument.sameRefs (a b : Std.HashMap String (String × String)) : Bool :=
  a.size == b.size && a.toList.all fun (k, v) => b[k]? == some v

/-- `true` if two passes gave the same contents (numbers, titles and pages). -/
def typesetDocument.sameToc (a b : Array (TocEntry × String)) : Bool :=
  a.size == b.size && (a.zip b).all fun ((e, p), (f, q)) =>
      e.level == f.level && e.number == f.number && tokText e.title == tokText f.title &&
        p == q

/-- The number of passes at most, if the caller does not give one. -/
def defaultPasses : Nat := 8

/-- Run the document passes and keep only the final pass's source map. -/
private def documentCore (collect : Bool) (src : String) (resolve : FontResolver)
    (cfg : LeAnTeX.Text.Settings := {}) (maxPasses : Nat := defaultPasses) :
    Except TypesetError (Sourced DocResult) := do
  if src.length > cfg.maxSource then
    throw { message := s!"source too long: more than {cfg.maxSource} characters" }
  let ⟨prepared, places⟩ ← match prepareVerbatim src with
    | .ok s => pure s
    | .error (pos, e) => throw { message := e, pos }
  let mut refs : Std.HashMap String (String × String) := {}
  let mut prevToc : Array (TocEntry × String) := #[]
  let mut last : Option (Array Page × St × Trace) := none
  let mut passes := 0
  let mut stable := false
  let ts := tokenize prepared
  let track := collect && prepared == src
  for _ in [0:max 1 maxPasses] do
    let st : St := { input := ts.reverse, groups := #[{}] }
    let action := passCore refs prevToc (if collect then ts else #[])
    let ((pages, trace), s) ← match (action.run (cfg, resolve)).run st with
      | .ok r => pure r
      | .error e => throw { e with pos := sourcePos places e.pos }
    passes := passes + 1
    if !s.doc.documentMode then
      throw { message := "Not a document: \\documentclass is missing" }
    let pageOf := fun (key : String) =>
      ((pages.findRev? (·.anchors.contains key)).map (·.text)).getD "??"
    let newRefs : Std.HashMap String (String × String) :=
      s.doc.labels.foldl (init := {}) fun m (k, t) => m.insert k (t, pageOf k)
    let newRefs := pages.foldl (init := newRefs) fun m p =>
      p.numbers.foldl (init := m) fun m (k, v) => m.insert k (toString v, p.text)
    let newToc := s.doc.toc.map fun e => (e, pageOf e.anchor)
    let same := typesetDocument.sameRefs newRefs refs && typesetDocument.sameToc newToc prevToc
    last := some (pages, s, trace)
    refs := newRefs
    prevToc := newToc
    stable := same
    if same then break
  let some (pages, s, trace) := last | throw { message := "internal: no pass ran" }
  let pageOf := fun (key : String) =>
    ((pages.findRev? (·.anchors.contains key)).map (·.text)).getD "??"
  let mathFallbacks := s.mathFallbacks.map fun (p, why) => (sourcePos places p, why)
  let unstable := s!"Label(s) may have changed: the references and page numbers are not stable \
    after {passes} passes"
  return ⟨{
    pages, stable, fonts := s.fonts, passes,
    labels := s.doc.labels.map fun (k, t) => (k, t, pageOf k)
    toc := s.doc.toc.map fun e => (e.level, e.number, tokText e.title, pageOf e.anchor)
    steps := s.doc.steps, probes := s.doc.probes, mathFallbacks
    warnings := s.warnings ++ s.doc.warnings ++
      (s.doc.undefinedRefs.map fun k => s!"Reference '{k}' undefined") ++
      (if stable then #[] else #[unstable]) ++ (fallbackWarning mathFallbacks).toArray },
      if track then trace.spans else #[], trace.masked, src⟩

/-- Typesets a whole document (see the module docstring). The result is its pages, or an
error in one of these cases:

* the front end does not understand the source
* the source goes past a cap of `cfg`
* the source is not a document (no `\documentclass`). -/
def typesetDocument (src : String) (resolve : FontResolver) (cfg : LeAnTeX.Text.Settings := {})
    (maxPasses : Nat := defaultPasses) : Except TypesetError DocResult :=
  (documentCore false src resolve cfg maxPasses).map Sourced.result

/-- Typeset a document and collect direct formula spans from the final pass. If verbatim
preprocessing rewrites the input, no offsets in that rewritten string are used. -/
def typesetDocumentWithSources (src : String) (resolve : FontResolver)
    (cfg : LeAnTeX.Text.Settings := {}) (maxPasses : Nat := defaultPasses) :
    Except TypesetError (Sourced DocResult) :=
  documentCore true src resolve cfg maxPasses

end LeAnTeX.Doc
