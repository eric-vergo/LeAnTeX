/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Doc.VList
import LeAnTeX.Doc.Color
import LeAnTeX.Text.Source

/-!
# The document layer's state

What the LaTeX front end keeps about a document, other than the paragraph that it builds:

* counters, labels and the references of the previous pass
* the table of contents
* the open environments
* the lists and their parameters
* theorem and environment definitions
* floats and footnotes
* the options of the class and the title.

Every field has a plain value. Thus a pass of the front end is a pure function of the source
and of the labels and contents of the previous pass.

## Main definitions

* `Counter`: a LaTeX counter (its value and the counters reset when it is stepped).
* `FrameKind`: the purpose of a nested vertical list (a footnote, a float, a box).
* `ListLevel`: the parameters of a list environment (LaTeX's `\list`).
* `FloatItem`: a figure or table, with its box, placement and caption number.
* `TocEntry`: a line of the table of contents.
* `PageOp`: what the source says about the page numbers and page styles.
* `DocState`: the complete state.
-/

namespace LeAnTeX.Doc

open LeAnTeX.Text

/-- A LaTeX counter: its value and the counters that go to zero when it is stepped (`\newcounter
{x}[y]` adds `x` to the list of `y`). -/
structure Counter where
  /-- The value. -/
  value : Int := 0
  /-- The counters that are reset when this counter is stepped. -/
  resets : Array String := #[]
  deriving Inhabited, Repr

/-- The table of counters, by name. -/
structure Counters where
  /-- The counters. -/
  table : Std.HashMap String Counter := {}
  deriving Inhabited

/-- The purpose of a nested vertical list (TeX's internal vertical mode). -/
inductive FrameKind where
  /-- The text of a footnote: an insertion at the place of the mark. -/
  | footnote
  /-- The body of a float: the float with that index. -/
  | float (index : Nat)
  /-- A `\parbox` or `minipage` of a width, or a `p{…}` table cell: a box placed in the
  horizontal list. `pos` is `t`, `c` or `b` (top line, center or bottom line on the
  baseline). -/
  | parbox (width : Int) (pos : Char)
  /-- The title block of `\maketitle`. -/
  | title
  /-- The text of an `\intertext` in an alignment. -/
  | intertext
  /-- The end mark of a proof (`\qedsymbol`), set once for the displays in the proof. -/
  | qedSymbol
  deriving Inhabited, BEq, Repr

/-- `true` for a box whose footnotes and floats go out with its line. -/
def FrameKind.isCell : FrameKind → Bool
  | .parbox .. => true
  | _ => false

/-- The parameters of a list environment at one level (LaTeX's `\list`, its `\@listi` …
`\@listvi` and the environment's own settings). -/
structure ListLevel where
  /-- The environment that opened the level (`itemize`, `enumerate`, …). It is empty for other
  environments. -/
  env : String := ""
  /-- `\topsep`. -/
  topSep : Glue := {}
  /-- `\partopsep`. -/
  parTopSep : Glue := {}
  /-- `\itemsep`. -/
  itemSep : Glue := {}
  /-- `\parsep`. -/
  parSep : Glue := {}
  /-- `\leftmargin`. -/
  leftMargin : Int := 0
  /-- `\rightmargin`. -/
  rightMargin : Int := 0
  /-- `\labelwidth`. -/
  labelWidth : Int := 0
  /-- `\labelsep`. -/
  labelSep : Int := 0
  /-- `\itemindent`. -/
  itemIndent : Int := 0
  /-- `\listparindent`. -/
  listParIndent : Int := 0
  /-- The label of an `\item` without its own label, as tokens. -/
  label : Array Tok := #[]
  /-- The counter that `\item` steps, if any. -/
  counter : Option String := none
  /-- How a label is set. 0 is flush right in `\labelwidth` (`\hfil` before it). 1 is as
  `description` sets it (`\labelsep` of space, then bold, at its natural width). -/
  labelStyle : Nat := 0
  /-- `true` if the list is a trivial list (`center`, `quote`'s skips only, no items). -/
  trivial : Bool := false
  /-- LaTeX's `\@topsepadd`: `\topsep`, plus `\partopsep` when the list began in vertical
  mode. -/
  topSepAdd : Glue := {}
  /-- LaTeX's `\@topsep`: `\@topsepadd` plus the `\parskip` outside. -/
  topSepItem : Glue := {}
  /-- The `\parskip` outside the list. -/
  outerParSkip : Glue := {}
  /-- `true` before the first item. -/
  newList : Bool := true
  /-- `true` if the list began directly after the label of an item (with no skips of its
  own). -/
  noParList : Bool := false
  /-- `true` if the label is set at its natural width (`description`). -/
  naturalLabel : Bool := false
  deriving Inhabited

/-- A figure or table. It has:

* its kind (`figure`, `table`)
* the placement that it permits (`htbp` letters, `!` ignored)
* its body as a vertical box
* its number (when it has a caption)
* the place where it was given in the source. -/
structure FloatItem where
  /-- `figure` or `table`. -/
  kind : String
  /-- The placement letters. -/
  placement : String := "tbp"
  /-- Its body. -/
  box : VBox := { width := 0, height := 0, depth := 0, content := #[], glue := {} }
  /-- Its number as printed, if it has a caption. -/
  number : Option String := none
  /-- The penalty that the output routine leaves in its place (`FloatSpec.penalty`). -/
  penalty : Int := 0
  /-- The `\parskip` taken back after the float, when the float is set here and began between
  paragraphs. -/
  unskip : Option Glue := none
  /-- `true` if the float began in a paragraph directly after a space. -/
  spaceBefore : Bool := false
  /-- `true` if the float is directly after a heading and can be set here. If it is set here, the
  next paragraph is not the first one after the heading for LaTeX (`\@addtocurcol` ends
  `\@nobreak`), so it has its indentation. -/
  endsHeading : Bool := false
  deriving Inhabited

/-- `true` for the placement `H` of the package `float`: the float is a box of the text. -/
def FloatItem.inText (f : FloatItem) : Bool := f.placement.contains 'H'

/-- What a message calls the float: `Table 2`, or `a table without a caption`. -/
def FloatItem.name (f : FloatItem) : String :=
  match f.number with
  | some n => s!"{if f.kind == "table" then "Table" else "Figure"} {n}"
  | none => s!"a {f.kind} without a caption"

/-- The key of `DocState.refs` that tells that the float `idx` (`FloatItem.endsHeading`) was not set
here in the previous pass. -/
def movedFloatKey (idx : Nat) : String := VNode.silentPrefix.toString ++ "moved" ++ toString idx

/-- An open `proof` of `amsthm`. -/
structure OpenProof where
  /-- `true` until the end mark is set, by a `\qedhere` or by the end of the proof. -/
  pending : Bool := true
  /-- The box of a `\qedsymbol` that the source defines. -/
  symbol : Option HNode := none
  deriving Inhabited

/-- An alignment of amsmath whose body was read and whose `\intertext`s are being set. -/
structure OpenAlign where
  /-- The environment. -/
  name : String
  /-- The source of the body. -/
  body : String
  /-- The number of pairs of columns that `alignat` gives. -/
  pairs : Option Nat := none
  /-- The vertical lists of the `\intertext`s set so far, in order. -/
  texts : Array (Array VNode) := #[]
  /-- The `\baselineskip` at the start. -/
  skip : Int := 0
  /-- The `\baselineskip` that amsmath's strut for the rows is made from. A formula of another size
  in an `\intertext`, also the number of a footnote, changes it for all that follows. -/
  strutSkip : Int := 0
  /-- `strutSkip` after each of the texts. -/
  strutSkips : Array Int := #[]
  deriving Inhabited

/-- A line of the table of contents. It has the level (1 section … 5 subparagraph) and the
number as printed. It also has the source tokens of the title and the label key of its page
anchor. The number is
empty for an unnumbered heading given with `\addcontentsline`. -/
structure TocEntry where
  /-- The level. -/
  level : Nat
  /-- The number. -/
  number : String
  /-- The title. -/
  title : Array Tok
  /-- The key of the page anchor. -/
  anchor : String
  deriving Inhabited

/-- What the source says about the page on which it falls. Pages are made after the front end
has read the source, so each command that depends on the page leaves an anchor in the vertical
list, and the page numbering (`makePages`) carries out the operations of each page in order. -/
inductive PageOp where
  /-- `\setcounter{page}{v}`. -/
  | set (v : Int)
  /-- `\addtocounter{page}{v}`. -/
  | add (v : Int)
  /-- A new definition of `\thepage`: its body. -/
  | format (body : Array Tok)
  /-- `\pagestyle`, for this page and the pages after it. -/
  | style (name : String)
  /-- `\thispagestyle`, for this page only. -/
  | thisStyle (name : String)
  /-- A use of the page counter. The next pass prints the value that the counter has here. -/
  | read
  deriving Inhabited

/-- A user-defined environment (`\newenvironment`): its parameters, the default of an
optional first parameter, and the code at its beginning and end. -/
structure EnvDef where
  /-- The number of parameters. -/
  params : Nat := 0
  /-- The default of the optional first parameter. -/
  default : Option (Array Tok) := none
  /-- The code at `\begin`. -/
  begin_ : Array Tok := #[]
  /-- The code at `\end`. -/
  end_ : Array Tok := #[]
  deriving Inhabited

/-- A theorem-like environment (`\newtheorem`): its printed name, its counter and its style.
The style is `plain`, `definition` or `remark` with `amsthm`, or the kernel's own style when
`amsthm` is not loaded. -/
structure TheoremDef where
  /-- The name printed in the head. -/
  name : Array Tok
  /-- The counter, `none` for the starred (unnumbered) form. -/
  counter : Option String
  /-- The style. -/
  style : String := "plain"
  deriving Inhabited

/-- An open environment: its name, and the code to run at its end. -/
structure EnvFrame where
  /-- The name. -/
  name : String
  /-- The tokens that `\end` executes before it closes the group. -/
  end_ : Array Tok := #[]
  /-- The group depth when the environment began. -/
  depth : Nat := 0
  deriving Inhabited

/-- A column of the preamble of a table. It has its alignment (`l`, `c`, `r`, `p`), the width
of a `p` column and the rules before and after it. It also records, for each side, if `\tabcolsep`
is left out (`@{}`). -/
structure Column where
  /-- `l`, `c`, `r` or `p`. -/
  align : Char := 'l'
  /-- The width of a `p` column. -/
  width : Int := 0
  /-- Rules before the column. Only the first column has them. For other columns, the previous
  column carries these rules after it. -/
  rulesBefore : Nat := 0
  /-- Rules after the column. -/
  rulesAfter : Nat := 0
  /-- No `\tabcolsep` on the left. -/
  noSepLeft : Bool := false
  /-- No `\tabcolsep` on the right. -/
  noSepRight : Bool := false
  deriving Inhabited, Repr

/-- A table cell as set. It has its material, its natural size, the columns it spans and its
own preamble (`\multicolumn`). The material is the horizontal list of the cell. For a `p` cell,
the material is one box. -/
structure Cell where
  /-- The material. -/
  content : Array HNode := #[]
  /-- The natural width. -/
  width : Int := 0
  /-- The height. -/
  height : Int := 0
  /-- The depth. -/
  depth : Int := 0
  /-- The columns spanned. -/
  span : Nat := 1
  /-- Its own column, for a `\multicolumn`. -/
  own : Option Column := none
  deriving Inhabited

/-- A row of a table: its cells and extra depth (`\\[dim]`), or rules (`\hline`, one for each
rule, with `\doublerulesep` between them). -/
inductive Row where
  /-- A row of cells. -/
  | cells (cs : Array Cell) (extra : Int)
  /-- `\hline` repeated `n` times. -/
  | hline (n : Nat)
  deriving Inhabited

/-- An open table. It has:

* its position (`t`, `c`, `b`)
* its columns
* the rows so far
* the cells of the current row
* the column, span and own preamble of the current cell
* the group depth of the current cell
* if the current cell is a `p` cell (a nested vertical list), and if it has any material. -/
structure Table where
  /-- `t`, `c` or `b`. -/
  pos : Char := 'c'
  /-- The columns. -/
  cols : Array Column := #[]
  /-- The finished rows. -/
  rows : Array Row := #[]
  /-- The cells of the current row. -/
  cells : Array Cell := #[]
  /-- The first column of the current cell. -/
  col : Nat := 0
  /-- The span of the current cell. -/
  span : Nat := 1
  /-- The current cell's own preamble (`\multicolumn`), if it has one. -/
  own : Option Column := none
  /-- The group depth of the current cell. -/
  depth : Nat := 0
  /-- `true` if the current cell is a `p` cell. -/
  pcell : Bool := false
  /-- `true` if the current cell has material (anything typed in it). -/
  touched : Bool := false
  /-- The array's environment (`tabular`) or `array`. -/
  env : String := "tabular"
  deriving Inhabited

/-- The options of the class and the title block. -/
structure ClassOptions where
  /-- The base size in points: 10, 11 or 12. -/
  size : Nat := 10
  /-- `true` if the paper is A4 (if not, US letter). -/
  a4 : Bool := false
  deriving Inhabited, Repr

/-- The state of the document layer (see the module docstring). -/
structure DocState where
  /-- `true` if the source has a `\documentclass` (document mode). -/
  documentMode : Bool := false
  /-- `true` if `\begin{document}` was read. -/
  inDocument : Bool := false
  /-- `true` if `\end{document}` was read. -/
  ended : Bool := false
  /-- The class options. -/
  options : ClassOptions := {}
  /-- The packages loaded. -/
  packages : Array String := #[]
  /-- The counters. -/
  counters : Counters := {}
  /-- How each counter is printed (the body of `\the<name>`), by name. -/
  counterFormats : Std.HashMap String (Array Tok) := {}
  /-- The labels defined in this pass: the key, which is also the page anchor, and the text. -/
  labels : Array (String × String) := #[]
  /-- The references of the previous pass: key to text and page. The key of a `PageOp.read`
  gives the value of the page counter there as its text. -/
  refs : Std.HashMap String (String × String) := {}
  /-- References to keys that no label defines (reported). -/
  undefinedRefs : Array String := #[]
  /-- The table of contents of this pass. -/
  toc : Array TocEntry := #[]
  /-- The table of contents of the previous pass, with the page of each entry. -/
  prevToc : Array (TocEntry × String) := #[]
  /-- The open environments, innermost last. -/
  envs : Array EnvFrame := #[]
  /-- The open lists, innermost last. -/
  lists : Array ListLevel := #[]
  /-- `true` if the label of the next `\item` waits to start its paragraph. -/
  inLabel : Bool := false
  /-- The label box of the next item. -/
  labelBox : Option HNode := none
  /-- `true` if the next paragraph is the first paragraph after a heading or the start of a list
  (LaTeX's `\@nobreak`). There is no break above this paragraph, and its first line has
  `\clubpenalty` 10000. -/
  noBreak : Bool := false
  /-- `true` if the next paragraph must start without its indentation, after a heading. -/
  afterHeading : Bool := false
  /-- `true` if the next paragraph, when it follows directly, continues after an environment
  without indentation (LaTeX's `\@endpe`). -/
  endPe : Bool := false
  /-- The user environments. -/
  environments : Std.HashMap String EnvDef := {}
  /-- The theorem environments. -/
  theorems : Std.HashMap String TheoremDef := {}
  /-- The images read so far, by path: the id, the `data:` URL, and the natural width and
  height in sp. Each file is read and encoded one time, also when it is included more than one
  time. -/
  images : Std.HashMap String (String × String × Int × Int) := {}
  /-- The bytes of the distinct images read so far (compared with `Settings.maxImagesTotal`). -/
  imageBytes : Nat := 0
  /-- The current theorem style (`\theoremstyle`). -/
  theoremStyle : String := "plain"
  /-- The floats, by index. -/
  floats : Array FloatItem := #[]
  /-- The footnote marks of the open footnotes (the innermost last). -/
  footnoteMarks : Array String := #[]
  /-- `\title`, `\author`, `\date`. -/
  title : Array Tok := #[]
  /-- `\author`. -/
  author : Array Tok := #[]
  /-- `\date`. The value `none` means `\today`. -/
  date : Option (Array Tok) := none
  /-- `\thanks` notes of the title block. -/
  thanks : Array (Array Tok) := #[]
  /-- What the source says about the pages, by the key of the anchor. -/
  pageOps : Std.HashMap String PageOp := {}
  /-- The number of definitions of `\thepage` up to now, in all groups. -/
  pageFormats : Nat := 0
  /-- The value of the page counter while the foot of a page is made. `none` while the source is
  read. -/
  pageValue : Option Int := none
  /-- A counter of the anchors made. Each heading and each `PageOp` gets one anchor. -/
  anchors : Nat := 0
  /-- User lengths (`\newlength`) and LaTeX's layout lengths, as glue. -/
  lengths : Std.HashMap String Glue := {}
  /-- `true` while the title block is set (`\thanks` marks are symbols there). -/
  inTitle : Bool := false
  /-- The open tables, innermost last. -/
  tables : Array Table := #[]
  /-- The alignments whose `\intertext`s are being set, innermost last. -/
  aligns : Array OpenAlign := #[]
  /-- The open proofs, innermost last. -/
  proofs : Array OpenProof := #[]
  /-- The colors that `\definecolor` defined, by name. -/
  colors : Std.HashMap String Color := {}
  /-- The undefined control sequences and environments read so far: the message and the position
  of the first use of each. The front end goes on after them, so that one run names them all. -/
  undefinedNames : Array (String × Nat) := #[]
  /-- The counter steps, in order: the counter and its printed value after the step. -/
  steps : Array (String × String) := #[]
  /-- The number of footnotes whose text goes to the main vertical list. -/
  notes : Nat := 0
  /-- Warnings of the document layer (undefined references, unknown packages). -/
  warnings : Array String := #[]
  /-- With `Text.Settings.probes`, explicit `\leantexprobe` records and the glyph boxes of
  displayed TeX formulas (`MATH`), in order. -/
  probes : Array String := #[]
  deriving Inhabited

end LeAnTeX.Doc
