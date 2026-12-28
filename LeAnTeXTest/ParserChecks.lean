/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX

/-!
# Checks of the parser on single formulas

The formulas that the corpora do not hold: the substitution of macro arguments, sizes and numbers
at their edges, ligatures, protocols, and the settings that are LeAnTeX's own
(`Settings.maxTokens`, `Settings.maxNesting`, `Settings.genfracDelimiters`). The expected values
are KaTeX 0.19.1's, except for those settings.

## Main definitions

* `ParserChecks.checks`: the checks.
-/

namespace ParserChecks

open LeAnTeX

/-- A JSON value without the locations in it. -/
partial def noLoc : Json → Json
  | .obj fs => .obj ((fs.filter (·.1 != "loc")).map fun (k, v) => (k, noLoc v))
  | .arr a => .arr (a.map noLoc)
  | j => j

/-- The parse tree of a formula as JSON without locations, or the message of its error. -/
def tree (tex : String) (settings : Settings := {}) : String :=
  match (parse tex settings).result with
  | .ok t => (noLoc (nodesToJson t)).compress
  | .error e => e.message

/-- `true` if two formulas have the same parse tree. -/
def same (a b : String) : Bool :=
  (parse a).result.toOption.isSome && tree a == tree b

/-- `true` if a formula fails with a message that contains `msg`. -/
def fails (tex msg : String) (settings : Settings := {}) : Bool :=
  match (parse tex settings).result with
  | .ok _ => false
  | .error e => (e.message.splitOn msg).length > 1

/-- The row stretch of the first array of a formula. -/
def arrayStretch (tex : String) : Option Float := do
  let t ← (parse tex).result.toOption
  let j := (nodesToJson t).compress
  let rest ← (j.splitOn "\"arraystretch\":")[1]?
  let num := (rest.takeWhile fun c => c != ',' && c != '}').toString
  (matchSize (num ++ "em")).map fun (sign, mag, _) => decimalToFloat (sign ++ mag)

/-- The checks. -/
def checks : Array (String × Bool) :=
  let many (s : String) (n : Nat) : String := String.join (List.replicate n s)
  let acute := "\u0301"
  let stretch (v : String) : Option Float :=
    arrayStretch ("\\def\\arraystretch{" ++ v ++ "}\\begin{matrix}a\\end{matrix}")
  let given (macros : Array (String × String)) (tex : String) : String := tree tex { macros }
  #[("genfrac: the delimiters of the argument are in the tree, also inside a macro",
      [("|", "|"), ("\\|", "\\|"), ("\\vert", "\\Vert"), ("(", "]"), (")", "("), ("<", ">")].all
        fun (l, r) =>
          let body := "\\genfrac{" ++ l ++ "}{" ++ r ++ "}{0pt}{}{n}{k}"
          let holds := fun (t : String) =>
            match (parse t).result with
            | .ok #[.genfrac _ _ _ _ _ _ a b _]
            | .ok #[.ordgroup _ _ #[.genfrac _ _ _ _ _ _ a b _] _] =>
              a == some l && b == some r
            | _ => false
          holds body && holds ("\\newcommand{\\qb}[2]{\\genfrac{" ++ l ++ "}{" ++ r ++
            "}{0pt}{}{#1}{#2}}\\qb{n}{k}")),
    ("genfrac: without `genfracDelimiters` the tree has the delimiters that KaTeX keeps",
      let of := fun (t : String) =>
        match (parse t { genfracDelimiters := false }).result with
        | .ok #[.genfrac _ _ _ _ _ _ a b _] => some (a, b)
        | _ => none
      of "\\genfrac||{0pt}{}{n}{k}" == some (none, none) &&
        of "\\genfrac(]{0pt}{}{n}{k}" == some (some "(", some "]")),
    ("macro: the arguments go to their places, more than one time and in any order",
      given #[("\\p", "#2x#1#2")] "\\p{bc}{d}" == tree "dxbcd" &&
        given #[("\\p", "#1x")] "\\p{}y" == tree "xy"),
    ("macro: `##` is one `#`, and an argument is not read again",
      given #[("\\p", "\\def\\b##1{##1#1}\\b{y}")] "\\p{x}z" ==
        given #[] "\\def\\b#1{#1x}\\b{y}z"),
    ("macro: a wrong placeholder is an error with KaTeX's message",
      fails "\\p b" "Not a valid argument number" { macros := #[("\\p", "#1#x")] } &&
        fails "\\p b" "Incomplete placeholder" { macros := #[("\\p", "#1#")] }),
    ("tokens: an expansion is counted before it is made",
      fails ("\\def\\a#1{" ++ many "#1" 1000 ++ "}\\a{" ++ many "x" 1000 ++ "}")
        "Too many tokens"),
    ("tokens: a body that the expansion reads counts, also with an empty argument",
      fails ("\\def\\a#1{" ++ many "#1" 1000 ++ "}" ++ many "\\a{}" 11) "Too many tokens" &&
        (parse ("\\def\\a#1{" ++ many "#1" 1000 ++ "}" ++ many "\\a{}" 10)).result.isOk),
    ("nesting: the accents on a letter are levels",
      fails ("x" ++ many acute 1001) "Too deeply nested: more than 1000 levels" &&
        (parse ("x" ++ many acute 900)).result.isOk &&
        fails ("x" ++ many acute 5) "more than 4 levels" { maxNesting := some 4 } &&
        fails ("{{x" ++ many acute 3 ++ "}}") "more than 4 levels" { maxNesting := some 4 } &&
        (parse ("x" ++ many acute 1001) { maxNesting := none }).result.isOk),
    ("comment: it ends at its line, also the last one, and lines of comments give nothing",
      same "a%b\nc" "ac" && same (many "%\n" 50 ++ "x% end") "x" && same "a% x % y\n%\n b" "ab"),
    ("superscript characters keep their order",
      same "x²³" "x^{23}" && same "x²⁺ⁿ" "x^{2+n}" && same "x₁₂³" "x_{12}^{3}"),
    ("ligatures: dashes and quotes from the left, and a merged character is not read again",
      let count (tex text : String) : Nat :=
        ((tree tex).splitOn ("\"text\":\"" ++ text ++ "\"")).length - 1
      count "\\text{-----}" "---" == 1 && count "\\text{-----}" "--" == 1 &&
        count "\\text{----}" "-" == 1 && count "\\text{'''}" "''" == 1 &&
        count "\\text{'''}" "'" == 1),
    ("size: a size without braces ends at its unit",
      same "\\kern1emx" "\\kern{1em}x" && same "\\kern-.5 exx" "\\kern{-.5ex}x" &&
        same "\\kern + 2.mu x" "\\kern{2mu}x" && fails "\\kern1.2.3em" "Invalid size" &&
        fails "\\kern em" "Invalid size"),
    ("size: the first match in the text, as KaTeX's pattern finds it",
      matchSize "1.2.3em" == some ("", "2.3", "em") && matchSize "--1em" == some ("-", "1", "em") &&
        matchSize "+ - 12 .5pt" == some ("", ".5", "pt") && matchSize "12.em" ==
          some ("", "12.", "em") && matchSize "1 e2em" == some ("", "2", "em") &&
        matchSize "1.2.e" == none && matchSize "." == none),
    ("number: more digits than a number holds give the nearest number",
      decimalToFloat ("0." ++ many "0" 2000 ++ "1") == 0 &&
        decimalToFloat ("1" ++ many "0" 400) == 1.0 / 0.0 &&
        decimalToFloat (many "0" 5000 ++ "1.5") == 1.5 &&
        decimalToFloat ("0." ++ many "3" 5000) == 1.0 / 3.0 &&
        -- half way between two numbers, and a digit past the 800th that decides
        decimalToFloat "9007199254740993" == 9007199254740992 &&
        decimalToFloat ("9007199254740993." ++ many "0" 3000 ++ "1") == 9007199254740994),
    ("number: `\\arraystretch` with an exponent, as JavaScript's `parseFloat` reads it",
      stretch "1e1" == some 10 && stretch "15E-1" == some 1.5 && stretch "2e+0" == some 2 &&
        stretch "2e" == some 2 && stretch "2ex" == some 2 && stretch ".5e1x" == some 5 &&
        fails "\\def\\arraystretch{0e5}\\begin{matrix}a\\end{matrix}" "Invalid" &&
        (arrayStretch "\\def\\arraystretch{1e999999999999}\\begin{matrix}a\\end{matrix}").isNone),
    ("json: a size that is not finite is `null`, and the text is JSON",
      let j := (nodesToJson ((parse ("\\rule{" ++ many "9" 400 ++
        "em}{1em}")).result.toOption.getD #[])).compress
      (j.splitOn "\"number\":null").length == 2 && (j.splitOn "inf").length == 1),
    ("trust: an untrusted `\\htmlData` is KaTeX's red text, whatever its names",
      same "\\htmlData{a b=c}{x}" "\\htmlData{a=c}{x}" &&
        fails "\\htmlData{a b=c}{x}" "Invalid attribute name 'data-a b'" { trust := true } &&
        fails "\\htmlData{ab}{x}" "missing equals"),
    ("url: the protocol, with KaTeX's refusals",
      protocolFromUrl " hTTps://x" == some "https" && protocolFromUrl "a/b:c" ==
          some "_relative" && protocolFromUrl "x&colon;y" == none &&
        protocolFromUrl "x&#0058;y" == none && protocolFromUrl "x&#X3A;y" == none &&
        protocolFromUrl "1a:b" == none && protocolFromUrl ":b" == none &&
        protocolFromUrl "a&b" == some "_relative")]

end ParserChecks
