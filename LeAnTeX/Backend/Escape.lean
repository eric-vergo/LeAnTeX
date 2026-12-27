/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Layout.Em

/-!
# Escaping and numbers for the back ends

The SVG and HTML back ends write some text that comes from TeX source. This is text, the
source of a formula in titles and alternative text, and color names. All of this text is untrusted.
The back ends escape it, or they check it against a strict form and drop it if it does not agree.
The back ends write numbers from integers, thus the output is the same on every machine.

* **Escaping** (`escape`): `<`, `>`, `&`, `"` and `'` become the entities `&lt;`, `&gt;`,
  `&amp;`, `&quot;` and `&#39;`. `escape` drops the characters that XML cannot carry: control
  characters other than tab, line feed and carriage return, and `U+FFFE` and `U+FFFF`. One
  function is used for text and for attribute values (it escapes quotes in both).
  `LeAnTeX.Backend.Proofs` proves that the result has no `<`, `>`, `"` or `'`. It also proves
  that if you decode the five entities, you get the input back without the dropped characters.
  A third theorem states that every `&` in the result starts one of the five entities.
* **Colors** (`cssColor?`): `#` and 3, 4, 6 or 8 hexadecimal digits, or a name of ASCII
  letters (at most 32). Anything else is no color, thus the item takes the surrounding color.
  A browser does the same with a color that it cannot read.
* **Numbers** (`fixed`, `ptText`): a decimal with at most a given number of places, rounded
  half away from zero. It has no trailing zeros and no exponent, and `0` replaces `-0`.

## Main definitions

* `xmlChar`, `escapeChar`, `entities`, `escapeList`, `escape`, `unescapeList`.
* `escapeContent`: the content of an element, which can begin with a combining mark.
* `cssColor?`.
* `fixed`, `ptText`, `bpText`, `spOf`.
* `terminalUnsafe`, `terminalText`: text from a source, made safe to print on a terminal.
* `cssIdent`: the prefix of a caller, made into a valid class name and id.
-/

namespace LeAnTeX.Backend

/-- `true` if XML 1.0 can carry the character (its `Char` production). -/
def xmlChar (c : Char) : Bool :=
  let n := c.toNat
  n == 0x9 || n == 0xA || n == 0xD || (0x20 ≤ n && n ≤ 0xD7FF) || (0xE000 ≤ n && n ≤ 0xFFFD) ||
    0x10000 ≤ n

/-- One character, escaped. The five special characters become entities. A character that XML
cannot carry is dropped. All other characters stay. -/
def escapeChar (c : Char) : List Char :=
  match c with
  | '<' => ['&', 'l', 't', ';']
  | '>' => ['&', 'g', 't', ';']
  | '&' => ['&', 'a', 'm', 'p', ';']
  | '"' => ['&', 'q', 'u', 'o', 't', ';']
  | '\'' => ['&', '#', '3', '9', ';']
  | c => if xmlChar c then [c] else []

/-- The five entities that `escapeChar` writes: `&lt;`, `&gt;`, `&amp;`, `&quot;` and `&#39;`. -/
def entities : List (List Char) :=
  [['&', 'l', 't', ';'], ['&', 'g', 't', ';'], ['&', 'a', 'm', 'p', ';'],
    ['&', 'q', 'u', 'o', 't', ';'], ['&', '#', '3', '9', ';']]

/-- A list of characters escaped, character by character. -/
def escapeList : List Char → List Char
  | [] => []
  | c :: cs => escapeChar c ++ escapeList cs

/-- A string escaped for XML and HTML text and attribute values (see the module docstring). -/
def escape (s : String) : String := String.ofList (escapeList s.toList)

/-- `true` for a combining mark of the blocks that mathematics and Latin letters use. -/
def isCombiningMark (c : Char) : Bool :=
  let n := c.toNat
  (0x300 ≤ n && n ≤ 0x36F) || (0x1AB0 ≤ n && n ≤ 0x1AFF) || (0x1DC0 ≤ n && n ≤ 0x1DFF) ||
    (0x20D0 ≤ n && n ≤ 0x20FF) || (0xFE20 ≤ n && n ≤ 0xFE2F)

/-- The text of an element, escaped. A combining mark at the start is written as a character
reference. If it were not, a program that normalizes the page would join it to the `>` of the tag
(`>` and U+0338 become `≯`), and the tag would be lost. -/
def escapeContent (s : String) : String :=
  match s.toList with
  | c :: rest =>
    if isCombiningMark c then
      s!"&#x{String.ofList (Nat.toDigits 16 c.toNat)};" ++ escape (String.ofList rest)
    else escape s
  | [] => ""

/-- The list with the five entities that `escape` writes decoded. All other characters stay.
This is the inverse of `escapeList` on the characters that XML can carry
(`LeAnTeX.Backend.unescape_escape`). -/
def unescapeList : List Char → List Char
  | [] => []
  | '&' :: 'l' :: 't' :: ';' :: r => '<' :: unescapeList r
  | '&' :: 'g' :: 't' :: ';' :: r => '>' :: unescapeList r
  | '&' :: 'a' :: 'm' :: 'p' :: ';' :: r => '&' :: unescapeList r
  | '&' :: 'q' :: 'u' :: 'o' :: 't' :: ';' :: r => '"' :: unescapeList r
  | '&' :: '#' :: '3' :: '9' :: ';' :: r => '\'' :: unescapeList r
  | c :: r => c :: unescapeList r

/-- `true` if a character is an ASCII hexadecimal digit. -/
def hexDigit (c : Char) : Bool :=
  ('0' ≤ c && c ≤ '9') || ('a' ≤ c && c ≤ 'f') || ('A' ≤ c && c ≤ 'F')

/-- `true` if a character is an ASCII letter. -/
def asciiLetter (c : Char) : Bool := ('a' ≤ c && c ≤ 'z') || ('A' ≤ c && c ≤ 'Z')

/-- A color from TeX source in a form that CSS can take. The form is `#` and 3, 4, 6 or 8
hexadecimal digits, or a name of 1 to 32 ASCII letters. The result is `none` for anything else. -/
def cssColor? (s : String) : Option String :=
  match s.toList with
  | '#' :: ds => if [3, 4, 6, 8].contains ds.length && ds.all hexDigit then some s else none
  | cs => if 0 < cs.length && cs.length ≤ 32 && cs.all asciiLetter then some s else none

/-- `n / 10 ^ places` as a decimal with at most `places` places and no trailing zeros. -/
def decimalOf (n : Int) (places : Nat) : String :=
  let a := n.natAbs
  let p := 10 ^ places
  let frac := toString (a % p)
  let frac := String.ofList (List.replicate (places - frac.length) '0') ++ frac
  let frac := String.ofList (frac.toList.reverse.dropWhile (· == '0')).reverse
  (if n < 0 then "-" else "") ++ toString (a / p) ++ (if frac.isEmpty then "" else "." ++ frac)

/-- `num / den` rounded half away from zero to `places` decimal places, as a decimal (`0` for a
zero denominator). -/
def fixed (num den : Int) (places : Nat) : String :=
  if den == 0 then "0" else decimalOf (Em.roundDiv (num * 10 ^ places) den) places

/-- A length in scaled points as points with at most three decimals (`12.5`, `-0.004`). -/
def ptText (sp : Int) : String := fixed sp 65536 3

/-- A length in scaled points (TeX points, 1/72.27 inch) as the points of CSS and SVG, with at
most three decimals. These points are 1/72 inch, the big points of PostScript. A page writes this
value in `pt` units. Thus ten TeX points are as long on a screen or in a PDF viewer as in the output
of TeX. -/
def bpText (sp : Int) : String := fixed (sp * 7200) (7227 * 65536) 3

/-- A display-list length in scaled points, for a display list whose em is `em` sp. -/
def spOf (em : Int) (e : Em) : Int := Em.roundDiv (e.raw * em) Em.unit

/-- A string made usable as a CSS class name and an id. Each character other than an ASCII
letter, a digit, `-` and `_` becomes `_`. If the string does not start with a letter (or is
empty), `x` goes first. The back ends pass the prefixes that a caller gives (`idPrefix`,
`imagePrefix`) through `cssIdent` before the prefixes go into a selector or an id. -/
def cssIdent (s : String) : String :=
  let t := s.map fun c => if (c.isAlphanum && c.toNat < 128) || c == '-' || c == '_' then c
    else '_'
  if t.front.isAlpha && t.front.toNat < 128 then t else "x" ++ t

/-! ### Text for a terminal -/

/-- `true` if a character must not go to a terminal or a log without change. These characters
are:

* the C0 and C1 control characters and `U+007F`
* the line and paragraph separators `U+2028`, `U+2029` (and `U+0085`, a C1 control)
* the bidirectional formatting characters (`U+061C`, `U+200E`, `U+200F`, `U+202A` to `U+202E`,
  `U+2066` to `U+2069`)
* the invisible formatting characters `U+00AD`, `U+034F`, `U+115F`, `U+1160`, `U+17B4`,
  `U+17B5`, `U+180B` to `U+180F`, `U+200B` to `U+200D`, `U+2060` to `U+2064`, `U+3164`,
  `U+FE00` to `U+FE0F`, `U+FEFF`, `U+FFA0` and `U+FFF9` to `U+FFFB`.

Each of these characters can start a terminal escape, end a line, or reorder or hide text. -/
def terminalUnsafe (c : Char) : Bool :=
  let v := c.val
  v < 0x20 || (0x7F ≤ v && v ≤ 0x9F) || v == 0xAD || v == 0x34F || v == 0x61C || v == 0x115F ||
    v == 0x1160 || v == 0x17B4 || v == 0x17B5 || (0x180B ≤ v && v ≤ 0x180F) ||
    (0x200B ≤ v && v ≤ 0x200F) || (0x2028 ≤ v && v ≤ 0x202E) || (0x2060 ≤ v && v ≤ 0x2064) ||
    (0x2066 ≤ v && v ≤ 0x2069) || v == 0x3164 || (0xFE00 ≤ v && v ≤ 0xFE0F) || v == 0xFEFF ||
    v == 0xFFA0 || (0xFFF9 ≤ v && v ≤ 0xFFFB)

/-- One character, as `terminalText` writes it. -/
def terminalChar (c : Char) : List Char :=
  if terminalUnsafe c then
    let digits := (Nat.toDigits 16 c.toNat).map Char.toUpper
    '<' :: 'U' :: '+' :: (List.replicate (4 - digits.length) '0' ++ digits ++ ['>'])
  else [c]

/-- The text with each `terminalUnsafe` character written as its code point (`<U+000A>` for a line
feed). All other characters stay, the backslash also, so that a command such as `\url` has its
usual spelling. The command-line programs print this text for each string that comes from their
input (messages that quote the source, file names, warnings). Thus the source cannot add a line to
their output or hide one. The result does not tell a character from its code point written in the
source. -/
def terminalText (s : String) : String := String.ofList (s.toList.flatMap terminalChar)

end LeAnTeX.Backend
