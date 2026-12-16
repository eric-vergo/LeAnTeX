/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Layout.Builders.Basic
import LeAnTeX.Layout.Builders.Scripts
import LeAnTeX.Layout.Builders.Misc
import LeAnTeX.Layout.Builders.Accents
import LeAnTeX.Layout.Builders.Array
import LeAnTeX.Layout.Builders.Enclose
import LeAnTeX.Parse.Parser

/-!
# The layout of a formula

The dispatch from parse nodes to their builders, and KaTeX's `buildHTML`. `buildHTML` gives the
formula as a sequence of unbreakable parts with struts, inside the `katex` span.

## Main definitions

* `buildGroupF`: KaTeX's `buildGroup`, with a bound on the nesting depth.
* `buildHTML`: the `katex-html` span of a parse tree.
* `buildHTMLTree`: the whole box tree as KaTeX's `__renderToHTMLTree` returns it.
* `LayoutResult`, `layout`: the parse and the layout of a formula.

## Implementation notes

The builders call back `buildGroupF` through a `BuildCtx`. Thus all the recursion is in this
one function, and it is structural on its `fuel` argument. A node at nesting depth `fuel` fails
with an error and does not loop. The fuel is far above all depths that the parser produces.

## References

* KaTeX's `src/buildHTML.ts` and `src/buildTree.ts` (MIT license, see `LICENSE-KaTeX`).
-/

namespace LeAnTeX

/-- Lays out one node with the given context (the builders of every construct). -/
def buildNode (ctx : BuildCtx) (n : Node) (o : Options) : BuildM Box := do
  match n with
  | .sym mode _ group text => buildSymbol mode group text o
  | .ordgroup _ _ body semisimple => buildOrdgroup ctx body semisimple o
  | .styling _ _ style resetFont body => buildStyling ctx style resetFont body o
  | .sizing _ _ size body => buildSizing ctx size body o
  | .font _ _ font body => buildFont ctx font body o
  | .text _ _ body font => buildText ctx body font o
  | .mclass _ _ mclass body _ => buildMclass ctx mclass body o
  | .color _ _ color body => buildColor ctx color body o
  | .kern _ _ dimension => buildKern dimension o
  | .supsub _ _ (some (.accent mode _ label isStretchy isShifty b)) sup sub =>
    if isCharacterBox b then
      buildAccent ctx mode label (isStretchy.getD false) (isShifty.getD false) b (some (sup, sub))
        o
    else buildSupsub ctx (some (.accent mode .absent label isStretchy isShifty b)) sup sub o
  | .supsub _ _ (some b@(.horizBrace _ _ label isOver base)) sup sub =>
    -- an over-brace with a superscript or an under-brace with a subscript takes it as a note
    if sub.isNone == isOver then
      buildHorizBrace ctx label isOver base (if sup.isSome then sup else sub) sup.isSome o
    else buildSupsub ctx (some b) sup sub o
  | .supsub _ _ base sup sub => buildSupsub ctx base sup sub o
  | .accent mode _ label isStretchy isShifty base =>
    buildAccent ctx mode label (isStretchy.getD false) (isShifty.getD false) base none o
  | .accentUnder _ _ label base => buildAccentUnder ctx label base o
  | .sqrt _ _ body index => buildSqrt ctx body index o
  | .cr _ _ newLine size => buildCr newLine size o
  | .op mode _ _ _ suppress _ symbol name body =>
    buildOp ctx mode symbol name body suppress none none false o
  | .operatorname _ _ body _ _ _ => buildOperatorname ctx body none none false o
  | .genfrac mode _ continued numer denom hasBarLine leftDelim rightDelim barSize =>
    buildGenfrac ctx mode continued numer denom hasBarLine leftDelim rightDelim barSize o
  | .mathchoice _ _ display text script scriptscript =>
    buildMathchoice ctx display text script scriptscript o
  | .htmlmathml _ _ html _ => buildHtmlmathml ctx html o
  | .lap _ _ alignment body => buildLap ctx alignment body o
  | .smash _ _ body smashHeight smashDepth => buildSmash ctx body smashHeight smashDepth o
  | .phantom _ _ body => buildPhantom ctx body o
  | .vphantom _ _ body => buildVphantom ctx body o
  | .rule _ _ shift width height => buildRule shift width height o
  | .overline _ _ body => buildOverline ctx body o
  | .underline _ _ body => buildUnderline ctx body o
  | .raisebox _ _ dy body => buildRaisebox ctx dy body o
  | .vcenter _ _ body => buildVcenter ctx body o
  | .hbox _ _ body => buildHbox ctx body o
  | .pmb _ _ mclass body => buildPmb ctx mclass body o
  | .verb mode _ body star => buildVerb mode body star o
  | .reflectbox _ _ body => buildReflectbox ctx body o
  | .html _ _ attributes body => buildHtml ctx attributes body o
  | .href _ _ href body => buildHref ctx href body o
  | .includegraphics _ _ alt width height totalheight src =>
    buildIncludegraphics alt width height totalheight src o
  | .delimsizing mode _ size mclass delim => buildDelimsizing mode size mclass delim o
  | .middle mode _ delim => buildMiddle mode delim o
  | .leftright mode _ body left right rightColor =>
    buildLeftright ctx mode body left right rightColor o
  | .array _ _ colSeparationType hskip addJot cols arraystretch body rowGaps hLines tags _ =>
    buildArray ctx colSeparationType hskip addJot (cols.getD #[]) arraystretch body rowGaps
      hLines tags o
  | .cdlabel _ _ side label => buildCdLabel ctx side label o
  | .cdlabelparent _ _ fragment => buildCdLabelParent ctx fragment o
  | .enclose _ _ label backgroundColor borderColor body =>
    buildEnclose ctx label backgroundColor borderColor body o
  | .xArrow _ _ label body below => buildXArrow ctx label body below o
  | .horizBrace _ _ label isOver base => buildHorizBrace ctx label isOver base none false o
  | .raw .. | .size .. | .url .. | .colorToken .. | .internal .. | .environment ..
  | .«infix» .. | .leftrightRight .. | .tag .. =>
    throwParse s!"Got group of unknown type: '{n.type}'"

/-- Gives a box (and the children of a fragment) the source range of the node for which it was
built. A box that has a source range keeps it. -/
def Box.withLoc (b : Box) (loc : OLoc) : Box :=
  let stamp (b : Box) : Box := match b.loc with
    | .absent => { b with loc }
    | _ => b
  let b := if b.isFragment then { b with children := b.children.map stamp } else b
  stamp b

/-- KaTeX's `buildGroup`. It lays out `n` in `o`. When the options `base` of the parent have
another size, it wraps the result in a span that changes the size. The height and depth of the
span are scaled to the size of the parent. -/
def buildGroupF : Nat → Node → Options → Option Options → BuildM Box
  | 0, _, _, _ => throwInternal "Formula nested too deeply"
  | fuel + 1, n, o, base => do
    let ctx : BuildCtx := { group := buildGroupF fuel }
    let out := (← buildNode ctx n o).withLoc n.loc
    match base with
    | some b =>
      if o.size != b.size then
        let wrapped := makeSpan (o.sizingClasses b) #[out] (some o)
        let k := o.sizeMultiplier / b.sizeMultiplier
        return { wrapped with height := wrapped.height * k, depth := wrapped.depth * k,
                              loc := n.loc }
      return out
    | none => return out

/-- The nesting depth that the layout accepts. -/
def layoutFuel : Nat := 1 <<< 20

/-- The top-level context. -/
def rootCtx : BuildCtx := { group := buildGroupF layoutFuel }

/-- An unbreakable part of the formula with a strut that gives it its height and depth
(`buildHTMLUnbreakable`). -/
def buildHTMLUnbreakable (children : Array Box) (o : Options) : Box :=
  let body := makeSpan #["katex-base"] children (some o)
  let strut := (makeSpan #["katex-strut"]).setStyle "height" (body.height + body.depth)
  let strut := if body.depth != 0 then strut.setStyle "verticalAlign" (-body.depth) else strut
  { body with children := #[strut] ++ body.children }

/-- The `katex-html` span of a parse tree (`buildHTML`). The span contains the equation tag and
the formula, broken after each binary operator and relation (with the spaces that follow). Each
part has its strut. -/
def buildHTML (tree : Array Node) (o : Options) : BuildM Box := do
  let (tree, tag) := match tree with
    | #[.tag _ _ body tag] => (body, some tag)
    | t => (t, none)
  let mut expression ← rootCtx.expr tree o .root
  let mut eqnNum : Option Box := none
  if expression.size == 2 && (expression.getD (1) default).hasClass "katex-tag" then
    eqnNum := expression.back?
    expression := expression.pop
  let mut children := #[]
  let mut parts : Array Box := #[]
  let mut i := 0
  for _ in [0:expression.size] do
    if i ≥ expression.size then break
    let e := (expression.getD (i) default)
    parts := parts.push e
    if e.hasClass "mbin" || e.hasClass "mrel" || e.hasClass "allowbreak" then
      let mut nobreak := false
      for _ in [0:expression.size] do
        if i < expression.size - 1 && (expression.getD (i + 1) default).hasClass "mspace" &&
            !(expression.getD (i + 1) default).hasClass "katex-newline" then
          i := i + 1
          parts := parts.push (expression.getD (i) default)
          if (expression.getD (i) default).hasClass "nobreak" then nobreak := true
        else break
      if !nobreak then
        children := children.push (buildHTMLUnbreakable parts o)
        parts := #[]
    else if e.hasClass "katex-newline" then
      parts := parts.pop
      if parts.size > 0 then
        children := children.push (buildHTMLUnbreakable parts o)
        parts := #[]
      children := children.push e
    i := i + 1
  if parts.size > 0 then children := children.push (buildHTMLUnbreakable parts o)
  let mut tagChild : Option Box := none
  if let some t := tag then
    let tc := buildHTMLUnbreakable (← rootCtx.expr t o .yes) o
    tagChild := some { tc with classes := #["katex-tag"] }
    children := children.push { tc with classes := #["katex-tag"] }
  else if let some e := eqnNum then
    children := children.push e
  let mut html := makeSpan #["katex-html"] children
  html := { html with attrs := #[("aria-hidden", "true")] }
  if tagChild.isSome then
    if let some tc := html.children.back? then
      let strut := (tc.children.getD 0 default).setStyle "height" (html.height + html.depth)
      let strut := if html.depth != 0 then strut.setStyle "verticalAlign" (-html.depth)
        else strut
      let tc' := { tc with children := tc.children.setIfInBounds 0 strut }
      html := { html with children := html.children.pop.push tc' }
  return html

/-- The layout options from the settings of a formula (`optionsFromSettings`). -/
def optionsOfSettings (s : Settings) : Options :=
  { style := if s.displayMode then MathStyle.display else MathStyle.text, strict := s.strict,
    maxSize := s.maxSize.bind fun m =>
      if m.isNaN || m ≤ 0 then some 0 else if m.isInf then none else some (Em.ofFloat m) }

/-- The whole box tree of a parse tree (`buildHTMLTree`). This is the `katex` span, wrapped in
`katex-display` in display mode. -/
def buildHTMLTree (tree : Array Node) (s : Settings) : BuildM Box := do
  let html ← buildHTML tree (optionsOfSettings s)
  let node := makeSpan #["katex"] #[html]
  if s.displayMode then
    let classes := #["katex-display"] ++ (if s.leqno then #["leqno"] else #[]) ++
      (if s.fleqn then #["fleqn"] else #[])
    return makeSpan classes #[node]
  return node

/-- The layout of a formula: the box tree or the error, and every strict-mode warning of the
parse and the layout, in order. -/
structure LayoutResult where
  /-- The box tree, or the reason why there is no tree. -/
  result : Except BuildError Box
  /-- The warnings. -/
  warnings : Array Warning

/-- The source of the formula in the error color, with the error as its title (`renderError`).
KaTeX shows a formula that it rejects in this form when `throwOnError` is off. -/
def renderError (input : String) (e : KError) (s : Settings) : Box :=
  let span := makeSpan #["katex-error"] #[newSymbol input "" 0 0 0 0 0 #[]]
  { span with attrs := #[("title", "ParseError: " ++ e.message),
                         ("style", "color:" ++ s.errorColor)] }

/-- Lay out a parse result while the caller retains its expanded tree. -/
private def finishLayout (input : String) (settings : Settings) (p : ParseResult) :
    LayoutResult :=
  let fail (e : BuildError) (ws : Array Warning) : LayoutResult :=
    match e with
    | .katex e@(.parse ..) =>
      if settings.throwOnError then { result := .error (.katex e), warnings := ws }
      else { result := .ok (renderError input e settings), warnings := ws }
    | e => { result := .error e, warnings := ws }
  match p.result with
  | .error e => fail (.katex e) p.warnings
  | .ok tree =>
    match (buildHTMLTree tree settings).run p.warnings with
    | .ok (b, ws) => { result := .ok b, warnings := ws }
    | .error e => fail e p.warnings

/-- The layout and the same expanded tree used to construct it, when parsing succeeded. -/
def layoutWithTree (input : String) (settings : Settings := {}) :
    LayoutResult × Option (Array Node) :=
  let p := parse input settings
  (finishLayout input settings p, p.result.toOption)

/-- Parses and lays out a formula. When `throwOnError` is off, a `ParseError` gives the box of
`renderError`, as in KaTeX. -/
def layout (input : String) (settings : Settings := {}) : LayoutResult :=
  finishLayout input settings (parse input settings)

end LeAnTeX
