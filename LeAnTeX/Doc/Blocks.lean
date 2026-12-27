/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Doc.Tables
import LeAnTeX.Doc.Graphics

/-!
# Blocks: theorems, user environments, equations, verbatim, accents, the title

* **`\newenvironment{name}[n][default]{begin}{end}`** (and `\renewenvironment`): the begin
  code with its arguments, and the end code at `\end`, inside the group of the environment.
* **`\newtheorem{name}{Name}[within]`**, **`\newtheorem{name}[shared]{Name}`**,
  `\newtheorem*` (with `amsthm`): the theorems of the kernel are a trivial list. The item label
  is the bold "Name n" (with the optional note in parentheses), and italic text follows it.
  With `amsthm`, the head ends with a period and `\thm@headsep` (5 pt plus 1 pt minus 1 pt).
  The `definition` and `remark` styles set the text upright. **`proof`** (`amsthm`): an italic
  "Proof." head, the text, and the end mark □ at the right of the last line (the
  `\penalty9999 \hbox{}\nobreak\hfill\quad □` of `\qed`).
* **Equations**: the math layout lays out these environments as one displayed formula:
  * `equation` (numbered, with `\theequation` in parentheses at the right, and amsmath's
    layout when `amsmath` is loaded)
  * `equation*` and `displaymath`
  * `flalign` and `flalign*`, set as `aligned`. Their rows step `equation`, but only one
    number is drawn.

  `\label` inside these environments records the number. `\nonumber` and `\notag` drop the
  number. The environments `align`, `align*`, `gather`, `gather*`, `multline` and `multline*`
  are set row by row, with a number for each row (`alignEnv`).
* **`verbatim`** and **`\verb`**: the raw text in the typewriter font. The raw text is taken
  out of the source before the source is read (`prepareVerbatim`). Each line is a separate
  paragraph with its spaces.
* **Accents** `\'` `` \` `` `\^` `\"` `\~` `\=` `\.` `\u` `\v` `\H` `\c` `\r` `\k` and `\i`, `\j`,
  `\aa`, `\AA`, `\ae`, `\AE`, `\oe`, `\OE`, `\o`, `\O`, `\ss`, `\l`, `\L`. Each gives the
  composed character when the font has it (as LuaLaTeX's Unicode fonts give it). If not, the
  character is built as TeX's `\accent` builds it. The accent is centered over the letter and
  raised by the height of the letter minus the x-height.
* **Rules**: `\hrule` in vertical mode (0.4 pt, the width of the list), `\vrule` in a paragraph
  (0.4 pt wide), both with `width`, `height`, `depth`.
* **Lengths**: `\newlength`, `\setlength` and `\addtolength` of user lengths and of the
  layout lengths.
* **The title**: `\title`, `\author` (`\and` between authors), `\date` (by default `\today`,
  from `Settings.today`), `\thanks`, `\maketitle` and `abstract`. They are set as the article
  class sets them without a title page.
-/

namespace LeAnTeX.Text.Typeset

open LeAnTeX.Doc

/-! ### User environments and theorems -/

/-- `\newenvironment` and `\renewenvironment` (`renew`). -/
def newEnvironment (at_ : Tok) (renew : Bool) : M Unit := do
  let name ← readWord at_
  let n := match ← readOptional? with
    | some ts => ((tokText ts).trimAscii.toString.toNat?).getD 0
    | none => 0
  if n > 9 then failAt at_ "You already have nine parameters"
  let default ← if n > 0 then readOptional? else pure none
  let b ← paramBody (← readArg at_) n
  let e ← readArg at_
  let exists_ := (← docSt).environments.contains name
  if !renew && exists_ then failAt at_ s!"Environment {name} already defined"
  let ed : EnvDef := { params := n, default, begin_ := b, end_ := e }
  modifyDoc fun d => { d with environments := d.environments.insert name ed }

/-- The beginning of a user environment: reads its arguments and puts back its begin code. -/
def beginUserEnv (at_ : Tok) (e : EnvDef) : M Unit := do
  let mut args : Array (Array Tok) := #[]
  if let some d := e.default then args := args.push ((← readOptional?).getD d)
  for _ in [args.size:e.params] do args := args.push (← readArg at_)
  let body := e.begin_.foldl (init := #[]) fun acc b => match b with
    | .param k => acc ++ (args[k - 1]?.getD #[])
    | b => acc.push b
  inject at_ body

/-- `\newtheorem{name}[shared]{Name}[within]` (`star`: unnumbered). -/
def newTheorem (at_ : Tok) : M Unit := do
  let star ← readStar
  let name ← readWord at_
  let shared ← readOptional?
  let printed ← readArg at_
  let within ← readOptional?
  let d ← docSt
  let counter ← if star then pure none
    else match shared with
      | some s => pure (some (tokText s).trimAscii.toString)
      | none => do
        let w := within.map fun w => (tokText w).trimAscii.toString
        let fmt := w.map fun w => s!"\\the{w}.\\arabic\{{name}}"
        defineCounter name w fmt
        pure (some name)
  let td : TheoremDef := { name := printed, counter, style := d.theoremStyle }
  modifyDoc fun d' => { d' with theorems := d'.theorems.insert name td }

/-- The beginning of a theorem (see the module docstring). -/
def beginTheorem (at_ : Tok) (th : TheoremDef) : M Unit := do
  let note ← readOptional?
  let num ← match th.counter with
    | some c => do refStepCounter at_ c; theCounter at_ c
    | none => pure ""
  let ams := (← docSt).packages.contains "amsthm"
  let p := at_.pos
  let lb := Tok.char '{' 1 p
  let rb := Tok.char '}' 2 p
  let sp := #[csT " " at_]
  let numT := if num.isEmpty then #[] else sp ++ textToks at_ num
  let noteT := match note with
    | some n => sp ++ (if ams then #[lb, csT "mdseries" at_] ++ textToks at_ "(" ++ n ++
        textToks at_ ")" ++ #[rb] else textToks at_ "(" ++ n ++ textToks at_ ")")
    | none => #[]
  let remark := ams && th.style == "remark"
  let face := if remark then "itshape" else "bfseries"
  let head := #[lb, csT face at_] ++ th.name ++ numT ++ noteT ++
    (if ams then textToks at_ "." else #[]) ++ #[rb]
  -- amsthm's remark style uses half of the usual theorem skips.
  beginList at_ (fun l =>
    if !remark then l else
    let g := l.topSep
    { l with topSep := { g with width := g.width / 2, stretch := g.stretch / 2,
                                shrink := g.shrink / 2 } }) (trivial := true) (ams := ams)
  let body := if th.style == "plain" || !ams then #[csT "itshape" at_] else #[]
  let sep := if ams then #[csT "hskip" at_] ++ textToks at_ "5pt plus 1pt minus 1pt" else #[]
  -- amsthm puts the head in the paragraph so its spaces participate in line breaking.
  if ams then
    inject at_ (#[csT "item" at_, Tok.char '[' 12 p, Tok.char ']' 12 p] ++ head ++ sep ++
      body ++ #[csT "leantex@ignorespaces" at_])
    return
  let pad := #[csT "hskip" at_, csT "labelsep" at_]
  inject at_ (#[csT "item" at_, Tok.char '[' 12 p] ++ pad ++ head ++
    #[Tok.char ']' 12 p] ++ body)

/-- `proof` (with `amsthm`): an italic head, and the end mark at `\end{proof}`. -/
def beginProof (at_ : Tok) : M Unit := do
  let title ← readOptional?
  let p := at_.pos
  let t := title.getD (textToks at_ "Proof")
  beginList at_ (fun l => { l with topSep := { width := 6 * 65536, stretch := 6 * 65536 } })
    (trivial := true)
  modifyVars fun v =>
    let k : FontKey := { v.key with bold := false, shape := .upright, family := .roman }
    { v with key := k }
  inject at_ (#[csT "item" at_, Tok.char '[' 12 p, csT "hskip" at_, csT "labelsep" at_,
    Tok.char '{' 1 p, csT "itshape" at_] ++ t ++ textToks at_ "." ++
    #[Tok.char '}' 2 p, Tok.char ']' 12 p])

/-- The end mark of a proof (`\qed`): `\penalty9999`, an empty box, `\nobreak\hfill\quad` and
□. -/
def qed (at_ : Tok) : M Unit := do
  startParagraph
  flushRun
  modify fun s => { s with hlist := match s.hlist.back? with
                           | some (.glue ..) => s.hlist.pop
                           | _ => s.hlist }
  push (.penalty 9999)
  push (.box 0 0 0 0 #[])
  push (.penalty 10000)
  push (.glue { stretch := 65536, stretchOrder := 2 } 0)
  let em := (← vars).key.size
  push (.glue { width := em } 0)
  let w := texTimes em 0 50972
  let h := texTimes em 0 44237
  let r : Int := 26214
  push (.box w h 0 0 #[.glue { width := (w - 5 * r / 2) / 2 } 0, .rule r h 0,
    .box (w - 2 * r) h 0 0 #[.rule (w - 2 * r) r 0, .box 0 (h - r) 0 0 #[],
      .kern (-(w - 2 * r)) .explicit, .box (w - 2 * r) h 0 (-(h - r)) #[.rule (w - 2 * r) r 0]],
    .rule r h 0])
  let _ := at_

/-! ### Equations -/

/-- The source of the body of an environment up to its `\end{name}`, as text. `\label{…}`,
`\nonumber` and `\notag` are taken out of it, and the labels are returned. -/
def readEnvBody (at_ : Tok) (name : String) : M (String × Array String × Bool) := do
  let mut out := ""
  let mut labels := #[]
  let mut nonum := false
  let (cfg, _) ← read
  for _ in [0:cfg.maxTokens + 1] do
    match ← next? with
    | none => failAt at_ s!"\\begin\{{name}} ended by the end of the source"
    | some t =>
      match t with
      | .cs "end" _ =>
        let n ← readWord at_
        if n == name then return (out, labels, nonum)
        out := out ++ s!"\\end\{{n}}"
      | .cs "label" _ => labels := labels.push (← readWord at_)
      | .cs "nonumber" _ | .cs "notag" _ => nonum := true
      | t => out := out ++ t.text
  failAt at_ "Equation too long"

/-- The source of the body of an environment up to its `\end{name}`, as text, with nothing
taken out. The alignments use it, because they take labels and `\notag` row by row. -/
def readEnvBodyRaw (at_ : Tok) (name : String) : M (String × Array String × Bool) := do
  let mut out := ""
  let (cfg, _) ← read
  for _ in [0:cfg.maxTokens + 1] do
    match ← next? with
    | none => failAt at_ s!"\\begin\{{name}} ended by the end of the source"
    | some t =>
      match t with
      | .cs "end" _ =>
        let n ← readWord at_
        if n == name then return (out, #[], false)
        out := out ++ s!"\\end\{{n}}"
      | t => out := out ++ t.text
  failAt at_ "Equation too long"

/-- A source with amsmath's `\tag{x}` or `\tag*{x}` taken out, and the tag. The tag has its
text and if it was starred. A starred tag is set without parentheses. The function is linear
in the length of the source. -/
def extractTag (src : String) : String × Option (String × Bool) := Id.run do
  let parts := src.splitOn "\\tag"
  let some first := parts.head? | return (src, none)
  match parts.drop 1 with
  | [] => return (src, none)
  | rest :: more =>
    if (rest.toList.headD ' ').isAlpha then return (src, none)
    let rest := rest.trimAsciiStart.toString
    let star := rest.startsWith "*"
    let r := if star then (rest.drop 1).toString else rest
    let r := r.trimAsciiStart.toString
    if !r.startsWith "{" then return (src, none)
    -- the braced argument, nested braces counted
    let cs := r.toList.toArray
    let mut depth : Nat := 0
    let mut e := 0
    for h : k in [0:cs.size] do
      let c := cs[k]
      if c == '{' then depth := depth + 1
      if c == '}' then
        depth := depth - 1
        if depth == 0 then e := k; break
    let arg := String.ofList (cs.extract 1 e).toList
    let after := String.ofList (cs.extract (e + 1) cs.size).toList
    let rest' := String.join (more.map ("\\tag" ++ ·))
    return (first ++ after ++ rest', some (arg.trimAscii.toString, star))

/-- The box of an amsmath tag: `(x)` (`x` when starred) in the roman font at the current size.
A part of `x` between `$` signs is set as a formula. -/
def tagBox (at_ : Tok) (t : String) (starred : Bool) : M HNode := do
  let tf ← fontFor { (← vars).key with family := .roman, bold := false, shape := .upright }
  let text := if starred then t else "(" ++ t ++ ")"
  let mut out : Array HNode := #[]
  let mut inMath := false
  for part in text.splitOn "$" do
    if inMath then out := out.push (← formula at_ part false)
    else out := out ++ tf.shape part.toList.toArray
    inMath := !inMath
  let (w, _, _, h, d) := measure out
  return .box w h d 0 out

/-- The box of an equation number: `(n)` in the roman font at the current size. -/
def numberBox (num : String) : M HNode := do
  let tf ← fontFor { (← vars).key with family := .roman, bold := false, shape := .upright }
  let g := tf.shape ("(" ++ num ++ ")").toList.toArray
  let (w, _, _, h, d) := measure g
  return .box w h d 0 g

/-- An equation environment (see the module docstring). -/
def equationEnv (at_ : Tok) (name : String) : M Unit := do
  let (src, labels, nonum) ← readEnvBody at_ name
  let (src, tag) := if name == "equation" || name == "equation*" then extractTag src
    else (src, none)
  let numbered := (!name.endsWith "*" || tag.isSome) && name != "displaymath" && !nonum
  let ams := (← docSt).packages.contains "amsmath"
  let base := name.dropEnd (if name.endsWith "*" then 1 else 0) |>.toString
  let math := match base with
    | "align" | "flalign" | "alignat" => s!"\\begin\{aligned}{src}\\end\{aligned}"
    | "gather" | "multline" => s!"\\begin\{gathered}{src}\\end\{gathered}"
    | _ => src
  -- rows of a numbered alignment step the counter; only one number is drawn
  let rows := if base == "equation" || base == "displaymath" then 1
    else (src.splitOn "\\\\").length
  let mut eqno : Option HNode := none
  if numbered then
    -- amsmath steps the counter for a tagged equation too, then takes the step back
    for _ in [0:rows] do refStepCounter at_ "equation"
    if tag.isSome then
      modifyDoc fun d =>
        let v := d.counters.value "equation" - 1
        { d with counters := d.counters.set "equation" v }
    -- a tag's label is its text in braces, as amsmath's `\@currentlabel` keeps it
    let num ← match tag with
      | some (t, _) => pure ("{" ++ t ++ "}")
      | none => theCounter at_ "equation"
    for l in labels do addLabel l num
    eqno := some (← match tag with
      | some (t, starred) => tagBox at_ t starred
      | none => numberBox num)
  -- without a number, the label is the one in force outside
  else for l in labels do addLabel l (← vars).currentLabel
  -- the group the environment opened ends with it
  if name == "displaymath" then startDisplayParagraph true
  displayFormula at_ math eqno (fullWidth := ams)
  modifyDoc fun d => { d with envs := d.envs.pop }
  endGroup at_

/-! ### amsmath's alignments -/

/-- A row of an alignment. It has the source of its cells, the labels in it, and if it is
numbered. It also has the space that `\\[dim]` adds after it. `\notag` and `\nonumber` drop the
number. -/
structure AlignRow where
  /-- The source of the cells. -/
  cells : Array String
  /-- The labels. -/
  labels : Array String := #[]
  /-- `true` if the row is numbered. -/
  numbered : Bool := true
  /-- The source of the `[dim]` after the `\\` of the row, if any. -/
  space : Option String := none
  /-- The `\tag` of the row: its text and if it is starred. -/
  tag : Option (String × Bool) := none
  deriving Inhabited

/-- The body of an alignment, split into rows at `\\` and into cells at `&`, outside braces and
nested environments. `\label{key}`, `\notag` and `\nonumber` are taken out of each row. The
function is linear in the length of the body. -/
def splitAlignRows (src : String) : Array AlignRow := Id.run do
  let cs := src.toList.toArray
  let n := cs.size
  let mut rows : Array AlignRow := #[]
  let mut cells : Array String := #[]
  let mut cur := ""
  let mut labels : Array String := #[]
  let mut numbered := true
  let mut depth : Int := 0
  let mut envDepth : Int := 0
  let mut i := 0
  let at_ := fun (k : Nat) (pat : String) =>
    (List.range pat.length).all fun j => cs[k + j]? == pat.toList[j]?
  for _ in [0:n + 1] do
    if i ≥ n then break
    let c := cs[i]?.getD ' '
    if c == '\\' && depth == 0 && envDepth == 0 && cs[i + 1]? == some '\\' then
      -- a row ends: `\\`, `\\*`, `\\[dim]`
      let mut j := i + 2
      if cs[j]? == some '*' then j := j + 1
      let mut space : Option String := none
      let mut k := j
      for _ in [j:n] do
        if cs[k]? == some ' ' || cs[k]? == some '\n' then k := k + 1 else break
      if cs[k]? == some '[' then
        let mut e := k + 1
        for _ in [k + 1:n] do
          if cs[e]? == some ']' then break
          e := e + 1
        space := some (String.ofList (cs.extract (k + 1) e).toList)
        j := e + 1
      rows := rows.push { cells := cells.push cur, labels, numbered, space }
      cells := #[]
      cur := ""
      labels := #[]
      numbered := true
      i := j
    else if c == '&' && depth == 0 && envDepth == 0 then
      cells := cells.push cur
      cur := ""
      i := i + 1
    else if c == '\\' && depth == 0 && at_ i "\\label" &&
        !((cs[i + 6]?.map Char.isAlpha).getD false) then
      let mut b := i + 6
      for _ in [i + 6:n] do
        if cs[b]? == some ' ' then b := b + 1 else break
      let mut e := b + 1
      for _ in [b + 1:n] do
        if cs[e]? == some '}' then break
        e := e + 1
      labels := labels.push (String.ofList (cs.extract (b + 1) e).toList).trimAscii.toString
      i := e + 1
    else if c == '\\' && (at_ i "\\notag" || at_ i "\\nonumber") &&
        !((cs[i + (if at_ i "\\notag" then 6 else 9)]?.map Char.isAlpha).getD false) then
      numbered := false
      i := i + (if at_ i "\\notag" then 6 else 9)
    else
      if c == '\\' then
        if at_ i "\\begin" then envDepth := envDepth + 1
        if at_ i "\\end" then envDepth := envDepth - 1
        -- a control symbol keeps its character (`\{`, `\&`, `\\` inside a group)
        if let some d := cs[i + 1]? then
          if !d.isAlpha then
            cur := cur.push c |>.push d
            i := i + 2
            continue
      if c == '{' then depth := depth + 1
      if c == '}' then depth := depth - 1
      cur := cur.push c
      i := i + 1
  let last := cells.push cur
  -- an empty last row (after a final `\\`) is dropped
  if !(last.size == 1 && (last[0]?.getD "").trimAscii.isEmpty) then
    rows := rows.push { cells := last, labels, numbered }
  -- each row's `\tag`, taken out of its cells
  return rows.map fun r => Id.run do
    let mut tag := none
    let mut out := #[]
    for c in r.cells do
      let (c', t) := extractTag c
      if t.isSome then tag := t
      out := out.push c'
    return { r with cells := out, tag }

/-- amsmath's `align`, `align*`, `gather`, `gather*`, `multline`, `multline*` as amsmath builds
them. Each is a display whose rows are separate boxes, one after the other on the vertical
list.

* **Vertical**:
  1. `\predisplaypenalty` and `\abovedisplayskip` (never the short skip).
  2. For `align` and `gather`, `\vskip-\jot`. For `multline`, a penalty of 10000.
  3. Each row, with the interline glue of `\baselineskip` plus `\jot`. When the rows come
     closer than `\lineskiplimit`, the glue is `\lineskip` plus `\jot`. Each row has at least
     the height and depth of the strut. After each row come `\interdisplaylinepenalty`
     (10000) and the `\\[dim]` space of the row.
  4. `\postdisplaypenalty` and `\belowdisplayskip`.
* **Horizontal**:
  * The columns of `align` are in pairs, aligned right then left. The source of the left cell
    comes after `{}`, so that a relation keeps its space. Each column is as wide as its widest
    cell. The space that is left is divided equally among the margins and the gaps between
    pairs. The number of these spaces is the number of pairs plus one.
  * The rows of `gather` are centered.
  * The first row of `multline` is flush left and its last row is flush right, `\multlinegap`
    (10 pt) from the margins. The other rows are centered.
  * The number of a row goes flush right in the display width, in the roman font at the
    current size.
* **Numbers**: every row of a numbered environment steps `equation`, but not the rows with
  `\notag` or `\nonumber`. `multline` has one number, on its last row. The `\label` of a row
  records its number.

The math layout lays out the cells in display style. The `\tag{x}` (`\tag*{x}`) of a row is its
number, set as `(x)` (`x`), and the counter is not stepped. Not modeled: `\intertext`, `split`,
`alignat` and `flalign` (set as `aligned`), and a number that does not fit next to its row. -/
def alignEnv (at_ : Tok) (name : String) : M Unit := do
  let (src, _, _) ← readEnvBodyRaw at_ name
  let base := (name.dropEnd (if name.endsWith "*" then 1 else 0)).toString
  let star := name.endsWith "*"
  let rows := splitAlignRows src
  startDisplayParagraph false
  let wasH := (← get).hmode
  if wasH then endParagraph (display := true)
  let v ← vars
  let z := v.lineWidth.getD v.p.hsize
  let sh := v.totalLeftMargin
  let jot : Int := 3 * 65536
  let (strutH, strutD) := (texTimes v.baselineSkip.width 0 45875,
    texTimes v.baselineSkip.width 0 19661)
  -- the cells, laid out
  let mut laid : Array (Array HNode) := #[]
  for r in rows do
    let mut cs := #[]
    for h : k in [0:r.cells.size] do
      let cell := r.cells[k]
      let src := if base == "align" && k % 2 == 1 then "{}" ++ cell else cell
      -- An empty alignment cell has a position but no formula or glyph.
      if cell.trimAscii.isEmpty then cs := cs.push (.box 0 0 0 0 #[])
      else cs := cs.push (← formula at_ src true)
    laid := laid.push cs
  -- the numbers
  let mut tags : Array (Option HNode) := #[]
  for h : i in [0:rows.size] do
    let r := rows[i]
    let numbered := !star && r.numbered && (base != "multline" || i + 1 == rows.size)
    let labels := if base == "multline" then rows.foldl (init := #[]) (· ++ ·.labels)
      else r.labels
    if let some (t, starred) := r.tag then
      -- amsmath's `\tag`: the text as the number, the counter not stepped
      for l in labels do addLabel l ("{" ++ t ++ "}")
      tags := tags.push (some (← tagBox at_ t starred))
    else if numbered then
      refStepCounter at_ "equation"
      let num ← theCounter at_ "equation"
      for l in labels do addLabel l num
      tags := tags.push (some (← numberBox num))
    else
      for l in labels do addLabel l (← vars).currentLabel
      tags := tags.push none
  -- the columns of `align`
  let ncols := laid.foldl (init := 0) fun m cs => max m cs.size
  let widths := (List.range ncols).toArray.map fun k =>
    laid.foldl (init := (0 : Int)) fun m cs => max m ((cs[k]?.map HNode.width).getD 0)
  let total := widths.foldl (· + ·) 0
  let pairs := (ncols + 1) / 2
  let gap := if pairs == 0 then 0 else max 0 ((z - total) / (pairs + 1))
  let anyTag := tags.any (·.isSome)
  -- the vertical list
  pushV (.penalty v.preDisplayPenalty)
  pushV (.glue v.aboveDisplaySkip 4)
  if base == "multline" then pushV (.penalty 10000) else pushV (.glue { width := -jot } 0)
  let p ← interline
  let p := { p with baselineSkip := { p.baselineSkip with width := p.baselineSkip.width + jot },
                    lineSkip := { p.lineSkip with width := p.lineSkip.width + jot } }
  for h : i in [0:rows.size] do
    let cs := laid[i]?.getD #[]
    let tag := tags[i]?.getD none
    let rh := cs.foldl (init := strutH) fun m c => max m c.height
    let rd := cs.foldl (init := strutD) fun m c => max m c.depth
    let (rh, rd) := match tag with
      | some t => (max rh t.height, max rd t.depth)
      | none => (rh, rd)
    let cellBox := fun (c : HNode) => HNode.box c.width c.height c.depth 0 #[c]
    let tagNodes := fun (x : Int) => match tag with
      | some t => #[HNode.kern (z - t.width - x) .explicit, t]
      | none => #[]
    let (content, width) : Array HNode × Int :=
      if base == "align" then Id.run do
        let mut out := #[]
        let mut x : Int := 0
        let mut col : Int := 0
        for k in [0:ncols] do
          if k % 2 == 0 then col := col + gap
          let w := widths.getD k 0
          let c := cs[k]?
          let cw := (c.map HNode.width).getD 0
          let at_x := if k % 2 == 0 then col + w - cw else col
          if let some c := c then
            out := out.push (.kern (at_x - x) .explicit) |>.push (cellBox c)
            x := at_x + cw
          col := col + w
        if anyTag then
          let t := tagNodes x
          return (out ++ (if t.isEmpty then #[HNode.kern (z - x) .explicit] else t), z)
        return (out.push (.kern (col - x) .explicit), col)
      else if base == "gather" then
        let c := cs[0]?.getD (.box 0 0 0 0 #[])
        -- The gather indent is computed by dividing the free width by two.
        let x := (z - c.width).tdiv 2
        let t := tagNodes (x + c.width)
        (#[HNode.kern x .explicit, cellBox c] ++
          (if t.isEmpty then #[HNode.kern (z - x - c.width) .explicit] else t), z)
      else
        -- multline: the content directly in the row
        let c := cs[0]?.getD (.box 0 0 0 0 #[])
        let gapM : Int := 10 * 65536
        let x := if i == 0 && rows.size > 1 then gapM
          else if i + 1 == rows.size && rows.size > 1 then
            z - gapM - c.width - (match tag with | some t => t.width | none => 0)
          else half (z - c.width)
        let t := tagNodes (x + c.width)
        (#[HNode.kern x .explicit, c] ++
          (if t.isEmpty then #[HNode.kern (z - x - c.width) .explicit] else t), z)
    let s ← get
    let (l, pd) := LeAnTeX.Doc.appendBox s.vlist p s.vPrev (.hbox width rh rd sh content {})
    set { s with vlist := l, vPrev := pd }
    let y ← stack rh rd
    let line : Line := { nodes := content, width, indent := 0, natural := width, height := rh,
                         depth := rd, glue := {} }
    modify fun s => { s with lines := s.lines.push (line, y), width := v.p.hsize }
    pushV (.penalty 10000)
    let space ← match (rows[i]?.bind (·.space)) with
      | some d => dimFrom at_ (textToks at_ d)
      | none => pure 0
    pushV (.glue { width := space } 0)
  pushV (.penalty v.postDisplayPenalty)
  pushV (.glue v.belowDisplaySkip 5)
  if wasH then
    modify fun s => { s with noIndent := true, afterDisplay := true }
    startParagraph
  if let some t ← nextNonSpace? then unread #[t]
  modifyDoc fun d => { d with envs := d.envs.pop }
  endGroup at_

/-! ### Verbatim -/

/-- The hexadecimal digits of the UTF-8 bytes of a text. -/
def hexOf (s : String) : String :=
  String.join (s.toUTF8.toList.map fun b =>
    let h := fun (n : Nat) => (Nat.toDigits 16 n).headD '0'
    s!"{h (b.toNat / 16)}{h (b.toNat % 16)}")

/-- The text whose UTF-8 bytes the hexadecimal digits give (empty for invalid text). -/
def unhex (s : String) : String := Id.run do
  let cs := s.toList.toArray
  let v := fun (c : Char) => if c.isDigit then c.toNat - '0'.toNat else c.toNat - 'a'.toNat + 10
  let mut bytes : ByteArray := .empty
  for i in [0:cs.size / 2] do
    bytes := bytes.push (v (cs[2 * i]?.getD '0') * 16 + v (cs[2 * i + 1]?.getD '0')).toUInt8
  return (String.fromUTF8? bytes).getD ""

/-- A piece of the prepared source (`Prepared`) that begins at `out`. If it is `copied`, its
characters are the characters of the source from `src` on. If not, it stands for the text of the
source that begins at `src`. -/
structure Piece where
  /-- The offset of the piece in the prepared source. -/
  out : Nat
  /-- The offset in the source. -/
  src : Nat
  /-- `true` if the piece is a copy. -/
  copied : Bool
  deriving Inhabited, Repr

/-- A source after `prepareVerbatim`: the text that the front end reads, and its pieces in
order. -/
structure Prepared where
  /-- The text. -/
  text : String
  /-- The pieces. -/
  pieces : Array Piece := #[]
  deriving Inhabited

/-- The offset in the source of the offset `pos` in the prepared source. The pieces are in order,
so the search halves them. -/
def sourcePos (pieces : Array Piece) (pos : Nat) : Nat := Id.run do
  let mut lo := 0
  let mut hi := pieces.size
  for _ in [0:pieces.size] do
    if hi ≤ lo + 1 then break
    let mid := (lo + hi) / 2
    if (pieces[mid]?.any (·.out ≤ pos)) then lo := mid else hi := mid
  match pieces[lo]? with
  | some p => if p.copied then p.src + (pos - p.out) else p.src
  | none => pos

/-- The source with every `verbatim` environment and `\verb` replaced by commands of the front
end that hold the raw text in hexadecimal. These commands are control sequences named by the
private-use characters U+E000 and U+E001. Thus the reader never sees the contents of the
verbatim text. The text of a `\verb*` begins with `*`, which hexadecimal text cannot have.

The function also takes out these texts, which are not read as TeX:

* the `comment` environment, with the package `comment` or `verbatim`, unless the source defines
  an environment of that name. The command named U+E003 takes its place.
* a `%` in the address of `\url` or `\href`, with the package `url` or `hyperref`. The character
  U+E002 takes its place.

Comments are kept as they are (outside verbatim text, a `%` starts a comment). A backslash and
the character after it are one control symbol, so `\\%` starts a comment and `\%` does not. If a
`\begin{verbatim}`, a `\begin{comment}` or a `\verb` is not ended, the result is an error with
its character offset. -/
def prepareVerbatim (src : String) : Except (Nat × String) Prepared := Id.run do
  let begin_ := "\\begin{verbatim}"
  let end_ := "\\end{verbatim}"
  let cs := src.toList.toArray
  let n := cs.size
  let mut out := ""
  -- the length of `out`, and its pieces
  let mut len := 0
  let mut pieces : Array Piece := #[{ out := 0, src := 0, copied := true }]
  let mut packages : List String := []
  let mut ownComment := false
  let mut i := 0
  for _ in [0:n + 1] do
    if i ≥ n then break
    let some c := cs[i]? | break
    let start := i
    let mut made : Option String := none
    if c == '%' then
      -- a comment: copy to the end of the line
      let mut j := i
      for _ in [i:n] do
        if cs[j]? == some '\n' then break
        j := j + 1
      i := j
    else if c == '\\' && startsAt cs i begin_ then
      let s := i + begin_.length
      match find cs s end_ with
      | none => return .error (i, "\\begin{verbatim} not ended")
      | some e =>
        -- the text after the line break that follows \begin{verbatim}
        let s := if cs[s]? == some '\n' then s + 1 else s
        let raw := String.ofList (cs.extract s e).toList
        let raw := if raw.endsWith "\n" then (raw.dropEnd 1).toString else raw
        made := some ("\\\uE000{" ++ hexOf raw ++ "}")
        i := e + end_.length
    else if c == '\\' && startsAt cs i "\\begin{comment}" && !ownComment &&
        (packages.contains "comment" || packages.contains "verbatim") then
      match find cs i "\\end{comment}" with
      | none => return .error (i, "\\begin{comment} not ended")
      | some e =>
        made := some "\\\uE003"
        i := e + "\\end{comment}".length
    else if c == '\\' && (startsAt cs i "\\url" && !(isLetterAt cs (i + 4)) ||
        startsAt cs i "\\href" && !(isLetterAt cs (i + 5))) &&
        (packages.contains "url" || packages.contains "hyperref") then
      -- the address up to its closing brace, with `%` as an ordinary character
      let mut j := i + (if cs[i + 1]? == some 'u' then 4 else 5)
      for _ in [j:n] do
        if cs[j]?.any Char.isWhitespace then j := j + 1 else break
      i := j
      if cs[j]? == some '{' then
        let mut depth := 0
        for _ in [j:n] do
          if cs[j]? == some '{' then depth := depth + 1
          if cs[j]? == some '}' then depth := depth - 1
          j := j + 1
          if depth == 0 then break
        i := j
        let text := cs.extract start j
        if text.contains '%' then
          -- the same number of characters, so the piece is still a copy
          out := out ++ String.ofList (text.map fun c => if c == '%' then '\uE002' else c).toList
          len := len + text.size
          continue
    else if c == '\\' && startsAt cs i "\\verb" && !(isLetterAt cs (i + 5)) then
      let star := cs[i + 5]? == some '*'
      let d := i + 5 + (if star then 1 else 0)
      match cs[d]? with
      | none => return .error (i, "\\verb ended by the end of the source")
      | some delim =>
        let mut j := d + 1
        let mut ok := false
        for _ in [d + 1:n] do
          if cs[j]? == some '\n' then break
          if cs[j]? == some delim then ok := true; break
          j := j + 1
        if !ok then return .error (i, "\\verb ended by end of line")
        made := some ("\\\uE001{" ++ (if star then "*" else "") ++
          hexOf (String.ofList (cs.extract (d + 1) j).toList) ++ "}")
        i := j + 1
    else if c == '\\' then
      if startsAt cs i "\\usepackage" || startsAt cs i "\\RequirePackage" then
        packages := packages ++ namesAfter cs i
      if startsAt cs i "\\newenvironment" || startsAt cs i "\\renewenvironment" then
        if namesAfter cs i == ["comment"] then ownComment := true
      i := min n (i + 2)
    else
      for _ in [i:n] do
        if cs[i]? == some '\\' || cs[i]? == some '%' then break
        i := i + 1
    match made with
    | some t =>
      pieces := pieces.push { out := len, src := start, copied := false }
      out := out ++ t
      len := len + t.length
      pieces := pieces.push { out := len, src := i, copied := true }
    | none =>
      out := out ++ String.ofList (cs.extract start i).toList
      len := len + (i - start)
  return .ok { text := out, pieces }
where
  /-- The names in the first braces after `i`, separated by commas. The search ends after 300
  characters, so that the time stays linear in the source. -/
  namesAfter (cs : Array Char) (i : Nat) : List String := Id.run do
    for k in [i:min cs.size (i + 300)] do
      if cs[k]? == some '{' then
        for e in [k:min cs.size (k + 300)] do
          if cs[e]? == some '}' then
            return ((String.ofList (cs.extract (k + 1) e).toList).splitOn ",").map
              (·.trimAscii.toString)
        return []
    return []
  /-- `true` if `pat` occurs at `i`. -/
  startsAt (cs : Array Char) (i : Nat) (pat : String) : Bool :=
    let p := pat.toList.toArray
    (List.range p.size).all fun k => cs[i + k]? == p[k]?
  /-- The first occurrence of `pat` at or after `i`. -/
  find (cs : Array Char) (i : Nat) (pat : String) : Option Nat := Id.run do
    for k in [i:cs.size] do
      if startsAt cs k pat then return some k
    return none
  /-- `true` if a letter is at `i`. -/
  isLetterAt (cs : Array Char) (i : Nat) : Bool := (cs[i]?.map Char.isAlpha).getD false

/-- Typewriter characters with their spaces kept. Each space is the space of the font or, with
`visible` (`\verb*`), the character ␣. -/
def verbText (s : String) (visible : Bool := false) : M Unit := do
  modifyVars fun v =>
    let k : FontKey := { v.key with family := .mono, bold := false, shape := .upright }
    { v with key := k }
  for c in s.toList do
    if c == ' ' then if visible then addChar '␣' else addSpace (some 1000)
    else if c != '\r' then addChar c
  flushRun

/-! ### Accents -/

/-- The composed character of an accent command and a letter, if Unicode has one. -/
def composeAccent (acc : String) (c : Char) : Option Char :=
  let table : List (String × String × String) :=
    [("'", "aeiouyAEIOUYcCnNsSzZ", "áéíóúýÁÉÍÓÚÝćĆńŃśŚźŹ"),
     ("`", "aeiouAEIOU", "àèìòùÀÈÌÒÙ"),
     ("^", "aeiouAEIOUcCgGhHjJsSwWyY", "âêîôûÂÊÎÔÛĉĈĝĜĥĤĵĴŝŜŵŴŷŶ"),
     ("\"", "aeiouyAEIOUY", "äëïöüÿÄËÏÖÜŸ"),
     ("~", "anoANOiuIU", "ãñõÃÑÕĩũĨŨ"),
     ("=", "aeiouAEIOU", "āēīōūĀĒĪŌŪ"),
     (".", "czeCZEgGI", "ċżėĊŻĖġĠİ"),
     ("u", "agueAGUE", "ăğŭĕĂĞŬĔ"),
     ("v", "cdenrstzCDENRSTZ", "čďěňřšťžČĎĚŇŘŠŤŽ"),
     ("H", "ouOU", "őűŐŰ"),
     ("c", "cgklnrstCGKLNRST", "çģķļņŗşţÇĢĶĻŅŖŞŢ"),
     ("r", "auAU", "åůÅŮ"),
     ("k", "aeiuAEIU", "ąęįųĄĘĮŲ")]
  match table.find? (·.1 == acc) with
  | some (_, from_, to) =>
    let f := from_.toList
    let t := to.toList
    match f.findIdx? (· == c) with
    | some k => t[k]?
    | none => none
  | none => none

/-- The accent character that an accent command draws when it is built as TeX builds it. -/
def accentChar : String → Char
  | "'" => '´' | "`" => '`' | "^" => 'ˆ' | "\"" => '¨' | "~" => '˜' | "=" => '¯' | "." => '˙'
  | "u" => '˘' | "v" => 'ˇ' | "H" => '˝' | "c" => '¸' | "r" => '˚' | "k" => '˛'
  | _ => '´'

/-- An accent command on its argument (see the module docstring). -/
def accent (at_ : Tok) (acc : String) : M Unit := do
  let arg ← readArg at_
  let base := match arg.toList.filter (!·.isSpace) with
    | [.char c _ _] => some c
    | [.cs "i" _] => some 'ı'
    | [.cs "j" _] => some 'ȷ'
    | _ => none
  let some b := base | failAt at_ s!"\\{acc} needs a single letter here"
  let tf ← fontFor (← vars).key
  match composeAccent acc (if b == 'ı' then 'i' else b) with
  | some c =>
    if tf.info.font.glyph c != 0 then addChar c; return
  | none => pure ()
  -- TeX's \accent: the accent centred over the letter and raised
  startParagraph
  let a := tf.shape #[accentChar acc]
  let l := tf.shape #[b]
  let (aw, _, _, ah, ad) := measure a
  let (lw, _, _, lh, _) := measure l
  let (_, ex) ← fontUnits
  let raise := if lh != ex then lh - ex else 0
  let delta := (lw - aw) / 2
  push (.kern delta .accent)
  -- The shift alone raises the measured height and reduces the depth.
  push (.box aw ah ad (-raise) a)
  push (.kern (-aw - delta) .accent)
  for n in l do push n

/-- The special letters (`\ae`, `\ss`, …) and dotless `\i`, `\j`. -/
def specialLetter? : String → Option Char
  | "i" => some 'ı' | "j" => some 'ȷ' | "aa" => some 'å' | "AA" => some 'Å' | "ae" => some 'æ'
  | "AE" => some 'Æ' | "oe" => some 'œ' | "OE" => some 'Œ' | "o" => some 'ø' | "O" => some 'Ø'
  | "ss" => some 'ß' | "l" => some 'ł' | "L" => some 'Ł'
  | _ => none

/-! ### Rules and lengths -/

/-- Reads the `width`, `height` and `depth` keywords of a rule. -/
def ruleSpec (at_ : Tok) (w h d : Option Int) : M (Option Int × Option Int × Option Int) := do
  let mut (w, h, d) := (w, h, d)
  for _ in [0:8] do
    if ← keyword "width" then w := some (← readDimen at_).1
    else if ← keyword "height" then h := some (← readDimen at_).1
    else if ← keyword "depth" then d := some (← readDimen at_).1
    else break
  return (w, h, d)

/-- `\addtolength{\x}{dim}` and `\setlength` of a user length. -/
def addToLength (at_ : Tok) (set_ : Bool) : M Unit := do
  let some (.cs reg _) := (← readArg at_).toList.find? (!·.isSpace)
    | failAt at_ "Missing length register"
  let g ← readGlueArg at_
  let cur ← dimenOf reg
  let d ← docSt
  if d.lengths.contains reg then
    let old := (d.lengths[reg]?).getD {}
    let ng : Glue := if set_ then g else
      { width := old.width + g.width, stretch := old.stretch + g.stretch,
        shrink := old.shrink + g.shrink }
    modifyDoc fun d => { d with lengths := d.lengths.insert reg ng }
  else
    let some c := cur | failAt at_ s!"Undefined length \\{reg}"
    let ng : Glue := if set_ then g else { g with width := c + g.width }
    let ok ← setGlue reg (if isGlueParam reg then ng else { width := ng.width })
    if !ok then failAt at_ s!"\\{reg} cannot be changed"

/-! ### The title -/

/-- `\newpage`: ends the paragraph, then adds `\vskip -\pagedepth` (the last depth of the page,
as LuaLaTeX shows it), `\vfil` and a forced break. It leaves `\prevdepth` as it is. -/
def newPage : M Unit := do
  endParagraph
  pushV (.mark "@pagedepth")
  pushV (.glue { stretch := 65536, stretchOrder := 1 } 0)
  pushV (.penalty (-10000))

/-- `\maketitle` (see the module docstring). It starts a page, and no float goes above the title
on it. The page has the `plain` style. -/
def makeTitle (at_ : Tok) : M Unit := do
  let d ← docSt
  let p := at_.pos
  let lb := Tok.char '{' 1 p
  let rb := Tok.char '}' 2 p
  let (cfg, _) ← read
  let date := d.date.getD (textToks at_ cfg.today)
  let author := d.author
  newPage
  pushV (.mark "@notop")
  modifyDoc fun d => { d with inTitle := true, counterFormats := d.counterFormats }
  inject at_ (#[csT "leantex@null" at_, csT "vskip" at_] ++ textToks at_ "2em" ++
    #[csT "begin" at_, lb] ++ textToks at_ "center" ++ #[rb, lb, csT "LARGE" at_] ++
    d.title ++ #[csT "par" at_, rb, csT "vskip" at_] ++ textToks at_ "1.5em" ++
    #[lb, csT "large" at_, csT "lineskip" at_] ++ textToks at_ "0.5em " ++
    #[csT "begin" at_, lb] ++ textToks at_ "tabular" ++ #[rb] ++ textToks at_ "[t]" ++ #[lb] ++
    textToks at_ "c" ++ #[rb] ++ author ++ #[csT "end" at_, lb] ++ textToks at_ "tabular" ++
    #[rb, csT "par" at_, rb, csT "vskip" at_] ++ textToks at_ "1em" ++
    #[lb, csT "large" at_] ++ date ++ #[rb, csT "end" at_, lb] ++ textToks at_ "center" ++
    #[rb, csT "par" at_, csT "vskip" at_] ++ textToks at_ "1.5em" ++
    #[csT "thispagestyle" at_, lb] ++ textToks at_ "plain" ++ #[rb, csT "leantex@endtitle" at_])

end LeAnTeX.Text.Typeset
