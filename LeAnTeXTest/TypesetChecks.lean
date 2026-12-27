/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Text
import LeAnTeXTest.FrontChecks

/-!
# Typesetting goldens and front-end checks

* **Goldens.** Every `fixtures/typeset/*.tex` is typeset to a display list in its text form
  (`DisplayList.textForm`), with the two committed test fonts (`*.test.txt`, always) and with
  Latin Modern (`*.lm.txt`, when the fonts are installed), and must equal the file; each is
  typeset twice to check that the output is deterministic. `lake exe leantex-test --update`
  rewrites them.
* **Checks.** Named checks of the front end as a user writes source: macros, groups, spacing,
  errors with their messages; and untrusted source (mutated and hostile inputs) ending in a
  result or a clean error under the caps.
-/

namespace TypesetChecks

open LeAnTeX LeAnTeX.Text FontTest

/-- A resolver that gives the committed CFF test font for every key. -/
def testFonts : IO FontResolver := do
  let bytes ← IO.FS.readBinFile "fixtures/font/leantex-test-cff.otf"
  match OpenType.Font.read bytes with
  | .ok f =>
    let info := FontInfo.ofFont f "leantex-test-cff.otf"
    return fun _ => some info
  | .error _ => throw (IO.userError "the committed test font does not read")

/-- The text form of a file typeset with a resolver, or its error. -/
def render (src : String) (resolve : FontResolver) : String :=
  match typeset src resolve with
  | .ok d => d.toDisplayList.textForm
  | .error e => s!"error at {e.pos}: {e.message}\n"

/-- The golden files: compares (or with `update` writes) every file's text forms. -/
def goldens (update : Bool) : IO (Array String) := do
  let test ← testFonts
  let lm ← FrontChecks.latinModern
  let mut fails := #[]
  let mut n := 0
  let entries := (← System.FilePath.readDir "fixtures/typeset").map (·.path)
  for path in entries.qsort (·.toString < ·.toString) do
    if path.extension != some "tex" then continue
    let src ← IO.FS.readFile path
    for (suffix, res) in [("test", some test), ("lm", lm)] do
      let some res := res | continue
      let out := render src res
      let gold := path.withExtension s!"{suffix}.txt"
      n := n + 1
      if out != render src res then fails := fails.push s!"{gold}: not deterministic"
      if update then IO.FS.writeFile gold out
      else
        let have_ ← if ← gold.pathExists then IO.FS.readFile gold else pure ""
        if have_ != out then
          fails := fails.push s!"{gold}: differs (`lake exe leantex-test --update-typeset` after \
            checking the change)"
  IO.println s!"  typesetting goldens: {n - fails.size} of {n} display lists as recorded"
  return fails

/-- Whether typesetting `src` fails with a message containing `msg`. -/
def failsWith (res : FontResolver) (src msg : String) (cfg : Text.Settings := {}) : Bool :=
  match typeset src res cfg with
  | .error e => (e.message.splitOn msg).length > 1
  | .ok _ => false

/-- The glyphs of the first paragraph, as text. -/
def glyphText (res : FontResolver) (src : String) : String :=
  match typeset src res with
  | .ok d => String.ofList ((d.paragraphs[0]?.getD #[]).toList.filterMap fun
      | .glyph c .. => some c
      | .glue _ 13 => some ' '
      | _ => none)
  | .error e => "error: " ++ e.message

/-- The baselines of the lines of a source, downward from the first one, in points. -/
def baselines (res : FontResolver) (src : String) : Option (List Int) :=
  match typeset src res with
  | .ok d => d.lines[0]?.map fun (_, y) => (d.lines.map fun l => (l.2 - y) / 65536).toList
  | .error _ => none

/-- The number of paragraphs of a source. -/
def paragraphCount (res : FontResolver) (src : String) : Option Nat :=
  (typeset src res).toOption.map (·.paragraphs.size)

/-- The excess of each overfull line of a source, in sp, from the warnings. -/
def excesses (res : FontResolver) (src : String) : Option (List Nat) :=
  (typeset src res).toOption.map fun d => (d.warnings.filterMap fun w =>
    if w.startsWith "overfull line by " then
      ((w.drop 17).takeWhile Char.isDigit).toString.toNat?
    else none).toList

/-- The number of glyphs that a source draws, at any depth of boxes. -/
def drawn (res : FontResolver) (src : String) : Option Nat :=
  (typeset src res).toOption.map fun d => (d.toDisplayList.items.filter fun i =>
    i matches .glyph ..).size

/-- The named checks, with Latin Modern if present (else the test font). -/
def checks : IO (Array (String × Bool)) := do
  let res ← match ← FrontChecks.latinModern with
    | some r => pure r
    | none => testFonts
  let g := glyphText res
  let nested (n : Nat) : String := String.join (List.replicate n "\\mbox{") ++ "LOST" ++
    String.join (List.replicate n "}")
  -- TeX's amounts for Latin Modern, in points with five digits: `x` is not known more exactly
  let near (points : Float) (l : Option (List Nat)) : Bool := match l with
    | some [n] => (n.toFloat / 65536 - points).abs < 0.00002
    | _ => false
  let lm := (← FrontChecks.latinModern).isSome
  return #[
    ("an empty line after a comment ends a paragraph, also with spaces",
      ["a% x\n\nb", "a % x\n\nb", "a%\n  \t\nb", "a\n% x\n\nb", "a%\n\n  % y\n\nb"].all fun s =>
        paragraphCount res s == some 2),
    ("lines of comments do not end a paragraph, and the space after a comment is skipped",
      ["a% x\n% y\nb", "a%\n  % y\n  b"].all fun s =>
        paragraphCount res s == some 1 && g s == "ab"),
    ("a line that ends in CR LF or CR is one line",
      ["a\r\nb", "a\rb"].all (fun s => paragraphCount res s == some 1 && g s == "a b") &&
        ["a\r\n\r\nb", "a\r\rb", "a% x\r\n\r\nb"].all fun s =>
          paragraphCount res s == some 2),
    ("a backslash before the end of a line or a tab is a control space",
      ["a\\\nb", "a\\\tb", "a\\\r\nb", "a\\\rb", "a\\\n  b"].all fun s =>
        g s == "a b" && paragraphCount res s == some 1),
    ("a control space at the end of a line does not hide an empty line",
      paragraphCount res "a\\\n\nb" == some 2),
    ("\\\\ and \\newline: the space goes after the line, and \\\\* gives no star",
      baselines res "a\\\\b\\\\[20pt]c" == some [0, 12, 44] &&
        baselines res "a\\\\*[20pt]b" == some [0, 32] && g "a\\\\*b" == "ab" &&
        baselines res "a\\\\[-2pt]b" == some [0, 10] && g "a\\\\ [20pt]b" == "ab"),
    ("\\\\ with an argument that is not a length fails",
      failsWith res "a\\\\[x]b" "Missing number" && failsWith res "a\\\\[1pt x]b" "Extra tokens"),
    ("\\newline has no argument and no star",
      g "One\\newline [Note] two" == "One[Note] two" && g "a\\newline* b" == "a* b" &&
        g "a\\newline[2pt]b" == "a[2pt]b"),
    ("\\vspace in a paragraph goes after its line",
      baselines res "a\\vspace{20pt} b\\\\c\\\\d" == some [0, 32, 44]),
    ("a line without shrink that is too wide gives a warning",
      (excesses res "\\hsize=20pt \\parindent=0pt WWWWWWWWWW").map (·.length) == some 1 &&
        excesses res "\\hsize=200pt \\parindent=0pt WWWW" == some []),
    ("the excess of an overfull line is TeX's, without and with shrink",
      !lm || (near 82.79999 (excesses res "\\hsize=20pt \\parindent=0pt WWWWWWWWWW") &&
        near 16.13998 (excesses res
          "\\hsize=60pt \\parindent=0pt \\mbox{aaaaaaa}~\\mbox{bbbbbbb}"))),
    ("a formula in the text of a formula, with each pair of delimiters",
      ["$x=1 \\text{ if $y$ holds}$ z", "\\(x \\text{ if \\(y\\) or $z$}\\) z",
        "$$x \\text{ if $y$ holds}$$ z", "\\[x \\text{ if \\(y\\)}\\] z"].all fun s =>
          (typeset s res).toOption.isSome),
    ("a formula with an open brace fails with a message about the brace",
      failsWith res "$\\text{a $b$ c" "Missing } inserted"),
    ("\\, is LaTeX's .16667em, 109230 sp at ten points", match typeset "a\\,b" res with
      | .ok d => (d.paragraphs[0]?.getD #[]).any fun | .kern 109230 _ => true | _ => false
      | .error _ => false),
    ("text in boxes nested 70 deep and 90 deep is drawn",
      drawn res "LOST" == some 4 && drawn res (nested 70) == some 4 &&
        drawn res (nested 90) == some 4),
    ("a macro is counted before it is expanded, and an empty argument counts its body",
      let ones := String.join (List.replicate 1000 "#1")
      failsWith res ("\\def\\a#1{" ++ ones ++ "}\\a{" ++ String.join (List.replicate 1000 "x") ++
          "}") "Too many tokens" { maxTokens := 10000 } &&
        failsWith res ("\\def\\a#1{" ++ ones ++ "}" ++ String.join (List.replicate 20 "\\a{}"))
          "Too many tokens" { maxTokens := 10000 }),
    ("the macros of all formulas are counted",
      failsWith res "\\def\\a{x}\\def\\b{y}$x$ $x$ $x$" "Too many macros for the formulas"
          { maxFormulaMacros := 5 } &&
        (typeset "\\def\\a{x}\\def\\b{y}$x$ $x$ $x$" res
          { maxFormulaMacros := 6 }).toOption.isSome),
    ("macro without arguments", g "\\newcommand{\\x}{abc}\\x\\x" == "abcabc"),
    ("macro with two arguments", g "\\newcommand{\\p}[2]{#2#1}\\p{a}{b}" == "ba"),
    ("macro with a default argument", g "\\newcommand{\\d}[1][z]{#1}\\d \\d[y]" == "zy"),
    ("\\def with a parameter", g "\\def\\t#1{#1#1}\\t{ab}" == "abab"),
    ("definitions are local to groups",
      g "\\def\\a{x}{\\def\\a{y}\\a}\\a" == "yx"),
    ("\\renewcommand of an undefined command fails",
      failsWith res "\\renewcommand{\\nothing}{x}" "undefined"),
    ("\\newcommand of a defined command fails",
      failsWith res "\\newcommand{\\a}{x}\\newcommand{\\a}{y}" "already defined"),
    ("an undefined command fails with its name", failsWith res "a \\frobnicate b" "\\frobnicate"),
    ("a runaway argument fails", failsWith res "\\textbf{abc" "runaway"),
    ("an unclosed group fails", failsWith res "{abc" "group is not closed"),
    ("too many }'s fail", failsWith res "abc}" "Too many }"),
    ("an unclosed formula fails", failsWith res "a $x b" "formula not closed"),
    ("a bad formula fails with the math layout's message", failsWith res "$\\frac{a$" "formula"),
    ("& outside a table fails", failsWith res "a & b" "alignment tab"),
    ("^ outside math fails", failsWith res "a^b" "Missing $"),
    ("a macro bomb hits the token cap",
      failsWith res "\\def\\a{xxxxxxxxxx}\\def\\b{\\a\\a\\a\\a\\a\\a\\a\\a\\a\\a}\
        \\def\\c{\\b\\b\\b\\b\\b\\b\\b\\b\\b\\b}\\def\\d{\\c\\c\\c\\c\\c\\c\\c\\c\\c\\c}\
        \\d\\d\\d\\d\\d\\d\\d\\d\\d\\d" "Too many" { maxTokens := 10000 }),
    ("a recursive macro hits the expansion cap",
      failsWith res "\\def\\a{\\a}\\a" "Too many" { maxExpansions := 1000 }),
    ("deep nesting hits the depth cap",
      failsWith res (String.join (List.replicate 300 "{") ++ "x" ++
        String.join (List.replicate 300 "}")) "nested too deeply"),
    ("source past the size cap fails", failsWith res "abc" "too long" { maxSource := 2 }),
    ("--- and -- are dashes, `` and '' quotes", g "a---b--c ``d''" == "a—b–c “d”"),
    ("~ is a tie: a penalty and a space",
      match typeset "a~b" res with
      | .ok d => (d.paragraphs[0]?.getD #[]).any fun | .penalty 10000 => true | _ => false
      | .error _ => false),
    ("\\\\ ends a line", match typeset "a\\\\b" res with
      | .ok d => d.lines.size == 2 | .error _ => false),
    ("an empty line ends a paragraph", match typeset "a\n\nb" res with
      | .ok d => d.paragraphs.size == 2 | .error _ => false),
    ("\\noindent leaves out the indentation", match typeset "\\noindent a" res with
      | .ok d => !(d.paragraphs[0]?.getD #[]).any fun | .box .. => true | _ => false
      | .error _ => false),
    ("an inline formula is one node", match typeset "a $x+y$ b" res with
      | .ok d => ((d.paragraphs[0]?.getD #[]).filter fun | .math .. => true | _ => false).size
        == 1
      | .error _ => false),
    ("a displayed formula is a line of its own", match typeset "a \\[x\\] b" res with
      | .ok d => d.lines.size == 3 | .error _ => false),
    ("text macros reach formulas", match typeset "\\newcommand{\\R}{x}$\\R$" res with
      | .ok _ => true | .error _ => false),
    ("12.5pt is 819200 sp", match typeset "\\hsize=12.5pt a" res with
      | .ok d => d.width == 819200 | .error _ => false),
    ("1in is 4736286 sp", match typeset "\\hsize=1in a" res with
      | .ok d => d.width == 4736286 | .error _ => false),
    ("\\hspace{\\fill} is fill glue", match typeset "a\\hspace{\\fill}b" res with
      | .ok d => (d.paragraphs[0]?.getD #[]).any fun
        | .glue g _ => g.stretchOrder == 2 | _ => false
      | .error _ => false)]

/-- Mutated and hostile sources: every one must end in a document or an error. Returns the
number run and a checksum of the outcomes (so that a run is seen to have done the work). -/
def fuzz : IO (Nat × Nat) := do
  let res ← testFonts
  let seeds := #["In olden times \\textbf{when} wishing $x^2$ \\[y\\] ~ \\\\ {a}",
    "\\newcommand{\\a}[2][x]{#1#2}\\a{b} \\def\\c#1{#1} \\c{d} \\hspace{1em} \\vspace{2pt}",
    "\\hbox{\\mbox{a b}} \\parshape 2 1pt 10pt 2pt 20pt text text \\hangindent=5pt"]
  let pieces := #["{", "}", "$", "\\", "#", "%", "~", "&", "^", "\\def", "\\newcommand",
    "\\hbox", "[", "]", "\\par", "\n\n", "1", "pt", "\\hspace", "\\kern", "-", "\\fontsize",
    "\\penalty", "\\textbf", "=", "\\tolerance", "\\parshape", "99999999999", "\\[", "\\]"]
  let mut seed : Nat := 12345
  let mut n := 0
  let mut sum := 0
  for s in seeds do
    let cs := s.toList.toArray
    for _ in [0:300] do
      seed := (seed * 1103515245 + 12345) % 2147483648
      let pos := seed % (cs.size + 1)
      seed := (seed * 1103515245 + 12345) % 2147483648
      let piece := pieces[seed % pieces.size]?.getD ""
      seed := (seed * 1103515245 + 12345) % 2147483648
      let cut := seed % 4
      let src := String.ofList (cs.extract 0 pos).toList ++ piece ++
        String.ofList (cs.extract (pos + cut) cs.size).toList
      n := n + 1
      sum := sum + match typeset src res { maxTokens := 20000, maxExpansions := 2000 } with
        | .ok d => d.lines.size + 1
        | .error e => e.message.length
  return (n, sum)

/-- Runs the goldens, the checks and the fuzzing; prints summaries, returns failures. -/
def run (update : Bool := false) : IO (Array String) := do
  let mut fails ← goldens update
  let cs ← checks
  for (name, ok) in cs do
    if !ok then fails := fails.push s!"front-end check: {name}"
  IO.println s!"  front-end checks: {(cs.filter (·.2)).size} of {cs.size} hold"
  let (n, sum) ← fuzz
  IO.println s!"  front-end fuzz: {n} mutated sources, each a document or an error \
    (checksum {sum})"
  return fails

end TypesetChecks
