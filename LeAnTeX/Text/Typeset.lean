/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Text.Source
import LeAnTeX.Text.Font
import LeAnTeX.Text.Pack
import LeAnTeX.Layout.Alternative
import LeAnTeX.Layout.Display
import LeAnTeX.Doc.State
import LeAnTeX.TeXMath.Front
import LeAnTeX.TeXMath.Setup
import LeAnTeX.TeXMath.Display

/-!
# Typesetting text

The front end of the text layer. LaTeX source goes in, and paragraphs broken into lines come
out. The front end does these steps:

1. It reads the source as TeX does (tokens, macros, groups).
2. It builds the horizontal list of each paragraph. The list holds glyphs through the fonts of
   the caller, interword glue with the TeX space factors, hyphenation points, and formulas
   through the math layout.
3. It breaks the list with the TeX line breaker.
4. It stacks the lines with the TeX interline glue.

## What is understood

* Paragraphs: an empty line or `\par` ends a paragraph. `\noindent`, `\indent`. `\\` and
  `\newline` end a line. `\\[…]` adds space after the line, and `\\*` forbids a page break
  there. `\vspace{…}` adds space between paragraphs, or in a paragraph after the line that it
  is in.
* Spaces: `~`, `\ `, `\,`, `\quad`, `\qquad`, `\enspace`, `\hspace{…}` (and `\hspace*`),
  `\hfill`, `\hfil`, `\hss`, `\hskip`, `\kern`, `\penalty`, `\nobreak`, `\break`,
  `\allowbreak`, `\-`, `\relax`, `\/` (an italic correction of 0).
* Fonts: `\textrm`, `\textsf`, `\texttt`, `\textbf`, `\textmd`, `\textit`, `\textsl`, `\textsc`,
  `\textup`, `\textnormal`, `\emph` (italic inside upright and upright inside italic), the
  declarations `\rmfamily`, `\sffamily`, `\ttfamily`, `\bfseries`, `\mdseries`, `\itshape`,
  `\slshape`, `\scshape`, `\upshape`, `\normalfont`, `\em`. The sizes `\tiny` … `\Huge`
  (LaTeX's ten-point classes) and `\fontsize{…}{…}\selectfont`. The `FontResolver` of the
  caller finds the fonts.
* Boxes: `\hbox{…}`, `\mbox{…}`: unbreakable material at its natural width.
* Formulas: `$…$`, `\(…\)` in a line. `\[…\]`, `$$…$$` displayed, centered on their own line.
  The math layout of LeAnTeX lays them out at the size of the current font.
* Macros: `\newcommand`, `\renewcommand`, `\providecommand` (with their `*` forms), with up to
  nine parameters and a default for the first parameter. `\def` with undelimited parameters
  `#1`…`#9`. Definitions are local to the group that they are made in. Text macros are also
  defined for the formulas (but not those with a default argument).
* Parameters:
  * dimensions: `\hsize`, `\textwidth`, `\linewidth`, `\parindent`, `\emergencystretch`,
    `\hangindent`
  * integers: `\tolerance`, `\pretolerance`, `\looseness`, `\linepenalty`, `\hyphenpenalty`,
    `\exhyphenpenalty`, `\adjdemerits`, `\doublehyphendemerits`, `\finalhyphendemerits`,
    `\hangafter`, `\lefthyphenmin`, `\righthyphenmin`
  * glue: `\leftskip`, `\rightskip`, `\parfillskip`, `\baselineskip`, `\parskip`
  * `\parshape`.

  They are assigned as TeX assigns them (`\tolerance=500`) or with `\setlength`. They are
  local to groups, as in TeX. The paragraph shape is reset after each paragraph.
* Escaped characters `\%`, `\&`, `\#`, `\$`, `\_`, `\{`, `\}`, and `\textbackslash`.

Everything else is an error that names the command. This includes environments, lists and
sectioning, counters, references, floats, tables, accents (`\'e`), `\vadjust`, `\vbox`, and the
programming primitives of TeX. The document layer (`LeAnTeX.Doc`) adds most of these for a
full document. Source is untrusted. These values have caps:

* the source length
* the number of tokens that all macro expansions make together (`Settings.maxTokens`)
* the number of expansions
* the nesting of groups and boxes
* the steps of the line breaker (for each paragraph and over the document,
  `Settings.maxBreakWork`)
* the macros given to the formulas (`Settings.maxFormulaMacros`)
* the text of the page numbers of all pages (`Settings.maxPageText`).

Past a cap, the result is an error that names the cap. The caps count these quantities. They are not
a proved bound on the time of each stage.

## Main definitions

* `FontKey`, `FontResolver`: what the caller gives to name fonts.
* `Settings`: the caps and the hyphenation patterns.
* `typeset`: source to a `Document`.
* `Document`: the fonts used, the lines with their positions, and the warnings.

## Implementation notes

TeX's space factor: the `\sfcode` of a character sets it. The codes are:

* 999 for capitals
* 3000 after `.`, `?`, `!`
* 2000 after `:`
* 1500 after `;`
* 1250 after `,`
* 0 for `)`, `]`, `'` and closing quotes, which leave the space factor unchanged
* 1000 for all other characters.

The TeX rule applies: a code above 1000 right after a capital gives 1000. A space is set from
the current font at the current space factor.

Hyphenation is applied as LuaTeX applies it (found by comparison with its output), with the
current minima. It applies to each run of letters that starts the list or follows a glue, a box
or a character that is not a letter. A letter here is `Char.isAlpha` or a Latin letter of
U+00C0–U+024F. It does not apply to a run that follows a penalty, a kern, a discretionary or an
explicit hyphen. A word whose letters are split over a font change is cut there.
-/

namespace LeAnTeX.Text

/-- The caps on the work, and the language. -/
structure Settings where
  /-- The maximum number of characters of source. -/
  maxSource : Nat := 4000000
  /-- The maximum number of tokens that all macro expansions make together. -/
  maxTokens : Nat := 1000000
  /-- The maximum number of macro expansions. -/
  maxExpansions : Nat := 100000
  /-- The deepest nesting of groups and boxes. -/
  maxDepth : Nat := 200
  /-- The maximum number of steps that the line breaker can take over all paragraphs together.
  Each paragraph also has the limit `LeAnTeX.Text.Params.maxWork`. -/
  maxBreakWork : Nat := 100000000
  /-- The maximum number of macros that all formulas together are given. Each formula gets each
  macro of the text that is defined where the formula is. -/
  maxFormulaMacros : Nat := 50000000
  /-- The maximum number of characters and tokens of the page numbers (`\thepage`) in the feet of
  all pages together. A page number that is only the number in a style (`\arabic{page}`) does not
  count, up to 64 characters. -/
  maxPageText : Nat := 100000
  /-- The hyphenation patterns (`Patterns.english`, LaTeX's default). -/
  patterns : Patterns := Patterns.english
  /-- `true` if the text layer hyphenates. -/
  hyphenate : Bool := true
  /-- The images that a document can include (`\includegraphics`), by the path that it gives:
  their bytes, or `none`. The caller decides which files are reachable. Paths are checked
  before they are asked for (relative, no `..`, and only letters, digits, `.`, `_`, `-`,
  `/`). -/
  images : String → Option ByteArray := fun _ => none
  /-- The maximum number of bytes of an image. -/
  maxImage : Nat := 16777216
  /-- The maximum number of bytes of the distinct images of a document together. Each file
  counts one time, for any number of inclusions. -/
  maxImagesTotal : Nat := 33554432
  /-- Set a document on one continuous page (no page breaks, and floats where they are given).
  This is the web view of the HTML back end. -/
  continuous : Bool := false
  /-- What `\today` prints. The output of a document must not depend on the clock. -/
  today : String := "January 1, 2000"
  /-- The settings for formulas. The macros of the text are added to them. -/
  math : LeAnTeX.Settings := {}
  /-- The metric files of the Computer Modern math fonts (`LeAnTeX.TeXMath.MathFontSet`). With
  these files, the TeX-rule layout (`LeAnTeX.TeXMath`) lays out formulas as TeX's boxes, and
  inline formulas can break after relations and binary operations. Without these files (or
  for a formula that the TeX-rule layout does not build), the KaTeX-compatible layout lays out
  the formula as one box. -/
  mathTfms : Std.HashMap String LeAnTeX.TeXMath.Tfm := {}
  /-- `true` if `\leantexprobe{label}` records the list parameters in force (for the
  comparison with those of LuaLaTeX, `tools/list-params.sh`). When `false`, the command is
  undefined. With probes on, displays also record their glyph boxes in sp. -/
  probes : Bool := false

/-- A macro: its number of parameters, the default of its first parameter (for an optional
first argument), and its body. -/
structure Macro where
  /-- The number of parameters. -/
  params : Nat
  /-- The default of the optional first argument, if it is optional. -/
  default : Option (Array Tok) := none
  /-- The body, with `Tok.param` for the parameters. -/
  body : Array Tok
  /-- The body as source text, for formulas. It is made at most one time for each definition. -/
  source : Thunk String := Thunk.mk fun _ => String.join (body.toList.map Tok.text)
  deriving Inhabited

/-- The values that groups keep local: the font, the macros and the TeX parameters. -/
structure Vars where
  /-- The current font. -/
  key : FontKey := {}
  /-- The macros. -/
  macros : Std.HashMap String Macro := {}
  /-- The number of the definition of `\thepage` that applies (`defineMacro`). A group restores
  it, so two places have the same number if and only if they have the same definition. -/
  pageFormat : Nat := 0
  /-- The parameters of the line breaker. -/
  p : Params := {}
  /-- `\hyphenpenalty`. -/
  hyphenPenalty : Int := 50
  /-- `\exhyphenpenalty`. -/
  exHyphenPenalty : Int := 50
  /-- `\lefthyphenmin`. -/
  leftHyphenMin : Int := 2
  /-- `\righthyphenmin`. -/
  rightHyphenMin : Int := 3
  /-- `\parindent`. -/
  parIndent : Int := 15 * 65536
  /-- `\parfillskip`. -/
  parFillSkip : Glue := { stretch := 65536, stretchOrder := 1 }
  /-- `\baselineskip`. -/
  baselineSkip : Glue := { width := 12 * 65536 }
  /-- `\parskip`. -/
  parSkip : Glue := { stretch := 65536 }
  /-- `\lineskip`. -/
  lineSkip : Glue := { width := 65536 }
  /-- `\lineskiplimit`. -/
  lineSkipLimit : Int := 0
  /-- `\interlinepenalty`. -/
  interlinePenalty : Int := 0
  /-- The space factor code of `.` (`3000`). The LaTeX bibliography sets `1000`. -/
  periodSf : Nat := 3000
  /-- `\clubpenalty`. -/
  clubPenalty : Int := 150
  /-- `\widowpenalty`. -/
  widowPenalty : Int := 150
  /-- `\displaywidowpenalty`. -/
  displayWidowPenalty : Int := 50
  /-- `\brokenpenalty`. -/
  brokenPenalty : Int := 100
  /-- `\predisplaypenalty`. -/
  preDisplayPenalty : Int := 10000
  /-- `\postdisplaypenalty`. -/
  postDisplayPenalty : Int := 0
  /-- `\abovedisplayskip`. -/
  aboveDisplaySkip : Glue := { width := 10 * 65536, stretch := 2 * 65536, shrink := 5 * 65536 }
  /-- `\belowdisplayskip`. -/
  belowDisplaySkip : Glue := { width := 10 * 65536, stretch := 2 * 65536, shrink := 5 * 65536 }
  /-- `\abovedisplayshortskip`. -/
  aboveDisplayShortSkip : Glue := { stretch := 3 * 65536 }
  /-- `\belowdisplayshortskip`. -/
  belowDisplayShortSkip : Glue :=
    { width := 6 * 65536, stretch := 3 * 65536, shrink := 3 * 65536 }
  /-- The left margin of the open lists (LaTeX's `\@totalleftmargin`). -/
  totalLeftMargin : Int := 0
  /-- The width of a line in the open lists (LaTeX's `\linewidth`), when it is not
  `\hsize`. -/
  lineWidth : Option Int := none
  /-- The list skips at level 1 that the current size sets itself (`\topsep`, `\itemsep`,
  `\parsep` of the `\@listi` that `\small` and `\footnotesize` define). `none` for the skips
  of the class. -/
  listOne : Option (Glue × Glue × Glue) := none
  /-- `true` if `\\` ends the paragraph (LaTeX's `\centering`, `\raggedright`,
  `\raggedleft`). -/
  crPar : Bool := false
  /-- LaTeX's `\@currentlabel`: the text that a `\label` records. -/
  currentLabel : String := ""
  deriving Inhabited

/-- The reason that source cannot be typeset. It has a message and the source offset (in
characters) of the token that the message is about, if this offset is known. -/
structure TypesetError where
  /-- The message. -/
  message : String
  /-- The offset in the source. -/
  pos : Nat := 0
  deriving Inhabited, Repr

/-- A set document. It has:

* its fonts, as the glyph nodes index them (the font and the size)
* its lines with their positions (`Line.indent` from the left margin, and `y` the baseline
  below the baseline of the first line)
* its width (`\hsize` of the last paragraph)
* the warnings. -/
structure Document where
  /-- The fonts, as glyph nodes index them. -/
  fonts : Array (FontInfo × Int) := #[]
  /-- The lines, each with its baseline below the baseline of the first line. -/
  lines : Array (Line × Int) := #[]
  /-- The width of the text. -/
  width : Int := 0
  /-- The horizontal list of each paragraph, as the line breaker received it. -/
  paragraphs : Array (Array HNode) := #[]
  /-- Warnings (overfull lines, glue made finite). -/
  warnings : Array String := #[]
  /-- The formulas that the TeX-rule layout refused, although its fonts were there
  (`Typeset.St.mathFallbacks`). -/
  mathFallbacks : Array (Nat × String) := #[]

/-- The maximum number of fallbacks that `fallbackWarning` names one by one. -/
def maxFallbacksNamed : Nat := 3

/-- The warning for formulas that the TeX-rule layout refused and the KaTeX-compatible layout
set instead. It gives how many there are, and the offsets and reasons of the first
`maxFallbacksNamed`. The result is `none` when there are no such formulas. -/
def fallbackWarning (fs : Array (Nat × String)) : Option String :=
  if fs.isEmpty then none
  else
    let named := (fs.extract 0 maxFallbacksNamed).toList.map fun (p, why) =>
      s!"at character {p} ({why})"
    let more := if fs.size > maxFallbacksNamed then ", …" else ""
    let n := if fs.size == 1 then "1 formula" else s!"{fs.size} formulas"
    some s!"{n} set by the KaTeX-compatible layout, which the TeX-rule layout refused: \
      {", ".intercalate named}{more}"

namespace Typeset

/-- A box that is being built: the depth of the group that it closes with, and the list and
space factor outside it. -/
structure BoxFrame where
  /-- The group depth when the box began. -/
  depth : Nat
  /-- The horizontal list outside the box. -/
  outer : Array HNode
  /-- The space factor outside the box. -/
  sf : Nat
  /-- `true` if the box began in vertical mode (then it starts a paragraph). -/
  wasVertical : Bool
  /-- The width that the box is set to (`\hbox to`), if it is not its natural width. -/
  target : Option Int := none

/-- The data of the surrounding list that a nested vertical list saves: one level of TeX's
semantic nest. -/
structure Outer where
  /-- The vertical list outside. -/
  vlist : Array LeAnTeX.Doc.VNode
  /-- Its `\prevdepth`. -/
  vPrev : Int
  /-- `true` if a paragraph was being built outside. -/
  hmode : Bool
  /-- The horizontal list outside. -/
  hlist : Array HNode
  /-- Its pending characters. -/
  run : Array Char
  /-- Their font. -/
  runKey : FontKey
  /-- Its space factor. -/
  sf : Nat
  /-- Its vertical material that waits for the lines. -/
  adjust : Array (Nat × LeAnTeX.Doc.VNode)
  /-- Its `\noindent` state. -/
  noIndent : Bool
  /-- The boxes being built outside. -/
  boxes : Array BoxFrame
  /-- The paragraph flags of the document layer outside (after a heading, the label of an
  item, after an environment). -/
  flags : Bool × Bool × Bool × Option HNode × Bool
  /-- The paragraph flags of the paragraph outside. -/
  par : Bool × Bool × Bool
  deriving Inhabited

/-- A nested vertical list that is being built: its purpose, the group depth that it closes
with, and the data that it saved. -/
structure Frame where
  /-- Its purpose. -/
  kind : LeAnTeX.Doc.FrameKind
  /-- The group depth when it began. -/
  depth : Nat
  /-- The state outside. -/
  outer : Outer
  deriving Inhabited

/-- The state of the front end. -/
structure St where
  /-- The tokens that are still to read, with the next token last. -/
  input : Array Tok
  /-- The tokens that the expansions made. -/
  produced : Nat := 0
  /-- The steps that the line breaker took over all paragraphs up to now. -/
  breakWork : Nat := 0
  /-- Expansions done. -/
  expansions : Nat := 0
  /-- The macros given to the formulas up to now (`Settings.maxFormulaMacros`). -/
  formulaMacros : Nat := 0
  /-- The group stack. The last group is the current group. -/
  groups : Array Vars
  /-- The boxes that are being built, with the innermost last. -/
  boxes : Array BoxFrame := #[]
  /-- `true` if a paragraph is being built. -/
  hmode : Bool := false
  /-- The current horizontal list. -/
  hlist : Array HNode := #[]
  /-- Characters not yet set, in the font `runKey`. -/
  run : Array Char := #[]
  /-- The font of `run`. -/
  runKey : FontKey := {}
  /-- The space factor. -/
  sf : Nat := 1000
  /-- The fonts used, and their indices. -/
  fonts : Array (FontInfo × Int) := #[]
  /-- The index of each font used, by key. -/
  fontIndex : Std.HashMap FontKey Nat := {}
  /-- The lines set. -/
  lines : Array (Line × Int) := #[]
  /-- The bottom of the last box stacked. -/
  cursor : Int := 0
  /-- The depth of the last box stacked (`none` before the first box). -/
  prevDepth : Option Int := none
  /-- `true` if the next paragraph starts without its indentation. -/
  noIndent : Bool := false
  /-- Warnings. -/
  warnings : Array String := #[]
  /-- The characters without a glyph that the warnings name, each with the index of its font. -/
  missing : Std.HashSet (Nat × Char) := {}
  /-- The width of the text. -/
  width : Int := 0
  /-- The horizontal lists of the paragraphs. -/
  paragraphs : Array (Array HNode) := #[]
  /-- The vertical list that is being built (the main list, or that of a nested list). -/
  vlist : Array LeAnTeX.Doc.VNode := #[]
  /-- Its `\prevdepth`. -/
  vPrev : Int := LeAnTeX.Doc.ignoreDepth
  /-- Vertical material made in the paragraph (labels, insertions, `\vadjust`), with the
  index in the horizontal list where it was made. The material goes after the line that holds
  that index. -/
  adjust : Array (Nat × LeAnTeX.Doc.VNode) := #[]
  /-- The nested vertical lists that are being built, with the innermost last. -/
  nest : Array Frame := #[]
  /-- The state of the document layer. -/
  doc : LeAnTeX.Doc.DocState := {}
  /-- `true` if the paragraph that is being built continues a paragraph that a display
  interrupted. There is no `\parskip`. The `\clubpenalty` applies to its first line, because
  TeX numbers the lines after a display from `prev_graf` + 1. -/
  afterDisplay : Bool := false
  /-- `true` if the paragraph that is being built takes no `\clubpenalty` (after a display or
  a heading). -/
  noClub : Bool := false
  /-- `true` if the first line of the paragraph that is being built takes `\clubpenalty` 10000
  (the first paragraph after a heading). -/
  clubMax : Bool := false
  /-- TeX's `\predisplaysize` from the last line set. -/
  preDisplay : Int := -1073741823
  /-- The math families made for each text size (the fonts of the TeX-rule layout). -/
  mathFams : Std.HashMap Int LeAnTeX.TeXMath.Families := {}
  /-- The formulas that the TeX-rule layout refused, although its fonts were there. The
  KaTeX-compatible layout set each of them instead. Each entry is the offset of the formula in
  the source and the reason. -/
  mathFallbacks : Array (Nat × String) := #[]

/-- The monad of the front end. -/
abbrev M := ReaderT (Settings × FontResolver) (StateT St (Except TypesetError))

/-- Fails with a message about token `t`. -/
def failAt {α : Type} (t : Tok) (msg : String) : M α := throw { message := msg, pos := t.pos }

/-- Fails with a message. -/
def fail {α : Type} (msg : String) : M α := throw { message := msg }

/-- The values of the current group. -/
def vars : M Vars := do return (← get).groups.back?.getD {}

/-- Changes the values of the current group. -/
def modifyVars (f : Vars → Vars) : M Unit :=
  modify fun s => { s with groups := s.groups.modify (s.groups.size - 1) f }

/-- The next token, unexpanded. -/
def next? : M (Option Tok) := do
  let s ← get
  match s.input.back? with
  | some t => set { s with input := s.input.pop }; return some t
  | none => return none

/-- Puts tokens back to be read next, in order. -/
def unread (ts : Array Tok) : M Unit :=
  modify fun s => { s with input := s.input ++ ts.reverse }

/-- The next token that is not a space. -/
def nextNonSpace? : M (Option Tok) := do
  for _ in [0:(← get).input.size + 1] do
    match ← next? with
    | some t => if !t.isSpace then return some t
    | none => return none
  return none

/-- Reads the tokens of a balanced group after its `{` was read. -/
def readGroupBody (open_ : Tok) : M (Array Tok) := do
  let mut out := #[]
  let mut depth := 1
  for _ in [0:(← get).input.size + 1] do
    match ← next? with
    | none => failAt open_ "Missing } inserted (runaway argument)"
    | some t =>
      if t.isBegin then depth := depth + 1
      else if t.isEnd then
        depth := depth - 1
        if depth == 0 then return out
      out := out.push t
  failAt open_ "Missing } inserted (runaway argument)"

/-- Reads a macro argument: the contents of a balanced group, or one token. -/
def readArg (at_ : Tok) : M (Array Tok) := do
  match ← nextNonSpace? with
  | none => failAt at_ "Missing argument"
  | some t =>
    if t.isBegin then readGroupBody t
    else if t.isEnd then failAt t "Argument of a command ends the group (missing argument)"
    else return #[t]

/-- Reads an optional argument `[…]` (balanced in braces), if one follows. -/
def readOptional? : M (Option (Array Tok)) := do
  match ← nextNonSpace? with
  | some t@(.char '[' 12 _) =>
    let mut out := #[]
    let mut depth := 0
    for _ in [0:(← get).input.size + 1] do
      match ← next? with
      | none => failAt t "Missing ] (runaway optional argument)"
      | some u =>
        if u.isBegin then depth := depth + 1
        if u.isEnd then depth := depth - 1
        if depth == 0 && u.isChar ']' 12 then return some out
        out := out.push u
    failAt t "Missing ] (runaway optional argument)"
  | some t => unread #[t]; return none
  | none => return none

/-- `true` if a `*` follows (and reads it). -/
def readStar : M Bool := do
  match ← next? with
  | some (.char '*' 12 _) => return true
  | some t => unread #[t]; return false
  | none => return false

/-- Counts the tokens that an expansion makes or reads against the caps. -/
def countExpansion (at_ : Tok) (n : Nat) : M Unit := do
  let (cfg, _) ← read
  let s ← get
  if s.produced + n > cfg.maxTokens then
    failAt at_ s!"Too many tokens: the macros expand to more than {cfg.maxTokens} tokens"
  if s.expansions + 1 > cfg.maxExpansions then
    failAt at_ s!"Too many expansions: more than {cfg.maxExpansions}"
  set { s with produced := s.produced + n, expansions := s.expansions + 1 }

/-- Expands macro `m` named by token `t`: reads its arguments and puts its body back with the
arguments in place of its parameters. -/
def expandMacro (t : Tok) (m : Macro) : M Unit := do
  let mut args : Array (Array Tok) := #[]
  if let some d := m.default then
    args := args.push ((← readOptional?).getD d)
  for _ in [args.size:m.params] do
    args := args.push (← readArg t)
  -- the expansion is counted before it is made. A body that is longer than its expansion, as with
  -- empty arguments, counts itself.
  let size := m.body.foldl (init := 0) fun n b => match b with
    | .param k => n + (args[k - 1]?.getD #[]).size
    | _ => n + 1
  countExpansion t (max size m.body.size)
  let body := m.body.foldl (init := #[]) fun acc b => match b with
    | .param n => acc ++ (args[n - 1]?.getD #[])
    | b => acc.push b
  unread body

/-! ### Numbers, lengths and glue -/

/-- Reads a keyword (case-insensitive letters), and skips the spaces before it. If the keyword
is not there, puts the tokens back and returns `false`. -/
def keyword (w : String) : M Bool := do
  let mut got := #[]
  match ← nextNonSpace? with
  | none => return false
  | some t => got := got.push t
  let ws := w.toList.toArray
  for i in [0:ws.size] do
    let want := (ws[i]?.getD ' ').toLower
    let t := got[i]?.getD (.param 0)
    match t with
    | .char c _ _ =>
      if c.toLower != want then unread got; return false
    | _ => unread got; return false
    if i + 1 < ws.size then
      match ← next? with
      | some u => got := got.push u
      | none => unread got; return false
  return true

/-- Reads an optional `=` (spaces around it skipped). -/
def skipEquals : M Unit := do
  match ← nextNonSpace? with
  | some (.char '=' 12 _) => pure ()
  | some t => unread #[t]
  | none => pure ()

/-- Reads one space, if one comes next (TeX's optional space after a number or unit). -/
def skipOneSpace : M Unit := do
  match ← next? with
  | some t => if !t.isSpace then unread #[t]
  | none => pure ()

/-- Reads signs. Returns `true` if the signs give a negative number. -/
def readSigns : M Bool := do
  let mut neg := false
  for _ in [0:(← get).input.size + 1] do
    match ← nextNonSpace? with
    | some (.char '-' 12 _) => neg := !neg
    | some (.char '+' 12 _) => pure ()
    | some t => unread #[t]; break
    | none => break
  return neg

/-- Reads digits. Returns their value and the digits. -/
def readDigits : M (Nat × List Nat) := do
  let mut ds : Array Nat := #[]
  for _ in [0:(← get).input.size + 1] do
    match ← next? with
    | some t@(.char c _ _) =>
      if c.isDigit then ds := ds.push (c.toNat - '0'.toNat) else unread #[t]; break
    | some t => unread #[t]; break
    | none => break
  return (ds.foldl (fun a d => min (a * 10 + d) 0x7FFFFFFF) 0, ds.toList)

/-- Reads an integer (TeX's `scan_int`, decimal only). -/
def readInt (at_ : Tok) : M Int := do
  let neg ← readSigns
  let (v, ds) ← readDigits
  if ds.isEmpty then failAt at_ "Missing number"
  skipOneSpace
  return if neg then -v else v

/-- The length of the internal dimension named by a control sequence, if it is one. -/
def dimenOf (name : String) : M (Option Int) := do
  let v ← vars
  if let some g := (← get).doc.lengths[name]? then return some g.width
  return match name with
    | "hsize" | "textwidth" | "linewidth" | "columnwidth" => some v.p.hsize
    | "parindent" => some v.parIndent
    | "emergencystretch" => some v.p.emergencyStretch
    | "hangindent" => some v.p.hangIndent
    | "baselineskip" => some v.baselineSkip.width
    | "parskip" => some v.parSkip.width
    | "leftskip" => some v.p.leftSkip.width
    | "rightskip" => some v.p.rightSkip.width
    | "lineskip" => some v.lineSkip.width
    | "lineskiplimit" => some v.lineSkipLimit
    | "fill" => some 0
    | _ => none

/-- The em (the size) and the ex (the x-height, or half an em if there is no x-height) of the
current font. -/
def fontUnits : M (Int × Int) := do
  let (_, resolve) ← read
  let key := (← vars).key
  let em := key.size
  -- the x-height as the height of the font's `x`
  let ex := match resolve key with
    | some info =>
      let h := (info.box (info.font.glyph 'x')).1
      if h > 0 then Em.roundDiv (h * key.size) info.font.unitsPerEm else em / 2
    | none => em / 2
  return (em, ex)

/-- A length `v` times a decimal factor `whole + f / 65536`, as TeX calculates it for a factor
before an internal length or an `em` or `ex` unit. The formula is `nx_plus_y(whole, v,
xn_over_d(v, f, 65536))`: the part from the fraction is truncated toward zero. -/
def texTimes (v : Int) (whole f : Nat) : Int :=
  let fracPart := if v ≥ 0 then v * f / 65536 else -((-v) * f / 65536)
  v * whole + fracPart

/-- Fails if the length `v` (sp) is larger than the largest dimension of TeX, 16383.99998 pt. -/
def checkDimen (at_ : Tok) (v : Int) : M Unit := do
  if v.natAbs ≥ 1073741824 then failAt at_ "Dimension too large (the limit is 16383.99998pt)"

/-- Reads a dimension (TeX's `scan_dimen`): a decimal number and a unit, or an internal
dimension with an optional factor before it (`0.5\textwidth`). With `infinite`, `fil`,
`fill` and `filll` are also units, and the order is returned. -/
def scanDimen (at_ : Tok) (infinite : Bool) : M (Int × Nat) := do
  let neg ← readSigns
  let sign := fun (v : Int) => if neg then -v else v
  match ← nextNonSpace? with
  | some (.cs name _) =>
    match ← dimenOf name with
    | some v => return (sign v, 0)
    | none => failAt at_ s!"Missing number: \\{name} is not a length"
  | some t => unread #[t]
  | none => failAt at_ "Missing number"
  let (whole, ds) ← readDigits
  let mut frac : List Nat := []
  match ← next? with
  | some (.char '.' _ _) | some (.char ',' _ _) => frac := (← readDigits).2
  | some t => unread #[t]
  | none => pure ()
  if ds.isEmpty && frac.isEmpty then failAt at_ "Missing number"
  let f := (roundDecimals frac).toNat
  -- an internal dimension as the unit: the number is a factor
  match ← nextNonSpace? with
  | some u@(.cs name _) =>
    match ← dimenOf name with
    | some v => return (sign (texTimes v whole f), 0)
    | none => unread #[u]
  | some u => unread #[u]
  | none => pure ()
  if infinite then
    if ← keyword "fil" then
      let mut order := 1
      for _ in [0:2] do
        if ← keyword "l" then order := order + 1
      skipOneSpace
      return (sign ((whole * 65536 + f : Nat) : Int), order)
  let (em, ex) ← fontUnits
  let times := fun (u : Int) => sign (texTimes u whole f)
  if ← keyword "em" then skipOneSpace; return (times em, 0)
  if ← keyword "ex" then skipOneSpace; return (times ex, 0)
  let _ ← keyword "true"
  for u in ["pt", "pc", "in", "bp", "cm", "mm", "dd", "cc", "sp"] do
    if ← keyword u then
      skipOneSpace
      if u == "sp" then return (sign whole, 0)
      let (num, den) := (unitRatio u).getD (1, 1)
      return (sign (scaleUnit whole f num den), 0)
  failAt at_ "Illegal unit of measure (pt inserted)"

/-- Reads a dimension (`scanDimen`) that is not larger than TeX's largest dimension
(`checkDimen`). -/
def readDimen (at_ : Tok) (infinite : Bool := false) : M (Int × Nat) := do
  let (v, order) ← scanDimen at_ infinite
  checkDimen at_ v
  return (v, order)

/-- Reads glue: a dimension with optional `plus` and `minus` parts. -/
def readGlue (at_ : Tok) : M Glue := do
  let (w, _) ← readDimen at_
  let mut g : Glue := { width := w }
  if ← keyword "plus" then
    let (s, o) ← readDimen at_ true
    g := { g with stretch := s, stretchOrder := o }
  if ← keyword "minus" then
    let (s, o) ← readDimen at_ true
    g := { g with shrink := s, shrinkOrder := o }
  return g

/-- The glue that a whole argument gives. `\fill` alone is `0pt plus 1fill`. An argument that is
not glue is an error. -/
def glueOfArg (at_ : Tok) (arg : Array Tok) : M Glue := do
  match arg.toList.filter (!·.isSpace) with
  | [.cs "fill" _] => return { stretch := 65536, stretchOrder := 2 }
  | [.cs "hfill" _] => return { stretch := 65536, stretchOrder := 2 }
  | _ =>
    let saved := (← get).input
    modify fun s => { s with input := arg.reverse }
    let g ← readGlue at_
    let rest := (← get).input
    modify fun s => { s with input := saved }
    if rest.any (!·.isSpace) then failAt at_ "Extra tokens in a length"
    return g

/-- Reads glue from a whole argument (`\hspace{…}`, `\setlength{…}{…}`). -/
def readGlueArg (at_ : Tok) : M Glue := do glueOfArg at_ (← readArg at_)

/-! ### Fonts and the horizontal list -/

/-- The most characters without a glyph that the warnings name. -/
def maxMissing : Nat := 50

/-- Notes the characters that the font does not have, each of them once. The text keeps them, with
the width of the glyph that the font has for a missing character. -/
def noteMissing (tf : TextFont) (cs : Array Char) : M Unit := do
  for c in cs do
    if tf.info.glyphOf c != 0 then continue
    let s ← get
    if s.missing.contains (tf.index, c) || s.missing.size ≥ maxMissing then continue
    set { s with missing := s.missing.insert (tf.index, c),
                 warnings := s.warnings.push (missingWarning tf.info.name c) }

/-- The font for a key, registered in the table of the document. -/
def fontFor (key : FontKey) : M TextFont := do
  let (_, resolve) ← read
  let some info := resolve { key with color := none }
    | fail s!"No font for {repr key.family}, bold {key.bold}, {repr key.shape}, \
        {key.size} sp"
  let info := { info with color := key.color }
  let s ← get
  match s.fontIndex[key]? with
  | some i => return { info, size := key.size, index := i }
  | none =>
    let i := s.fonts.size
    set { s with fonts := s.fonts.push (info, key.size), fontIndex := s.fontIndex.insert key i }
    return { info, size := key.size, index := i }

/-- `true` if a character is a letter for hyphenation. -/
def isLetter (c : Char) : Bool :=
  c.isAlpha || (c.toNat ≥ 0xC0 && c.toNat ≤ 0x24F && c.toNat != 0xD7 && c.toNat != 0xF7)

/-- Split a run at the characters that admit an explicit hyphen break. -/
private def splitAtHyphens (dashes : Std.HashSet Nat) (cs : Array Char) :
    List (List Char) := Id.run do
  let mut done := #[]
  let mut cur : Array Char := #[]
  for h : i in [0:cs.size] do
    if cs[i] == '-' || dashes.contains i then
      done := done.push cur.toList
      cur := #[]
    else cur := cur.push cs[i]
  return (done.push cur.toList).toList

/-- A run split at its explicit hyphens. -/
def splitHyphens (cs : Array Char) : List (List Char) :=
  splitAtHyphens {} cs

/-- Sets the pending characters into the horizontal list. -/
def flushRun : M Unit := do
  let s ← get
  if s.run.isEmpty then return
  let (cfg, _) ← read
  let v ← vars
  let tf ← fontFor s.runKey
  noteMissing tf s.run
  -- a monospaced font has neither TeX's ligatures nor hyphenation (LaTeX's typewriter
  -- families load it without them and set no hyphen character)
  let (cs, dashes) := if s.runKey.family == .mono || tf.info.mono then (s.run, {})
    else ligatureRun s.run
  -- the words LuaTeX hyphenates: runs of letters that start the list, follow a glue, a box
  -- or a rule (a strut), or follow a character that is not a letter (other than an explicit
  -- hyphen); not those right after a penalty, a kern or a discretionary
  let before := match s.hlist.back? with
    | none | some (.glue ..) | some (.box ..) | some (.rule ..) => true
    | _ => false
  let mut words : Array (Nat × Nat) := #[]
  if cfg.hyphenate && !tf.info.mono then
    let mut i := 0
    for _ in [0:cs.size + 1] do
      if i ≥ cs.size then break
      if isLetter (cs[i]?.getD ' ') then
        let mut j := i
        for _ in [i:cs.size] do
          if isLetter (cs[j]?.getD ' ') then j := j + 1 else break
        let ok := if i == 0 then before else
          cs[i - 1]?.getD '-' != '-' && !dashes.contains (i - 1)
        if ok then words := words.push (i, j)
        i := j
      else i := i + 1
  -- explicit hyphens split the run into parts
  let mut out := #[]
  let parts := (splitAtHyphens dashes cs).toArray
  let mut off := 0
  -- the words are in order and inside one part each, so one pass over them serves all parts
  let mut wi := 0
  for h : k in [0:parts.size] do
    let part := parts[k].toArray
    let mut points := #[]
    for _ in [wi:words.size] do
      let some (i, j) := words[wi]? | break
      if i ≥ off + part.size then break
      wi := wi + 1
      if off ≤ i && j ≤ off + part.size then
        let w := String.ofList (cs.extract i j).toList
        for p in cfg.patterns.points w v.leftHyphenMin.toNat v.rightHyphenMin.toNat do
          points := points.push (i - off + p)
    out := out ++ tf.shapeRun part points v.hyphenPenalty
    if k + 1 < parts.size then
      let hy := tf.shape #[cs[off + part.size]?.getD '-']
      if dashes.contains (off + part.size) then
        -- Keep the substituted glyph in the run. Both branches include it.
        out := (out ++ hy).push (.disc v.exHyphenPenalty #[] #[] #[] .automatic)
      else out := out.push (.disc v.exHyphenPenalty hy #[] hy .automatic)
    off := off + part.size + 1
  set { (← get) with hlist := (← get).hlist ++ out, run := #[] }

/-- Adds a node to the end of the horizontal list (after the pending characters). -/
def push (n : HNode) : M Unit := do
  flushRun
  modify fun s => { s with hlist := s.hlist.push n }

/-- The space factor code of a character (LaTeX's `\nonfrenchspacing`). -/
def sfCode (c : Char) : Nat :=
  if c.isUpper then 999
  else match c with
    | '.' | '?' | '!' => 3000 | ':' => 2000 | ';' => 1500 | ',' => 1250
    | ')' | ']' | '\'' | '’' | '”' => 0
    | _ => 1000

/-! ### Paragraphs and the vertical list -/

/-- Stacks a box of `height` and `depth` with TeX's interline glue. Returns its baseline. -/
def stack (height depth : Int) : M Int := do
  let v ← vars
  let s ← get
  let base := match s.prevDepth with
    | none => s.cursor + height
    | some pd =>
      let gap := v.baselineSkip.width - pd - height
      let gap := if gap < v.lineSkipLimit then v.lineSkip.width else gap
      s.cursor + gap + height
  set { s with cursor := base + depth, prevDepth := some depth }
  return base

/-- The interline parameters in force. -/
def interline : M LeAnTeX.Doc.Interline := do
  let v ← vars
  return { baselineSkip := v.baselineSkip, lineSkip := v.lineSkip,
           lineSkipLimit := v.lineSkipLimit }

/-- Adds a box to the end of the vertical list with TeX's interline glue
(`append_to_vlist`). -/
def appendV (n : LeAnTeX.Doc.VNode) : M Unit := do
  let p ← interline
  let s ← get
  let (l, pd) := LeAnTeX.Doc.appendBox s.vlist p s.vPrev n
  set { s with vlist := l, vPrev := pd }

/-- Adds an item other than a box to the end of the vertical list. -/
def pushV (n : LeAnTeX.Doc.VNode) : M Unit :=
  modify fun s => { s with vlist := s.vlist.push n }

/-- The index in the horizontal list of the paragraph for material made now. It is the end of
the list, or, inside a box, the place where the outermost box will go. -/
def hereIndex : M Nat := do
  let s ← get
  return match s.boxes[0]? with
    | some fr => fr.outer.size
    | none => s.hlist.size + (if s.run.isEmpty then 0 else 1)

/-- Adds vertical material. In a paragraph, the material goes after the line that holds this
place (as TeX moves insertions and `\vadjust` material out of a line). If not in a paragraph,
it goes to the vertical list. -/
def adjustV (n : LeAnTeX.Doc.VNode) : M Unit := do
  if (← get).hmode then
    let i ← hereIndex
    modify fun s => { s with adjust := s.adjust.push (i, n) }
  else pushV n

/-- The place of vertical material in a horizontal list, where the list must have a node: it takes
no room, but TeX does not discard it after a line break. -/
def adjustMark : HNode := .box 0 0 0 0 #[.penalty 0]

/-- `true` for `adjustMark`. -/
def isAdjustMark : HNode → Bool
  | .box 0 0 0 0 #[.penalty 0] => true
  | _ => false

/-- `true` if a paragraph is open and a space is the last thing in it. -/
def afterSpace : M Bool := do
  flushRun
  let s ← get
  return s.hmode && s.hlist.back?.any fun n => match n with
    | .glue g _ => g.width > 0
    | _ => false

/-- The end of a command that leaves only vertical material in a paragraph (LaTeX's
`\@esphack`). If a space came before it (`spaceBefore`), `\nobreak\hskip0pt` follows and the spaces
after it are ignored. -/
def esphack (spaceBefore : Bool) : M Unit := do
  if spaceBefore && (← get).hmode then
    push adjustMark
    push (.penalty 10000)
    push (.glue {} 0)
    if let some t ← nextNonSpace? then unread #[t]

/-- A formula of the current size in an `\intertext`: amsmath makes the strut of the rows anew when
the size is not the size of the alignment. -/
def noteFormulaSize : M Unit := do
  let skip := (← vars).baselineSkip.width
  if let some a := (← get).doc.aligns.back? then
    if skip != a.skip then
      modify fun s => { s with doc := { s.doc with
        aligns := s.doc.aligns.pop.push { a with strutSkip := skip } } }

/-- Starts a paragraph (in vertical mode), with its indentation if `\noindent` did not stop it.
This is TeX's `new_graf`, with `\parskip` glue first (in a nested list, only when the list is
not empty). After a heading (LaTeX's `\@afterheading`), there is no indentation and no break
after the first line. After an `\item`, the label of the item starts the paragraph. -/
def startParagraph : M Unit := do
  let s ← get
  if s.hmode then return
  let v ← vars
  let afterHeading := s.doc.afterHeading || s.doc.endPe
  let indent := if s.noIndent || afterHeading || s.doc.inLabel then #[]
    else #[HNode.box v.parIndent 0 0 0 #[]]
  let indent := match s.doc.labelBox with
    | some b => if s.doc.inLabel then indent.push b |>.push (.penalty 0) else indent
    | none => indent
  let cursor := if s.prevDepth.isSome then s.cursor + v.parSkip.width else s.cursor
  let vlist := if s.afterDisplay then s.vlist
    else if s.nest.isEmpty || !s.vlist.all LeAnTeX.Doc.VNode.silent then
      s.vlist.push (.glue v.parSkip 3)
    else s.vlist
  set { s with hmode := true, hlist := indent, sf := 1000, noIndent := false, cursor, vlist,
               noClub := false, clubMax := if s.afterDisplay then s.clubMax else s.doc.noBreak,
               afterDisplay := false,
               doc := { s.doc with afterHeading := false, noBreak := false, inLabel := false,
                                   labelBox := none, endPe := false } }

/-- TeX's `pre_display_size` for a display after line `l` (shifted by its indentation). It is
the right end of the last visible item of the line, plus two em of the current font. -/
def preDisplaySize (l : Line) (em : Int) : Int := Id.run do
  let mut v := l.indent + 2 * em
  let mut w : Int := -1073741823
  for n in l.nodes do
    if isAdjustMark n then continue
    match n with
    | .glyph .. | .box .. | .rule .. | .math .. =>
      v := v + n.width
      w := v
    | .glue g _ =>
      if (l.glue.sign == 1 && l.glue.order == g.stretchOrder && g.stretch != 0) ||
         (l.glue.sign == 2 && l.glue.order == g.shrinkOrder && g.shrink != 0) then
        v := 1073741823
      else v := v + g.width
    | n => v := v + n.width
  return w

/-- Ends the paragraph that is being built (TeX's `\par`). The last glue of the list is
removed, and `\penalty10000\parfillskip` is added at the end. Then the lines are broken, set
and stacked. On the vertical list, TeX's interline penalties go between the lines. Each
penalty is `\interlinepenalty`, with `\clubpenalty` after the first line, `\widowpenalty`
before the last line and `\brokenpenalty` after a hyphen. When a display follows,
`\displaywidowpenalty` replaces `\widowpenalty`.
The vertical material made in each line goes after that line (`lineOfNode`). An empty paragraph
(after a display) adds no line. Inside a list, the lines take the margin and width of the list
(LaTeX's `\parshape`). -/
def endParagraph (display : Bool := false) : M Unit := do
  flushRun
  let s ← get
  if !s.hmode || !s.boxes.isEmpty then return
  let v ← vars
  -- A vertical adjustment is itself paragraph material, even after a display.
  let empty := s.hlist.isEmpty && s.adjust.all fun (_, n) => n.silent
  let mut items := s.hlist
  if let some (.glue ..) := items.back? then items := items.pop
  items := items.push (.penalty 10000) |>.push (.glue v.parFillSkip 15)
  let adjust := s.adjust
  set { s with hmode := false, hlist := #[], paragraphs := s.paragraphs.push items,
               adjust := #[] }
  -- TeX resets the paragraph shape after every paragraph
  modifyVars fun x => { x with p := { x.p with hangIndent := 0, hangAfter := 1, parShape := #[] } }
  let p := if v.p.parShape.isEmpty && v.p.hangIndent == 0 then
      match v.lineWidth with
      | some w => { v.p with parShape := #[(v.totalLeftMargin, w)] }
      | none => v.p
    else v.p
  let (cfg, _) ← read
  let left := cfg.maxBreakWork - min cfg.maxBreakWork (← get).breakWork
  let p := { p with maxWork := min p.maxWork left }
  match breakParagraph items p with
  | .error (.tooMuchWork n) =>
    if n < cfg.maxBreakWork && n == left then
      fail s!"paragraph: the document's paragraphs are too costly to break: more than \
        {cfg.maxBreakWork} steps"
    else fail s!"paragraph: {(BreakError.tooMuchWork n).message}"
  | .error e => fail s!"paragraph: {e.message}"
  | .ok r =>
    modify fun s => { s with warnings := s.warnings ++ r.warnings, width := v.p.hsize,
                             breakWork := s.breakWork + r.work }
    let ls := setLines items p r.breaks
    -- the material made in each line: the time is linear in the list and the material
    let mut made : Array (Array LeAnTeX.Doc.VNode) := #[]
    if !adjust.isEmpty then
      made := Array.replicate ls.size #[]
      let lineOf := lineOfNode (lineRanges items (r.breaks.map (·.pos)))
      for (i, n) in adjust do
        made := made.modify (lineOf[i]?.getD (ls.size - 1)) (·.push n)
    let noClub := (← get).noClub
    let clubMax := (← get).clubMax
    for h : k in [0:ls.size] do
      let l := ls[k]
      let excess := l.excess
      if excess > 0 then
        let msg := s!"overfull line by {excess} sp"
        modify fun s => { s with warnings := s.warnings.push msg }
      let y ← stack l.height l.depth
      let after := made[k]?.getD #[]
      let skip := after.foldl (init := (0 : Int)) fun a n => match n with
        | .glue g _ => a + g.width
        | _ => a
      modify fun s => { s with lines := s.lines.push (l, y), cursor := s.cursor + skip }
      if empty then continue
      appendV (.hbox l.width l.height l.depth l.indent l.nodes l.glue)
      for n in after do pushV n
      if k + 1 < ls.size then
        let mut pen := v.interlinePenalty
        if k == 0 && !noClub then pen := pen + (if clubMax then 10000 else v.clubPenalty)
        if k + 2 == ls.size then
          pen := pen + (if display then v.displayWidowPenalty else v.widowPenalty)
        if (r.breaks[k]?.map (·.hyphenated)).getD false then pen := pen + v.brokenPenalty
        if pen != 0 then pushV (.penalty pen)
    if empty then
      for (_, n) in adjust do pushV n
    if let some l := ls.back? then
      -- a display that directly follows another one has no line before it
      let (em, _) ← fontUnits
      modify fun s =>
        { s with preDisplay := if empty then -1073741823 else preDisplaySize l em }
  -- a paragraph interrupted by a display keeps its `\clubpenalty`: LaTeX's `\everypar`, which
  -- resets it after a heading, runs only when a new paragraph starts
  modify fun s => { s with noClub := false, clubMax := display && s.clubMax }

/-- Adds vertical space. Between paragraphs, the space is added immediately. Inside a
paragraph, it is added after the line that it is in. This is how LaTeX's `\vspace` adds
`\vskip` glue followed by zero glue, through `\vadjust` in a paragraph. -/
def vspace (g : Glue) : M Unit := do
  if (← get).hmode then
    let space ← afterSpace
    adjustV (.glue g 0)
    adjustV (.glue {} 0)
    esphack space
  else
    modify fun s => { s with cursor := s.cursor + g.width }
    pushV (.glue g 0)
    pushV (.glue {} 0)

/-- The text macros as KaTeX macro definitions, for formulas. They are counted
(`Settings.maxFormulaMacros`). -/
def mathMacros : M (Array (String × String)) := do
  let (cfg, _) ← read
  let v ← vars
  let n := (← get).formulaMacros + v.macros.size
  if n > cfg.maxFormulaMacros then
    fail s!"Too many macros for the formulas: more than {cfg.maxFormulaMacros} in all formulas \
      together"
  modify fun s => { s with formulaMacros := n }
  return v.macros.toArray.filterMap fun (name, m) =>
    if m.default.isSome then none
    else some ("\\" ++ name, m.source.get)

/-- The families of the TeX-rule layout at the current size, made one time for each size. The
result is `none` when the document has no metric files or when a font is missing. -/
def mathFamilies : M (Option LeAnTeX.TeXMath.Families) := do
  let (cfg, resolve) ← read
  if cfg.mathTfms.isEmpty then return none
  let size := (← vars).key.size
  if let some fs := (← get).mathFams[size]? then return some fs
  let pk := (← get).doc.packages
  let set : LeAnTeX.TeXMath.MathFontSet :=
    { tfms := cfg.mathTfms,
      amsfonts := pk.contains "amssymb" || pk.contains "amsfonts" || pk.contains "amsmath",
      text := fun k => (resolve k).map fun i => (⟨i, k.size, 0⟩ : TextFont) }
  match set.families size with
  | .ok fs =>
    modify fun s => { s with mathFams := s.mathFams.insert size fs }
    return some fs
  | .error _ => return none

/-- TeX's quad of math at the current size: `\fontdimen6` of `\textfont2`. Without the metric
files, it is the size of the font. -/
def mathQuad : M Int := do
  match (← mathFamilies).bind (·.font? 2 0) with
  | some f => return f.param 6
  | none => return (← vars).key.size

/-- Keep the expanded tree from the successful layout for the alternative on its first
chunk. A rejected TeX layout will get a fresh tree in the fallback parser. -/
private def texFormulaTree (at_ : Tok) (src : String) (display penalties : Bool) :
    M (Option (Array LeAnTeX.TeXMath.Node × LeAnTeX.TeXMath.Families × String)) := do
  let some fs ← mathFamilies | return none
  let (cfg, resolve) ← read
  let v ← vars
  let size := v.key.size
  -- Keep the surrounding face distinct from math alphabets and explicit text commands.
  -- Family 12 belongs to this invocation only. The cache is shared by all faces of a size.
  let mut fs := fs
  if v.key.family != .roman || v.key.bold || v.key.shape != .upright then
    let (t, script, small) := LeAnTeX.TeXMath.mathSizes size
    for sz in #[t, script, small], i in [0:3] do
      if let some info := resolve { v.key with size := sz } then
        let (next, idx) := fs.addFont (.otf ⟨info, sz, 0⟩)
        fs := next.set (if v.key.family == .mono then 13 else 12)
          ⟨i % 3, Nat.mod_lt _ (by omega)⟩ idx
  let macros := cfg.math.macros ++ (← mathMacros)
  let settings := { cfg.math with displayMode := display, macros }
  let note := fun (why : String) =>
    modify fun (s : St) => { s with mathFallbacks := s.mathFallbacks.push (at_.pos, why) }
  let tree ← match LeAnTeX.TeXMath.parseForTeX src settings display with
    | .ok t => pure (some t)
    | .error e => do note (toString e); pure none
  let some tree := tree | return none
  let tf : Option TextFont := (resolve v.key).map fun i => { info := i, size, index := 0 }
  let bskip := v.baselineSkip.width
  let ctx : LeAnTeX.TeXMath.FrontCtx :=
    { source := src, displayMath := display, dollar := at_.isChar '$' 3, quad := size,
      xHeight := (tf.map fun t => (LeAnTeX.TeXMath.MathFont.otf t).param 5).getD 0,
      space := (tf.map (·.space)).getD {},
      strutHeight := LeAnTeX.TeXMath.xnOverD bskip 45875 65536,
      strutDepth := LeAnTeX.TeXMath.xnOverD bskip 19661 65536 }
  let env : LeAnTeX.TeXMath.Env := { fams := fs }
  let style := if display then LeAnTeX.TeXMath.Style.display else .text
  let run : LeAnTeX.TeXMath.M (Array LeAnTeX.TeXMath.Node) := do
    let l ← LeAnTeX.TeXMath.toMathList tree ctx
    LeAnTeX.TeXMath.mlistToHlist LeAnTeX.TeXMath.maxNesting l style penalties
  match (run.run env).run {} with
  | .ok (h, st) =>
    -- a list with a character that cannot be drawn is refused: the drawing never leaves it out
    if let some why := LeAnTeX.TeXMath.drawFault fs h st.warnings then note why; return none
    return some (h, fs, MathAlternative.spelling src settings tree)
  | .error e => note e; return none

/-- A formula laid out by the TeX-rule layout at the current size, as TeX's `mlist_to_hlist`
makes it. A displayed formula is in display style. `penalties` is for a formula in a
paragraph. The result is the list and the families. The result is `none` when the formula is
not built in this way: there are no metric files, or the layout refuses a construct. Sometimes
the layout refuses a formula although the metric files are there. The cause is a construct
that it does not build, or a formula past its work budget or nesting cap. Then the formula is
recorded in `St.mathFallbacks` with the offset of the token `at_`. -/
def texFormula (at_ : Tok) (src : String) (display penalties : Bool) :
    M (Option (Array LeAnTeX.TeXMath.Node × LeAnTeX.TeXMath.Families)) := do
  return (← texFormulaTree at_ src display penalties).map fun (h, fs, _) => (h, fs)

/-- A part of a formula drawn as one unbreakable node. The node holds the display list of its
list, in em of the size, with the record of the formula. `source` is empty for a part after the
first. The list has its natural width, or the width `to` with its glue set. -/
def mathChunk (fs : LeAnTeX.TeXMath.Families) (l : Array LeAnTeX.TeXMath.Node) (size : Int)
    (src : String) (display : Bool) (to : Option Int := none) : HNode :=
  let b := LeAnTeX.TeXMath.hpack l to
  let dl := LeAnTeX.TeXMath.displayListOf fs l size to
  let whole : Formula := ⟨0, dl.items.size, 0, 0, dl.width, dl.height, dl.depth, src, display⟩
  .math b.width b.height b.depth { dl with formulas := #[whole] } size

/-- Record the first glyph-bearing horizontal boxes in a TeX display. Stop descending
when a glyph is found, as the document shipout recorder does. Coordinates are in sp. -/
private def glyphBoxes : Nat → Bool → Array LeAnTeX.TeXMath.Node → GlueSet →
    Int → Int → Int → Int → Int → Array String
  | 0, _, _, _, _, _, _, _, _ => #[]
  | fuel + 1, vertical, nodes, g, x, y, w, h, d => Id.run do
    if !vertical && nodes.any (fun n => match n with
      | .char .. | .glyph .. => true
      | _ => false) then return #[s!"{x} {y} {w} {h} {d}"]
    let sizes := LeAnTeX.TeXMath.glueSizesOf g nodes
    let mut k := 0
    let mut dx := x
    let mut dy := y
    let mut out := #[]
    for n in nodes do
      if let .box v bw bh bd shift bg children := n then
        let left := if vertical then dx + shift else dx
        let baseline := if vertical then dy + bh else dy + shift
        out := out ++ glyphBoxes fuel v children bg left (if v then baseline - bh else baseline)
          bw bh bd
      let mut step := if vertical then n.vSize else n.width
      if let .glue .. := n then
        step := sizes.getD k 0
        k := k + 1
      if vertical then dy := dy + step else dx := dx + step
    return out

/-- The box tree of a formula by the KaTeX-compatible layout (or an error), and the source for the
record of the formula. -/
def katexTree (at_ : Tok) (src : String) (display : Bool) : M (LeAnTeX.Box × String) := do
  let (cfg, _) ← read
  let settings := { cfg.math with
    displayMode := display, macros := cfg.math.macros ++ (← mathMacros) }
  let (layout, tree) := LeAnTeX.layoutWithTree src settings
  match layout.result with
  | .error e =>
    let msg := match e with
      | .katex k => k.message
      | .unsupported w => s!"unsupported in math: {w}"
    failAt at_ s!"formula: {msg}"
  | .ok b =>
    -- Label pieces reparse normalized input for character offsets and definition ranges.
    -- Only preserve this spelling if the parser has no unseen external substitutions.
    let src := if settings.htmlIds && settings.macros.isEmpty then src
      else MathAlternative.spelling src settings (tree.getD #[])
    return (b, src)

/-- A box tree of the KaTeX-compatible layout as one node at the size `size`. -/
def katexNode (b : LeAnTeX.Box) (src : String) (display : Bool) (size : Int) : HNode :=
  let dl := DisplayList.ofBox b
  let whole : Formula := ⟨0, dl.items.size, 0, 0, dl.width, dl.height, dl.depth, src, display⟩
  let dl := { dl with formulas := #[whole] }
  let sc := fun (e : Em) => Em.roundDiv (e.raw * size) Em.unit
  .math (sc dl.width) (sc dl.height) (sc dl.depth) dl size

/-- Lays out a formula at the current size as one node by the KaTeX-compatible layout (or an
error). -/
def katexFormula (at_ : Tok) (src : String) (display : Bool) : M HNode := do
  let (b, src) ← katexTree at_ src display
  return katexNode b src display (← vars).key.size

/-- An item with the color `color` if it has none of its own. -/
def _root_.LeAnTeX.Item.colored (it : Item) (color : Option String) : Item :=
  match it with
  | .glyph f c x y s e sh col src => .glyph f c x y s e sh (col <|> color) src
  | .rule x y w h col src => .rule x y w h (col <|> color) src
  | .path d vb par x y w h clip col src => .path d vb par x y w h clip (col <|> color) src
  | it => it

/-- The color of an item. -/
def _root_.LeAnTeX.Item.color? : Item → Option String
  | .glyph _ _ _ _ _ _ _ col _ | .rule _ _ _ _ col _ | .path _ _ _ _ _ _ _ _ col _ => col
  | _ => none

/-- A formula in the current color: the items without a color get it, and a color name that
`\definecolor` or the package `xcolor` defines gets its value. Another name is an error. -/
def coloredFormula (at_ : Tok) (n : HNode) : M HNode := do
  let .math w h d dl size := n | return n
  let current := (← vars).key.color
  let doc := (← get).doc
  let named := doc.packages.contains "color" || doc.packages.contains "xcolor"
  if current.isNone && !named && !doc.documentMode then return n
  let value := fun (c : String) =>
    if !named || c.startsWith "#" then c
    else ((LeAnTeX.Doc.Color.eval? doc.colors c).map (·.toHex)).getD c
  -- the same error as in text
  for it in dl.items do
    if let some c := it.color? then
      if !c.startsWith "#" && (LeAnTeX.Doc.Color.eval? doc.colors c).isNone then
        failAt at_ s!"Undefined color '{c}'"
  let items := dl.items.map fun it => match it.colored current with
    | .glyph f c x y s e sh col src => .glyph f c x y s e sh (col.map value) src
    | .rule x y w h col src => .rule x y w h (col.map value) src
    | .path d vb par x y w h clip col src => .path d vb par x y w h clip (col.map value) src
    | it => it
  return .math w h d { dl with items } size

/-- A rule in the current color. -/
def ruleNode (w h d : Int) : M HNode := do
  let some c := (← vars).key.color | return .rule w h d
  let dl : DisplayList := { width := ⟨w⟩, height := ⟨h⟩, depth := ⟨d⟩,
                            items := #[.rule 0 ⟨-h⟩ ⟨w⟩ ⟨h + d⟩ (some c) none] }
  return .math w h d dl (Em.unit : Int)

/-- A formula that is laid out but not packed: what TeX's rule for a display asks about its list,
and the box of it at a width. -/
structure LaidOut where
  /-- The natural width. -/
  width : Int
  /-- The shrink of the glue in the list, for each order. -/
  shrink : Array Int
  /-- `true` if the list starts with glue. -/
  startsWithGlue : Bool
  /-- The formula as one node: at its natural width, or with its glue set for the given width. -/
  pack : Option Int → M HNode

/-- Lays out a formula at the current size, for one node (or an error). The TeX-rule layout does
this when it builds the formula. If not, the KaTeX-compatible layout does it. In that layout, the
glue that shrinks is the medium space of the line of the formula, as in TeX. -/
def layOut (at_ : Tok) (src : String) (display : Bool) : M LaidOut := do
  let size := (← vars).key.size
  if let some (h, fs, src) ← texFormulaTree at_ src display false then
    let startsWithGlue := match h[0]? with
      | some (LeAnTeX.TeXMath.Node.glue ..) => true
      | _ => false
    return {
      width := (LeAnTeX.TeXMath.hpack h).width
      shrink := (LeAnTeX.TeXMath.glueTotals h).2
      startsWithGlue
      pack := fun to => do
        let node ← coloredFormula at_ (mathChunk fs h size src display to)
        if display && (← read).1.probes then
          let set := match LeAnTeX.TeXMath.hpack h to with
            | .box _ _ _ _ _ g _ => g
            | _ => {}
          let lines := glyphBoxes 400 false h set 0 0 node.width node.height node.depth
          let key := s!"{size} {node.width} {node.height} {node.depth} {src}"
          let row := "MATH " ++ ";".intercalate lines.toList ++ "|" ++ key
          modify fun s => { s with doc := { s.doc with probes := s.doc.probes.push row } }
        return node }
  let (b, src) ← katexTree at_ src display
  let natural := katexNode b src display size
  let shrink := Em.roundDiv (b.mediumSpace.raw * size) Em.unit
  return {
    width := natural.width
    shrink := #[shrink, 0, 0, 0]
    startsWithGlue := false
    pack := fun to => do
      let some to := to | coloredFormula at_ natural
      let less := Em.roundDiv ((natural.width - to) * Em.unit) size
      match katexNode (b.shrinkMediumSpace ⟨less⟩) src display size with
      | .math _ h d dl size => coloredFormula at_ (.math to h d dl size)
      | n => return n }

/-- Lays out a formula at the current size as one node at its natural width (or an error). -/
def formula (at_ : Tok) (src : String) (display : Bool) : M HNode := do
  (← layOut at_ src display).pack none

/-- An inline formula added to the end of the horizontal list.

When the TeX-rule layout lays it out, it is TeX's list of the formula between its math nodes:

* the math nodes become explicit kerns of 0 (a line can break after the end of the formula
  before glue, as TeX's math node permits)
* glue and penalties stay the same, with a `\nobreak` before each glue (TeX does not break at
  glue inside a formula)
* the material between them is drawn as unbreakable parts.

Thus a line can break at the penalties after relations and binary operations (in a paragraph,
but not in a box).

When the KaTeX-compatible layout lays it out, it is one box, which no line break enters, at
any width. This occurs when there are no metric files. It also occurs for a formula that the
TeX-rule layout refuses, for example a formula past its work budget (about ten thousand atoms).

The space factor becomes 1000. -/
def inlineFormula (at_ : Tok) (src : String) : M Unit := do
  let v ← vars
  let size := v.key.size
  noteFormulaSize
  let penalties := (← get).hmode && (← get).boxes.isEmpty
  match ← texFormulaTree at_ src false penalties with
  | none => push (← coloredFormula at_ (← katexFormula at_ src false))
  | some (h, fs, src) =>
    push (.kern 0 .explicit)
    let chunk := fun (part : Array LeAnTeX.TeXMath.Node) (first : Bool) =>
      coloredFormula at_ (mathChunk fs part size (if first then src else "") false)
    let mut part : Array LeAnTeX.TeXMath.Node := #[]
    let mut first := true
    for n in h do
      match n with
      | .glue g st =>
        if !part.isEmpty then
          push (← chunk part first)
          first := false
          part := #[]
        push (.penalty 10000)
        push (.glue g st)
      | .penalty p =>
        if !part.isEmpty then
          push (← chunk part first)
          first := false
          part := #[]
        push (.penalty p)
      | n => part := part.push n
    if !part.isEmpty || first then
      push (← chunk part first)
    push (.kern 0 .explicit)
  modify fun s => { s with sf := 1000 }

/-- Reads the source of a formula up to its closing delimiter (`$`, `$$`, `\)` or `\]`). The
delimiters inside braces belong to a formula in the text of this one
(`$x \text{ if $y$ holds}$`). -/
def readFormula (at_ : Tok) (close : Tok → Bool) (double : Bool) : M String := do
  let mut out := ""
  let mut depth := 0
  for _ in [0:(← get).input.size + 1] do
    match ← next? with
    | none =>
      if depth > 0 then failAt at_ "Missing } inserted (a brace in the formula is not closed)"
      failAt at_ "Missing $ inserted (formula not closed)"
    | some t =>
      if t.isBegin then depth := depth + 1
      else if t.isEnd then depth := depth - 1
      if depth == 0 && close t then
        if double then
          match ← next? with
          | some u => if !close u then failAt u "Display math should end with $$"
          | none => failAt at_ "Display math should end with $$"
        return out
      out := out ++ t.text
  failAt at_ "Missing $ inserted (formula not closed)"

/-- TeX's `half`: half of `x`, rounded up when odd. -/
def half (x : Int) : Int := if x % 2 == 1 || x % 2 == -1 then (x + 1) / 2 else x / 2

/-- Start a paragraph when a display opens a document paragraph. Outside amsmath,
LaTeX's `\[` starts with a box of width `.6\linewidth` and suppresses the interline glue
before it. TeX uses the width of this line to choose the display skips.

After `\item`, TeX is still in vertical mode. Here the paragraph of the item then holds its label
and a penalty, and nothing else. -/
def startDisplayParagraph (bracket : Bool) : M Unit := do
  flushRun
  let s ← get
  let atItem := match s.hlist with
    | #[.box .., .penalty 0] => !s.doc.lists.isEmpty
    | _ => false
  if (s.hmode && !atItem) || !s.doc.inDocument then return
  let wide := bracket && !s.doc.packages.contains "amsmath"
  if wide then modify fun s => { s with vPrev := LeAnTeX.Doc.ignoreDepth }
  startParagraph
  if wide then
    let v ← vars
    push (.box (texTimes (v.lineWidth.getD v.p.hsize) 0 39322) 0 0 0 #[])

/-- Sets a displayed formula. The paragraph up to this point ends (TeX's display interrupts
it). The formula is centered on its own line, and the paragraph continues without indentation.
The spaces after the display are ignored. The width of the document is `\hsize`, as for a
paragraph.

On the vertical list it is TeX's display (*TeX: The Program* §1199–§1205):

* `\predisplaypenalty`
* `\abovedisplayskip` (or `\abovedisplayshortskip` when the formula starts to the right of
  `\predisplaysize`)
* the box of the formula with its interline glue, centered in the display width (inside a
  list, the line width of the list)
* `\postdisplaypenalty` and the matching skip below.

The width of the box is TeX's too (§1201). A formula that fits is at its natural width. If there is
no room for it, for the number `eqno` and for a quad between them, the glue of the formula shrinks
to make the room. If the glue cannot shrink that much, the number goes on a line of its own below
the formula, at the right, and the formula shrinks to the display width. A formula that is still
wider starts at the left margin and gives a warning.

A number on the line of the formula goes at the right. The formula moves left when the number would
come nearer than its own width (§1202), and it starts at the left margin when its list starts with
glue. The equations of amsmath start with an empty atom (`openFirst`), so glue is not first in them.
`after` is material that follows the formula in its box. -/
def displayFormula (at_ : Tok) (src : String) (eqno : Option HNode := none)
    (openFirst : Bool := false) (after : Array HNode := #[]) : M Unit := do
  startDisplayParagraph (at_.isCs "[")
  let wasH := (← get).hmode
  if wasH then endParagraph (display := true)
  let l ← layOut at_ src true
  let v ← vars
  let z := v.lineWidth.getD v.p.hsize
  let sh := v.totalLeftMargin
  let more := listWidth after
  let natural := l.width + more
  -- the squeeze of §1201
  let quad ← mathQuad
  let q := match eqno with | some b => b.width + quad | none => 0
  let shrink := l.shrink[0]?.getD 0
  let infinite := l.shrink.any (· != 0) (start := 1)
  let beside := eqno.isSome && (natural + q ≤ z || natural - shrink + q ≤ z || infinite)
  let to := if natural + q ≤ z then none
    else if beside then some (z - q)
    else if natural > z then some z
    else none
  let excess := if infinite then 0 else natural - shrink - z
  if to.isSome && excess > 0 then
    let msg := s!"overfull display by {excess} sp: {(src.trimAscii.toString.take 40)}"
    modify fun s => { s with warnings := s.warnings.push msg }
  let n ← l.pack (to.map (· - more))
  let n := if after.isEmpty then n else
    let content := #[n] ++ after
    let (w, _, _, h, d) := measure content
    .box w h d 0 content
  let (w, h, d) := (n.width, n.height, n.depth)
  modify fun s => { s with cursor := s.cursor + 10 * 65536 }
  let y ← stack h d
  let line : Line :=
    { nodes := #[n], width := w, indent := (v.p.hsize - w) / 2,
      natural := if excess > 0 then natural else w, height := h, depth := d, glue := {} }
  modify fun s =>
    { s with lines := s.lines.push (line, y), cursor := s.cursor + 10 * 65536, width := v.p.hsize }
  -- the vertical list
  let preD := (← get).preDisplay
  let pre := if wasH then preD else -1073741823
  -- the place of the formula (§1202)
  let e := match eqno with | some b => if beside then b.width else 0 | none => 0
  let mut dd := half (z - w)
  if e > 0 && dd < 2 * e then dd := if l.startsWithGlue && !openFirst then 0 else half (z - w - e)
  let short := !(dd + sh ≤ pre)
  pushV (.penalty v.preDisplayPenalty)
  pushV (.glue (if short then v.aboveDisplayShortSkip else v.aboveDisplaySkip)
    (if short then 6 else 4))
  match eqno, beside with
  | some b, true =>
    -- the formula and the number are boxes of their own in the line, as TeX makes them
    let content := #[HNode.box w h d 0 #[n], .kern (z - w - e - dd) .explicit, b]
    appendV (.hbox (z - dd) (max h b.height) (max d b.depth) (sh + dd) content {})
  | _, _ => appendV (.hbox w h d (sh + dd) #[n] {})
  match eqno, beside with
  | some b, false =>
    -- the number on a line of its own (§1205), with no skip below it
    pushV (.penalty 10000)
    appendV (.hbox b.width b.height b.depth (sh + z - b.width) #[b] {})
    pushV (.penalty v.postDisplayPenalty)
  | _, _ =>
    pushV (.penalty v.postDisplayPenalty)
    pushV (.glue (if short then v.belowDisplayShortSkip else v.belowDisplaySkip)
      (if short then 7 else 5))
  if wasH then
    modify fun s => { s with noIndent := true, afterDisplay := true }
    startParagraph
  -- spaces after a display are ignored (TeX after `$$`, LaTeX's `\]` with `\ignorespaces`)
  if let some t ← nextNonSpace? then unread #[t]

/-! ### Groups and boxes -/

/-- The glue of a list fixed at the sizes that a setting gives it (TeX's `hlist_out`
arithmetic). Each glue becomes glue of its set width. Thus the list keeps its look as the
content of a box at its natural width. -/
def freezeGlue (nodes : Array HNode) (g : GlueSet) : Array HNode := Id.run do
  if g.sign == 0 then return nodes
  let glues := nodes.filterMap fun n => match n with
    | .glue gl _ => some gl
    | _ => none
  let sizes := LeAnTeX.Doc.glueSizes g glues
  let mut out := #[]
  let mut k := 0
  for n in nodes do
    match n with
    | .glue _ st =>
      out := out.push (.glue { width := sizes.getD k 0 } st)
      k := k + 1
    | n => out := out.push n
  return out

/-- Opens a group. -/
def beginGroup (at_ : Tok) : M Unit := do
  let (cfg, _) ← read
  let s ← get
  if s.groups.size + s.boxes.size > cfg.maxDepth then failAt at_ "Groups nested too deeply"
  set { s with groups := s.groups.push (s.groups.back?.getD {}) }

/-- Closes a group. A box that began with the group is finished. -/
def endGroup (at_ : Tok) : M Unit := do
  let s ← get
  if s.groups.size ≤ 1 then failAt at_ "Too many }'s"
  match s.boxes.back? with
  | some fr =>
    if fr.depth == s.groups.size then
      flushRun
      let s ← get
      let content := s.hlist
      let (w, st, sh, h, d) := measure content
      let (w, content) := match fr.target with
        | some tw => (tw, freezeGlue content (hpackGlue w tw st sh))
        | none => (w, content)
      set { s with
        boxes := s.boxes.pop, hlist := fr.outer.push (.box w h d 0 content), sf := 1000,
        groups := s.groups.pop }
      return
  | none => pure ()
  flushRun
  modify fun s => { s with groups := s.groups.pop }

/-- Begins `\hbox{…}`: reads `{` and starts a list inside it. -/
def beginBox (at_ : Tok) (target : Option Int := none) : M Unit := do
  match ← nextNonSpace? with
  | some t =>
    if !t.isBegin then failAt t "A <box> was supposed to be here (missing {)"
  | none => failAt at_ "A <box> was supposed to be here"
  let wasVertical := !(← get).hmode
  startParagraph
  flushRun
  beginGroup at_
  modify fun s => { s with
    boxes := s.boxes.push
      { depth := s.groups.size, outer := s.hlist, sf := s.sf, wasVertical, target }
    hlist := #[] }

/-! ### Nested vertical lists -/

/-- Starts a nested vertical list (TeX's internal vertical mode) for `kind`. The current group
closes it. The material that is being built outside is saved, and a new list begins. -/
def openFrame (kind : LeAnTeX.Doc.FrameKind) : M Unit := do
  flushRun
  let s ← get
  let d := s.doc
  let outer : Outer :=
    { vlist := s.vlist, vPrev := s.vPrev, hmode := s.hmode, hlist := s.hlist, run := s.run,
      runKey := s.runKey, sf := s.sf, adjust := s.adjust, noIndent := s.noIndent,
      boxes := s.boxes, flags := (d.afterHeading, d.noBreak, d.inLabel, d.labelBox, d.endPe),
      par := (s.afterDisplay, s.noClub, s.clubMax) }
  set { s with nest := s.nest.push { kind, depth := s.groups.size, outer },
               vlist := #[], vPrev := LeAnTeX.Doc.ignoreDepth, hmode := false, hlist := #[],
               run := #[], adjust := #[], noIndent := false, boxes := #[],
               afterDisplay := false, noClub := false, clubMax := false,
               doc := { d with afterHeading := false, noBreak := false, inLabel := false,
                               labelBox := none, endPe := false } }

/-- Ends the innermost nested vertical list. Its paragraph ends, its items are returned with
its kind, and the state outside is restored. -/
def closeFrame : M (Option (LeAnTeX.Doc.FrameKind × Array LeAnTeX.Doc.VNode)) := do
  let some fr := (← get).nest.back? | return none
  endParagraph
  let s ← get
  let o := fr.outer
  let (ah, nb, il, lbx, ep) := o.flags
  let (ad, nc, cm) := o.par
  set { s with nest := s.nest.pop, vlist := o.vlist, vPrev := o.vPrev, hmode := o.hmode,
               hlist := o.hlist, run := o.run, runKey := o.runKey, sf := o.sf,
               adjust := o.adjust, noIndent := o.noIndent, boxes := o.boxes,
               afterDisplay := ad, noClub := nc, clubMax := cm,
               doc := { s.doc with afterHeading := ah, noBreak := nb, inLabel := il,
                                   labelBox := lbx, endPe := ep } }
  return some (fr.kind, s.vlist)

/-! ### Commands -/

/-- The font key after a declaration, if `name` is a declaration. -/
def fontDecl (name : String) (k : FontKey) : Option FontKey :=
  let at10 := fun (pt : Nat) (hundredths : Nat) =>
    ({ k with size := (pt * 65536 + hundredths * 65536 / 100 : Nat) } : FontKey)
  -- the size and the color stay
  let normal : FontKey := { k with family := .roman, bold := false, shape := .upright }
  match name with
  | "rmfamily" => some { k with family := .roman }
  | "sffamily" => some { k with family := .sans }
  | "ttfamily" => some { k with family := .mono }
  | "bfseries" => some { k with bold := true }
  | "mdseries" => some { k with bold := false }
  | "itshape" => some { k with shape := .italic }
  | "slshape" => some { k with shape := .slanted }
  | "scshape" => some { k with shape := .caps }
  | "upshape" => some { k with shape := .upright }
  | "normalfont" => some normal
  -- the declarations of the article class, which begin with `\normalfont`
  | "rm" => some normal
  | "sf" => some { normal with family := .sans }
  | "tt" => some { normal with family := .mono }
  | "bf" => some { normal with bold := true }
  | "it" => some { normal with shape := .italic }
  | "sl" => some { normal with shape := .slanted }
  | "sc" => some { normal with shape := .caps }
  | "em" => some { k with shape := if k.shape == .upright then .italic else .upright }
  | "tiny" => some (at10 5 0) | "scriptsize" => some (at10 7 0)
  | "footnotesize" => some (at10 8 0) | "small" => some (at10 9 0)
  | "normalsize" => some (at10 10 0) | "large" => some (at10 12 0)
  | "Large" => some (at10 14 40) | "LARGE" => some (at10 17 28)
  | "huge" => some (at10 20 74) | "Huge" => some (at10 24 88)
  | _ => none

/-- LaTeX's `\baselineskip` for a size command (the ten-point classes). -/
def sizeBaseline : String → Option Int
  | "tiny" => some (6 * 65536) | "scriptsize" => some (8 * 65536)
  | "footnotesize" => some (9 * 65536 + 32768) | "small" => some (11 * 65536)
  | "normalsize" => some (12 * 65536) | "large" => some (14 * 65536)
  | "Large" => some (18 * 65536) | "LARGE" => some (22 * 65536)
  | "huge" => some (25 * 65536) | "Huge" => some (30 * 65536)
  | _ => none

/-- The font command that a `\text…` command stands for. -/
def textFontCommand : String → Option String
  | "textrm" => some "rmfamily" | "textsf" => some "sffamily" | "texttt" => some "ttfamily"
  | "textbf" => some "bfseries" | "textmd" => some "mdseries" | "textit" => some "itshape"
  | "textsl" => some "slshape" | "textsc" => some "scshape" | "textup" => some "upshape"
  | "textnormal" => some "normalfont" | "emph" => some "em"
  | _ => none

/-- The character of a text symbol command. LaTeX's font encoding `TU` gives each of them the
Unicode character. -/
def textSymbol? : String → Option Char
  | "ldots" | "dots" | "textellipsis" => some '…'
  | "dag" | "textdagger" => some '†' | "ddag" | "textdaggerdbl" => some '‡'
  | "S" | "textsection" => some '§' | "P" | "textparagraph" => some '¶'
  | "copyright" | "textcopyright" => some '©' | "pounds" | "textsterling" => some '£'
  | "textendash" => some '–' | "textemdash" => some '—' | "textbullet" => some '•'
  | "textquoteleft" => some '‘' | "textquoteright" => some '’'
  | "textquotedblleft" => some '“' | "textquotedblright" => some '”'
  | "textasciitilde" => some '~' | "textasciicircum" => some '^'
  | "textless" => some '<' | "textgreater" => some '>' | "textbar" => some '|'
  | "textbackslash" => some '\\'
  | _ => none

/-- Assigns an integer parameter. -/
def setInt (name : String) (v : Int) : M Bool := do
  let f : Option (Vars → Vars) := match name with
    | "tolerance" => some fun x => { x with p := { x.p with tolerance := v } }
    | "pretolerance" => some fun x => { x with p := { x.p with pretolerance := v } }
    | "looseness" => some fun x => { x with p := { x.p with looseness := v } }
    | "linepenalty" => some fun x => { x with p := { x.p with linePenalty := v } }
    | "adjdemerits" => some fun x => { x with p := { x.p with adjDemerits := v } }
    | "doublehyphendemerits" =>
      some fun x => { x with p := { x.p with doubleHyphenDemerits := v } }
    | "finalhyphendemerits" => some fun x => { x with p := { x.p with finalHyphenDemerits := v } }
    | "hangafter" => some fun x => { x with p := { x.p with hangAfter := v } }
    | "hyphenpenalty" => some fun x => { x with hyphenPenalty := v }
    | "exhyphenpenalty" => some fun x => { x with exHyphenPenalty := v }
    | "lefthyphenmin" => some fun x => { x with leftHyphenMin := max 1 v }
    | "righthyphenmin" => some fun x => { x with rightHyphenMin := max 1 v }
    | "interlinepenalty" => some fun x => { x with interlinePenalty := v }
    | "clubpenalty" => some fun x => { x with clubPenalty := v }
    | "widowpenalty" => some fun x => { x with widowPenalty := v }
    | "displaywidowpenalty" => some fun x => { x with displayWidowPenalty := v }
    | "brokenpenalty" => some fun x => { x with brokenPenalty := v }
    | "predisplaypenalty" => some fun x => { x with preDisplayPenalty := v }
    | "postdisplaypenalty" => some fun x => { x with postDisplayPenalty := v }
    | _ => none
  match f with
  | some f => modifyVars f; return true
  | none => return false

/-- `true` if `name` is an integer parameter. -/
def isIntParam (name : String) : Bool :=
  ["tolerance", "pretolerance", "looseness", "linepenalty", "adjdemerits",
    "doublehyphendemerits", "finalhyphendemerits", "hangafter", "hyphenpenalty",
    "exhyphenpenalty", "lefthyphenmin", "righthyphenmin", "interlinepenalty", "clubpenalty",
    "widowpenalty", "displaywidowpenalty", "brokenpenalty", "predisplaypenalty",
    "postdisplaypenalty"].contains name

/-- Assigns a glue or dimension parameter (a dimension takes the width of the glue). -/
def setGlue (name : String) (g : Glue) : M Bool := do
  let f : Option (Vars → Vars) := match name with
    | "hsize" | "textwidth" | "linewidth" | "columnwidth" =>
      some fun x => { x with p := { x.p with hsize := g.width } }
    | "parindent" => some fun x => { x with parIndent := g.width }
    | "emergencystretch" => some fun x => { x with p := { x.p with emergencyStretch := g.width } }
    | "hangindent" => some fun x => { x with p := { x.p with hangIndent := g.width } }
    | "leftskip" => some fun x => { x with p := { x.p with leftSkip := g } }
    | "rightskip" => some fun x => { x with p := { x.p with rightSkip := g } }
    | "parfillskip" => some fun x => { x with parFillSkip := g }
    | "baselineskip" => some fun x => { x with baselineSkip := g }
    | "parskip" => some fun x => { x with parSkip := g }
    | "lineskip" => some fun x => { x with lineSkip := g }
    | "lineskiplimit" => some fun x => { x with lineSkipLimit := g.width }
    | "abovedisplayskip" => some fun x => { x with aboveDisplaySkip := g }
    | "belowdisplayskip" => some fun x => { x with belowDisplaySkip := g }
    | "abovedisplayshortskip" => some fun x => { x with aboveDisplayShortSkip := g }
    | "belowdisplayshortskip" => some fun x => { x with belowDisplayShortSkip := g }
    | _ => none
  match f with
  | some f => modifyVars f; return true
  | none => return false

/-- `true` if `name` is a glue parameter (its value can have `plus` and `minus`). -/
def isGlueParam (name : String) : Bool :=
  ["leftskip", "rightskip", "parfillskip", "baselineskip", "parskip", "lineskip",
    "abovedisplayskip", "belowdisplayskip", "abovedisplayshortskip",
    "belowdisplayshortskip"].contains name

/-- `true` if `name` is a dimension parameter. -/
def isDimenParam (name : String) : Bool :=
  ["hsize", "textwidth", "linewidth", "columnwidth", "parindent", "emergencystretch",
    "hangindent", "lineskiplimit"].contains name

/-- Reads the name of a macro that is being defined: `\name` or `{\name}`. -/
def readMacroName (at_ : Tok) : M String := do
  let arg ← readArg at_
  match arg.toList.filter (!·.isSpace) with
  | [.cs n _] => return n
  | _ => failAt at_ "Missing control sequence (a macro name was expected)"

/-- A macro body with `#n` as parameters, checked against the number of parameters. -/
def paramBody (body : Array Tok) (n : Nat) : M (Array Tok) := do
  let mut out := #[]
  let mut i := 0
  for _ in [0:body.size + 1] do
    if i ≥ body.size then break
    let t := body[i]?.getD (.param 0)
    match t with
    | .char '#' 6 _ =>
      match body[i + 1]? with
      | some (.char c _ _) =>
        if c.isDigit && c != '0' && c.toNat - '0'.toNat ≤ n then
          out := out.push (.param (c.toNat - '0'.toNat)); i := i + 2
        else if c == '#' then out := out.push (.char '#' 6 0); i := i + 2
        else failAt t s!"Illegal parameter number in definition of a macro"
      | _ => failAt t "Illegal parameter number in definition of a macro"
    | t => out := out.push t; i := i + 1
  return out

/-- Defines a macro in the current group. Each definition of `\thepage` gets a new number
(`Vars.pageFormat`). -/
def defineMacro (name : String) (m : Macro) : M Unit := do
  modifyVars fun v => { v with macros := v.macros.insert name m }
  if name == "thepage" then
    let n := (← get).doc.pageFormats + 1
    modify fun s => { s with doc := { s.doc with pageFormats := n } }
    modifyVars fun v => { v with pageFormat := n }

/-- `\newcommand`, `\renewcommand`, `\providecommand`: `kind` 0, 1, 2. -/
def newCommand (at_ : Tok) (kind : Nat) : M Unit := do
  let _ ← readStar
  let name ← readMacroName at_
  let n := match ← readOptional? with
    | some ts => (String.join (ts.toList.map Tok.text)).trimAscii.toString.toNat?
    | none => some 0
  let some n := n | failAt at_ "You already have nine parameters (bad number of parameters)"
  if n > 9 then failAt at_ "You already have nine parameters"
  let default ← if n > 0 then readOptional? else pure none
  let body ← readArg at_
  let body ← paramBody body n
  let exists_ := (← vars).macros.contains name || isBuiltin name
  if kind == 0 && exists_ then failAt at_ s!"Command \\{name} already defined"
  if kind == 1 && !exists_ then failAt at_ s!"Command \\{name} undefined"
  if kind == 2 && exists_ then return
  defineMacro name { params := n, default, body }
where
  /-- `true` if the front end itself defines `name`. -/
  isBuiltin (name : String) : Bool :=
    (fontDecl name {}).isSome || (textFontCommand name).isSome || isIntParam name ||
      isGlueParam name || isDimenParam name ||
      ["par", "parshape", "noindent", "indent", "hbox", "mbox", "hspace", "vspace", "hfill",
        "hfil", "hss",
        "quad", "qquad", "enspace", "newline", "penalty", "kern", "hskip", "nobreak", "break",
        "allowbreak", "relax", "newcommand", "renewcommand", "providecommand", "def",
        "setlength", "fontsize", "selectfont", "textbackslash", "TeX", "LaTeX", "sloppy",
        "fussy"].contains name || (textSymbol? name).isSome

/-- `\def\name#1#2{body}`: only undelimited parameters. -/
def defMacro (at_ : Tok) : M Unit := do
  let some (.cs name _) ← nextNonSpace? | failAt at_ "Missing control sequence after \\def"
  let mut n := 0
  for _ in [0:10] do
    match ← next? with
    | some t@(.char '#' 6 _) =>
      match ← next? with
      | some (.char c _ _) =>
        if c.toNat == '0'.toNat + n + 1 then n := n + 1
        else failAt t "Parameters must be numbered consecutively"
      | _ => failAt t "Parameters must be numbered consecutively"
    | some t =>
      if t.isBegin then
        let body ← readGroupBody t
        let body ← paramBody body n
        defineMacro name { params := n, body }
        return
      else failAt t "Only undelimited parameters are supported in \\def"
    | none => failAt at_ "Missing { in \\def"
  failAt at_ "Too many parameters in \\def"

/-- Adds a character to the paragraph. -/
def addChar (c : Char) : M Unit := do
  startParagraph
  let v ← vars
  let s ← get
  if !s.run.isEmpty && s.runKey != v.key then flushRun
  let code := if c == '.' then v.periodSf else sfCode c
  modify fun s => { s with
    run := s.run.push c, runKey := v.key
    sf := if code == 0 then s.sf
      else if code ≤ 1000 || s.sf ≥ 1000 then code else 1000 }

/-- Adds an interword space at the current space factor (`sf`, 1000 for `\ `). -/
def addSpace (sf : Option Nat := none) : M Unit := do
  if !(← get).hmode then return
  let v ← vars
  let tf ← fontFor v.key
  flushRun
  let f := sf.getD (← get).sf
  modify fun s => { s with hlist := s.hlist.push (.glue (tf.space f) 13) }

/-- LaTeX's script size (`\sf@size`) for a text size: the defaults of its math sizes. -/
def scriptSize (size : Int) : Int :=
  let pt := fun (x : Nat) => (x * 65536 / 100 : Nat)
  let table : List (Nat × Nat) := [(500, 500), (600, 500), (700, 500), (800, 600), (900, 600),
    (1000, 700), (1095, 800), (1200, 800), (1440, 1000), (1728, 1200), (2074, 1440),
    (2488, 2074)]
  match table.find? (fun (t, _) => (pt t : Int) ≥ size - 655) with
  | some (_, s) => (pt s : Int)
  | none => size * 7 / 10

/-- LaTeX's `\TeX`: a `T`, a lowered `E` and an `X`, with the kerns between them. The space after
it is the space inside a sentence (`\@`). -/
def texLogo : M Unit := do
  let tf ← fontFor (← vars).key
  let (em, ex) ← fontUnits
  addChar 'T'
  flushRun
  push (.kern (-(texTimes em 0 (roundDecimals [1, 6, 6, 7]).toNat)) .explicit)
  let e := tf.shape #['E']
  let (w, _, _, h, d) := measure e
  let low := texTimes ex 0 32768
  push (.box w (max 0 (h - low)) (max 0 (d + low)) 0 #[.box w h d low e])
  push (.kern (-(texTimes em 0 (roundDecimals [1, 2, 5]).toNat)) .explicit)
  addChar 'X'
  modify fun s => { s with sf := 1000 }

/-- Does a control sequence of the text layer. The dispatcher of the document layer,
`LeAnTeX.Text.Typeset.command`, calls it for the names that it does not handle itself. -/
def textCommand (t : Tok) (name : String) : M Unit := do
  let v ← vars
  if let some m := v.macros[name]? then expandMacro t m; return
  if let some k := fontDecl name v.key then
    flushRun
    modifyVars fun x => { x with key := k }
    if let some b := sizeBaseline name then
      modifyVars fun x => { x with baselineSkip := { width := b } }
    return
  if let some decl := textFontCommand name then
    let arg ← readArg t
    countExpansion t (arg.size + 3)
    unread (#[Tok.char '{' 1 t.pos, .cs decl t.pos] ++ arg ++ #[.char '}' 2 t.pos])
    return
  if isIntParam name then
    skipEquals
    let _ ← setInt name (← readInt t)
    return
  if isGlueParam name then
    skipEquals
    let _ ← setGlue name (← readGlue t)
    return
  if isDimenParam name then
    skipEquals
    let (d, _) ← readDimen t
    let _ ← setGlue name { width := d }
    return
  let em := v.key.size
  match name with
  | "par" => endParagraph
  | "noindent" =>
    if !(← get).hmode then modify fun s => { s with noIndent := true }
  | "indent" =>
    if (← get).hmode then push (.box v.parIndent 0 0 0 #[]) else startParagraph
  | "hbox" =>
    if ← keyword "to" then
      let (w, _) ← readDimen t
      beginBox t (some w)
    else beginBox t
  | "mbox" => beginBox t
  | "\\" | "newline" =>
    -- LaTeX's `\newline` has no star and no argument
    let mut star := false
    let mut skip : Option Glue := none
    if name == "\\" then
      -- the star can follow spaces, but not with amsmath, which redefines `\@ifstar`
      if (← get).doc.packages.contains "amsmath" then star := ← readStar
      else
        match ← nextNonSpace? with
        | some (.char '*' 12 _) => star := true
        | some u => unread #[u]
        | none => pure ()
      if let some arg ← readOptional? then skip := some (← glueOfArg t arg)
    if (← get).hmode then
      flushRun
      modify fun s => { s with hlist := match s.hlist.back? with
                               | some (.glue ..) => s.hlist.pop | _ => s.hlist }
      -- LaTeX's `\vadjust` with `\nobreak` and `\vskip`, which has no effect in a box
      if (← get).boxes.isEmpty then
        if star then adjustV (.penalty 10000)
        if let some g := skip then adjustV (.glue g 0)
      push (.glue { stretch := 65536, stretchOrder := 1 } 0)
      push (.penalty (-10000))
  | "hspace" =>
    let _ ← readStar
    let g ← readGlueArg t
    startParagraph
    push (.glue g 0)
  | "vspace" =>
    let _ ← readStar
    let g ← readGlueArg t
    vspace g
  | "hfill" => startParagraph; push (.glue { stretch := 65536, stretchOrder := 2 } 0)
  | "hfil" => startParagraph; push (.glue { stretch := 65536, stretchOrder := 1 } 0)
  | "hss" =>
    startParagraph
    push (.glue { stretch := 65536, stretchOrder := 1, shrink := 65536, shrinkOrder := 1 } 0)
  | "quad" => startParagraph; push (.glue { width := em } 0)
  | "qquad" => startParagraph; push (.glue { width := 2 * em } 0)
  | "enspace" => startParagraph; push (.kern (em / 2) .explicit)
  | "," =>
    -- LaTeX's `\kern .16667em`
    startParagraph
    push (.kern (texTimes em 0 (roundDecimals [1, 6, 6, 6, 7]).toNat) .explicit)
  | " " => startParagraph; addSpace (some 1000)
  | "/" => pure ()
  | "-" =>
    startParagraph
    let tf ← fontFor v.key
    push (.disc v.hyphenPenalty (tf.shape #['-']) #[] #[] .explicit)
  | "penalty" => let p ← readInt t; startParagraph; push (.penalty p)
  | "kern" => let (d, _) ← readDimen t; startParagraph; push (.kern d .explicit)
  | "hskip" => let g ← readGlue t; startParagraph; push (.glue g 0)
  | "nobreak" => if (← get).hmode then push (.penalty 10000)
  | "break" => if (← get).hmode then push (.penalty (-10000))
  | "allowbreak" => if (← get).hmode then push (.penalty 0)
  | "relax" | "selectfont" => pure ()
  | "newcommand" => newCommand t 0
  | "renewcommand" => newCommand t 1
  | "providecommand" => newCommand t 2
  | "def" => defMacro t
  | "parshape" =>
    skipEquals
    let n ← readInt t
    if n < 0 || n > 10000 then failAt t "Bad \\parshape count"
    let mut shape := #[]
    for _ in [0:n.toNat] do
      let (i, _) ← readDimen t
      let (l, _) ← readDimen t
      shape := shape.push (i, l)
    modifyVars fun x => { x with p := { x.p with parShape := shape } }
  | "setlength" =>
    let some (.cs reg _) := (← readArg t).toList.find? (!·.isSpace)
      | failAt t "\\setlength needs a length register"
    let g ← readGlueArg t
    if isIntParam reg then failAt t s!"\\{reg} is not a length"
    let ok ← setGlue reg (if isGlueParam reg then g else { width := g.width })
    if !ok then failAt t s!"Undefined length \\{reg}"
  | "fontsize" =>
    let a ← readArg t
    let b ← readArg t
    let dim := fun (ts : Array Tok) => do
      let saved := (← get).input
      let src := ts ++ (if ts.any fun x => match x with | .char c _ _ => c.isAlpha | _ => false
        then #[] else #[Tok.char 'p' 11 0, .char 't' 11 0])
      modify fun s => { s with input := src.reverse }
      let (d, _) ← readDimen t
      modify fun s => { s with input := saved }
      return d
    let size ← dim a
    let skip ← dim b
    if size ≤ 0 then failAt t "Font size must be positive"
    flushRun
    modifyVars fun x => { x with key := { x.key with size }, baselineSkip := { width := skip } }
  | "(" => startParagraph; inlineFormula t (← readFormula t (·.isCs ")") false)
  | "[" => displayFormula t (← readFormula t (·.isCs "]") false)
  | "%" | "&" | "#" | "$" | "_" | "{" | "}" => addChar (name.toList.headD ' ')
  | "@" => modify fun s => { s with sf := 1000 }
  | "TeX" => texLogo
  | "LaTeX" =>
    -- the small A has the size of a script, with its top at the height of the T
    let (em, _) ← fontUnits
    addChar 'L'
    flushRun
    push (.kern (-(texTimes em 0 (roundDecimals [3, 6]).toNat)) .explicit)
    let tf ← fontFor v.key
    let small ← fontFor { v.key with size := scriptSize em }
    let (_, _, _, top, _) := measure (tf.shape #['T'])
    let a := small.shape #['A']
    let (w, _, _, h, d) := measure a
    push (.box w (max 0 top) 0 0 #[.box w h d (h - top) a])
    push (.kern (-(texTimes em 0 (roundDecimals [1, 5]).toNat)) .explicit)
    texLogo
  | "sloppy" =>
    let (em, _) ← fontUnits
    modifyVars fun x =>
      { x with p := { x.p with tolerance := 9999, emergencyStretch := 3 * em } }
  | "fussy" =>
    modifyVars fun x => { x with p := { x.p with tolerance := 200, emergencyStretch := 0 } }
  | _ =>
    if let some c := textSymbol? name then addChar c
    else failAt t s!"Undefined control sequence \\{name}"

/-- The control sequences that `command` does itself (other than macros, font declarations and
parameters). -/
def basicNames : Array String :=
  #[" ", "#", "$", "%", "&", "(", ",", "-", "/", "@", "LaTeX", "TeX", "[", "\\", "_",
    "allowbreak", "break", "def", "enspace", "fontsize", "fussy", "hbox", "hfil", "hfill",
    "hskip", "hspace", "hss", "indent", "kern", "mbox", "newcommand", "newline", "nobreak",
    "noindent", "par", "parshape", "penalty", "providecommand", "qquad", "quad", "relax",
    "renewcommand", "selectfont", "setlength", "sloppy", "vspace", "{", "}"]

end Typeset

end LeAnTeX.Text
