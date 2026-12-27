/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Backend.Escape
import LeAnTeX.Backend.Fonts
import LeAnTeX.Layout.Delimiter
import LeAnTeX.Layout.Options
import LeAnTeX.Parse.Parser
import LeAnTeX.Parse.Tables

/-!
# MathML

The parse tree of a formula written as MathML (Core), for screen readers and other software
that reads mathematics. A page that shows the formula as a picture (`LeAnTeX.Backend.Svg`) can
put this MathML next to the picture. The MathML tells what the formula is, not how it is drawn.
It contains:

* identifiers, numbers and operators (`mi`, `mn`, `mo`), with their characters from the KaTeX
  symbol table
* fractions, roots, scripts, limits, fences, accents, over- and underbraces, matrices and
  arrays, and text
* font changes, as the Unicode mathematical alphanumeric characters.

A `\not` is written as the negated relation: `∉` for `\not\in`. Text (`\text`,
`\operatorname`) has the characters that text mode gives: hyphens and dashes, curly quotation
marks, special letters, and letters composed with their accents.

Spacing, colors, sizes, boxes and other presentational commands keep only their content, but
`\colorbox` and `\fcolorbox` keep their background. A phantom stays a phantom. The source is kept
as an `application/x-tex` annotation.

Each part of the formula is in the math style (display, text, script or scriptscript, cramped
or not) that the layout (`LeAnTeX.layout`) gives it. MathML Core gives most of these styles from
the structure alone: scripts, fractions and roots change the style as TeX does. Where TeX's
style is another one (the style commands, `\\dfrac`, a lower limit, the index of a root, the
base of a brace, a table cell), an `mstyle` sets `displaystyle`, `scriptlevel` or `math-shift`.
The layout stops at scriptscript, and MathML Core makes each script level past 2 smaller, so
the writer sets `scriptlevel="2"` where the markup would go deeper. The branch of
`\\mathchoice`, and the place of the scripts of an operator (limits or scripts), follow the
style as in the layout.

All text is escaped (`escape`), and nesting deeper than `maxDepth` is left out. Thus hostile
source gives well-formed markup of bounded size.

## Main definitions

* `ShownStyle`: the style that a MathML Core renderer computes at a point of the markup.
* `rowOf`: nodes as MathML, each in the style of the layout.
* `mathMLOfTree`: a parse tree as a `<math>` element.
* `mathML`: the source of a formula, parsed and written, or the parse error.

## References

* KaTeX's `src/stretchy.ts` and `src/functions/enclose.ts` (MIT license, see `LICENSE-KaTeX`).
-/

namespace LeAnTeX.Backend

/-- The deepest nesting of the tree that is written. Deeper material is left out. -/
def maxDepth : Nat := 200

/-- The character that KaTeX draws for the name of a symbol in math mode. When the table has no
character for the name, the result is the name itself, without its backslash. -/
def symbolChar (name : String) : String :=
  match (Tables.mathSymbols.get? name).bind (·.replace) with
  | some r => r
  | none => if name.startsWith "\\" then (name.drop 1).toString else name

/-- An element with its attributes (already escaped) and content. -/
private def el (tag : String) (attrs : String) (body : String) : String :=
  s!"<{tag}{attrs}>{body}</{tag}>"

/-- The character of an accent command, or of a stretchy arrow or brace, for `mover` and
`munder` (the code points of KaTeX's `stretchy.ts`, MIT license, see `LICENSE-KaTeX`). -/
def accentChar : String → String
  | "\\hat" | "\\widehat" | "\\^" => "^"
  | "\\check" | "\\widecheck" | "\\v" => "ˇ"
  | "\\tilde" | "\\widetilde" | "\\utilde" | "\\~" => "~"
  | "\\bar" | "\\overline" | "\\=" => "¯"
  | "\\vec" | "\\overrightarrow" | "\\underrightarrow" | "\\xrightarrow" => "→"
  | "\\overleftarrow" | "\\underleftarrow" | "\\xleftarrow" => "←"
  | "\\overleftrightarrow" | "\\underleftrightarrow" => "↔"
  | "\\dot" | "\\." => "˙"
  | "\\ddot" | "\\\"" => "¨"
  | "\\dddot" => "⃛"
  | "\\acute" | "\\'" => "´"
  | "\\grave" | "\\`" => "`"
  | "\\breve" | "\\u" => "˘"
  | "\\mathring" | "\\r" => "˚"
  | "\\H" => "˝"
  | "\\c" => "¸"
  | "\\textcircled" => "◯"
  | "\\overbrace" => "⏞"
  | "\\underbrace" => "⏟"
  | "\\overgroup" => "⏠"
  | "\\undergroup" => "⏡"
  | "\\overlinesegment" => "‾"
  | "\\underlinesegment" => "_"
  | "\\Overrightarrow" | "\\xRightarrow" => "⇒"
  | "\\xLeftarrow" => "⇐"
  | "\\xLeftrightarrow" => "⇔"
  | "\\xleftrightarrow" => "↔"
  | "\\overleftharpoon" | "\\xleftharpoonup" => "↼"
  | "\\overrightharpoon" | "\\xrightharpoonup" => "⇀"
  | "\\xleftharpoondown" => "↽"
  | "\\xrightharpoondown" => "⇁"
  | "\\xhookleftarrow" => "↩"
  | "\\xhookrightarrow" => "↪"
  | "\\xmapsto" => "↦"
  | "\\xrightleftharpoons" | "\\xrightequilibrium" => "⇌"
  | "\\xleftrightharpoons" | "\\xleftequilibrium" => "⇋"
  | "\\xtwoheadleftarrow" => "↞"
  | "\\xtwoheadrightarrow" => "↠"
  | "\\xlongequal" | "\\cdlongequal" | "\\\\cdlongequal" => "="
  | "\\xtofrom" | "\\xrightleftarrows" => "⇄"
  | "\\cdrightarrow" | "\\\\cdrightarrow" => "→"
  | "\\cdleftarrow" | "\\\\cdleftarrow" => "←"
  | "\\overbracket" => "⎴"
  | "\\underbracket" => "⎵"
  | "\\underline" | "\\underbar" => "_"
  | l => symbolChar l

/-- The KaTeX face that a font command sets letters in, for `mathAlphanumeric`. -/
def fontFace (font : String) : String :=
  match if font.startsWith "\\" then (font.drop 1).toString else font with
  | "mathbf" | "bold" => "Main-Bold"
  | "boldsymbol" | "bm" => "Math-BoldItalic"
  | "mathsfit" => "SansSerif-Italic"
  | "mathbb" | "Bbb" => "AMS-Regular"
  | "mathcal" => "Caligraphic-Regular"
  | "mathscr" => "Script-Regular"
  | "mathfrak" | "frak" => "Fraktur-Regular"
  | "mathsf" | "sf" => "SansSerif-Regular"
  | "mathtt" | "tt" => "Typewriter-Regular"
  | "mathit" | "it" => "Math-Italic"
  | _ => "Main-Regular"

/-- A text in the mathematical alphanumeric characters of the face. A character stays
unchanged if Unicode has no such character for it. -/
def styled (face : String) (s : String) : String :=
  let face := if face == "Main-Bold" then "Math-Bold" else face
  if face == "Main-Regular" || face == "Math-Italic" then s
  else String.ofList (s.toList.map fun c => (mathAlphanumeric face c).getD c)

/-- `true` if a character is an operator: a relation sign, an arrow or one of the Unicode
mathematical operators. The character is one that the symbol table does not class, for example
the MathML branch of `\\ne`. -/
def isOperatorChar (ch : String) : Bool :=
  match ch.toList with
  | [c] => "=<>+-*/|:".contains c || (0x2190 ≤ c.toNat && c.toNat ≤ 0x22FF) ||
      (0x27F0 ≤ c.toNat && c.toNat ≤ 0x27FF) || (0x2A00 ≤ c.toNat && c.toNat ≤ 0x2AFF)
  | _ => false

/-- The base of a decimal alphabet, including Unicode mathematical digits. -/
private def digitBase (c : Char) : Option Nat :=
  if c.isDigit then some 0x30
  else if 0x1D7CE ≤ c.toNat && c.toNat ≤ 0x1D7FF then
    some (c.toNat - (c.toNat - 0x1D7CE) % 10)
  else none

/-- A symbol as a token element: a digit string as `mn`, an atom of an operator class as `mo`,
and anything else as `mi`. When a font is set, a single letter is in the characters of the
face. -/
def symbolToken (face : Option String) (group : Group) (text : String) : String :=
  -- The symbol table maps a styled input letter to its drawing slot in a separate font.
  let wide := text.toList.head?.any fun c => 0x1D400 ≤ c.toNat && c.toNat ≤ 0x1D7FF
  let ch := if wide then text else symbolChar text
  let face := match face with
    | some "Math-BoldItalic" =>
      if group == Group.mathord && (charMetrics ch "Math-BoldItalic" .math).isSome then face
      else some "Main-Bold"
    | f => f
  let face := face.filter fun f => (charMetrics ch f .math).isSome
  let value := match face with | some f => styled f ch | none => ch
  if ch.isEmpty then ""
  else if ch.all (fun c => (digitBase c).isSome || (group == .textord && c == '.')) then
    el "mn" "" (escape value)
  else if group.isAtom || isOperatorChar ch then el "mo" "" (escapeContent ch)
  else
    let attr := match face with
      | some f => if f == "Main-Regular" && ch.length == 1 then " mathvariant=\"normal\"" else ""
      | none => ""
    el "mi" attr (escapeContent value)

/-- The glyph of a delimiter. Only in a delimiter position do comparison signs denote
angle brackets. -/
private def fenceChar (d : String) : String := symbolChar (normalizeDelim d)

/-- A delimiter of `\left`, `\right` or `\big` as an `mo` (nothing for `.`). -/
def fence (d : String) (attrs : String := " fence=\"true\"") : String :=
  if d == "." || d.isEmpty then "" else el "mo" attrs (escape (fenceChar d))

/-- The combining mark of an accent command of text mode, if there is one. -/
def combiningAccent? : String → Option Char
  | "\\'" => some '\u0301' | "\\`" => some '\u0300' | "\\^" => some '\u0302'
  | "\\~" => some '\u0303' | "\\=" => some '\u0304' | "\\u" => some '\u0306'
  | "\\." => some '\u0307' | "\\\"" => some '\u0308' | "\\r" => some '\u030A'
  | "\\H" => some '\u030B' | "\\v" => some '\u030C' | "\\c" => some '\u0327'
  | "\\textcircled" => some '\u20DD'
  | _ => none

/-- The letters with accents that KaTeX's table of Unicode symbols takes apart, by the letter with
its combining marks. -/
private def composedLetters : Std.HashMap String String :=
  Tables.unicodeSymbols.fold (init := {}) fun m composed parts => m.insert parts composed

/-- A letter with a combining mark after it: one character if Unicode has it. A dotless letter gets
its dot back, because a letter with a mark above is composed from the letter with a dot. -/
def withMark (base : String) (mark : Char) : String :=
  let base := if mark == '\u0327' then base else
    match base with | "ı" => "i" | "ȷ" => "j" | b => b
  let parts := base.push mark
  (composedLetters[parts]?).getD parts

/-- The character of a symbol in text mode. A hyphen stays a hyphen, two and three hyphens become
dashes, and quotation marks become curly, but not in typewriter text (`mono`), which has no
ligatures. -/
def textChar (mono : Bool) (name : String) : String :=
  if mono && ["--", "---", "``", "''"].contains name then name
  else match (Tables.textSymbols.get? name).bind (·.replace) with
    | some r => r
    | none => if name.startsWith "\\" then (name.drop 1).toString else name

/-- The plain text of a node of text mode, or of a node in `\operatorname`. The result is `none`
for a node that is not plain text, for example a formula. -/
def nodeText? (mono : Bool) : Nat → Node → Option String
  | 0, _ => none
  | fuel + 1, n =>
    let all := fun (mono : Bool) (b : Array Node) =>
      b.foldlM (init := "") fun acc x => (acc ++ ·) <$> nodeText? mono fuel x
    match n with
    | .sym m _ g t =>
      if g == .spacing then some " "
      else if m == .text then some (textChar mono t)
      -- the letters of an operator name are set in math mode, but its signs are those of text
      else some (match symbolChar t with | "−" => "-" | "∗" => "*" | s => s)
    | .ordgroup .text _ b _ => all mono b
    | .text _ _ b f =>
      if f == some "\\text" then all mono b else all (f == some "\\texttt") b
    | .accent .text _ l _ _ b => do
      let mark ← combiningAccent? l
      let base ← nodeText? mono fuel b
      guard (base.length == 1)
      return withMark base mark
    -- a space command, for example `\,` in the name of an operator
    | .kern _ _ d => some (if d.number > 0 then " " else "")
    | _ => none

/-- The plain text of nodes (for `\text` and `\operatorname`), or `none` if a part of them is not
plain text. -/
def plainText? (mono : Bool) (ns : Array Node) : Option String :=
  ns.foldlM (init := "") fun acc n => (acc ++ ·) <$> nodeText? mono 50 n

/-- The characters that Unicode has for a relation with a stroke (U+0338) through it: its canonical
compositions with that mark. -/
def negatedChars : List (Char × Char) :=
  "←→↔⇐⇔⇒∃∈∋∣∥∼≃≅≈=≡≍<>≤≥≲≳≶≷≺≻⊂⊃⊆⊇⊢⊨⊩⊫≼≽⊑⊒⊲⊳⊴⊵".toList.zip
    "↚↛↮⇍⇎⇏∄∉∌∤∦≁≄≇≉≠≢≭≮≯≰≱≴≵≸≹⊀⊁⊄⊅⊈⊉⊬⊭⊮⊯⋠⋡⋢⋣⋪⋫⋬⋭".toList

/-- A text with a stroke through its first character, as one character if Unicode has it. -/
def negated (s : String) : String :=
  match s.toList with
  | [] => s
  | c :: rest => String.ofList <| match negatedChars.lookup c with
    | some n => n :: rest
    | none => c :: '\u0338' :: rest

/-- The symbol that `\not` strikes, with the stroke in it: the symbol itself, or the first one of a
group or of a nucleus with scripts. The result is `none` if there is no such symbol. -/
def negate? : Nat → Node → Option Node
  | 0, _ => none
  | fuel + 1, n =>
    let first := fun (b : Array Node) => do
      return #[← negate? fuel (← b[0]?)] ++ b.extract 1 b.size
    match n with
    | .sym m l g t =>
      if g == .spacing then none
      else some (.sym m l g (negated (if m == .math then symbolChar t else textChar false t)))
    | .supsub m l (some b) x y => return .supsub m l (some (← negate? fuel b)) x y
    | .ordgroup m l b s => return .ordgroup m l (← first b) s
    | .mclass m l c b x => return .mclass m l c (← first b) x
    | .htmlmathml m l h b => return .htmlmathml m l h (← first b)
    | .font m l f b => return .font m l f (← negate? fuel b)
    | .color m l c b => return .color m l c (← first b)
    | _ => none

/-- `true` for `\not`: the stroke U+0338 on its own. -/
def isNot : Nat → Node → Bool
  | 0, _ => false
  | _ + 1, .sym _ _ _ t => t == "\u0338" || t == "\\not" || t == "\\@not"
  | fuel + 1, .htmlmathml _ _ _ b | fuel + 1, .ordgroup _ _ b _ =>
    match b with
    | #[x] => isNot fuel x
    | _ => false
  | _, _ => false

/-- Puts each `\not` into the symbol after it. A `\not` with no symbol after it stays. -/
def mergeNot (ns : Array Node) : Array Node := Id.run do
  let isNot := isNot 5
  if !ns.any isNot then return ns
  let mut out := #[]
  let mut pending : Option Node := none
  for n in ns do
    if let some stroke := pending then
      match negate? 20 n with
      | some m =>
        out := out.push m
        pending := none
        continue
      | none => out := out.push stroke
      pending := none
    if isNot n then pending := some n else out := out.push n
  return out ++ pending.toArray

/-- The style that a MathML Core renderer computes for an element: `math-style` (from
`displaystyle`), `math-depth` (from `scriptlevel`) and `math-shift` (compact for a cramped
style). -/
structure ShownStyle where
  /-- `displaystyle` is true. -/
  display : Bool
  /-- The script level. -/
  depth : Nat
  /-- `math-shift` is compact. -/
  compact : Bool
  deriving BEq, Inhabited, Repr

namespace ShownStyle

/-- The style of a child that MathML Core puts in a script (`msub`, `msup`, `msubsup` and the
under- and overscripts): one script level more, not display style. A subscript is cramped. -/
def script (s : ShownStyle) (compact : Bool := s.compact) : ShownStyle :=
  { display := false, depth := s.depth + 1, compact }

/-- The style of a numerator or denominator (`mfrac`): one script level more unless the
fraction is in display style, not display style. A denominator is cramped. -/
def frac (s : ShownStyle) (denominator : Bool) : ShownStyle :=
  { display := false, depth := s.depth + (if s.display then 0 else 1),
    compact := s.compact || denominator }

/-- The TeX style that a renderer shows for this style: display or text at script level 0,
script at level 1, scriptscript at level 2. A deeper level has no TeX style (its size is 4 or
more). -/
def texStyle (s : ShownStyle) : MathStyle :=
  let size := if s.depth == 0 then (if s.display then 0 else 1) else s.depth + 1
  ⟨2 * size + if s.compact then 1 else 0⟩

/-- The attributes of an `mstyle` that change `s` to show the TeX style `want`, and the style
after them. The attributes are empty when `s` already shows `want`. -/
def toward (s : ShownStyle) (want : MathStyle) : String × ShownStyle :=
  let display := want.size == 0
  -- the layout stops at scriptscript; MathML Core makes each level past 2 smaller still
  let depth := match want.size with
    | 0 | 1 => 0
    | 2 => 1
    | _ => 2
  let compact := want.cramped
  let attrs :=
    (if display != s.display then s!" displaystyle=\"{display}\"" else "") ++
    (if depth != s.depth then s!" scriptlevel=\"{depth}\"" else "") ++
    (if compact != s.compact then
      s!" style=\"math-shift: {if compact then "compact" else "normal"}\"" else "")
  (attrs, { display, depth, compact })

end ShownStyle

/-- Where a node is written: the font that a font command set (`none`: the default), the math
style in which the layout sets the node (`LeAnTeX.layout`), and the style that a MathML Core
renderer computes at this point of the markup. -/
structure MathMLCtx where
  /-- The face of a font command, or `none`. -/
  face : Option String := none
  /-- The style of the layout. -/
  style : MathStyle := .text
  /-- The style of the markup. -/
  shown : ShownStyle := { display := false, depth := 0, compact := false }
  deriving Inhabited

/-- `true` if the layout puts the scripts of `base` above and below it in `style` (TeXbook
rule 13a; KaTeX's `supsub` builder): a large operator with limits in display style or with
`\limits`, and `\operatorname*` likewise. -/
def limitsIn (style : MathStyle) : Option Node → Bool
  | some (.op _ _ limits always ..) => limits && (style.size == 0 || always == some true)
  | some (.operatorname _ _ _ always limits _) => always && (style.size == 0 || limits)
  | _ => false

/-- A style command or a size that is all of `b` (through groups): the style it sets (from
`want`) and its content. Otherwise `want` and `b`. -/
def unwrap (want : MathStyle) : Array Node → Nat → MathStyle × Array Node
  | b, 0 => (want, b)
  | #[.styling _ _ s _ b], fuel + 1 => unwrap (MathStyle.ofName s) b fuel
  | #[.sizing _ _ _ b], fuel + 1 => unwrap want.textOf b fuel
  | #[.ordgroup _ _ b _], fuel + 1 => unwrap want b fuel
  | b, _ + 1 => (want, b)

/-- A math digit, with the scripts that the parser puts on the last digit. -/
private def digit? : Node → Option (String × Nat)
  | .sym .math _ _ t | .supsub _ _ (some (.sym .math _ _ t)) .. => do
    let [c] := t.toList | none
    return (t, ← digitBase c)
  | _ => none

/-- Join a run of digits and at most one decimal point. A group, command or script ends the
run. The scripts of the last digit apply to the whole number. -/
private def numbers (ns : Array Node) : Array Node := Id.run do
  let mut out := #[]
  let mut digits := ""
  let mut decimal := false
  let mut alphabet := 0
  let number := fun t => Node.sym .math .absent .textord t
  for h : i in [0:ns.size] do
    let n := ns[i]
    if let some (digit, base) := digit? n then
      if alphabet != base && !digits.isEmpty && digits != "." then
        out := out.push (number digits)
        digits := ""
        decimal := false
      alphabet := base
      digits := digits ++ digit
      if let .supsub m l _ sup sub := n then
        out := out.push (.supsub m l (some (number digits)) sup sub)
        digits := ""
        decimal := false
      continue
    if let .sym .math _ .textord "." := n then
      let next := ns[i + 1]?.bind digit?
      if !decimal && next.any (fun d => digits.isEmpty || d.2 == alphabet) then
        decimal := true
        digits := digits.push '.'
        continue
    if !digits.isEmpty then
      out := out.push (number digits)
      digits := ""
      decimal := false
    out := out.push n
  if !digits.isEmpty then out := out.push (number digits)
  return out

/-- Pair a scripted closing fence with its opener in this row. An unmatched fence or
a punctuation mark such as a factorial does not consume the preceding expression. -/
private def scriptBases (ns : Array Node) : Array Node := Id.run do
  let mut out : Array Node := #[]
  let mut stack : List (String × Nat) := []
  for n in numbers (mergeNot ns) do
    match n with
    | .sym .math _ .open t | .delimsizing .math _ _ "mopen" t =>
      let glyph := fenceChar t
      let close := match glyph with
        | "(" => ")" | "[" => "]" | "{" => "}" | "⟨" => "⟩" | "⌈" => "⌉" | "⌊" => "⌋"
        | "∣" | "∥" | "|" => glyph
        | _ => ""
      stack := (close, out.size) :: stack
    | .sym .math _ .close t | .supsub _ _ (some (.sym .math _ .close t)) ..
    | .delimsizing .math _ _ "mclose" t
    | .supsub _ _ (some (.delimsizing .math _ _ "mclose" t)) .. =>
      let ch := fenceChar t
      if ch != "!" && ch != "?" then
        if let (expected, start) :: rest := stack then
          stack := rest
          if !expected.isEmpty && ch == expected then
            if let .supsub m l (some x) sup sub := n then
              let body := (out.extract start out.size).push x
              let base := Node.ordgroup m .absent body none
              out := (out.shrink start).push (.supsub m l (some base) sup sub)
              continue
    | _ => pure ()
    out := out.push n
  return out

/-- Remove braces in text, keeping formulas in their own mode. -/
private def textParts : Nat → Array Node → Array Node
  | 0, _ => #[]
  | fuel + 1, ns => ns.flatMap fun
    | .ordgroup .text _ b _ => textParts fuel b
    | n => #[n]

/-- An internal marker for automatic numbering. Escaped source cannot contain this element. -/
private def autoNumber := "<mtext data-auto=\"\"/>"

/-- Count just the automatic tags in the complete formula, in reading order. -/
private def numbered (s : String) : String := Id.run do
  if !s.contains autoNumber then return s
  let first :: rest := s.splitOn autoNumber | return s
  let mut out := first
  for (part, i) in rest.zipIdx do
    out := out ++ el "mtext" "" s!"({i + 1})" ++ part
  return out

/-- Write a formula with placeholders for automatic tags. -/
private def rawRow (c : MathMLCtx) : Nat → Array Node → String
  | 0, _ => ""
  | fuel + 1, ns =>
    let line := fun xs => String.join ((scriptBases xs).toList.map (nodeOf c fuel))
    let br := fun n => match n with | Node.cr _ _ true _ => true | _ => false
    if !ns.any br then line ns
    else
      let (attrs, shown) := ({ c.shown with display := false }).toward c.style
      el "mtable" "" <| String.join <| (ns.toList.splitOnP br).map fun xs =>
        let body := String.join ((scriptBases xs.toArray).toList.map (nodeOf { c with shown } fuel))
        let cell := if attrs.isEmpty then body else el "mstyle" attrs body
        el "mtr" "" (el "mtd" "" cell)
where
  /-- One node. -/
  nodeOf (c : MathMLCtx) : Nat → Node → String
    | 0, _ => ""
    | fuel + 1, n =>
      let row := fun (c : MathMLCtx) (b : Array Node) => rawRow c fuel b
      -- the nodes `b`, in the layout's style `want`, where the markup gives `shown`; a style
      -- command or a size that is all of `b` sets `want` itself, so that one `mstyle` does
      let slotRow := fun (shown : ShownStyle) (want : MathStyle) (b : Array Node) =>
        let (want, b) := unwrap want b fuel
        let (attrs, shown) := shown.toward want
        let body := row { c with style := want, shown } b
        if attrs.isEmpty then el "mrow" "" body else el "mstyle" attrs body
      let slot := fun (shown : ShownStyle) (want : MathStyle) (x : Node) => match x with
        | .ordgroup _ _ b _ => slotRow shown want b
        | x => slotRow shown want #[x]
      let one := slot c.shown c.style
      let st := c.style
      match n with
      | .sym _ _ g t => if g == .spacing then "" else symbolToken c.face g t
      | .ordgroup _ _ b _ | .color _ _ _ b | .mclass _ _ _ b _ | .html _ _ _ b | .hbox _ _ b
      | .pmb _ _ _ b | .href _ _ _ b =>
        el "mrow" "" (row c b)
      | .styling _ _ s _ b => slotRow c.shown (MathStyle.ofName s) b
      | .sizing _ _ _ b => slotRow c.shown st.textOf b
      | .htmlmathml _ _ _ m => el "mrow" "" (row c m)
      | .tag _ _ b t => el "mrow" "" (row c b ++ row c t)
      | .text _ _ b f =>
        let b := textParts fuel b
        let mono := f == some "\\texttt"
        -- runs of text as `mtext`; a formula inside the text (`$…$`) as MathML
        match plainText? mono b with
        | some t => el "mtext" "" (escapeContent t)
        | none =>
          let parts := b.toList.splitBy fun x y =>
            (nodeText? mono 50 x).isSome && (nodeText? mono 50 y).isSome
          el "mrow" "" <| String.join <| parts.map fun p => match plainText? mono p.toArray with
            | some t => el "mtext" "" (escapeContent t)
            | none => row c p.toArray
      | .verb _ _ b _ => el "mtext" "" (escapeContent b)
      | .operatorname _ _ b _ _ _ =>
        match plainText? false b with
        | some t => el "mi" "" (escapeContent t)
        | none => el "mrow" "" (row c b)
      | .font _ _ f b => el "mrow" "" (rawRow { c with face := some (fontFace f) } fuel #[b])
      | .supsub _ _ base sup sub =>
        let limits := limitsIn st base
        let b := match base with
          | some x =>
            let b := one x
            -- the scripts of a limit stay above and below in every style
            if limits then b.replace "<mo largeop=\"true\">"
              "<mo largeop=\"true\" movablelimits=\"false\">" else b
          | none => el "mrow" "" ""
        -- under a limit, MathML Core does not cramp; in a subscript it does
        let p := fun x => slot c.shown.script st.sup x
        let q := fun x => slot (c.shown.script (compact := !limits || c.shown.compact)) st.sub x
        let brace := match base with
          | some (.horizBrace _ _ _ over _) => some over
          | _ => none
        match sup, sub with
        | some x, none =>
          if brace == some true then el "mover" "" (b ++ p x)
          else if limits then el "mover" "" (b ++ p x) else el "msup" "" (b ++ p x)
        | none, some y =>
          if brace == some false then
            el "munder" "" (b ++ slot (c.shown.script (compact := c.shown.compact)) st.sub y)
          else if limits then el "munder" "" (b ++ q y) else el "msub" "" (b ++ q y)
        | some x, some y =>
          if limits then el "munderover" "" (b ++ q y ++ p x)
          else el "msubsup" "" (b ++ q y ++ p x)
        | none, none => b
      | .genfrac _ _ _ num den bar l r _ =>
        let frac := el "mfrac" (if bar then "" else " linethickness=\"0\"")
          (slot (c.shown.frac false) st.fracNum num ++ slot (c.shown.frac true) st.fracDen den)
        match l, r with
        | none, none => frac
        | _, _ => el "mrow" "" (fence (l.getD ".") ++ frac ++ fence (r.getD "."))
      | .sqrt _ _ b none =>
        el "msqrt" "" (row { c with style := st.cramp, shown.compact := true } #[b])
      | .sqrt _ _ b (some i) =>
        el "mroot" "" (slot { c.shown with compact := true } st.cramp b ++
          slot { display := false, depth := c.shown.depth + 2, compact := true } .scriptscript i)
      | .leftright _ _ b l r _ => el "mrow" "" (fence l ++ row c b ++ fence r)
      | .middle _ _ d => fence d
      | .delimsizing _ _ _ _ d => fence d " stretchy=\"false\""
      | .op _ _ _ _ _ _ sym name body =>
        match name, body with
        | some nm, _ =>
          if sym then el "mo" " largeop=\"true\"" (escape (symbolChar nm))
          else el "mi" "" (escape (if nm.startsWith "\\" then (nm.drop 1).toString else nm))
        | none, some b => el "mrow" "" (row c b)
        | none, none => ""
      | .accent _ _ l _ _ b =>
        el "mover" " accent=\"true\"" (slot { c.shown with compact := true } st.cramp b ++
          el "mo" "" (escape (accentChar l)))
      | .accentUnder _ _ l b =>
        el "munder" " accentunder=\"true\"" (one b ++ el "mo" "" (escape (accentChar l)))
      | .horizBrace _ _ l over b =>
        el (if over then "mover" else "munder") ""
          (slot c.shown .display b ++ el "mo" "" (escape (accentChar l)))
      | .overline _ _ b =>
        el "mover" " accent=\"true\"" (slot { c.shown with compact := true } st.cramp b ++
          el "mo" "" "¯")
      | .underline _ _ b => el "munder" " accentunder=\"true\"" (one b ++ el "mo" "" "_")
      | .xArrow _ _ l b below =>
        let arrow := el "mo" " stretchy=\"true\"" (escape (accentChar l))
        let over := match b with
          | some x => slot c.shown.script st.sup x
          | none => el "mrow" "" ""
        match below.join with
        | some u =>
          el "munderover" "" (arrow ++ slot (c.shown.script (compact := c.shown.compact)) st.sub u
            ++ over)
        | none => el "mover" "" (arrow ++ over)
      | .array _ _ _ _ _ _ _ body _ _ tags left =>
        let cell := { c.shown with display := false }
        let ts := tags.getD #[]
        let labels := ts.any fun t => match t with | .inl b => b | .inr _ => true
        el "mtable" "" <| String.join <| body.toList.zipIdx.map fun (r, i) =>
          let cells := String.join (r.toList.map fun x => el "mtd" "" (slot cell st x))
          let label := if !labels then "" else el "mtd" "" <| match ts[i]? with
            | some (.inr t) => slotRow cell st t
            | some (.inl true) => autoNumber
            | _ => ""
          el "mtr" "" (if left == some true then label ++ cells else cells ++ label)
      | .phantom _ _ b => el "mphantom" "" (row c b)
      | .vphantom _ _ b => el "mphantom" "" (row c #[b])
      | .enclose _ _ l background border b =>
        if l == "\\colorbox" || l == "\\fcolorbox" then
          -- the padding of 3 pt and the frame are those of KaTeX's `enclose.ts`
          let color := fun (c : Option String) => (c.bind cssColor?).getD ""
          let fill := match color background with
            | "" => ""
            | v => s!" mathbackground=\"{escape v}\""
          let frame := match color border with
            | "" => ""
            | v => s!" style=\"border: 0.04em solid {escape v}\""
          el "mpadded" (s!" width=\"+6pt\" height=\"+6pt\" lspace=\"3pt\" voffset=\"3pt\"" ++
            (if l == "\\fcolorbox" then frame else "") ++ fill) (row c #[b])
        else
        let kind := match l with
          | "\\angl" => "actuarial"
          | "\\phase" => "phasorangle"
          | "\\cancel" => "updiagonalstrike"
          | "\\bcancel" => "downdiagonalstrike"
          | "\\xcancel" => "updiagonalstrike downdiagonalstrike"
          | "\\sout" => "horizontalstrike"
          | _ => "box"
        el "menclose" s!" notation=\"{kind}\"" (row c #[b])
      | .cdlabel _ _ _ b => slot c.shown st.sup b
      | .smash _ _ b _ _ | .vcenter _ _ b | .raisebox _ _ _ b | .lap _ _ _ b
      | .reflectbox _ _ b | .cdlabelparent _ _ b => one b
      | .mathchoice _ _ d t s ss =>
        el "mrow" "" (row c (match st.size with | 0 => d | 1 => t | 2 => s | _ => ss))
      | _ => ""

/-- The MathML of nodes in a row. Each node is written in the style that the layout gives it:
where the markup alone would give another style, an `mstyle` sets `displaystyle`,
`scriptlevel` or `math-shift`. -/
def rowOf (c : MathMLCtx) (fuel : Nat) (ns : Array Node) : String :=
  numbered (rawRow c fuel ns)

/-- Write a single node with its scripts and equation labels. -/
def rowOf.nodeOf (c : MathMLCtx) (fuel : Nat) (n : Node) : String :=
  numbered (rawRow.nodeOf c fuel n)

/-- A parse tree as a `<math>` element (in display mode, `display="block"`), in display or
text style. The source is kept as its TeX annotation. -/
def mathMLOfTree (tree : Array Node) (display : Bool) (source : String) : String :=
  let style : MathStyle := if display then .display else .text
  let body := rowOf { style, shown := { display, depth := 0, compact := false } } maxDepth tree
  s!"<math xmlns=\"http://www.w3.org/1998/Math/MathML\"\
    {if display then " display=\"block\"" else ""}><semantics><mrow>{body}</mrow>\
    <annotation encoding=\"application/x-tex\">{escape source}</annotation></semantics></math>"

/-- The source of a formula, parsed with `settings` and written as MathML (see the module
docstring), or the error message of the parser. -/
def mathML (source : String) (settings : Settings := {}) : Except String String :=
  match (parse source settings).result with
  | .ok tree => .ok (mathMLOfTree tree settings.displayMode source)
  | .error e => .error e.message

end LeAnTeX.Backend
