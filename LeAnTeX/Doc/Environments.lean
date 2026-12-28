/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Doc.Blocks

/-!
# The document layer's commands: environments and the dispatcher

This module contains:

* `\begin{…}` and `\end{…}`: a group around the environment. `\end` checks the name.
* the `document` environment
* `docCommand`, which executes every command of the document layer (`LeAnTeX.Doc.Commands`
  and this module). For other commands, `docCommand` returns `false`, and the text layer then
  executes them.

The end of a group closes the nested vertical list or box that began with the group
(`closeGroup`).

The vertical commands are:

* `\newpage` and `\clearpage`: the paragraph ends, then `\vskip -\prevdepth`, `\vfil` and a
  forced break, as LuaLaTeX shows them.
* `\pagebreak[n]` and `\nopagebreak[n]`: penalties -10000, -4n×… as in LaTeX's table (0, -51,
  -151, -301, -10000 and their negatives).
* `\vfill`, `\vskip`, `\smallskip`, `\medskip`, `\bigskip`, `\addvspace`, `\pagestyle`,
  `\thispagestyle` and `\pagenumbering`.
-/

namespace LeAnTeX.Text.Typeset

open LeAnTeX.Doc

/-- The penalties of `\pagebreak[n]` for n = 0 … 4 (LaTeX's `\@lowpenalty`, `\@medpenalty`,
`\@highpenalty`, and a forced break). -/
def breakPenalty (n : Nat) : Int :=
  match n with | 0 => 0 | 1 => 51 | 2 => 151 | 3 => 301 | _ => 10000

/-- Reads `[n]` after `\pagebreak` (4 when absent). -/
def readPriority (at_ : Tok) : M Nat := do
  match ← readOptional? with
  | some ts => match (tokText ts).trimAscii.toString.toNat? with
    | some n => if n ≤ 4 then return n else failAt at_ "Bad \\pagebreak priority"
    | none => failAt at_ "Bad \\pagebreak priority"
  | none => return 4

/-- `\begin{figure}[placement]` (and `table`): a nested vertical list for the body of the
float, in the normal size and font, with the full column width, without indentation and `\parskip`.
A float inside a float or a footnote is an error, as in LaTeX. -/
def beginFloat (at_ : Tok) (kind : String) : M Unit := do
  let opt ← readOptional?
  let placement := match opt with
    | some ts => (tokText ts).trimAscii.toString
    | none => "tbp"
  let placement := if placement.isEmpty then "tbp" else placement
  for c in placement.toList do
    if !"htbpH!".contains c then failAt at_ s!"Unknown float option '{c}'"
  if (← get).nest.any fun fr => !fr.kind.isCell then
    failAt at_ "Not in outer par mode"
  discard holdLabel
  let idx := (← docSt).floats.size
  let vertical := !(← get).hmode
  let v ← vars
  let penalty := if vertical && (← docSt).noBreak then 10000 else v.interlinePenalty
  let unskip := if vertical then some v.parSkip else none
  -- LaTeX's `\@bsphack`: whether a space came before the float in the paragraph
  let spaceBefore ← afterSpace
  let item : FloatItem := { kind, placement, penalty, unskip, spaceBefore }
  modifyDoc fun d => { d with floats := d.floats.push item }
  openFrame (.float idx)
  -- LaTeX's `\@xfloat`: `\@parboxrestore`, `\normalfont` and `\normalsize`
  parboxRestore (← classP).textWidth
  plainFont "normalsize"
  modifyDoc fun d => { d with noBreak := true }

/-- `\caption[short]{text}`: steps the counter of the float, then adds `\abovecaptionskip`,
"Figure n: text" and `\belowcaptionskip`. The caption is centered on a separate line when it
fits. If not, it is set as a paragraph over the full width. The size is `\normalsize`, and
`\centering` has no effect on the caption (LaTeX's `\@caption`). -/
def caption (at_ : Tok) : M Unit := do
  let _ ← readOptional?
  let text ← readArg at_
  let some fr := (← get).nest.back? | failAt at_ "\\caption outside float"
  let .float idx := fr.kind | failAt at_ "\\caption outside float"
  let kind := (((← docSt).floats[idx]?).map (·.kind)).getD "figure"
  refStepCounter at_ kind
  let num ← theCounter at_ kind
  modifyDoc fun d => { d with floats := d.floats.modify idx fun f => { f with number := num } }
  endParagraph
  pushV (.glue { width := 10 * 65536 } 0)
  let name := if kind == "figure" then "Figure" else "Table"
  let p := at_.pos
  inject at_ (#[Tok.char '{' 1 p, csT "leantex@parboxrestore" at_, csT "normalsize" at_,
    csT "hbox" at_, Tok.char '{' 1 p] ++ textToks at_ (name ++ "~" ++ num ++ ": ") ++
    text ++ #[Tok.char '}' 2 p, csT "leantex@captionfit" at_, Tok.char '}' 2 p])

/-- After the box of a caption: centers the box on a line of the column width when it fits.
If not, the content of the box becomes a separate paragraph. -/
def captionFit (at_ : Tok) : M Unit := do
  flushRun
  let s ← get
  let v ← vars
  match s.hlist.back? with
  | some (.box w h d _ c) =>
    if w ≤ v.p.hsize then
      let fil : HNode := .glue { stretch := 65536, stretchOrder := 1 } 0
      let nodes := #[fil, HNode.box w h d 0 c, fil]
      let (nat, st, sh, _, _) := measure nodes
      let g := hpackGlue nat v.p.hsize st sh
      set { s with hmode := false, hlist := #[], adjust := #[] }
      appendV (.hbox v.p.hsize h d 0 (freezeGlue nodes g) {})
      -- the labels of the caption go after its line
      for (_, n) in s.adjust do pushV n
    else
      set { s with hlist := s.hlist.pop ++ c }
      endParagraph
  | _ => endParagraph
  pushV (.glue {} 0)
  let _ := at_

/-- `\begin{name}`. -/
def beginEnv (at_ : Tok) : M Unit := do
  let name ← readWord at_
  let d ← docSt
  match name with
  | "document" =>
    if !d.documentMode then failAt at_ "\\begin{document} without \\documentclass"
    if d.inDocument then failAt at_ "\\begin{document} ended by \\begin{document}"
    modifyDoc fun d => { d with inDocument := true }
    -- the document's vertical list starts with a `\prevdepth` of 0, as LuaLaTeX shows it (it
    -- matters only when a float placed here comes first)
    modify fun s => { s with vPrev := 0 }
  | _ =>
    if !d.inDocument && d.documentMode then failAt at_ "Missing \\begin{document}"
    beginGroup at_
    let depth := (← get).groups.size
    modifyDoc fun d => { d with envs := d.envs.push { name, depth } }
    if !(← beginNamed at_ name) then
      undefinedName at_ s!"Environment {name} undefined"
where
  /-- The beginning of the environment itself. The result is `true` if the environment is
known. -/
  beginNamed (at_ : Tok) (name : String) : M Bool := do
    if ← beginListEnv at_ name then
      setEnd #[csT "leantex@endlist" at_]
      return true
    let d ← docSt
    if let some e := d.environments[name]? then
      beginUserEnv at_ e
      setEnd e.end_
      return true
    if let some th := d.theorems[name]? then
      beginTheorem at_ th
      setEnd #[csT "leantex@endlist" at_]
      return true
    if name == "proof" then
      beginProof at_
      setEnd #[csT "leantex@endproof" at_, csT "leantex@endlist" at_]
      return true
    if ["align", "align*", "gather", "gather*", "multline", "multline*", "flalign", "flalign*",
        "alignat", "alignat*"].contains name then
      alignEnv at_ name
      return true
    if name == "eqnarray" || name == "eqnarray*" then
      eqnArray at_ name
      return true
    if ["equation", "equation*", "displaymath"].contains name then
      equationEnv at_ name
      return true
    if name == "abstract" then
      let p := at_.pos
      let lb := Tok.char '{' 1 p
      let rb := Tok.char '}' 2 p
      inject at_ (#[csT "small" at_, csT "begin" at_, lb] ++ textToks at_ "center" ++
        #[rb, lb, csT "bfseries" at_] ++ textToks at_ "Abstract" ++ #[csT "vspace" at_, lb] ++
        textToks at_ "-.5em" ++ #[rb, csT "vspace" at_, lb] ++ textToks at_ "0pt" ++
        #[rb, rb, csT "end" at_, lb] ++ textToks at_ "center" ++ #[rb, csT "begin" at_, lb] ++
        textToks at_ "quotation" ++ #[rb])
      setEnd (#[csT "end" at_, lb] ++ textToks at_ "quotation" ++ #[rb])
      return true
    if name == "tabular" then
      beginTabular at_
      setEnd #[csT "leantex@endtabular" at_]
      return true
    if name == "figure" || name == "table" || name == "figure*" || name == "table*" then
      beginFloat at_ (if name.startsWith "figure" then "figure" else "table")
      setEnd #[csT "leantex@endfloat" at_]
      return true
    return false
  /-- Sets the end code of the innermost environment. -/
  setEnd (ts : Array Tok) : M Unit :=
    modifyDoc fun d => { d with envs := d.envs.modify (d.envs.size - 1) fun e =>
                                { e with end_ := ts } }

/-- `\end{name}`. -/
def endEnv (at_ : Tok) : M Unit := do
  let name ← readWord at_
  let d ← docSt
  if name == "document" then
    if !d.inDocument then failAt at_ "\\end{document} without \\begin{document}"
    if let some e := d.envs.back? then
      failAt at_ s!"\\begin\{{e.name}} ended by \\end\{document}"
    clearPage
    modifyDoc fun d => { d with ended := true }
    -- everything after \end{document} is ignored
    modify fun s => { s with input := #[] }
    return
  match d.envs.back? with
  | none => failAt at_ s!"\\end\{{name}} without \\begin"
  | some e =>
    if e.name != name then
      -- an environment whose own beginning opened others: its end code closes them first
      -- (LaTeX runs the end code before it checks the name)
      match (List.range d.envs.size).reverse.find?
          (fun i => (d.envs[i]?.map EnvFrame.name) == some name) with
      | some i =>
        let code := (d.envs[i]?.map EnvFrame.end_).getD #[]
        if code.isEmpty then failAt at_ s!"\\begin\{{e.name}} ended by \\end\{{name}}"
        modifyDoc fun d => { d with envs := d.envs.modify i fun f => { f with end_ := #[] } }
        let p := at_.pos
        inject at_ (code ++ #[csT "end" at_, Tok.char '{' 1 p] ++ textToks at_ name ++
          #[Tok.char '}' 2 p])
      | none => failAt at_ s!"\\begin\{{e.name}} ended by \\end\{{name}}"
    else inject at_ (e.end_ ++ #[csT "leantex@endenv" at_])

/-- A superscript mark (LaTeX's `\@textsuperscript`, the superscript of a box in a formula).
The mark is `text` in the normal font at the script size of `size`. The superscript shift of
the math fonts at `size` raises the mark. This shift comes from rule 18c with `\fontdimen14`
of the symbol font when the metric files are there. If not, the shift is the Computer Modern
value, scaled. -/
def superscriptBox (text : String) (size : Int) : M HNode := do
  let tf ← fontFor { size := scriptSize size, color := (← vars).key.color }
  let g := tf.shape text.toList.toArray
  let (w, _, _, h, d) := measure g
  -- TeX's superscript shift in text style: `\fontdimen14` (sup2) of the symbol font of the
  -- size: Computer Modern's cmsy10 (scaled for 10 pt and above) and cmsy8
  let sup2 : Int := if size ≤ 8 * 65536 then 352917 else if size < 10 * 65536 then 357900
    else 362892
  let shift ← match ← mathFamilies with
    | some fs =>
      -- with the metric files: rule 18c exactly, `\fontdimen14` of family 2 at the size and
      -- the box's depth plus a quarter of the x-height
      match fs.font? 2 0 with
      | some f => pure (max (f.param 14) (d + (f.param 5).natAbs / 4))
      | none => pure ((size * sup2 + 500000) / 1000000)
    | none => pure ((size * sup2 + 500000) / 1000000)
  -- `\scriptspace` (0.5pt) follows the superscript
  return .box (w + 32768) (h + shift) (max 0 (d - shift)) 0
    #[.box w h d (-shift) g, .kern 32768 .explicit]

/-- The depth of LaTeX's `\strutbox` at a `\baselineskip`: 0.3 of it. -/
def strutDepth (baseline : Int) : Int := texTimes baseline 0 19661

/-- Insert the body of a footnote at the current point. It has the parameters of
`\footnotesize`, also the skips of its displays and lists, without `\parskip`. -/
private def footnoteText (at_ : Tok) (mark : String) (body : Array Tok) : M Unit := do
  let cp ← classP
  -- what LaTeX loses without a word: the text of a footnote inside a box of the page
  if (← get).nest.any fun fr => !(fr.kind.isCell || fr.kind == .intertext) then
    let text := (tokText body).trimAscii.toString
    let msg := s!"the text of footnote {mark} is not in the output, because the footnote is in a \
      float, in a footnote or in \\qedsymbol: {text}"
    modifyDoc fun d => { d with warnings := d.warnings.push msg }
  else modifyDoc fun d => { d with notes := d.notes + 1 }
  beginGroup at_
  -- the first paragraph after a heading has `\clubpenalty` 10000 (LaTeX's `\@afterheading`),
  -- and the footnote's paragraphs made in it keep that value
  let club ← if (← get).clubMax then pure 10000 else pure (← vars).clubPenalty
  openFrame .footnote
  plainFont "footnotesize"
  parboxRestore cp.textWidth
  noteFormulaSize
  modifyVars fun v =>
    { v with currentLabel := mark, clubPenalty := club, interlinePenalty := 100 }
  let p := at_.pos
  let lb := Tok.char '{' 1 p
  let rb := Tok.char '}' 2 p
  inject at_ (#[csT "parindent" at_] ++ textToks at_ "1em " ++ #[csT "noindent" at_,
    csT "hbox" at_] ++ textToks at_ "to 1.8em" ++ #[lb, csT "hss" at_,
    csT "leantex@supmark" at_, lb] ++ textToks at_ mark ++ #[rb, rb,
    csT "leantex@strut" at_, lb] ++ textToks at_ s!"{cp.footnoteSep}" ++ #[rb] ++
    #[csT "leantex@ignorespaces" at_] ++ body ++
    #[csT "leantex@finalstrut" at_, rb])

/-- `\footnote[n]{text}`:

* The counter is stepped. A given `n` is the number of this mark only, and the counter keeps its
  value.
* The mark goes in the text after a `\nobreak`, and the space factor is kept.
* The text becomes an insertion (LaTeX's `\@footnotetext` and the article class's
  `\@makefntext`). The insertion has the footnote size, `\interlinepenalty` 100 and the full
  column width. The mark is flush right in a box 1.8 em wide. A strut of `\footnotesep` is at
  the start, and a strut with the depth of the strut is at the end. -/
def footnote (at_ : Tok) (thanks : Bool := false) : M Unit := do
  let opt ← if thanks then pure none else readOptional?
  let body ← readArg at_
  let before := (← docSt).counters.value "footnote"
  match opt with
  | some n =>
    let some v := (← expandText at_ n).trimAscii.toString.toInt?
      | failAt at_ s!"Missing number (got '{tokText n}')"
    modifyDoc fun d => { d with counters := d.counters.set "footnote" v }
  | none => stepCounter at_ "footnote"
  let mark ← if thanks then do
      let v := (← docSt).counters.value "footnote"
      pure ((NumberStyle.fnsymbol.format? v).getD "?")
    else theCounter at_ "footnote"
  -- a given number is for this mark only
  if opt.isSome then modifyDoc fun d => { d with counters := d.counters.set "footnote" before }
  if thanks then
    modifyDoc fun d => { d with steps := d.steps.modify (d.steps.size - 1) fun (n, _) =>
      (n, mark) }
  let size := (← vars).key.size
  startParagraph
  push (.penalty 10000)
  let sf := (← get).sf
  let mb ← superscriptBox mark size
  -- a title's mark takes no width (LaTeX's `\rlap`)
  push (if thanks then match mb with
      | .box _ h d s c => .box 0 h d s c
      | b => b
    else mb)
  modify fun s => { s with sf }
  if thanks && (← docSt).inTitle then
    -- Typeset the note outside the author table and after the title's final skip.
    let lb := Tok.char '{' 1 at_.pos
    let rb := Tok.char '}' 2 at_.pos
    let note := #[csT "leantex@titletext" at_, lb] ++ textToks at_ mark ++ #[rb, lb] ++
      body ++ #[rb]
    modifyDoc fun d => { d with thanks := d.thanks.push note }
  else footnoteText at_ mark body

/-- Sets the float `idx` with the placement `H` in the text, as the package `float` does: the
paragraph ends, and the box of the float goes to the vertical list with `\intextsep` above and below
it and with the interline glue of a box. -/
def floatInText (idx : Nat) : M Unit := do
  endParagraph
  let sep := (← classP).inTextSep
  let box := ((← docSt).floats[idx]?.map (·.box)).getD default
  pushV (.glue sep 0)
  if let some g := interlineGlue (← interline) (← get).vPrev box.height then pushV g
  pushV (.float idx)
  modify fun s => { s with vPrev := box.depth }
  pushV (.glue sep 0)

/-- Closes a group. A nested vertical list or a box that began with the group is finished.
The list of a footnote becomes its insertion. -/
def closeGroup (at_ : Tok) : M Unit := do
  let s ← get
  let mut inText := none
  if let some fr := s.nest.back? then
    if fr.depth == s.groups.size then
      let v ← vars
      let cp ← classP
      if let some (kind, content) ← closeFrame then
        match kind with
        | .footnote =>
          adjustV (.ins 254 content { width := cp.footnoteSep }
            (strutDepth v.baselineSkip.width) 20000)
        | .float idx =>
          let box := vpack content
          let s ← get
          let endsHeading := !s.hmode && s.doc.noBreak &&
            (s.doc.floats[idx]?).any (·.placement.contains 'h')
          modifyDoc fun d => { d with floats := d.floats.modify idx fun f =>
                                { f with box, endsHeading } }
          -- the first pass takes it that the float is set here
          if endsHeading && !s.doc.refs.contains (movedFloatKey idx) then
            modifyDoc fun d => { d with noBreak := false, afterHeading := false }
          -- a float with the placement `H` is set after the group, with the parameters outside it;
          -- in a box it goes out with the line
          if (s.doc.floats[idx]?).any (·.inText) && s.nest.isEmpty && s.boxes.isEmpty then
            inText := some idx
          else adjustFloat idx
        | .intertext =>
          modifyDoc fun d => { d with aligns := d.aligns.modify (d.aligns.size - 1) fun a =>
                                      { a with texts := a.texts.push content,
                                               strutSkips := a.strutSkips.push a.strutSkip } }
        | .qedSymbol =>
          let line := content.findSome? fun n => match n with
            | .hbox _ _ _ _ nodes _ => nodes.find? (fun n => n matches .box ..)
            | _ => none
          modifyDoc fun d => { d with proofs := d.proofs.modify (d.proofs.size - 1) fun p =>
                                      { p with symbol := line } }
        | _ => pure ()
  let before := (← vars).pageFormat
  endGroup at_
  notePageFormat before
  if let some idx := inText then floatInText idx

/-- The end of an environment after its own end code: closes the group. -/
def endEnvGroup (at_ : Tok) : M Unit := do
  let e := (← docSt).envs.back?
  modifyDoc fun d => { d with envs := d.envs.pop }
  closeGroup at_
  if let some e := e then
    if isListEnv e.name then modifyDoc fun d => { d with endPe := true }
    -- a float in a paragraph after a space ends as LaTeX's `\@Esphack`: `\nobreak\hskip\z@skip`
    -- and the spaces after it ignored
    if ["figure", "table", "figure*", "table*"].contains e.name then
      if let some f := (← docSt).floats.back? then
        if f.spaceBefore then esphack true
        else if (← get).hmode then push adjustMark

/-- `\leantexprobe{label}` (with `Settings.probes`): records the list parameters that apply
now. The form is the same as the form in which `tools/doc-reference/probe.tex` writes the
parameters of LuaLaTeX (glue as width, stretch and shrink, in sp). -/
def probe (label : String) : M Unit := do
  let d ← docSt
  let v ← vars
  let cp ← classP
  let outer := cp.lists[0]?.getD default
  let l := d.lists.back?.getD { outer with labelWidth := outer.leftMargin - cp.labelSep,
                                           labelSep := cp.labelSep }
  let g := fun (x : Glue) => s!"{x.width},{x.stretch},{x.shrink}"
  let line := s!"PROBE {label} topsep={g l.topSep} partopsep={g l.parTopSep} \
    itemsep={g l.itemSep} parsep={g l.parSep} parskip={g v.parSkip} \
    leftmargin={l.leftMargin} rightmargin={l.rightMargin} labelwidth={l.labelWidth} \
    labelsep={l.labelSep} itemindent={l.itemIndent} listparindent={l.listParIndent} \
    totalleftmargin={v.totalLeftMargin} linewidth={v.lineWidth.getD v.p.hsize} \
    parindent={v.parIndent} abovedisplayskip={g v.aboveDisplaySkip} \
    belowdisplayskip={g v.belowDisplaySkip} abovedisplayshortskip={g v.aboveDisplayShortSkip} \
    belowdisplayshortskip={g v.belowDisplayShortSkip}"
  modifyDoc fun d => { d with probes := d.probes.push line }

/-- The color argument of `\color` and `\textcolor`, with its optional model, as `#rrggbb`. The
packages `color` and `xcolor` define these commands. -/
def readColor (at_ : Tok) : M String := do
  let d ← docSt
  if !(d.packages.contains "color" || d.packages.contains "xcolor") then
    failAt at_ "Colors need \\usepackage{xcolor} or \\usepackage{color}"
  let model ← readOptional?
  let value ← readWord at_
  let c := match model.map fun m => (tokText m).trimAscii.toString with
    | none | some "named" => Color.eval? d.colors value
    | some m => Color.ofModel? m value
  let some c := c | failAt at_ s!"Undefined color '{value}'"
  return c.toHex

/-- An alignment tab `&` (only inside a table). -/
def alignTab (at_ : Tok) : M Unit := nextCell at_

/-- The commands of the document layer (see the module docstrings). The result is `false` for
a command that the document layer does not execute. -/
def docCommand (t : Tok) (name : String) : M Bool := do
  let d ← docSt
  if d.documentMode then
    if (← setSize name) then return true
  match name with
  | "documentclass" => documentClass t
  | "usepackage" | "RequirePackage" => usePackage t
  | "begin" => beginEnv t
  | "end" => endEnv t
  | "leantex@endenv" => endEnvGroup t
  | "section" | "subsection" | "subsubsection" | "paragraph" | "subparagraph" =>
    match sectionSpec? name with
    | some spec => heading t name spec
    | none => return false
  | "leantex@afterheading" => afterHeading t
  | "leantex@runin" => runIn t
  | "leantex@startpar" | "leavevmode" => startParagraph
  | "leantex@ignorespaces" | "ignorespaces" =>
    if let some u ← nextNonSpace? then unread #[u]
  | "leantex@hanglast" =>
    flushRun
    match (← get).hlist.back? with
    | some (.box w ..) => modifyVars fun v => { v with p := { v.p with hangIndent := w } }
    | _ => pure ()
  | "leantex@addleftskip" =>
    let arg ← readArg t
    let saved := (← get).input
    modify fun s => { s with input := arg.reverse }
    let (w, _) ← readDimen t
    modify fun s => { s with input := saved }
    modifyVars fun v => { v with p := { v.p with leftSkip :=
                                 { v.p.leftSkip with width := v.p.leftSkip.width + w } } }
  | "leantex@hskipleft" =>
    startParagraph
    push (.glue { width := -(← vars).p.leftSkip.width } 0)
  | "leantex@dotfill" =>
    startParagraph
    push (.glue { stretch := 65536, stretchOrder := 2 } 100)
  | "leantex@tocline" => tocLine t
  | "footnote" => footnote t
  | "includegraphics" => includeGraphics t
  | "thanks" => footnote t (thanks := true)
  | "newenvironment" => newEnvironment t false
  | "renewenvironment" => newEnvironment t true
  | "newtheorem" => newTheorem t
  | "theoremstyle" =>
    let st ← readWord t
    modifyDoc fun d => { d with theoremStyle := st }
  | "leantex@intertext" =>
    -- opens the list of an `\intertext`; the group closes it (`closeGroup`)
    openFrame .intertext
    modify fun s => { s with noIndent := true }
  | "leantex@alignrows" => alignRows t
  | "protect" => pure ()
  | "qed" => qed t
  | "leantex@endproof" => endProof t
  | "leantex@openbox" => push (← openBox)
  | "leantex@qedframe" =>
    -- opens the list of a `\qedsymbol`; the group closes it (`closeGroup`)
    openFrame .qedSymbol
    modify fun s => { s with noIndent := true }
  | "qedhere" => qedHere t
  | "[" => if d.documentMode then bracketDisplay t else return false
  | "DeclareMathOperator" =>
    let star ← readStar
    let name ← readMacroName t
    let body ← readArg t
    if (← vars).macros.contains name then failAt t s!"Command \\{name} already defined"
    let body := textToks t (if star then "\\operatorname*" else "\\operatorname") ++
      #[Tok.char '{' 1 t.pos] ++ body ++ #[Tok.char '}' 2 t.pos]
    defineMacro name { params := 0, body }
  | "numberwithin" =>
    let style ← readOptional?
    let name ← readWord t
    let within ← readWord t
    needCounter t name
    needCounter t within
    if name == within || ((← docSt).counters.allWithin name).contains within then
      failAt t s!"Counter '{within}' is within '{name}' already"
    modifyDoc fun d => { d with counters := d.counters.addReset name within }
    let body := #[csT ("the" ++ within) t] ++ textToks t "." ++
      style.getD #[csT "arabic" t] ++ textToks t ("{" ++ name ++ "}")
    let before := (← vars).pageFormat
    defineMacro ("the" ++ name) { params := 0, body }
    notePageFormat before
  | "part" => part t
  | "leantex@afterpart" => afterPart t
  | "leantex@nobreakv" => pushV (.penalty 10000)
  | "appendix" =>
    endParagraph
    for c in ["section", "subsection"] do setCounter c 0
    let body := tokenize "\\Alph{section}"
    modifyVars fun v => { v with macros := v.macros.insert "thesection" { params := 0, body } }
  | "color" =>
    let c ← readColor t
    flushRun
    modifyVars fun v => { v with key := { v.key with color := some c } }
    inject t #[csT "leantex@ignorespaces" t]
  | "textcolor" =>
    let c ← readColor t
    let body ← readArg t
    startParagraph
    inject t (#[Tok.char '{' 1 t.pos, csT "leantex@setcolor" t, Tok.char '{' 1 t.pos] ++
      textToks t c ++ #[Tok.char '}' 2 t.pos] ++ body ++ #[Tok.char '}' 2 t.pos])
  | "leantex@setcolor" =>
    let c ← readWord t
    flushRun
    modifyVars fun v => { v with key := { v.key with color := some c } }
  | "definecolor" =>
    let name ← readWord t
    let model ← readWord t
    let value ← readWord t
    let c := if model == "named" then Color.eval? d.colors value else Color.ofModel? model value
    let some c := c | failAt t s!"Bad color '{value}' of the model '{model}'"
    modifyDoc fun d => { d with colors := d.colors.insert name c }
  | "url" | "nolinkurl" | "path" =>
    let pkgs := d.packages
    if !(pkgs.contains "hyperref" || (pkgs.contains "url" && name != "nolinkurl")) then
      return false
    addressText (urlText (← readArg t))
  | "href" =>
    if !d.packages.contains "hyperref" then return false
    let _ ← readArg t
    let body ← readArg t
    startParagraph
    inject t (#[Tok.char '{' 1 t.pos] ++ body ++ #[Tok.char '}' 2 t.pos])
  | "hypersetup" =>
    if !d.packages.contains "hyperref" then return false
    let _ ← readArg t
  | "leantex@null" =>
    if (← get).hmode then push (.box 0 0 0 0 #[]) else appendV (.hbox 0 0 0 0 #[] {})
  | "\uE001" =>
    startParagraph
    let word ← readWord t
    let star := word.startsWith "*"
    beginGroup t
    verbText (unhex (if star then (word.drop 1).toString else word)) (visible := star)
    endGroup t
  | "\uE003" =>
    -- a `comment` environment (LaTeX's `\@bsphack` and `\@esphack`): the spaces after it are
    -- ignored if there is a space before it
    if (← get).hmode then
      flushRun
      if let some (.glue ..) := (← get).hlist.back? then
        inject t #[csT "leantex@ignorespaces" t]
  | "\uE000" =>
    -- `verbatim` (LaTeX's `\@verbatim`): a trivial list whose item starts the first line,
    -- `\vskip\parskip` (the list's, the outer `\parskip`) after the item, `\parskip` zero
    -- inside, every line ended by `\penalty\interlinepenalty`; the lines are set once the
    -- item's label has started the first one
    let hex ← readArg t
    beginGroup t
    beginList t id (trivial := true)
    modifyVars fun v => { v with parIndent := 0, parFillSkip := flushGlue, parSkip := {},
                                 p := { v.p with leftSkip := {}, rightSkip := {} } }
    inject t (#[csT "item" t, csT "relax" t, csT "leantex@verblines" t, .char '{' 1 t.pos] ++
      hex ++ #[.char '}' 2 t.pos])
  | "leantex@verblines" =>
    let txt := unhex (← readWord t)
    let outer := (((← docSt).lists.back?).map (·.parSep)).getD {}
    flushRun
    modify fun s => { s with vlist := match s.vlist.back? with
      | some (.glue g 3) => s.vlist.pop.push (.glue outer 0) |>.push (.glue g 3)
      | _ => s.vlist.push (.glue outer 0) }
    let ls := (txt.splitOn "\n").toArray
    for h : k in [0:ls.size] do
      if k > 0 then
        modify fun s => { s with noIndent := true }
        startParagraph
      verbText ls[k]
      if ls[k].isEmpty then push (.box 0 0 0 0 #[])
      endParagraph
      pushV (.penalty (← vars).interlinePenalty)
    endList t
    endGroup t
    modifyDoc fun d => { d with endPe := true }
  | "'" | "`" | "^" | "\"" | "~" | "=" | "." | "u" | "v" | "H" | "c" | "r" | "k" =>
    accent t name
  | "i" | "j" | "aa" | "AA" | "ae" | "AE" | "oe" | "OE" | "o" | "O" | "ss" | "l" | "L" =>
    addChar ((specialLetter? name).getD '?')
  | "hrule" =>
    let (w, h, dp) ← ruleSpec t none none none
    endParagraph
    pushV (.rule w (h.getD 26214) (dp.getD 0))
    modify fun s => { s with vPrev := ignoreDepth }
  | "vrule" =>
    let size := (← vars).key.size
    let (w, h, dp) ← ruleSpec t none none none
    startParagraph
    push (← ruleNode (w.getD 26214) (h.getD (size * 3 / 4)) (dp.getD (size / 4)))
  | "newlength" =>
    let some (.cs reg _) := (← readArg t).toList.find? (!·.isSpace)
      | failAt t "Missing length register"
    if (← docSt).lengths.contains reg || (← dimenOf reg).isSome then
      failAt t s!"\\{reg} already defined"
    modifyDoc fun d => { d with lengths := d.lengths.insert reg {} }
  | "addtolength" => addToLength t false
  | "setlength" =>
    let saved := (← get).input
    let arg ← readArg t
    let some (.cs reg _) := arg.toList.find? (!·.isSpace) | unread #[t]; return false
    modify fun s => { s with input := saved }
    if !(← docSt).lengths.contains reg then return false
    addToLength t true
  | "title" => let a ← readArg t; modifyDoc fun d => { d with title := a }
  | "author" => let a ← readArg t; modifyDoc fun d => { d with author := a }
  | "date" => let a ← readArg t; modifyDoc fun d => { d with date := some a }
  | "today" =>
    let (cfg, _) ← read
    inject t (textToks t cfg.today)
  | "and" =>
    let p := t.pos
    inject t (#[csT "end" t, .char '{' 1 p] ++ textToks t "tabular" ++ #[.char '}' 2 p,
      csT "hskip" t] ++ textToks t "1em plus .17fil" ++ #[csT "begin" t, .char '{' 1 p] ++
      textToks t "tabular" ++ #[.char '}' 2 p] ++ textToks t "[t]" ++ #[.char '{' 1 p] ++
      textToks t "c" ++ #[.char '}' 2 p])
  | "maketitle" => makeTitle t
  | "leantex@endtitle" =>
    inject t (← docSt).thanks.flatten
    modifyDoc fun d =>
      { d with inTitle := false, thanks := #[], counters := d.counters.set "footnote" 0 }
  | "leantex@titletext" =>
    let mark ← readWord t
    footnoteText t mark (← readArg t)
  | "leantex@supmark" =>
    let txt ← readWord t
    push (← superscriptBox txt (← vars).key.size)
  | "leantex@strut" =>
    let h := ((← readWord t).toInt?).getD 0
    startParagraph
    push (.rule 0 h 0)
  | "leantex@finalstrut" =>
    if (← get).hmode then
      flushRun
      modify fun s => { s with hlist := match s.hlist.back? with
                               | some (.glue ..) => s.hlist.pop
                               | _ => s.hlist }
      push (.penalty 10000)
      push (.rule 0 0 (strutDepth (← vars).baselineSkip.width))
  | "item" => item t
  | "leantexprobe" =>
    let (cfg, _) ← read
    if !cfg.probes then return false
    probe (← readWord t)
  | "leantex@endtabular" => endTabular t
  | "hline" => hline t
  | "multicolumn" => multicolumn t
  | "leantex@labelbox" => labelBox t
  | "leantex@joinlabels" => joinLabels
  | "leantex@parboxrestore" => parboxRestore (← vars).p.hsize
  | "leantex@fitlast" => fitLast t
  | "leantex@fitleft" => fitLabel t true
  | "leantex@endlist" => endList t
  | "leantex@biblist" => bibList t
  | "leantex@bibcite" => bibCite t
  | "bibitem" => bibItem t
  | "cite" => cite t
  | "\\" =>
    if (← curTable).isSome then
      endRow t
      return true
    if !(← vars).crPar then return false
    let _ ← readStar
    let skip ← readOptional?
    endParagraph
    -- LaTeX's `\@centercr` cancels the next paragraph skip, including stretch and shrink.
    pushV (.glue (negGlue (← vars).parSkip) 0)
    if let some sk := skip then
      let saved := (← get).input
      modify fun s => { s with input := sk.reverse }
      let g ← readGlue t
      modify fun s => { s with input := saved }
      pushV (.glue g 0)
  | "flushright" | "flushleft" | "center" =>
    -- the environments' commands used as declarations (`{\flushright …}`): LaTeX starts their
    -- trivial list and never ends it
    let _ ← beginListEnv t name
  | "centering" | "raggedright" | "raggedleft" =>
    let (ls, rs, pf) := match name with
      | "centering" => (flushGlue, flushGlue, ({} : Glue))
      | "raggedright" => ({}, flushGlue, flushGlue)
      | _ => (flushGlue, {}, {})
    modifyVars fun v => { v with p := { v.p with leftSkip := ls, rightSkip := rs },
                                 parIndent := 0, parFillSkip := pf, crPar := true }
  | "par" =>
    -- directly after an `\item`, LaTeX is still between paragraphs
    if !(← holdLabel) then
      if !(← get).hmode then modifyDoc fun d => { d with endPe := false }
      return false
  | "tableofcontents" => tableOfContents t
  | "begingroup" => beginGroup t
  | "endgroup" => closeGroup t
  | "null" => inject t #[csT "hbox" t, .char '{' 1 t.pos, .char '}' 2 t.pos]
  | "label" =>
    discard holdLabel
    label t
  | "ref" => reference t false false
  | "pageref" => reference t true false
  | "eqref" => reference t false true
  | "newcounter" =>
    let n ← readWord t
    let within ← readOptional?
    if ← hasCounter n then failAt t s!"Counter '{n}' already defined"
    defineCounter n ((within.map fun w => (tokText w).trimAscii.toString))
  | "setcounter" =>
    let n ← readWord t
    let v ← readNumberArg t
    needCounter t n
    setCounter n v
  | "addtocounter" =>
    let n ← readWord t
    let v ← readNumberArg t
    needCounter t n
    addToCounter n v
  | "stepcounter" => stepCounter t (← readWord t)
  | "refstepcounter" => refStepCounter t (← readWord t)
  | "value" =>
    let n ← readWord t
    needCounter t n
    inject t (textToks t (toString (← counterValue n)))
  | "the" =>
    match ← next? with
    | some (.cs "value" _) =>
      let n ← readWord t
      needCounter t n
      inject t (textToks t (toString (← counterValue n)))
    | some u => failAt u "\\the is supported before \\value only"
    | none => failAt t "Missing argument of \\the"
  | "arabic" | "roman" | "Roman" | "alph" | "Alph" | "fnsymbol" =>
    let n ← readWord t
    needCounter t n
    let st := (NumberStyle.ofName? name).getD .arabic
    match st.format? (← counterValue n) with
    | some s => inject t (textToks t s)
    | none => failAt t "Counter too large"
  | "newpage" => newPage
  | "clearpage" | "cleardoublepage" => clearPage
  | "caption" => caption t
  | "leantex@captionfit" => captionFit t
  | "leantex@endfloat" =>
    endParagraph
    pushV (.glue {} 0)
  | "rule" =>
    let r ← readOptional?
    let raise ← match r with
      | some ts => dimOf t ts
      | none => pure 0
    let w ← dimOf t (← readArg t)
    let h ← dimOf t (← readArg t)
    startParagraph
    push (.box w (h + raise) (max 0 (-raise)) 0 #[← ruleNode w (h + raise) (-raise)])
  | "pagebreak" =>
    let n ← readPriority t
    if (← get).hmode then
      let space ← afterSpace
      adjustV (.penalty (-(breakPenalty n)))
      esphack space
    else
      pushV (.penalty (-(breakPenalty n)))
  | "linebreak" | "nolinebreak" =>
    -- LaTeX's `\@no@lnbk`: the last glue taken off, the penalty, the glue put back after it
    -- and the spaces that follow ignored; an error between paragraphs
    let n ← readPriority t
    if !(← get).hmode then failAt t s!"\\{name}: there's no line here to end"
    flushRun
    let saved := match (← get).hlist.back? with
      | some (.glue g st) => some (g, st)
      | _ => none
    if saved.isSome then modify fun s => { s with hlist := s.hlist.pop }
    let pen := breakPenalty n
    push (.penalty (if name == "linebreak" then -pen else pen))
    if let some (g, st) := saved then
      push (.glue g st)
      inject t #[csT "leantex@ignorespaces" t]
  | "nopagebreak" =>
    let n ← readPriority t
    if (← get).hmode then
      let space ← afterSpace
      adjustV (.penalty (breakPenalty n))
      esphack space
    else
      pushV (.penalty (breakPenalty n))
  | "vfill" =>
    endParagraph
    pushV (.glue { stretch := 65536, stretchOrder := 2 } 0)
  | "vfil" =>
    endParagraph
    pushV (.glue { stretch := 65536, stretchOrder := 1 } 0)
  | "vskip" =>
    let g ← readGlue t
    endParagraph
    pushV (.glue g 0)
  | "smallskip" | "medskip" | "bigskip" =>
    -- `\vspace{\smallskipamount}` …: after the current line in a paragraph
    let k : Int := if name == "smallskip" then 1 else if name == "medskip" then 2 else 4
    vspace { width := 3 * k * 65536, stretch := k * 65536, shrink := k * 65536 }
  | "addvspace" =>
    let g ← readGlueArg t
    if (← get).hmode then failAt t "Something's wrong--perhaps a missing \\item"
    addVSpace g
  | "pagestyle" =>
    let st ← readWord t
    if st != "plain" && st != "empty" then
      failAt t s!"Page style '{st}' is not available (plain and empty are)"
    let _ ← pageOp (.style st)
  | "thispagestyle" =>
    let st ← readWord t
    if st != "plain" && st != "empty" then
      failAt t s!"Page style '{st}' is not available (plain and empty are)"
    let _ ← pageOp (.thisStyle st)
  | "pagenumbering" =>
    -- the counter goes to 1, and `\thepage` prints it in the style, in every group
    let st ← readWord t
    if (NumberStyle.ofName? st).isNone then failAt t s!"Unknown page numbering '{st}'"
    setCounter "page" 1
    let before := (← vars).pageFormat
    let m : Macro := { params := 0, body := tokenize s!"\\{st}\{page}" }
    defineMacro "thepage" m
    let n := (← vars).pageFormat
    modify fun s => { s with groups := s.groups.map fun v =>
      { v with macros := v.macros.insert "thepage" m, pageFormat := n } }
    notePageFormat before
  | _ => return false
  return true
where
  /-- A dimension from tokens. -/
  dimOf (at_ : Tok) (ts : Array Tok) : M Int := do
    let saved := (← get).input
    modify fun s => { s with input := ts.reverse }
    let (d, _) ← readDimen at_
    modify fun s => { s with input := saved }
    return d
  /-- A number argument (`\setcounter{x}{3}`, `{\value{y}}`). -/
  readNumberArg (at_ : Tok) : M Int := do
    let arg ← readArg at_
    let txt ← expandText at_ arg
    match txt.trimAscii.toString.toInt? with
    | some v => return v
    | none => failAt at_ s!"Missing number (got '{txt}')"

end LeAnTeX.Text.Typeset
