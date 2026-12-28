/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Spec

/-!
# Source locations, tokens, errors and settings

The basic vocabulary of the parser. This is a source text, a location in it, a token, a parse
error with the exact message of KaTeX, and the settings. The settings change how the parser
reads a formula.

## Main definitions

* `Source`, `Loc`, `OLoc`: a text, a range in it, and a location that can be absent or null.
* `Token`: a lexed token.
* `KError`: a `ParseError` (KaTeX's message and position) or an internal error.
* `Settings`, `Strict`: the parse options.

## Implementation notes

Positions are offsets in UTF-16 code units, as JavaScript counts them. Thus error positions and
the `loc` fields of parse nodes are the numbers that KaTeX gives. KaTeX keeps a location that is
not set (`undefined`, removed from the JSON) apart from a location that is `null`. A `null`
location is the range of two tokens from different lexers. `OLoc` keeps that difference.

## References

* KaTeX's `src/SourceLocation.ts`, `src/Token.ts`, `src/ParseError.ts`, `src/Settings.ts` and
  `src/strict.ts` (MIT license, see `LICENSE-KaTeX`).
-/

namespace LeAnTeX

/-- The number of UTF-16 code units of a character. -/
def utf16Len (c : Char) : Nat := if c.val ≥ 0x10000 then 2 else 1

/-- The length of a string in UTF-16 code units (JavaScript's `length`). -/
def utf16Length (s : String) : Nat := s.foldl (fun n c => n + utf16Len c) 0

/-- The characters of `s` whose UTF-16 range is in `[a, b)`. This is JavaScript's `slice`, but
a surrogate pair cut in half is removed. -/
def utf16Slice (s : String) (a b : Nat) : String := Id.run do
  let mut out := ""
  let mut pos := 0
  for c in s.toList do
    let next := pos + utf16Len c
    if pos ≥ a && next ≤ b then out := out.push c
    pos := next
  return out

/-- A text that the lexer reads tokens from: the formula or a macro body. `id` identifies the
text, because KaTeX compares lexers by identity. -/
structure Source where
  /-- A number that is unique to this text in one parse. -/
  id : Nat
  /-- The text. -/
  text : String
  deriving Inhabited

/-- A range of a source, in UTF-16 code units. The end is exclusive. -/
structure Loc where
  /-- The text. -/
  src : Source
  /-- The start offset. -/
  start : Nat
  /-- The end offset. -/
  stop : Nat
  deriving Inhabited

/-- A location as KaTeX stores it: not set, `null`, or a range. -/
inductive OLoc where
  /-- No location (`undefined` in KaTeX). -/
  | absent
  /-- An explicit `null` (a range over two texts). -/
  | null
  /-- A range. -/
  | at (loc : Loc)
  deriving Inhabited

/-- The range from the start of `a` to the end of `b` (`SourceLocation.range`). The result is
`null` if `a` and `b` are not both ranges of the same text. -/
def OLoc.range (a b : OLoc) : OLoc :=
  match a, b with
  | .at x, .at y => if x.src.id == y.src.id then .at ⟨x.src, x.start, y.stop⟩ else .null
  | _, _ => .null

/-- A token: its text, its location and the two flags that `\noexpand` sets. -/
structure Token where
  /-- The token text (`"EOF"` at the end of the input). -/
  text : String
  /-- The location that the token comes from. -/
  loc : OLoc := .absent
  /-- `true` if the token is not expanded. -/
  noexpand : Bool := false
  /-- `true` if the token counts as `\relax`. `\noexpand` sets this flag. -/
  treatAsRelax : Bool := false
  deriving Inhabited

/-- The token from `a` to `b` with the given text (`Token.range`). -/
def Token.range (a b : Token) (text : String) : Token := { text, loc := OLoc.range a.loc b.loc }

/-- An error of the parser. -/
inductive KError where
  /-- KaTeX's `ParseError`: the message without context, and the location that the message
  refers to. -/
  | parse (raw : String) (loc : OLoc)
  /-- An error that KaTeX raises as a plain JavaScript error: its class and message. -/
  | internal (cls : String) (msg : String)
  deriving Inhabited

/-- A `ParseError` at a token. -/
def KError.at (raw : String) (tok : Token) : KError := .parse raw tok.loc

/-- The combining low line KaTeX puts after every character of the offending text. -/
private def underline (s : String) : String :=
  s.foldl (fun acc c => (acc.push c).push '̲') ""

/-- The full message of an error, as KaTeX's `ParseError` builds it. The message has
`KaTeX parse error: `, the raw message, and the position with fifteen characters of context on
each side. -/
def KError.message : KError → String
  | .internal _ msg => msg
  | .parse raw loc =>
    let base := "KaTeX parse error: " ++ raw
    match loc with
    | .at l =>
      if l.start ≤ l.stop then
        let input := l.src.text
        let len := utf16Length input
        let pos := if l.start == len then " at end of input: "
          else s!" at position {l.start + 1}: "
        let left := if l.start > 15 then "…" ++ utf16Slice input (l.start - 15) l.start
          else utf16Slice input 0 l.start
        let right := if l.stop + 15 < len then utf16Slice input l.stop (l.stop + 15) ++ "…"
          else utf16Slice input l.stop len
        base ++ pos ++ left ++ underline (utf16Slice input l.start l.stop) ++ right
      else base
    | _ => base

/-- The position (UTF-16 offset) and the length that a `ParseError` reports, if the error has a
location. -/
def KError.position : KError → Option (Nat × Nat)
  | .parse _ (.at l) => if l.start ≤ l.stop then some (l.start, l.stop - l.start) else none
  | _ => none

/-- KaTeX's `strict` setting: what to do with input that LaTeX does not accept. -/
inductive Strict where
  /-- Accept without a warning (`false`, `"ignore"`). -/
  | ignore
  /-- Accept with a warning (`"warn"`, the default). -/
  | warn
  /-- Reject (`true`, `"error"`). -/
  | error
  deriving BEq, Repr, Inhabited

/-- A warning of strict mode that the parser raises: the full warning text of KaTeX. -/
abbrev Warning := String

/-- KaTeX's `handleStrict` with `report: true`. Under `error`, the result is a `ParseError` at
`loc`. Under `warn`, the result is the warning text. Under `ignore`, the result is nothing. -/
def strictReport (strict : Strict) (code msg : String) (loc : OLoc) :
    Except KError (Option Warning) :=
  match strict with
  | .error => throw (.parse ("LaTeX-incompatible input and strict mode is set to 'error': " ++
      s!"{msg} [{code}]") loc)
  | .warn => pure (some ("LaTeX-incompatible input and strict mode is set to 'warn': " ++
      s!"{msg} [{code}]"))
  | .ignore => pure none

/-- The default limit on the tokens that the macro expansions of one formula produce together
(`Settings.maxTokens`). -/
def defaultMaxTokens : Nat := 20000

/-- The limit on the tokens read as arguments, as a multiple of `Settings.maxTokens` (see
`Settings.maxTokens`). -/
def argumentReadFactor : Nat := 50

/-- The default limit on the nesting of groups, arguments and environments in one formula
(`Settings.maxNesting`). -/
def defaultMaxNesting : Nat := 1000

/-- The options that change the parse (KaTeX's `Settings`, without the options that change only
the output). -/
structure Settings where
  /-- Display style (`displayMode`). -/
  displayMode : Bool := false
  /-- Equation numbers on the left (`leqno`). -/
  leqno : Bool := false
  /-- Flush-left display equations (`fleqn`). -/
  fleqn : Bool := false
  /-- `true` if an undefined command raises an error. If `false`, the command is rendered in
  red. -/
  throwOnError : Bool := true
  /-- The color of unsupported commands when `throwOnError` is off. -/
  errorColor : String := "#cc0000"
  /-- User macros: name and body (`macros`). -/
  macros : Array (String × String) := #[]
  /-- `true` if `\color` behaves as `\textcolor`. -/
  colorIsTextColor : Bool := false
  /-- The behavior in strict mode. -/
  strict : Strict := .warn
  /-- `true` if `\href`, `\url`, `\includegraphics` and the `\html…` commands are trusted. -/
  trust : Bool := false
  /-- `true` if `\htmlId` and `\htmlData` are accepted when `trust` is `false`. This is a
  setting of LeAnTeX, not of KaTeX. These two commands name a part of the formula
  (`LeAnTeX.Backend.Parts`). They give no address and no style, so a formula from an untrusted
  source can use them. -/
  htmlIds : Bool := false
  /-- `true` if a command that writes a link, a class, an id, a style or an image into the output
  (`\href`, `\url`, `\includegraphics`, `\htmlClass`, `\htmlStyle`, and `\htmlId` and
  `\htmlData` unless `htmlIds` accepts them) is an error when `trust` does not trust it. KaTeX,
  and this parser without the setting, draws the name of such a command in `errorColor`
  instead. This is a setting of LeAnTeX, not of KaTeX. The parser checks it where it parses the
  command, after every macro expansion, so a macro of `macros`, `\def`, `\newcommand`, `\let`
  or a group does not get past it. -/
  refuseUntrusted : Bool := false
  /-- `true` if the nodes of function calls and of bases with scripts have the source range of
  the whole construct, from its first token to its last (`\\frac{a}{b}`, `x^2`), a prime has the
  range of its `'`, and a token that a macro expansion makes has the range of the
  macro call. This is a setting of LeAnTeX, not of KaTeX, which gives these nodes no location.
  `LeAnTeX.Backend.Parts` uses it for the source text of the parts of a formula. With `false`,
  the parse tree is that of KaTeX. -/
  nodeRanges : Bool := false
  /-- `true` if `\genfrac` keeps each delimiter that `\left` accepts, on both sides. This is a
  setting of LeAnTeX, not of KaTeX. KaTeX keeps only an opening delimiter on the left and a closing
  one on the right, and drops the others, for example the bars of `\genfrac{|}{|}{0pt}{}{n}{k}`,
  without a warning. With `false`, the parse tree is that of KaTeX. -/
  genfracDelimiters : Bool := true
  /-- The limit on macro expansions. -/
  maxExpand : Nat := 1000
  /-- The limit on the tokens that all macro expansions produce together. This is a setting of
  LeAnTeX, not of KaTeX. `maxExpand` counts expansions, thus a few hundred expansions of a long
  macro can make a formula of hundreds of thousands of tokens. Above the limit, the parser gives
  an error (`Too many tokens: …`). An expansion is counted before it is made. An expansion that is
  shorter than the body of its macro (a macro with empty arguments) counts as the body. The
  default, `defaultMaxTokens`, is far above what a formula written by hand produces. `none` means
  no limit, as in KaTeX.

  The same setting limits the reading of arguments. The parser reads an argument once to find
  its end before it parses the argument. Thus an argument inside `k` other arguments is read
  `k + 1` times. The tokens read in this way can together come to `argumentReadFactor` times
  this limit. -/
  maxTokens : Option Nat := some defaultMaxTokens
  /-- The limit on the nesting of groups, arguments and environments. This is a setting of
  LeAnTeX, not of KaTeX. The parser recurses once for each level, and each combining accent on a
  letter is a level of the parse tree. Thus the depth that the parser accepts must have a limit,
  so that its stack has a limit. Above the limit, the parser gives an error
  (`Too deeply nested: …`). The default, `defaultMaxNesting`, is far above what a formula written
  by hand reaches. `none` means no limit, as in KaTeX. -/
  maxNesting : Option Nat := some defaultMaxNesting
  /-- The largest size that a user can give, in em (`maxSize`). Each size written in the formula
  (`\rule`, `\hspace`, `\kern`, a row gap, …) is cut to this size, as `calculateSize` cuts it. A
  negative value counts as 0, as in KaTeX's `Settings`. `none` (KaTeX's default, `Infinity`) and
  an infinite value mean no limit. -/
  maxSize : Option Float := none
  /-- `true` if definitions at top level are global (`globalGroup`). -/
  globalGroup : Bool := false
  deriving Inhabited

end LeAnTeX
