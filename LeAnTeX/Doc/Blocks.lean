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

  `\label` inside these environments records the number. `\nonumber` and `\notag` drop the
  number. The environments `align`, `flalign`, `alignat`, `gather` and `multline`, with their
  starred forms, are set row by row, with a number for each row (`alignRows`), with `\intertext`
  between rows. LaTeX's own `eqnarray` is set by `eqnArray`.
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
  endParagraph
  beginList at_ (fun l => { l with topSep := { width := 6 * 65536, stretch := 6 * 65536 } })
    (trivial := true)
  modifyVars fun v =>
    let k : FontKey := { v.key with bold := false, shape := .upright, family := .roman }
    { v with key := k }
  modifyDoc fun d => { d with proofs := d.proofs.push {} }
  -- a symbol of the source is set now, in a list of its own, for a `\qedhere` in a display
  let own := match (← vars).macros["qedsymbol"]? with
    | some m => m.body.size != 1 || !m.body.all (·.isCs "leantex@openbox")
    | none => false
  let symbol := if !own then #[] else
    #[csT "begingroup" at_, csT "leantex@qedframe" at_, csT "hbox" at_, Tok.char '{' 1 p,
      csT "qedsymbol" at_, Tok.char '}' 2 p, csT "endgroup" at_]
  inject at_ (symbol ++ #[csT "item" at_, Tok.char '[' 12 p, csT "hskip" at_, csT "labelsep" at_,
    Tok.char '{' 1 p, csT "itshape" at_] ++ t ++ textToks at_ "." ++
    #[Tok.char '}' 2 p, Tok.char ']' 12 p])

/-- amsthm's `\openbox`: a box `.77778em` wide with a frame of rules of 0.4 pt around a space of
`.6em` in its middle, `.675em` high. -/
def openBox : M HNode := do
  let em := (← vars).key.size
  let w := texTimes em 0 50972
  let h := texTimes em 0 44237
  let inner := texTimes em 0 39322
  let r : Int := 26214
  let side := (w - inner - 2 * r) / 2
  let bar ← ruleNode inner r 0
  let post ← ruleNode r h 0
  return .box w h 0 0 #[.kern side .explicit, post,
    .box inner h 0 0 #[bar, .kern (-inner) .explicit, .box inner r 0 (-(h - r)) #[bar]],
    post, .kern (w - inner - 2 * r - side) .explicit]

/-- The end mark of a proof (`\qed`): `\penalty9999`, an empty box, `\nobreak\hfill\quad` and
`\qedsymbol` (`openBox`, if the source does not define another). -/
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
  if (← vars).macros.contains "qedsymbol" then
    inject at_ #[csT "hbox" at_, Tok.char '{' 1 at_.pos, csT "qedsymbol" at_,
      Tok.char '}' 2 at_.pos]
  else push (← openBox)

/-- The end of a proof: its end mark, if no `\qedhere` set it. -/
def endProof (at_ : Tok) : M Unit := do
  let pending := (((← docSt).proofs.back?).map (·.pending)).getD true
  modifyDoc fun d => { d with proofs := d.proofs.pop }
  if pending then qed at_

/-- Takes `\qedhere` out of the source of a formula. The second part of the result is `true` if
there was one in an open proof, whose end then has no mark. -/
def takeQedHere (src : String) : M (String × Bool) := do
  let parts := src.splitOn "\\qedhere"
  let some first := parts.head? | return (src, false)
  let mut out := first
  let mut found := false
  for p in parts.drop 1 do
    if (p.toList.headD ' ').isAlpha then out := out ++ "\\qedhere" ++ p
    else
      out := out ++ p
      found := true
  if !found then return (src, false)
  if (← docSt).proofs.isEmpty then return (out, false)
  dropQed
  return (out, true)
where
  /-- Notes that the innermost proof has its end mark. -/
  dropQed : M Unit := modifyDoc fun d =>
    { d with proofs := d.proofs.modify (d.proofs.size - 1) fun p => { p with pending := false } }

/-- `\qedhere` in text: the end mark here, and not at the end of the proof. -/
def qedHere (at_ : Tok) : M Unit := do
  if (← docSt).proofs.isEmpty then return
  takeQedHere.dropQed
  qed at_

/-- The box of the end mark, for a display of the innermost proof. -/
def qedBox : M HNode := do
  match ((← docSt).proofs.back?).bind (·.symbol) with
  | some b => return b
  | none => openBox

/-- The end mark inside a formula, where amsthm has no better place for it: `\quad` and the
symbol. -/
def qedInFormula : M (Array HNode) :=
  return #[.glue { width := (← vars).key.size } 0, ← qedBox]

/-- `\[…\]` in a document. A `\qedhere` goes to the place of an equation number. -/
def bracketDisplay (at_ : Tok) : M Unit := do
  let (src, here) ← takeQedHere (← readFormula at_ (·.isCs "]") false)
  displayFormula at_ src (← if here then some <$> qedBox else pure none)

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
  let (src, here) ← takeQedHere src
  let (src, tag) := if name == "equation" || name == "equation*" then extractTag src
    else (src, none)
  let numbered := (!name.endsWith "*" || tag.isSome) && name != "displaymath" && !nonum
  let ams := (← docSt).packages.contains "amsmath"
  let mut eqno : Option HNode := none
  if numbered then
    -- amsmath steps the counter for a tagged equation too, then takes the step back
    refStepCounter at_ "equation"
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
  if here then
    let mark ← qedBox
    let v ← vars
    match eqno with
    | none => displayFormula at_ src (some mark)
    | some b =>
      let b := if ams then underNumber v b mark else
        -- without amsmath the mark comes before the number
        let content := #[mark, HNode.glue { width := v.key.size } 0, b]
        let (w, _, _, h, d) := measure content
        HNode.box w h d 0 content
      displayFormula at_ src (some b) (openFirst := ams)
  else displayFormula at_ src eqno (openFirst := ams)
  modifyDoc fun d => { d with envs := d.envs.pop }
  endGroup at_
where
  /-- The number `b` with the end mark `mark` on a line below it, both at the right. -/
  underNumber (v : Vars) (b mark : HNode) : HNode :=
    let w := max b.width mark.width
    let gap := v.baselineSkip.width - b.depth - mark.height
    let gap := if gap < v.lineSkipLimit then v.lineSkip.width else gap
    let y := b.depth + gap + mark.height
    .box w b.height (y + mark.depth) 0 #[.kern (w - b.width) .explicit, b,
      .kern (-mark.width) .explicit, .box mark.width mark.height mark.depth y #[mark]]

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
  /-- The sources of the `\intertext`s before the row. -/
  before : Array String := #[]
  deriving Inhabited

/-- The body of an alignment, split into rows at `\\` and into cells at `&`, outside braces and
nested environments. `\label{key}`, `\notag` and `\nonumber` are taken out of each row. An
`\intertext{…}` ends the row before it, if there is one. The function is linear in the length of
the body. -/
def splitAlignRows (src : String) : Array AlignRow := Id.run do
  let cs := src.toList.toArray
  let n := cs.size
  let mut rows : Array AlignRow := #[]
  let mut cells : Array String := #[]
  let mut cur := ""
  let mut labels : Array String := #[]
  let mut numbered := true
  let mut before : Array String := #[]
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
      rows := rows.push { cells := cells.push cur, labels, numbered, space, before }
      before := #[]
      cells := #[]
      cur := ""
      labels := #[]
      numbered := true
      i := j
    else if c == '\\' && depth == 0 && envDepth == 0 && at_ i "\\intertext" &&
        !((cs[i + 10]?.map Char.isAlpha).getD false) then
      if !(cells.isEmpty && cur.trimAscii.isEmpty) then
        rows := rows.push { cells := cells.push cur, labels, numbered, before }
        before := #[]
        cells := #[]
        labels := #[]
        numbered := true
      cur := ""
      -- the argument, nested braces counted
      let mut e := i + 10
      let mut open_ := 0
      for _ in [i + 10:n] do
        if cs[e]? == some '\\' then e := e + 2; continue
        if cs[e]? == some '{' then open_ := open_ + 1
        if cs[e]? == some '}' then open_ := open_ - 1
        e := e + 1
        if open_ == 0 && cs[e - 1]? != some ' ' then break
      before := before.push (String.ofList (cs.extract (i + 10) e).toList).trimAscii.toString
      i := e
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
  if !(last.size == 1 && (last[0]?.getD "").trimAscii.isEmpty && before.isEmpty) then
    rows := rows.push { cells := last, labels, numbered, before }
  -- each row's `\tag`, taken out of its cells
  return rows.map fun r => Id.run do
    let mut tag := none
    let mut out := #[]
    for c in r.cells do
      let (c', t) := extractTag c
      if t.isSome then tag := t
      out := out.push c'
    return { r with cells := out, tag }

/-- The horizontal places of an alignment of amsmath (`\measure@`). -/
structure AlignPlaces where
  /-- The left end of the first column (`\eqnshift@`). -/
  shift : Int
  /-- The space between pairs of columns (`\alignsep@`). -/
  sep : Int
  /-- For each row, if its number goes below it, because there is no room beside it. -/
  below : Array Bool

/-- amsmath's `\measure@` and `\calc@shift@align`: the places of the columns in a display `z`
wide. `level` is 0 for `alignat`, 1 for `align` and 2 for `flalign`, `widths` has the widths of
the columns (an even number of them), and `rows` has the widths of the cells and of the number of
each row (0 for none). `tagSep` is `\mintagsep`. The divisions are TeX's, truncated toward
zero. -/
def alignPlaces (level : Nat) (z : Int) (widths : Array Int) (rows : Array (Array Int × Int))
    (tagSep : Int) : AlignPlaces := Id.run do
  let total := widths.foldl (· + ·) 0
  let pairs := widths.size / 2
  let level := if level == 2 && pairs < 2 then 0 else level
  let minSep : Int := if level == 0 then 0 else 10 * 65536
  let free := z - total
  -- the spaces between pairs, and the number of parts that the free width is divided into
  let gaps := if level == 0 then 0 else pairs - 1
  let parts := match level with | 0 => 2 | 1 => pairs + 1 | _ => gaps
  let mut shift := if level == 2 then 0 else free.tdiv parts
  let mut sep := if level == 0 then 0 else free.tdiv parts
  if sep < minSep then
    sep := minSep
    if shift > 0 then shift := (z - total - gaps * sep).tdiv 2
  shift := max 0 shift
  let mut below := rows.map fun _ => false
  for j in [0:rows.size] do
    let i := rows.size - 1 - j
    let (cells, tag) := rows[i]?.getD (#[], 0)
    if tag ≤ 0 then continue
    -- the width up to the end of the last cell, without the spaces between pairs
    let mut used : Int := 0
    let mut rest : Int := 0
    for h : k in [0:cells.size] do
      let w := widths.getD k 0
      if cells[k] > 0 then
        used := used + rest + (if k % 2 == 0 then w else cells[k])
        rest := if k % 2 == 0 then 0 else w - cells[k]
      else rest := rest + w
    let here := min gaps ((cells.size - 1) / 2)
    let share := parts - (gaps - here)
    used := used + tag
    if used + here * minSep + tagSep * (if level == 2 then 1 else 2) > z then
      below := below.setIfInBounds i true
    else if shift + used + here * sep + tag > z then
      let room := (z - used - (if level == 2 then tagSep else 0)).tdiv (max 1 share)
      if room < minSep then
        sep := minSep
        shift := (z - used - here * sep).tdiv 2
      else
        shift := min shift (max 0 room)
        sep := min sep room
  return { shift, sep, below }

/-- amsmath's `\calc@shift@gather`: the left end of a row of `gather` that is `w` wide, with a
number `tag` wide (0 for none) in a display `z` wide, and `true` if the number goes below the row.
The number needs a space `tagSep` on both sides of the row. A row that is nearer to its number than
two times its width moves left by half of it, and a row wider than the display starts at the left
margin. -/
def gatherPlace (z w tag tagSep : Int) : Int × Bool :=
  let below := tag > 0 && 2 * tagSep + w + tag > z
  let free := z - w
  let free := if tag > 0 && !below && free < 4 * tag then free - tag else free
  (max 0 (free.tdiv 2), below)

/-- The warning for a row of a display that is `w` wide in a display `z` wide, if it is too
wide. -/
def warnWide (w z : Int) (src : String) : M Unit := do
  if w > z then
    let msg := s!"overfull display by {w - z} sp: {src.trimAscii.toString.take 40}"
    modify fun s => { s with warnings := s.warnings.push msg }

/-- amsmath's alignments, starred and not: reads the body, sets the `\intertext`s in it, each as
a vertical list of its own, and then the rows (`alignRows`). `alignat` has the number of its
pairs of columns as its argument. -/
def alignEnv (at_ : Tok) (name : String) : M Unit := do
  let pairs ← if name.startsWith "alignat" then do
      let some n := (← readWord at_).toNat? | failAt at_ s!"Missing number of columns of {name}"
      if n == 0 || n > 1000 then failAt at_ s!"Bad number of columns of {name}"
      pure (some n)
    else pure none
  let (body, _, _) ← readEnvBodyRaw at_ name
  let skip := (← vars).baselineSkip.width
  let a : OpenAlign := { name, body, pairs, skip, strutSkip := skip }
  modifyDoc fun d => { d with aligns := d.aligns.push a }
  let mut out := #[]
  if (body.splitOn "\\intertext").length > 1 then
    for r in splitAlignRows body do
      for t in r.before do
        out := out ++ #[csT "begingroup" at_, csT "leantex@intertext" at_] ++ textToks at_ t ++
          #[csT "endgroup" at_]
  inject at_ (out.push (csT "leantex@alignrows" at_))

/-- amsmath's `align`, `flalign`, `alignat`, `gather` and `multline`, with their starred forms, as
amsmath builds them. Each is a display whose rows are separate boxes, one after the other on the
vertical list.

* **Vertical**:
  1. `\predisplaypenalty` and `\abovedisplayskip` (never the short skip).
  2. For `align` and `gather`, `\vskip-\jot`. For `multline`, a penalty of 10000.
  3. Each row, with the interline glue of `\baselineskip` plus `\jot`. When the rows come
     closer than `\lineskiplimit` plus `\jot`, the glue is `\lineskip` plus `\jot`. Each row has at
     least the height and depth of the strut. After each row come `\interdisplaylinepenalty`
     (10000) and the `\\[dim]` space of the row.
  4. `\postdisplaypenalty` and `\belowdisplayskip`.
  5. For an `\intertext`, between two rows: `\postdisplaypenalty`, `\belowdisplayskip`, the box
     of the text, `\predisplaypenalty` and `\abovedisplayskip`.
* **Horizontal**:
  * The columns of `align`, `flalign` and `alignat` are in pairs, aligned right then left. The
    source of the left cell comes after `{}`, so that a relation keeps its space. Each column is
    as wide as its widest cell. The space that is left goes to the margins and the gaps between
    pairs in equal parts (`align`), to the gaps only (`flalign`) or to the margins only
    (`alignat`). A gap is at least `\minalignsep` (10 pt), but there is none in `alignat`
    (`alignPlaces`).
  * The rows of `gather` are centered. A row moves left when its number is near (`gatherPlace`).
  * The first row of `multline` is flush left and its last row is flush right, `\multlinegap`
    (10 pt) from the margins. The other rows are centered. The source of a row comes after `{}`.
    The glue of a row that is too wide shrinks.
  * The number of a row goes flush right in the display width, in the roman font at the
    current size. A number for which the row has no room goes below the row.
  * A row that is wider than the display starts at the left margin and gives a warning.
* **Numbers**: every row of a numbered environment steps `equation`, but not the rows with
  `\notag` or `\nonumber`. `multline` has one number, on its last row. The `\label` of a row
  records its number.

The math layout lays out the cells in display style. The `\tag{x}` (`\tag*{x}`) of a row is its
number, set as `(x)` (`x`), and the counter is not stepped. -/
def alignRows (at_ : Tok) : M Unit := do
  let some a := (← docSt).aligns.back? | failAt at_ "internal: no alignment"
  modifyDoc fun d => { d with aligns := d.aligns.pop }
  let name := a.name
  let base := (name.dropEnd (if name.endsWith "*" then 1 else 0)).toString
  let star := name.endsWith "*"
  -- `none` for `gather` and `multline`, which have no columns
  let level? := match base with
    | "alignat" => some 0 | "align" => some 1 | "flalign" => some 2 | _ => none
  let columns := level?.isSome
  let rows := splitAlignRows a.body
  if let some n := a.pairs then
    if rows.any (·.cells.size > 2 * n) then failAt at_ "Extra & on this line"
  startDisplayParagraph false
  let wasH := (← get).hmode
  if wasH then endParagraph (display := true)
  let v ← vars
  let z := v.lineWidth.getD v.p.hsize
  let sh := v.totalLeftMargin
  let jot : Int := 3 * 65536
  -- the strut of a row, after the first `n` texts of `\intertext`. The rows are set twice, first to
  -- measure them: before the first text, the strut is the one that the last text leaves.
  let strutAfter := fun (n : Nat) =>
    let skip := (if n == 0 then a.strutSkips.back? else a.strutSkips[n - 1]?).getD
      v.baselineSkip.width
    (texTimes skip 0 45875, texTimes skip 0 19661)
  -- the cells, laid out
  let mut laid : Array (Array HNode) := #[]
  let mut marks : Array Bool := #[]
  -- the rows of `multline`, whose glue can shrink
  let mut lines : Array (Option LaidOut) := #[]
  for r in rows do
    let mut mark := false
    let mut cs := #[]
    for h : k in [0:r.cells.size] do
      let (cell, here) ← takeQedHere r.cells[k]
      let src := if columns && k % 2 == 1 || base == "multline" then "{}" ++ cell else cell
      -- An empty alignment cell has a position but no formula or glyph.
      if cell.trimAscii.isEmpty then
        cs := cs.push (.box 0 0 0 0 #[])
        lines := lines.push none
      else
        let l ← layOut at_ src true
        cs := cs.push (← l.pack none)
        lines := lines.push (if here then none else some l)
      if here then
        -- amsthm has a place for the mark in the unnumbered `align*` and `gather*` only
        if name == "align*" || name == "gather*" then mark := true
        else
          let content := (cs.back?.toArray ++ (← qedInFormula))
          let (w, _, _, h, d) := measure content
          cs := cs.pop.push (.box w h d 0 content)
    marks := marks.push mark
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
      tags := tags.push (← if marks.getD i false then some <$> qedBox else pure none)
  -- the columns, in pairs
  let ncols := laid.foldl (init := 2 * a.pairs.getD 0) fun m cs => max m cs.size
  let ncols := ncols + ncols % 2
  let widths := (List.range ncols).toArray.map fun k =>
    laid.foldl (init := (0 : Int)) fun m cs => max m ((cs[k]?.map HNode.width).getD 0)
  let tagSep ← match (← mathFamilies).bind (·.font? 2 0) with
    | some f => pure (texTimes (f.param 6) 0 32768)
    | none => pure (v.key.size / 2)
  let places := alignPlaces (level?.getD 1) z widths
    ((laid.zip tags).map fun (cs, t) => (cs.map HNode.width, (t.map HNode.width).getD 0)) tagSep
  let anyTag := tags.any (·.isSome)
  if columns then
    warnWide (widths.foldl (· + ·) 0) z <|
      String.intercalate " & " (rows[0]?.getD default).cells.toList
  -- the vertical list
  pushV (.penalty v.preDisplayPenalty)
  pushV (.glue v.aboveDisplaySkip 4)
  if base == "multline" then pushV (.penalty 10000) else pushV (.glue { width := -jot } 0)
  let p ← interline
  let p := { p with baselineSkip := { p.baselineSkip with width := p.baselineSkip.width + jot },
                    lineSkip := { p.lineSkip with width := p.lineSkip.width + jot },
                    lineSkipLimit := p.lineSkipLimit + jot }
  let mut text := 0
  for h : i in [0:rows.size] do
    for _ in rows[i].before do
      -- the box of the text keeps no footnotes: they go out after it
      let (notes, content) := (a.texts[text]?.getD #[]).partition (· matches .ins ..)
      let box := (vpack content).toNode
      text := text + 1
      pushV (.penalty v.postDisplayPenalty)
      pushV (.glue v.belowDisplaySkip 0)
      let s ← get
      let (l, pd) := LeAnTeX.Doc.appendBox s.vlist p s.vPrev box
      set { s with vlist := l ++ notes, vPrev := pd }
      pushV (.penalty v.preDisplayPenalty)
      pushV (.glue v.aboveDisplaySkip 0)
    let mut cs := laid[i]?.getD #[]
    let tagWidth := ((tags[i]?.getD none).map HNode.width).getD 0
    let source := (rows[i].cells[0]?).getD ""
    -- the first cell is the row of `gather` and `multline`; `gap` is `\multlinegap` and the space
    -- before the number of a `multline`
    let gap : Int := 10 * 65536
    let (left, below) := match base with
      | "gather" => gatherPlace z ((cs[0]?.map HNode.width).getD 0) tagWidth tagSep
      | "multline" => (0, tagWidth > 0 && ((cs[0]?.map HNode.width).getD 0) + tagWidth + gap > z)
      | _ => (0, places.below.getD i false)
    if base == "gather" then warnWide ((cs[0]?.map HNode.width).getD 0) z source
    if base == "multline" then
      let ends := rows.size > 1 && (i == 0 || i + 1 == rows.size)
      let room := if !ends then z
        else if tagWidth > 0 && !below then z - gap - tagWidth else z - gap
      if let some l := lines[i]?.getD none then
        if l.width > room then
          cs := #[← l.pack (some room)]
          warnWide (l.width - l.shrink[0]?.getD 0) room source
    let (strutH, strutD) := strutAfter text
    -- a number below the row: a box as deep as the cells, then the number on a line of its own. The
    -- depth is amsmath's `\lineht@`: 0 in `gather`, whose `\\` clears it before the number is
    -- placed, and in the first row of `align` the largest depth of all rows, which the pass that
    -- measures them leaves
    let tag := (tags[i]?.getD none).map fun t =>
      if !below then t else
      let deep := if base == "gather" then 0
        else (if i == 0 && columns then laid.flatten else cs).foldl (init := (0 : Int)) fun m c =>
          max m c.depth
      let th := max strutH t.height
      let gap := v.baselineSkip.width - deep - th
      let gap := if gap < v.lineSkipLimit then v.lineSkip.width else gap
      let base := deep + gap + th
      .box t.width 0 (base + max strutD t.depth) 0
        #[.box t.width t.height t.depth base #[t]]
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
      if columns then Id.run do
        let mut out := #[]
        let mut x : Int := 0
        let mut col : Int := places.shift
        for k in [0:ncols] do
          if k % 2 == 0 && k > 0 then col := col + places.sep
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
        let x := left
        let t := tagNodes (x + c.width)
        (#[HNode.kern x .explicit, cellBox c] ++
          (if t.isEmpty then #[HNode.kern (z - x - c.width) .explicit] else t), z)
      else
        -- multline: the content directly in the row
        let c := cs[0]?.getD (.box 0 0 0 0 #[])
        let x := if i == 0 && rows.size > 1 then gap
          else if i + 1 == rows.size && rows.size > 1 then
            z - gap - c.width - (if below then 0 else tagWidth)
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
  -- after rows wider than the line, amsmath's `\black@` sets a box over the last strut
  let rowWidth := if columns then widths.foldl (· + ·) 0 else widths.getD 0 0
  if base != "multline" && rowWidth > z then
    let (strutH, strutD) := strutAfter text
    pushV (.glue { width := -strutH } 0)
    pushV (.glue { width := -strutD } 0)
    pushV (.vbox v.p.hsize strutH strutD 0 #[] {})
  pushV (.penalty v.postDisplayPenalty)
  pushV (.glue v.belowDisplaySkip 5)
  if wasH then
    modify fun s => { s with noIndent := true, afterDisplay := true }
    startParagraph
  if let some t ← nextNonSpace? then unread #[t]
  modifyDoc fun d => { d with envs := d.envs.pop }
  endGroup at_

/-- LaTeX's `eqnarray` and `eqnarray*`: a display whose rows have three cells, set right (in
display style), centered (in text style) and left (in display style), with twice `\arraycolsep`
(5 pt) on both sides of the middle column. The rows are centered together. Each row has
`\baselineskip` as in a paragraph, with `\jot` more after it. Every row steps `equation` and has
its number at the right margin, but not the rows with `\nonumber` and the rows of
`eqnarray*`. -/
def eqnArray (at_ : Tok) (name : String) : M Unit := do
  let (body, _, _) ← readEnvBodyRaw at_ name
  let star := name.endsWith "*"
  let rows := splitAlignRows body
  if rows.any (·.cells.size > 3) then failAt at_ "Too many columns in eqnarray environment"
  startDisplayParagraph false
  let wasH := (← get).hmode
  if wasH then endParagraph (display := true)
  let v ← vars
  let z := v.lineWidth.getD v.p.hsize
  let sh := v.totalLeftMargin
  -- the counter is stepped before the first row and after each numbered row, and the last step is
  -- taken back
  refStepCounter at_ "equation"
  let mut laid : Array (Array HNode × Option HNode) := #[]
  for r in rows do
    let mut cs := #[]
    for h : k in [0:r.cells.size] do
      let (cell, here) ← takeQedHere r.cells[k]
      let n ← if cell.trimAscii.isEmpty then pure (HNode.box 0 0 0 0 #[])
        else formula at_ ("{" ++ cell ++ "}") (k != 1)
      if here then
        let content := #[n] ++ (← qedInFormula)
        let (w, _, _, h, d) := measure content
        cs := cs.push (.box w h d 0 content)
      else cs := cs.push n
    let num ← theCounter at_ "equation"
    for l in r.labels do addLabel l num
    let tag ← if star || !r.numbered then pure none else some <$> numberBox num
    if tag.isSome then refStepCounter at_ "equation"
    laid := laid.push (cs, tag)
  modifyDoc fun d => { d with counters := d.counters.add "equation" (-1) }
  let widths := (Array.range 3).map fun k =>
    laid.foldl (init := (0 : Int)) fun m (cs, _) => max m ((cs[k]?.map HNode.width).getD 0)
  let sep : Int := 10 * 65536
  let total := widths.foldl (· + ·) 0 + 2 * sep
  -- the space on both sides is LaTeX's `\@centering`, `0pt plus 1000pt`; rows that are too wide
  -- start at the left margin, with the numbers at their right end
  warnWide total z (String.intercalate " & " (rows[0]?.getD default).cells.toList)
  let free := max 0 (z - total)
  let centering : Glue := { stretch := 65536000 }
  let setting : GlueSet := { sign := 1, order := 0,
                             ratio := ratio32 free.natAbs (2 * 65536000) }
  let sides := glueSizes setting #[centering, centering]
  let left := sides.getD 0 0
  pushV (.penalty v.preDisplayPenalty)
  pushV (.glue v.aboveDisplaySkip 4)
  let ams := (← docSt).packages.contains "amsmath"
  let penalty := if ams then 10000 else 100
  for h : i in [0:laid.size] do
    let (cs, tag) := laid[i]
    let mut content := #[]
    let mut x : Int := 0
    let mut col := left
    for k in [0:3] do
      let w := widths.getD k 0
      if k > 0 then col := col + sep
      if let some c := cs[k]? then
        let at_x := match k with
          | 0 => col + w - c.width
          | 1 => col + half (w - c.width)
          | _ => col
        content := content.push (HNode.kern (at_x - x) .explicit) |>.push
          (.box c.width c.height c.depth 0 #[c])
        x := at_x + c.width
      col := col + w
    if let some t := tag then
      -- the number is in a box of width 0 at the margin (`\hb@xt@\z@{\hss …}`), and with amsmath in
      -- a box of its own
      let glyphs := match t with | .box _ _ _ _ g => if ams then #[t] else g | t => #[t]
      let margin := left + total + sides.getD 1 0
      content := content.push (.kern (margin - x) .explicit) |>.push
        (.box 0 t.height t.depth 0 (#[.kern (-t.width) .explicit] ++ glyphs))
      x := margin
    content := content.push (.kern (z - x) .explicit)
    let all := cs ++ tag.toArray
    let rh := all.foldl (init := (0 : Int)) fun m c => max m c.height
    let rd := all.foldl (init := (0 : Int)) fun m c => max m c.depth
    appendV (.hbox z rh rd sh content {})
    let y ← stack rh rd
    let line : Line := { nodes := content, width := z, indent := 0, natural := z, height := rh,
                         depth := rd, glue := {} }
    modify fun s => { s with lines := s.lines.push (line, y), width := v.p.hsize }
    if i + 1 < laid.size then
      pushV (.penalty penalty)
      pushV (.glue { width := 3 * 65536 } 0)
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

/-! ### Addresses -/

/-- The text of `\url`: the source of the argument without its spaces, with U+E002 as `%`. -/
def urlText (ts : Array Tok) : Array Char := Id.run do
  let mut out := #[]
  for t in ts do
    for c in t.text.toList do
      if !c.isWhitespace then out := out.push (if c == '\uE002' then '%' else c)
  return out

/-- An address in typewriter characters, with the line breaks of `url.sty`. There, an address is a
formula in which these characters have the classes of operators:

* `:` is a relation, with a penalty of 500 after it
* `.@\/!_|;>])},?&'+=#%` are binary operators, with a penalty of 700 after them
* `(`, `[`, `{` and `<` are opening delimiters, and the others are ordinary.

As in each formula, an operator at the start, or after an operator, a relation or an opening
delimiter, is ordinary, and so is an operator before a relation. There is no penalty at the
end. -/
def addressText (cs : Array Char) : M Unit := do
  startParagraph
  let tf ← fontFor { (← vars).key with family := .mono }
  noteMissing tf cs
  push (.kern 0 .explicit)
  -- the classes: 0 ordinary, 1 operator, 2 relation, 3 opening
  let mut classes : Array Nat := #[]
  for c in cs do
    let k := if c == ':' then 2 else if "([{<".contains c then 3
      else if ".@\\/!_|;>]),?&'+=#%".contains c then 1 else 0
    let last := classes.back?.getD 3
    if k == 1 && last != 0 then classes := classes.push 0
    else
      if k == 2 && last == 1 then classes := classes.pop.push 0
      classes := classes.push k
  for h : i in [0:cs.size] do
    for n in tf.shape #[cs[i]] do push n
    if i + 1 < cs.size then
      match classes.getD i 0 with
      | 1 => push (.penalty 700)
      | 2 => if classes.getD (i + 1) 0 != 2 then push (.penalty 500)
      | _ => pure ()
  push (.kern 0 .explicit)
  modify fun s => { s with sf := 1000 }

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
verbatim text. Each line end of the raw text (CR LF, CR or LF) is a line feed there. The text of a
`\verb*` begins with `*`, which hexadecimal text cannot have.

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
  -- of the packages that the source loads, those that change how the source is read
  let mut comments := false
  let mut addresses := false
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
        if isLineEnd cs j then break
        j := j + 1
      i := j
    else if c == '\\' && startsAt cs i begin_ then
      let s := i + begin_.length
      match find cs s end_ with
      | none => return .error (i, "\\begin{verbatim} not ended")
      | some e =>
        -- the text after the line break that follows \begin{verbatim}
        let s := if cs[s]? == some '\r' && cs[s + 1]? == some '\n' then s + 2
          else if isLineEnd cs s then s + 1 else s
        let raw := lineFeeds cs s e
        let raw := if raw.endsWith "\n" then (raw.dropEnd 1).toString else raw
        made := some ("\\\uE000{" ++ hexOf raw ++ "}")
        i := e + end_.length
    else if c == '\\' && startsAt cs i "\\begin{comment}" && !ownComment && comments then
      match find cs i "\\end{comment}" with
      | none => return .error (i, "\\begin{comment} not ended")
      | some e =>
        made := some "\\\uE003"
        i := e + "\\end{comment}".length
    else if c == '\\' && (startsAt cs i "\\url" && !(isLetterAt cs (i + 4)) ||
        startsAt cs i "\\href" && !(isLetterAt cs (i + 5))) && addresses then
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
          if isLineEnd cs j then break
          if cs[j]? == some delim then ok := true; break
          j := j + 1
        if !ok then return .error (i, "\\verb ended by end of line")
        made := some ("\\\uE001{" ++ (if star then "*" else "") ++
          hexOf (String.ofList (cs.extract (d + 1) j).toList) ++ "}")
        i := j + 1
    else if c == '\\' then
      if startsAt cs i "\\usepackage" || startsAt cs i "\\RequirePackage" then
        let names := namesAfter cs i
        comments := comments || names.contains "comment" || names.contains "verbatim"
        addresses := addresses || names.contains "url" || names.contains "hyperref"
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
  /-- `true` if a line feed or a carriage return is at `i`. -/
  isLineEnd (cs : Array Char) (i : Nat) : Bool := cs[i]? == some '\n' || cs[i]? == some '\r'
  /-- The text from `s` to `e` with each line end (CR LF, CR or LF) as one line feed. -/
  lineFeeds (cs : Array Char) (s e : Nat) : String := Id.run do
    let mut out := ""
    for k in [s:e] do
      let some c := cs[k]? | break
      if c != '\r' then out := out.push c
      else if cs[k + 1]? != some '\n' then out := out.push '\n'
    return out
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
    for v in [ng.width, ng.stretch, ng.shrink] do checkDimen at_ v
    modifyDoc fun d => { d with lengths := d.lengths.insert reg ng }
  else
    let some c := cur | failAt at_ s!"Undefined length \\{reg}"
    let ng : Glue := if set_ then g else { g with width := c + g.width }
    checkDimen at_ ng.width
    let ok ← setGlue reg (if isGlueParam reg then ng else { width := ng.width })
    if !ok then failAt at_ s!"\\{reg} cannot be changed"

/-! ### The title -/

/-- `\newpage`: ends the paragraph, then adds `\vskip` back by `\prevdepth` (at most the
`\maxdepth` of the page, which only the page builder knows), `\vfil` and a forced break. It leaves
`\prevdepth` as it is. Directly after a heading or a list, the next paragraph is an ordinary one.
After an `\item` without text, the label has a line of its own. -/
def newPage : M Unit := do
  flushLabel
  endParagraph
  modifyDoc fun d => { d with noBreak := false, endPe := false
                              afterHeading := d.afterHeading && !d.noBreak }
  pushV (.mark (prevDepthMark (← get).vPrev))
  pushV (.glue { stretch := 65536, stretchOrder := 1 } 0)
  pushV (.penalty (-10000))

/-- `\clearpage`: `\newpage`, then the page builder puts out every float that waits and the rest of
the footnotes. The empty box in it sets `\prevdepth` to 0. -/
def clearPage : M Unit := do
  newPage
  pushV (.mark "@clearpage")
  modify fun s => { s with vPrev := 0 }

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
