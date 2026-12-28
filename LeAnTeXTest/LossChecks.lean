/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX

/-!
# No content of a document is lost

Random documents are typeset, and every marked word of the source must be on the pages one time.
If a word is not there, a warning must name it. (LaTeX also drops the text of a footnote inside a
float.) An error is a failure, because every document of the generator is valid.

A document is a mix of paragraphs, footnotes of 1 to 45 sentences, floats with every placement
and of every size (also higher than the page), `\clearpage`, `\cleardoublepage`, `\newpage`, lists,
lists directly in an `\item`, displays, tables with paragraph cells and headings. Each document is
set on pages and as one continuous page.

`lake test` runs a fixed set. `lake exe leantex-test --loss COUNT SEED` runs others.

## Main definitions

* `LossChecks.document`: the random document of a seed, with the number of its words.
* `LossChecks.lost`: the words that are not on the pages one time, although no warning names them.
* `LossChecks.run`: runs the documents of consecutive seeds.
-/

namespace LossChecks

open LeAnTeX LeAnTeX.Backend LeAnTeX.Doc LeAnTeX.Text

/-- The state of the generator. -/
structure Gen where
  /-- The state of the random numbers. -/
  seed : Nat
  /-- The number of words up to now. -/
  words : Nat := 0

/-- The monad of the generator. -/
abbrev G := StateM Gen

/-- A random number below `n`. -/
def below (n : Nat) : G Nat := modifyGet fun g =>
  let seed := (g.seed * 6364136223846793005 + 1442695040888963407) % 2 ^ 64
  (seed / 2 ^ 32 % n, { g with seed })

/-- A random element of a list. -/
def pick (l : List String) : G String := return l.getD (← below l.length) ""

/-- `true` in `n` of 100 cases. -/
def chance (n : Nat) : G Bool := return (← below 100) < n

/-- The mark of the word `i`: no mark is a part of another one, and none has a place for a
hyphen. -/
def mark (i : Nat) : String := s!"ZK{i}K"

/-- A new marked word. -/
def word : G String := modifyGet fun g => (mark g.words, { g with words := g.words + 1 })

/-- The strings that `f` gives, `n` times. -/
def times (n : Nat) (f : G String) : G String := do
  let mut out := ""
  for _ in [0:n] do out := out ++ (← f)
  return out

/-- A sentence that starts with a marked word. -/
def sentence : G String := do
  let w ← word
  let s ← pick ["the quay was rebuilt in spring, and the gulls grew used to the noise.",
    "a clerk walked along the jetty.", "they were lit at dusk and put out at dawn again.",
    "a barge brought gravel, pipes and a quantity of yellow brick from upriver, as before."]
  return w ++ " " ++ s ++ " "

/-- From `a` to `b` sentences. -/
def text (a b : Nat) : G String := do times (a + (← below (b + 1 - a))) sentence

/-- A footnote. -/
def footnote : G String := do
  let n := [1, 1, 2, 4, 10, 25, 45].getD (← below 7) 1
  let more ← if ← chance 15 then pure (← times 1 do
      return "\\[ a=\\text{" ++ (← word) ++ "} \\]" ++ (← sentence)) else pure ""
  return "\\footnote{" ++ (← text 1 n) ++ more ++ "}"

/-- A paragraph. -/
def paragraph : G String := do
  let a ← text 1 6
  if ← chance 30 then
    let f ← footnote
    return a ++ f ++ " " ++ (← text 0 2) ++ "\n\n"
  return a ++ "\n\n"

/-- A table with `n` rows. -/
def table (n : Nat) : G String := do
  let p ← chance 30
  let rows ← times n do
    let note ← if ← chance 3 then footnote else pure ""
    return (← word) ++ note ++ " & " ++ (← word) ++ "\\\\\n"
  return "\\begin{tabular}{l" ++ (if p then "p{3cm}" else "r") ++ "}" ++ rows ++ "\\end{tabular}"

/-- A float with a random placement and size. `[H]` has more weight than the others: such a float
does not go through the output routine, and only some places on a page test it. -/
def float : G String := do
  let kind ← pick ["figure", "table"]
  let place ← pick ["", "[h]", "[t]", "[b]", "[p]", "[ht]", "[hb]", "[tb]", "[htbp]", "[bp]",
    "[tp]", "[hp]", "[!h]", "[!t]", "[!b]", "[!htbp]", "[H]", "[H]", "[H]"]
  let center ← pick ["\\centering ", ""]
  let body ← if kind == "table" then table ([1, 3, 5, 9, 14, 20, 30, 40, 60].getD (← below 9) 1)
    else do
      let w ← word
      return w ++ "\\par\\rule{3cm}{" ++ (← pick ["20", "60", "100", "150", "200", "260", "330",
        "420", "500", "560", "700"]) ++ "pt}"
  let caption ← if ← chance 85 then
      pure ("\\caption{" ++ (← if ← chance 50 then sentence else word) ++ "}")
    else pure ""
  let note ← if ← chance 3 then pure (" x\\footnote{" ++ (← word) ++ "}") else pure ""
  let after ← pick ["\n\n", "\n", " "]
  return "\\begin{" ++ kind ++ "}" ++ place ++ center ++ body ++ caption ++ note ++
    "\\end{" ++ kind ++ "}" ++ after

/-- A display or an alignment. -/
def display : G String := do
  let w ← word
  if ← chance 60 then
    return (← sentence) ++ "\\[ x=\\text{" ++ w ++ "} \\]" ++ (← sentence) ++ "\n\n"
  let note ← if ← chance 20 then footnote else pure ""
  return (← sentence) ++ "\\begin{align*} a&=\\text{" ++ w ++ "}\\\\ \\intertext{" ++
    (← sentence) ++ note ++ "} b&=c \\end{align*}\n" ++ (← sentence) ++ "\n\n"

/-- The items of a list. The first one of a nested list can come directly after the outer
`\item`. -/
def list : G String := do
  let env ← pick ["itemize", "enumerate", "description", "quote", "center"]
  let bare := env == "quote" || env == "center"
  let more ← below 4
  let body ← times (if bare then 1 else 1 + more) do
    let item ← if bare then pure "" else if env == "description" then
        pure ("\\item[" ++ (← word) ++ "] ") else pure "\\item "
    let inner ← pick ["itemize", "enumerate"]
    let start ← match ← below 12 with
      | 0 => pure ("\\begin{" ++ inner ++ "}\\item " ++ (← sentence) ++ "\\item " ++ (← sentence) ++
          "\\end{" ++ inner ++ "}\n")
      | 1 => float
      | 2 => pure "\n\n"
      | _ => pure ""
    let last ← match ← below 12 with | 0 => footnote | 1 => float | _ => pure ""
    return item ++ start ++ (← text 1 3) ++ last ++ "\n"
  return "\\begin{" ++ env ++ "}\n" ++ body ++ "\\end{" ++ env ++ "}\n" ++ (← pick ["", "\n"])

/-- A part of a document. -/
def piece : G String := do
  match ← below 20 with
  | 0 | 1 | 2 | 3 | 4 | 5 | 6 => paragraph
  | 7 | 8 | 9 | 10 => float
  | 11 | 12 => list
  | 13 | 14 => display
  | 15 => return (← table (1 + (← below 6))) ++ "\n\n"
  | 16 => pick ["\\pagebreak\n", "\\nopagebreak[3]\n", "\\vfill\n", "\\bigskip\n", "\\newpage\n"]
  | 17 => return "\\" ++ (← pick ["section", "subsection", "paragraph"]) ++ "{" ++ (← word) ++
      " heading}\n"
  | _ => pick ["\\clearpage\n", "\\cleardoublepage\n", "\\newpage\n", "\\clearpage\\clearpage\n"]

/-- The random document of a seed, with the number of its words. -/
def document (seed : Nat) : String × Nat :=
  let (body, g) := (do times (1 + (← below 25)) piece : G String).run { seed }
  ("\\documentclass{article}\n\\usepackage{amsmath}\n\\usepackage{float}\n" ++
    "\\begin{document}\n" ++ body ++ "\\end{document}\n", g.words)

/-- The numbers of the marks in a text, in order. -/
def marksIn (cs : List Char) : Array Nat :=
  (go cs none #[]).2
where
  /-- The number that is being read, and the numbers before it. -/
  go : List Char → Option Nat → Array Nat → Option Nat × Array Nat
    | [], n, out => (n, out)
    | 'Z' :: 'K' :: cs, _, out => go cs (some 0) out
    | c :: cs, some n, out =>
      if c.isDigit then go cs (some (10 * n + (c.toNat - 48))) out
      else go cs none (if c == 'K' then out.push n else out)
    | _ :: cs, none, out => go cs none out

/-- The words of a result that are not on its pages one time and that no warning names, with the
number of times that they are there. `n` is the number of words of the source. -/
def lost (r : DocResult) (n : Nat) : Array (Nat × Nat) :=
  let chars := r.pages.flatMap fun p => (pageDisplayList r.fonts p).items.filterMap fun
    | .glyph _ c .. => some c
    | _ => none
  let count := (marksIn chars.toList).foldl (init := Array.replicate n 0) fun a i =>
    a.modify i (· + 1)
  let named := r.warnings.flatMap fun w => marksIn w.toList
  (count.mapIdx fun i c => (i, c)).filter fun (i, c) =>
    if named.contains i then c > 0 else c != 1

/-- Runs the documents of `count` seeds from `first`, on pages and as one continuous page. The
result is the documents with a lost word or with an error. -/
def run (resolve : FontResolver) (count : Nat := 300) (first : Nat := 1) :
    IO (Array String) := do
  let mut fails := #[]
  let mut words := 0
  let mut pages := 0
  for seed in [first:first + count] do
    let (src, n) := document seed
    words := words + n
    for continuous in [false, true] do
      let name := s!"random document {seed}{if continuous then " (continuous)" else ""}"
      match typesetDocument src resolve { continuous } with
      | .error e => fails := fails.push s!"{name}: error: {e.message}"
      | .ok r =>
        pages := pages + r.pages.size
        let l := lost r n
        if !l.isEmpty then
          let first := ", ".intercalate ((l.toList.take 5).map fun (i, c) => s!"{mark i} {c}")
          fails := fails.push s!"{name}: {l.size} of {n} words are not in the output one time \
            (word and count: {first})"
  IO.println s!"  no content lost: {2 * count - fails.size} of {2 * count} random documents \
    ({words} marked words, {pages} pages) have every word one time"
  return fails

end LossChecks
