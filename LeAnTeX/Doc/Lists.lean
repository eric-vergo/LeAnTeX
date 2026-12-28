/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Doc.Commands

/-!
# Lists

LaTeX's list environments, as LaTeX's documentation describes `\list` and `\trivlist` and as
LuaLaTeX shows them:

* **The start** (`\@trivlist`):
  * The paragraph before the list ends.
  * `\@topsepadd` is `\topsep`, plus `\partopsep` when the list starts after a blank line (in
    vertical mode).
  * `\parskip` becomes `\parsep`, and `\parindent` becomes `\listparindent`.
  * The lines are `\leftmargin` further in and `\leftmargin + \rightmargin` shorter (LaTeX's
    `\@totalleftmargin` and `\linewidth`).
* **An item** (`\item[label]`):
  * Before the first item: `\addpenalty{-51}` (`\@beginparpenalty`), `\addvspace` of
    `\@topsepadd` plus the outer `\parskip`, and `\addvspace{-\parskip}`. Directly after a
    heading, only `\addvspace` of the outer `\parskip` minus the `\parskip` of the list
    (`\@nbitem`).
  * Before the other items: `\addpenalty{-51}` and `\addvspace{\itemsep}`.
  * The paragraph of the item starts without the indentation, with the label box:
    `\hskip\itemindent \hskip-\labelwidth \hskip-\labelsep`, the label in a box `\labelwidth`
    wide, `\hskip\labelsep`, then `\penalty 0`. The label is flush right. It is at its natural
    width when it is wider, and always for `description`.
  * A numbered list steps its counter (`\refstepcounter`) for an item without its own label.
* **The end** (`\endtrivlist`):
  * The paragraph ends.
  * A final skip is replaced by itself plus the inner `\parskip` minus the outer one.
  * `\addpenalty{-51}` and `\addvspace{\@topsepadd}`.
  * If the next paragraph follows without a blank line, it is not indented (`\@endpe`).
* **Levels**: levels 1 to 4 use the parameters of the class (`\@listi` …). Deeper levels use
  `\leftmarginv` and `\leftmarginvi`. There are at most six levels. A deeper level is an error,
  as in LaTeX. The labels of `itemize` and of `enumerate` follow the level of each environment.
  LaTeX counts these levels separately (`\@itemdepth`, `\@enumdepth`, at most four each). For
  example, an `itemize` inside an `enumerate` inside an `itemize` has the second `itemize`
  label.

The environments are:

* `itemize` (labels •, bold –, ∗, ·)
* `enumerate` (labels `1.`, `(a)`, `i.`, `A.`, and `\ref` texts `1`, `1a`, `1(a)i`, `1(a)iA`)
* `description` (bold labels at their natural width, with the item indented by
  `-\leftmargin`)
* `quote`, `quotation`, `center`, `flushleft`, `flushright` and `trivlist`
* `thebibliography` (with `\bibitem` and `\cite`, see `bibList`).
-/

namespace LeAnTeX.Text.Typeset

open LeAnTeX.Doc

/-- LaTeX's flush glue: `0pt plus 1fil`. -/
def flushGlue : Glue := { stretch := 65536, stretchOrder := 1 }

/-- LaTeX's `\@parboxrestore`, for a box `width` wide: no indentation, no `\parskip`, no margins and
`\sloppy` (with the em of the font that is current now). -/
def parboxRestore (width : Int) : M Unit := do
  let (em, _) ← fontUnits
  modifyVars fun v =>
    { v with
      p := { v.p with hsize := width, leftSkip := {}, rightSkip := {}, parShape := #[],
                      tolerance := 9999, emergencyStretch := 3 * em },
      lineWidth := none, totalLeftMargin := 0, parFillSkip := flushGlue, parIndent := 0,
      parSkip := {}, crPar := false }

/-- `\normalfont` in the size `size` of the class, without a color. -/
def plainFont (size : String) : M Unit := do
  flushRun
  modifyVars fun v => { v with key := { family := .roman, bold := false, shape := .upright,
                                        size := v.key.size } }
  let _ ← setSize size

/-- Takes back the paragraph of an `\item` that has no text yet. LaTeX's `\item` only keeps the
label, and the next paragraph starts with it (`startParagraph`). So a list or a float directly after
an `\item` starts between paragraphs. The result is `true` if a label waits. -/
def holdLabel : M Bool := do
  flushRun
  let s ← get
  if !s.hmode then return s.doc.inLabel
  if s.doc.lists.isEmpty then return false
  let #[label@(.box ..), .penalty 0] := s.hlist | return false
  let vlist : Array VNode := match s.vlist.back? with
    | some (.glue _ 3) => s.vlist.pop
    | _ => s.vlist
  set { s with hmode := false, hlist := #[], adjust := #[], clubMax := false,
               vlist := vlist ++ s.adjust.map Prod.snd,
               doc := { s.doc with inLabel := true, labelBox := some label,
                                   noBreak := s.clubMax } }
  return true

/-- A paragraph that has only the label that waits, if one does (`holdLabel`). -/
def flushLabel : M Unit := do
  if (← docSt).inLabel then
    startParagraph
    endParagraph

/-- Starts a list (`\list` and `\@trivlist`). The function applies the parameters of the level
first. Then it applies `setup` (the settings of the environment). Then it makes the records of
the vertical skips and sets the new margins.

The level is the number of enclosing lists that are not trivial (LaTeX's `\@listdepth`, which
`\trivlist` does not change). Level 1 takes the `\@listi` of the current size. (`\small` and
`\footnotesize` have their own, `Vars.listOne`.) Level 1 keeps the current `\labelwidth`,
because `\@listi` does not set it. Inside a trivial list, this value is 0. Levels 2 to 4 set
`\labelwidth` from their left margin.

A trivial list keeps these values of the enclosing list: the skips, `\rightmargin`,
`\listparindent`, `\linewidth` and `\parindent`. Outside every list, the skips are those of
level 1 of the class. The `\parsep` of a trivial list is the `\parskip` outside it.

With `ams` (amsthm's theorems), the skip above is only `\topsep`, and the skip below is also
only `\topsep` (`\@topsep\thm@preskip`, `\@topsepadd\thm@postskip`). These skips do not include
`\partopsep` and the outer `\parskip`. -/
def beginList (at_ : Tok) (setup : ListLevel → ListLevel) (trivial : Bool := false)
    (ams : Bool := false) : M Unit := do
  let noParList ← holdLabel
  let d ← docSt
  let enclosing := d.lists.back?
  let depth := (d.lists.filter (!·.trivial)).size + 1
  if depth > 6 && !trivial then failAt at_ "Too deeply nested"
  let cp ← classP
  let v0 ← vars
  let one := match v0.listOne with
    | some (t, i, p) => { (cp.lists[0]?.getD default) with topSep := t, itemSep := i, parSep := p }
    | none => cp.lists[0]?.getD default
  let defaultLabel := (cp.lists[0]?.map (·.leftMargin)).getD 0 - cp.labelSep
  -- a trivial list outside every list has the `\topsep` the class's `\@listi` set at the
  -- start (a size command defines its own `\@listi` without carrying it out)
  let lvl := if trivial then enclosing.getD (cp.lists[0]?.getD default)
    else if depth == 1 then one
    else cp.lists[(min depth 4) - 1]?.getD default
  let left := if trivial then 0 else if depth ≤ 4 then lvl.leftMargin else cp.leftMarginDeep
  let labelWidth := if trivial then 0
    else if depth == 1 then (enclosing.map (·.labelWidth)).getD defaultLabel
    else left - cp.labelSep
  let inherited := fun (f : ListLevel → Int) => (enclosing.map f).getD 0
  let base : ListLevel :=
    { lvl with leftMargin := left, labelWidth, labelSep := cp.labelSep,
               rightMargin := if trivial then inherited (·.rightMargin) else 0, itemIndent := 0,
               listParIndent := if trivial then inherited (·.listParIndent) else 0, label := #[],
               counter := none, labelStyle := 0, trivial, naturalLabel := false, env := "" }
  let base := if trivial then { base with parSep := v0.parSkip } else base
  let l := setup base
  let wasV := !(← get).hmode
  if !wasV then endParagraph
  let v ← vars
  let topSepAdd := if wasV && !ams then
      { l.topSep with width := l.topSep.width + l.parTopSep.width,
                      stretch := l.topSep.stretch + l.parTopSep.stretch,
                      shrink := l.topSep.shrink + l.parTopSep.shrink } else l.topSep
  let topSepItem := if ams then l.topSep
    else { topSepAdd with width := topSepAdd.width + v.parSkip.width,
                          stretch := topSepAdd.stretch + v.parSkip.stretch,
                          shrink := topSepAdd.shrink + v.parSkip.shrink }
  let l := { l with topSepAdd, topSepItem, outerParSkip := v.parSkip, newList := true,
                    noParList }
  modifyDoc fun d => { d with lists := d.lists.push l }
  -- `\@trivlist` leaves `\linewidth` and `\parindent` as they are
  let width := (v.lineWidth.getD v.p.hsize) -
    (if trivial then 0 else l.rightMargin + l.leftMargin)
  modifyVars fun v =>
    { v with
      parSkip := l.parSep, parIndent := if trivial then v.parIndent else l.listParIndent,
      lineWidth := some width,
      totalLeftMargin := v.totalLeftMargin + l.leftMargin,
      p := { v.p with leftSkip := {}, rightSkip := {} }, parFillSkip := flushGlue,
      crPar := false }

/-- Changes the record of the innermost list. -/
def modifyList (f : ListLevel → ListLevel) : M Unit :=
  modifyDoc fun d => { d with lists := d.lists.modify (d.lists.size - 1) f }

/-- `\item[label]` (see the module docstring). -/
def item (at_ : Tok) : M Unit := do
  let opt ← readOptional?
  let some l := (← docSt).lists.back?
    | failAt at_ "Lonely \\item--perhaps a missing list environment"
  if (← get).hmode then endParagraph
  let mut outerLabel := none
  if !(l.newList && l.noParList) then flushLabel
  if l.newList then
    if l.noParList then
      -- directly after an outer `\item` (LaTeX's `\@donoparitem`): one line has both labels
      let ls ← lastSkip
      let v ← vars
      let o := l.outerParSkip
      pushV (.glue (negGlue ls) 0)
      pushV (.glue { ls with width := ls.width + o.width - v.parSkip.width,
                             stretch := ls.stretch + o.stretch - v.parSkip.stretch,
                             shrink := ls.shrink + o.shrink - v.parSkip.shrink } 0)
      outerLabel := (← docSt).labelBox
      modifyDoc fun d => { d with inLabel := false, labelBox := none }
    else if !(← docSt).noBreak then
      addPenalty (-51)
      addVSpace l.topSepItem
      addVSpace (negGlue (← vars).parSkip)
    else
      -- right after a heading (LaTeX's `\@nbitem`): `\addvspace` of the outer `\parskip`
      -- less the list's, so that the skip after the heading stays what it was once the
      -- item's paragraph adds the list's `\parskip`
      let ps := (← vars).parSkip
      let o := l.outerParSkip
      addVSpace { o with width := o.width - ps.width, stretch := o.stretch - ps.stretch,
                         shrink := o.shrink - ps.shrink }
  else
    addPenalty (-51)
    addVSpace l.itemSep
  modifyList fun l => { l with newList := false }
  let label ← match opt with
    | some ts => pure ts
    | none => do
      if let some c := l.counter then refStepCounter at_ c
      pure l.label
  let p := at_.pos
  let lb := Tok.char '{' 1 p
  let rb := Tok.char '}' 2 p
  let dim := fun (v : Int) => textToks at_ s!"{v}sp "
  -- `description`'s `\descriptionlabel`: `\hspace\labelsep\normalfont\bfseries` and the label
  let made := if l.env == "thebibliography" && opt.isSome then
      #[csT "hbox" at_, lb] ++ label ++ #[rb, csT "leantex@fitleft" at_, lb] ++
        dim l.labelWidth ++ #[rb]
    else if l.labelStyle == 1 then
      #[lb, csT "hskip" at_] ++ dim l.labelSep ++ #[csT "normalfont" at_, csT "bfseries" at_] ++
        label ++ #[rb]
    else if l.naturalLabel then #[lb] ++ label ++ #[rb]
    else #[csT "leantex@labelbox" at_, lb] ++ dim l.labelWidth ++ #[rb, lb] ++ label ++ #[rb]
  -- the item's paragraph starts with the label box (no indentation)
  modify fun s => { s with noIndent := true }
  startParagraph
  if let some b := outerLabel then
    push (.glue { width := -l.leftMargin } 0)
    push b
    push (.glue { width := l.leftMargin } 0)
  inject at_ (#[csT "hbox" at_, lb, csT "hskip" at_] ++ dim l.itemIndent ++
    #[csT "hskip" at_] ++ dim (-l.labelWidth) ++ #[csT "hskip" at_] ++ dim (-l.labelSep) ++
    made ++ #[csT "hskip" at_] ++ dim l.labelSep ++ #[rb, csT "leantex@joinlabels" at_,
    csT "penalty" at_] ++
    textToks at_ "0 " ++ #[csT "leantex@ignorespaces" at_])

/-- After the label of an `\item`: one box for it and the labels before it in the line. -/
def joinLabels : M Unit := do
  flushRun
  let l := (← get).hlist
  if l.size > 1 then
    let (w, _, _, h, d) := measure l
    modify fun s => { s with hlist := #[.box w h d 0 l] }

/-- A label in a box `w` wide, flush right (see `fitLabel` for a wider label). -/
def labelBox (at_ : Tok) : M Unit := do
  let wTok ← readArg at_
  let label ← readArg at_
  let p := at_.pos
  inject at_ (#[csT "hbox" at_, Tok.char '{' 1 p] ++ label ++ #[Tok.char '}' 2 p,
    csT "leantex@fitlast" at_, Tok.char '{' 1 p] ++ wTok ++ #[Tok.char '}' 2 p])

/-- Set the last box to at least the label width. Optional bibliography labels are flush
left. A wider label retains its natural width.

In `itemize` and `enumerate` the label is in a box of width 0 at the right end of the label width
(`\hss\llap{…}`). So a wider label sticks out into the left margin. -/
def fitLabel (at_ : Tok) (left : Bool) : M Unit := do
  let arg ← readArg at_
  let saved := (← get).input
  modify fun s => { s with input := arg.reverse }
  let (w, _) ← readDimen at_
  modify fun s => { s with input := saved }
  flushRun
  let lap := !left && ["itemize", "enumerate"].contains
    (((← docSt).lists.back?.map (·.env)).getD "")
  match (← get).hlist.back? with
  | some (.box bw h d sh c) =>
    if lap then
      let label := HNode.box 0 h d 0 (#[.glue { width := -bw } 0] ++ c)
      let b := HNode.box w h d sh #[.glue { width := w } 0, label]
      modify fun s => { s with hlist := s.hlist.pop.push b }
    else if bw ≤ w then
      let pad := HNode.glue { width := w - bw } 0
      let b := HNode.box w h d sh (if left then c.push pad else #[pad] ++ c)
      modify fun s => { s with hlist := s.hlist.pop.push b }
  | _ => pure ()

/-- Align the last box to the right in the label width unless the box is wider. -/
def fitLast (at_ : Tok) : M Unit := fitLabel at_ false

/-- Ends a list (see the module docstring). -/
def endList (at_ : Tok) : M Unit := do
  let some l := (← docSt).lists.back? | failAt at_ "internal: no list to end"
  flushLabel
  if (← get).hmode then endParagraph
  if !l.noParList then
    let ls ← lastSkip
    if ls.width > 0 then
      let ps := (← vars).parSkip
      let t : Glue := { ls with width := ls.width + ps.width - l.outerParSkip.width,
                                stretch := ls.stretch + ps.stretch - l.outerParSkip.stretch,
                                shrink := ls.shrink + ps.shrink - l.outerParSkip.shrink }
      pushV (.glue (negGlue ls) 0)
      pushV (.glue t 0)
    modifyDoc fun d => { d with noBreak := false }
    addPenalty (-51)
    addVSpace l.topSepAdd
  modifyDoc fun d => { d with lists := d.lists.pop }

/-- The label of an `itemize` level. -/
def itemizeLabel (at_ : Tok) (depth : Nat) : Array Tok :=
  match depth with
  | 1 => textToks at_ "•"
  | 2 => #[csT "normalfont" at_, csT "bfseries" at_] ++ textToks at_ "–"
  | 3 => textToks at_ "∗"
  | _ => textToks at_ "·"

/-- The counter of an `enumerate` level. -/
def enumCounter (depth : Nat) : String :=
  match depth with | 1 => "enumi" | 2 => "enumii" | 3 => "enumiii" | _ => "enumiv"

/-- The label of an `enumerate` level. -/
def enumLabel (at_ : Tok) (depth : Nat) : Array Tok :=
  let c := enumCounter depth
  let the := #[csT ("the" ++ c) at_]
  match depth with
  | 2 => textToks at_ "(" ++ the ++ textToks at_ ")"
  | _ => the ++ textToks at_ "."

/-- The beginnings of the list environments (see the module docstring). The result is `true`
if `name` is a list environment. -/
def beginListEnv (at_ : Tok) (name : String) : M Bool := do
  -- LaTeX counts the levels of `itemize` and of `enumerate` apart (`\@itemdepth`,
  -- `\@enumdepth`), each to four, inside the six levels of all lists (`\@listdepth`)
  let levels := (← docSt).lists
  let depthOf := fun (env : String) => (levels.filter (·.env == env)).size + 1
  match name with
  | "itemize" =>
    let depth := depthOf "itemize"
    if depth > 4 then failAt at_ "Too deeply nested"
    beginList at_ fun l => { l with label := itemizeLabel at_ depth, env := "itemize" }
  | "enumerate" =>
    let depth := depthOf "enumerate"
    let c := enumCounter depth
    if depth > 4 then failAt at_ "Too deeply nested"
    modifyDoc fun d => { d with counters := d.counters.set c 0 }
    beginList at_ fun l =>
      { l with label := enumLabel at_ depth, counter := some c, env := "enumerate" }
  | "description" =>
    beginList at_ fun l => { l with labelWidth := 0, itemIndent := -l.leftMargin,
                                    naturalLabel := true, labelStyle := 1,
                                    label := #[] }
  | "quote" =>
    beginList at_ fun l => { l with rightMargin := l.leftMargin }
    inject at_ #[csT "item" at_, csT "relax" at_, csT "leantex@ignorespaces" at_]
  | "quotation" =>
    let (em, _) ← fontUnits
    let pi := em + em / 2
    -- An explicit no-indent starts the first paragraph without the label offset.
    let first ← match ← nextNonSpace? with
      | some (.cs "noindent" _) => pure 0
      | some t => do unread #[t]; pure pi
      | none => pure pi
    beginList at_ fun l => { l with listParIndent := pi, itemIndent := first,
                                    rightMargin := l.leftMargin, parSep := { stretch := 65536 } }
    inject at_ #[csT "item" at_, csT "relax" at_, csT "leantex@ignorespaces" at_]
  | "verse" =>
    -- `\list{}{\itemsep\z@ \itemindent -1.5em \listparindent\itemindent
    -- \rightmargin\leftmargin \advance\leftmargin 1.5em}`, `\\` ending the line
    let (em, _) ← fontUnits
    let pi := em + em / 2
    beginList at_ fun l => { l with itemSep := {}, itemIndent := -pi, listParIndent := -pi,
                                    rightMargin := l.leftMargin, leftMargin := l.leftMargin + pi }
    modifyVars fun v => { v with crPar := true }
    inject at_ #[csT "item" at_, csT "relax" at_, csT "leantex@ignorespaces" at_]
  | "thebibliography" =>
    -- `\section*{\refname}`, then the list
    let w ← readArg at_
    let p := at_.pos
    inject at_ (#[csT "section" at_, Tok.char '*' 12 p, Tok.char '{' 1 p] ++
      textToks at_ "References" ++ #[Tok.char '}' 2 p, csT "leantex@biblist" at_,
      Tok.char '{' 1 p] ++ w ++ #[Tok.char '}' 2 p])
  | "trivlist" => beginList at_ id (trivial := true)
  | "center" | "flushleft" | "flushright" =>
    beginList at_ id (trivial := true)
    let (ls, rs, pf) := match name with
      | "center" => (flushGlue, flushGlue, ({} : Glue))
      | "flushleft" => ({}, flushGlue, flushGlue)
      | _ => (flushGlue, {}, {})
    modifyVars fun v => { v with p := { v.p with leftSkip := ls, rightSkip := rs },
                                 parIndent := 0, parFillSkip := pf, crPar := true }
    inject at_ #[csT "item" at_, csT "relax" at_, csT "leantex@ignorespaces" at_]
  | _ => return false
  return true

/-! ### Bibliographies -/

/-- The list of `thebibliography` (`\list{\@biblabel{\@arabic\c@enumiv}}{…}` of the article
class):

* `\labelwidth` is the width of `[w]` for the widest label `w` (the argument of the
  environment).
* `\leftmargin` is `\labelwidth` plus `\labelsep`.
* The items are numbered with `enumiv`, printed in arabic.
* Then `\sloppy` (`\tolerance 9999`, `\emergencystretch 3em`), `\clubpenalty 4000`,
  `\widowpenalty 4000` and a space factor of `1000` after a full stop. -/
def bibList (at_ : Tok) : M Unit := do
  let w ← readArg at_
  let txt ← expandText at_ w
  let tf ← fontFor (← vars).key
  let width := (tf.shape ("[" ++ txt ++ "]").toList.toArray).foldl (· + ·.width) 0
  let (em, _) ← fontUnits
  modifyDoc fun d => { d with counters := d.counters.set "enumiv" 0 }
  let theNum : Macro := { params := 0, body := tokenize "\\arabic{enumiv}" }
  modifyVars fun v => { v with macros := v.macros.insert "theenumiv" theNum }
  let lab := textToks at_ "[" ++ #[csT "theenumiv" at_] ++ textToks at_ "]"
  beginList at_ fun l =>
    { l with labelWidth := width, leftMargin := width + l.labelSep, counter := some "enumiv",
             env := "thebibliography", label := lab }
  modifyVars fun v =>
    { v with p := { v.p with tolerance := 9999, emergencyStretch := 3 * em },
             clubPenalty := 4000, widowPenalty := 4000, periodSf := 1000 }

/-- The key of a citation in the labels: `bib@` and the citation key. -/
def bibKey (key : String) : String := "bib@" ++ key

/-- `\bibitem[label]{key}`: an item whose label is `[label]` flush left in `\labelwidth`, or the
next number. The text of the label is recorded for `\cite` (LaTeX's `\bibcite`). -/
def bibItem (at_ : Tok) : M Unit := do
  let opt ← readOptional?
  let key ← readWord at_
  let some _ := (← docSt).lists.back?
    | failAt at_ "Lonely \\item--perhaps a missing list environment"
  let p := at_.pos
  let lb := Tok.char '{' 1 p
  let rb := Tok.char '}' 2 p
  match opt with
  | some ts =>
    let txt ← expandText at_ ts
    recordLabel (bibKey key) key txt
    -- `\item[\@biblabel{label}\hfill]`: the label left in its box
    inject at_ (#[csT "item" at_, Tok.char '[' 12 p, lb] ++ textToks at_ "[" ++ ts ++
      textToks at_ "]" ++ #[rb, Tok.char ']' 12 p])
  | none =>
    inject at_ (#[csT "item" at_, csT "leantex@bibcite" at_, lb] ++ textToks at_ key ++
      #[rb, csT "leantex@ignorespaces" at_])

/-- After a numbered `\bibitem`: records its number for `\cite`. -/
def bibCite (at_ : Tok) : M Unit := do
  let key ← readWord at_
  let txt ← theCounter at_ "enumiv"
  recordLabel (bibKey key) key txt

/-- `\cite[note]{a,b}`: `[1, 2]` or `[1, note]` from the labels of the previous pass. The keys
are separated by `,\penalty\@m\ ` (LaTeX's `\@citex`). An unknown key prints a bold `?` and is
reported. -/
def cite (at_ : Tok) : M Unit := do
  let note ← readOptional?
  let keys := ((tokText (← readArg at_)).splitOn ",").map (·.trimAscii.toString)
  let p := at_.pos
  let lb := Tok.char '{' 1 p
  let rb := Tok.char '}' 2 p
  let mut body : Array Tok := #[]
  for (k, i) in keys.zipIdx do
    if i > 0 then
      body := body ++ textToks at_ "," ++ #[csT "penalty" at_] ++ textToks at_ "1000" ++
        #[csT " " at_]
    let t ← refText (bibKey k) false
    body := body ++ (if t == "??" then #[lb, csT "bfseries" at_] ++ textToks at_ "?" ++ #[rb]
      else textToks at_ t)
  if let some n := note then body := body ++ textToks at_ ", " ++ n
  inject at_ (textToks at_ "[" ++ #[lb] ++ body ++ #[rb] ++ textToks at_ "]")

/-- `true` if an environment is a list that `endList` ends. -/
def isListEnv (name : String) : Bool :=
  ["itemize", "enumerate", "description", "quote", "quotation", "verse", "trivlist", "center",
    "flushleft", "flushright", "thebibliography"].contains name

end LeAnTeX.Text.Typeset
