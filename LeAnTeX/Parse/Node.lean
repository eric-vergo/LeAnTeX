/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Parse.Base

/-!
# Parse nodes

The parse tree. It has one constructor for each type of KaTeX parse node, with the field names
of KaTeX. Thus a tree prints to the same JSON as KaTeX's `__parse` (`LeAnTeX.Parse.NodeJson`).

## Main definitions

* `Measurement`: a number with a TeX unit.
* `AlignSpec`: a column of an array (alignment and gaps, or a separator rule).
* `Node`: a parse node.

## Implementation notes

Each constructor starts with the mode and the location of the node. An `Option` field is `none`
where KaTeX leaves the field out or sets it to `null`. Which of the two KaTeX does is a property
of the field, and the JSON printer knows it. Symbols of all six atom classes and of five
ordinary kinds use the same constructor, `sym`. Its `Group` gives the type of KaTeX (`atom`
with a family, or the kind).

## References

* KaTeX's `src/types/nodes.ts` and `src/environments/array.ts` (MIT license, see
  `LICENSE-KaTeX`).
-/

namespace LeAnTeX

/-- A dimension: a number and a TeX unit (`pt`, `em`, `mu`, …). -/
structure Measurement where
  /-- The number. -/
  number : Float
  /-- The unit, as two letters. -/
  unit : String
  deriving Inhabited, Repr

/-- A column specification of an array. -/
inductive AlignSpec where
  /-- A vertical rule between columns: `|` or `:` (dashed). -/
  | separator (separator : String)
  /-- A column: `l`, `c` or `r`, with the gaps before and after it in em, when they are set. -/
  | align (align : String) (pregap : Option Float) (postgap : Option Float)
  deriving Inhabited, Repr

/-- A KaTeX parse node. The field names and their meanings are as in KaTeX. -/
inductive Node where
  /-- An array or matrix: rows of cells, row gaps, horizontal lines and equation tags. A tag is
  `inl b` for "numbered or not", and `inr nodes` for an explicit `\tag`. -/
  | array (mode : Mode) (loc : OLoc) (colSeparationType : Option String)
      (hskipBeforeAndAfter : Option Bool) (addJot : Option Bool) (cols : Option (Array AlignSpec))
      (arraystretch : Float) (body : Array (Array Node)) (rowGaps : Array (Option Measurement))
      (hLinesBeforeRow : Array (Array Bool)) (tags : Option (Array (Sum Bool (Array Node))))
      (leqno : Option Bool)
  /-- A label beside a vertical arrow in a commutative diagram. -/
  | cdlabel (mode : Mode) (loc : OLoc) (side : String) (label : Node)
  /-- The group of a vertical arrow and its labels in a commutative diagram. -/
  | cdlabelparent (mode : Mode) (loc : OLoc) (fragment : Node)
  /-- Colored material. -/
  | color (mode : Mode) (loc : OLoc) (color : String) (body : Array Node)
  /-- A parsed color argument. -/
  | colorToken (mode : Mode) (loc : OLoc) (color : String)
  /-- A large operator: a symbol (`\sum`), a name (`\sin`) or a body (`\mathop{…}`). -/
  | op (mode : Mode) (loc : OLoc) (limits : Bool) (alwaysHandleSupSub : Option Bool)
      (suppressBaseShift : Option Bool) (parentIsSupSub : Bool) (symbol : Bool)
      (name : Option String) (body : Option (Array Node))
  /-- A group of nodes (`{…}`, an argument). `semisimple` is for `\begingroup … \endgroup`. -/
  | ordgroup (mode : Mode) (loc : OLoc) (body : Array Node) (semisimple : Option Bool)
  /-- A raw string argument. -/
  | raw (mode : Mode) (loc : OLoc) (string : String)
  /-- A parsed size argument. `isBlank` is `true` if the argument was empty. -/
  | size (mode : Mode) (loc : OLoc) (value : Measurement) (isBlank : Bool)
  /-- A style change (`\displaystyle` …). `resetFont` resets the math font. -/
  | styling (mode : Mode) (loc : OLoc) (style : String) (resetFont : Option Bool)
      (body : Array Node)
  /-- A nucleus with a superscript, a subscript or both. The nucleus can be missing. -/
  | supsub (mode : Mode) (loc : OLoc) (base : Option Node) (sup : Option Node)
      (sub : Option Node)
  /-- A formula with an equation tag. -/
  | tag (mode : Mode) (loc : OLoc) (body : Array Node) (tag : Array Node)
  /-- Text (`\text{…}` and similar commands), with the command that set its font. -/
  | text (mode : Mode) (loc : OLoc) (body : Array Node) (font : Option String)
  /-- A parsed URL argument. -/
  | url (mode : Mode) (loc : OLoc) (url : String)
  /-- `\verb` text. -/
  | verb (mode : Mode) (loc : OLoc) (body : String) (star : Bool)
  /-- A symbol: an atom of the given class or an ordinary symbol of the given kind. -/
  | sym (mode : Mode) (loc : OLoc) (group : Group) (text : String)
  /-- An accent over a base. -/
  | accent (mode : Mode) (loc : OLoc) (label : String) (isStretchy : Option Bool)
      (isShifty : Option Bool) (base : Node)
  /-- An accent under a base. -/
  | accentUnder (mode : Mode) (loc : OLoc) (label : String) (base : Node)
  /-- A line break (`\\`, `\newline`), with an optional extra gap. -/
  | cr (mode : Mode) (loc : OLoc) (newLine : Bool) (size : Option Measurement)
  /-- A sized delimiter (`\big(` …). -/
  | delimsizing (mode : Mode) (loc : OLoc) (size : Nat) (mclass : String) (delim : String)
  /-- An enclosure (`\boxed`, `\cancel`, `\colorbox`, …). -/
  | enclose (mode : Mode) (loc : OLoc) (label : String) (backgroundColor : Option String)
      (borderColor : Option String) (body : Node)
  /-- An `\end{…}` (or a `\begin{…}` before its handler replaces it). -/
  | environment (mode : Mode) (loc : OLoc) (name : String) (nameGroup : Node)
  /-- A font change (`\mathbf{…}` …). -/
  | font (mode : Mode) (loc : OLoc) (font : String) (body : Node)
  /-- A generalized fraction (`\frac`, `\binom`, `\genfrac`, …). -/
  | genfrac (mode : Mode) (loc : OLoc) (continued : Bool) (numer : Node) (denom : Node)
      (hasBarLine : Bool) (leftDelim : Option String) (rightDelim : Option String)
      (barSize : Option Measurement)
  /-- `\hbox{…}`. -/
  | hbox (mode : Mode) (loc : OLoc) (body : Array Node)
  /-- A horizontal brace or bracket over or under a base. -/
  | horizBrace (mode : Mode) (loc : OLoc) (label : String) (isOver : Bool) (base : Node)
  /-- A link. -/
  | href (mode : Mode) (loc : OLoc) (href : String) (body : Array Node)
  /-- Material with HTML attributes (`\htmlClass` …). -/
  | html (mode : Mode) (loc : OLoc) (attributes : Array (String × String)) (body : Array Node)
  /-- Different material for HTML and MathML output. -/
  | htmlmathml (mode : Mode) (loc : OLoc) (html : Array Node) (mathml : Array Node)
  /-- An image. -/
  | includegraphics (mode : Mode) (loc : OLoc) (alt : String) (width : Measurement)
      (height : Measurement) (totalheight : Measurement) (src : String)
  /-- An infix operator (`\over` …) before it is replaced by its fraction. -/
  | «infix» (mode : Mode) (loc : OLoc) (replaceWith : String) (size : Option Measurement)
      (token : Option Token)
  /-- A node that is not kept in the tree (`\relax`, a definition). -/
  | internal (mode : Mode) (loc : OLoc)
  /-- A kern or skip. -/
  | kern (mode : Mode) (loc : OLoc) (dimension : Measurement)
  /-- An overlapping box (`\mathllap` …). -/
  | lap (mode : Mode) (loc : OLoc) (alignment : String) (body : Node)
  /-- `\left … \right`. -/
  | leftright (mode : Mode) (loc : OLoc) (body : Array Node) (left : String) (right : String)
      (rightColor : Option String)
  /-- The `\right` of a `\left … \right` before it is merged. -/
  | leftrightRight (mode : Mode) (loc : OLoc) (delim : String) (color : Option String)
  /-- `\mathchoice`. -/
  | mathchoice (mode : Mode) (loc : OLoc) (display : Array Node) (text : Array Node)
      (script : Array Node) (scriptscript : Array Node)
  /-- `\middle`. -/
  | middle (mode : Mode) (loc : OLoc) (delim : String)
  /-- Material of a given atom class (`\mathrel{…}` …). -/
  | mclass (mode : Mode) (loc : OLoc) (mclass : String) (body : Array Node)
      (isCharacterBox : Bool)
  /-- `\operatorname{…}`. -/
  | operatorname (mode : Mode) (loc : OLoc) (body : Array Node) (alwaysHandleSupSub : Bool)
      (limits : Bool) (parentIsSupSub : Bool)
  /-- `\overline{…}`. -/
  | overline (mode : Mode) (loc : OLoc) (body : Node)
  /-- `\underline{…}`. -/
  | underline (mode : Mode) (loc : OLoc) (body : Node)
  /-- `\phantom{…}`. -/
  | phantom (mode : Mode) (loc : OLoc) (body : Array Node)
  /-- `\vphantom{…}`. -/
  | vphantom (mode : Mode) (loc : OLoc) (body : Node)
  /-- Poor man's bold (`\pmb`). -/
  | pmb (mode : Mode) (loc : OLoc) (mclass : String) (body : Array Node)
  /-- `\raisebox`. -/
  | raisebox (mode : Mode) (loc : OLoc) (dy : Measurement) (body : Node)
  /-- `\rule`. -/
  | rule (mode : Mode) (loc : OLoc) (shift : Option Measurement) (width : Measurement)
      (height : Measurement)
  /-- A size change (`\large` …), size 1 to 11. -/
  | sizing (mode : Mode) (loc : OLoc) (size : Nat) (body : Array Node)
  /-- `\smash`. -/
  | smash (mode : Mode) (loc : OLoc) (body : Node) (smashHeight : Bool) (smashDepth : Bool)
  /-- A square root with an optional index. -/
  | sqrt (mode : Mode) (loc : OLoc) (body : Node) (index : Option Node)
  /-- `\vcenter`. -/
  | vcenter (mode : Mode) (loc : OLoc) (body : Node)
  /-- An extensible arrow (`\xrightarrow` …). For `@=` in the `{CD}` environment, the body and
  the label below are missing (not `null`), because `@=` calls the handler without arguments. -/
  | xArrow (mode : Mode) (loc : OLoc) (label : String) (body : Option Node)
      (below : Option (Option Node))
  /-- `\reflectbox`. -/
  | reflectbox (mode : Mode) (loc : OLoc) (body : Node)
  deriving Inhabited

namespace Node

/-- KaTeX's type name of the node (`"genfrac"`, `"atom"`, `"leftright-right"`, …). -/
def type : Node → String
  | array .. => "array" | cdlabel .. => "cdlabel" | cdlabelparent .. => "cdlabelparent"
  | color .. => "color" | colorToken .. => "color-token" | op .. => "op"
  | ordgroup .. => "ordgroup" | raw .. => "raw" | size .. => "size" | styling .. => "styling"
  | supsub .. => "supsub" | tag .. => "tag" | text .. => "text" | url .. => "url"
  | verb .. => "verb"
  | sym _ _ g _ => if g.isAtom then "atom" else g.name
  | accent .. => "accent" | accentUnder .. => "accentUnder" | cr .. => "cr"
  | delimsizing .. => "delimsizing" | enclose .. => "enclose" | environment .. => "environment"
  | font .. => "font" | genfrac .. => "genfrac" | hbox .. => "hbox"
  | horizBrace .. => "horizBrace" | href .. => "href" | html .. => "html"
  | htmlmathml .. => "htmlmathml" | includegraphics .. => "includegraphics"
  | «infix» .. => "infix" | internal .. => "internal" | kern .. => "kern" | lap .. => "lap"
  | leftright .. => "leftright" | leftrightRight .. => "leftright-right"
  | mathchoice .. => "mathchoice" | middle .. => "middle" | mclass .. => "mclass"
  | operatorname .. => "operatorname" | overline .. => "overline" | underline .. => "underline"
  | phantom .. => "phantom" | vphantom .. => "vphantom" | pmb .. => "pmb"
  | raisebox .. => "raisebox" | rule .. => "rule" | sizing .. => "sizing" | smash .. => "smash"
  | sqrt .. => "sqrt" | vcenter .. => "vcenter" | xArrow .. => "xArrow"
  | reflectbox .. => "reflectbox"

/-- The mode of the node. -/
def mode : Node → Mode
  | array m .. | cdlabel m .. | cdlabelparent m .. | color m .. | colorToken m ..
  | op m .. | ordgroup m .. | raw m .. | size m .. | styling m .. | supsub m .. | tag m ..
  | text m .. | url m .. | verb m .. | sym m .. | accent m .. | accentUnder m .. | cr m ..
  | delimsizing m .. | enclose m .. | environment m .. | font m .. | genfrac m .. | hbox m ..
  | horizBrace m .. | href m .. | html m .. | htmlmathml m .. | includegraphics m ..
  | «infix» m .. | internal m .. | kern m .. | lap m .. | leftright m .. | leftrightRight m ..
  | mathchoice m .. | middle m .. | mclass m .. | operatorname m .. | overline m ..
  | underline m .. | phantom m .. | vphantom m .. | pmb m .. | raisebox m .. | rule m ..
  | sizing m .. | smash m .. | sqrt m .. | vcenter m .. | xArrow m .. | reflectbox m .. => m

/-- The location of the node. -/
def loc : Node → OLoc
  | array _ l .. | cdlabel _ l .. | cdlabelparent _ l .. | color _ l .. | colorToken _ l ..
  | op _ l .. | ordgroup _ l .. | raw _ l .. | size _ l .. | styling _ l .. | supsub _ l ..
  | tag _ l .. | text _ l .. | url _ l .. | verb _ l .. | sym _ l .. | accent _ l ..
  | accentUnder _ l .. | cr _ l .. | delimsizing _ l .. | enclose _ l .. | environment _ l ..
  | font _ l .. | genfrac _ l .. | hbox _ l .. | horizBrace _ l .. | href _ l .. | html _ l ..
  | htmlmathml _ l .. | includegraphics _ l .. | «infix» _ l .. | internal _ l .. | kern _ l ..
  | lap _ l .. | leftright _ l .. | leftrightRight _ l .. | mathchoice _ l .. | middle _ l ..
  | mclass _ l .. | operatorname _ l .. | overline _ l .. | underline _ l .. | phantom _ l ..
  | vphantom _ l .. | pmb _ l .. | raisebox _ l .. | rule _ l .. | sizing _ l .. | smash _ l ..
  | sqrt _ l .. | vcenter _ l .. | xArrow _ l .. | reflectbox _ l .. => l

/-- The node with the location `l`. -/
def setLoc (l : OLoc) : Node → Node
  | array m _ a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 => array m l a0 a1 a2 a3 a4 a5 a6 a7 a8 a9
  | cdlabel m _ a0 a1 => cdlabel m l a0 a1
  | cdlabelparent m _ a0 => cdlabelparent m l a0
  | color m _ a0 a1 => color m l a0 a1
  | colorToken m _ a0 => colorToken m l a0
  | op m _ a0 a1 a2 a3 a4 a5 a6 => op m l a0 a1 a2 a3 a4 a5 a6
  | ordgroup m _ a0 a1 => ordgroup m l a0 a1
  | raw m _ a0 => raw m l a0
  | size m _ a0 a1 => size m l a0 a1
  | styling m _ a0 a1 a2 => styling m l a0 a1 a2
  | supsub m _ a0 a1 a2 => supsub m l a0 a1 a2
  | tag m _ a0 a1 => tag m l a0 a1
  | text m _ a0 a1 => text m l a0 a1
  | url m _ a0 => url m l a0
  | verb m _ a0 a1 => verb m l a0 a1
  | sym m _ a0 a1 => sym m l a0 a1
  | accent m _ a0 a1 a2 a3 => accent m l a0 a1 a2 a3
  | accentUnder m _ a0 a1 => accentUnder m l a0 a1
  | cr m _ a0 a1 => cr m l a0 a1
  | delimsizing m _ a0 a1 a2 => delimsizing m l a0 a1 a2
  | enclose m _ a0 a1 a2 a3 => enclose m l a0 a1 a2 a3
  | environment m _ a0 a1 => environment m l a0 a1
  | font m _ a0 a1 => font m l a0 a1
  | genfrac m _ a0 a1 a2 a3 a4 a5 a6 => genfrac m l a0 a1 a2 a3 a4 a5 a6
  | hbox m _ a0 => hbox m l a0
  | horizBrace m _ a0 a1 a2 => horizBrace m l a0 a1 a2
  | href m _ a0 a1 => href m l a0 a1
  | html m _ a0 a1 => html m l a0 a1
  | htmlmathml m _ a0 a1 => htmlmathml m l a0 a1
  | includegraphics m _ a0 a1 a2 a3 a4 => includegraphics m l a0 a1 a2 a3 a4
  | «infix» m _ a0 a1 a2 => «infix» m l a0 a1 a2
  | internal m _ => internal m l
  | kern m _ a0 => kern m l a0
  | lap m _ a0 a1 => lap m l a0 a1
  | leftright m _ a0 a1 a2 a3 => leftright m l a0 a1 a2 a3
  | leftrightRight m _ a0 a1 => leftrightRight m l a0 a1
  | mathchoice m _ a0 a1 a2 a3 => mathchoice m l a0 a1 a2 a3
  | middle m _ a0 => middle m l a0
  | mclass m _ a0 a1 a2 => mclass m l a0 a1 a2
  | operatorname m _ a0 a1 a2 a3 => operatorname m l a0 a1 a2 a3
  | overline m _ a0 => overline m l a0
  | underline m _ a0 => underline m l a0
  | phantom m _ a0 => phantom m l a0
  | vphantom m _ a0 => vphantom m l a0
  | pmb m _ a0 a1 => pmb m l a0 a1
  | raisebox m _ a0 a1 => raisebox m l a0 a1
  | rule m _ a0 a1 a2 => rule m l a0 a1 a2
  | sizing m _ a0 a1 => sizing m l a0 a1
  | smash m _ a0 a1 a2 => smash m l a0 a1 a2
  | sqrt m _ a0 a1 => sqrt m l a0 a1
  | vcenter m _ a0 => vcenter m l a0
  | xArrow m _ a0 a1 a2 => xArrow m l a0 a1 a2
  | reflectbox m _ a0 => reflectbox m l a0

/-- The symbol text of a symbol node (KaTeX's `checkSymbolNodeType`). -/
def symText? : Node → Option String
  | sym _ _ _ t => some t
  | _ => none

/-- An empty `ordgroup` in `mode`. -/
def emptyGroup (mode : Mode) : Node := ordgroup mode .absent #[] none

/-- The body of an argument as a list: the nodes of the group, or the node itself
(KaTeX's `ordargument`). -/
def ordargument : Node → Array Node
  | ordgroup _ _ body _ => body
  | n => #[n]

/-- The only node of a group of one node, or else the node itself (KaTeX's
`normalizeArgument`). -/
def normalizeArgument : Node → Node
  | n@(ordgroup _ _ body _) => if h : body.size = 1 then body[0] else n
  | n => n

end Node

end LeAnTeX
