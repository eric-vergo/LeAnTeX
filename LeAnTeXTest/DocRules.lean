/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeXTest.MathBoxChecks

/-!
# Rules of documents that have no page to compare

The corpus documents compare the pages with those of LuaLaTeX. The checks here are about the
other answers of the document layer: errors and their positions in the source, warnings, the
stability of the references, colors, text in deep boxes, and the commands that the documents of
`docs/` name as supported or as missing.

## Main definitions

* `DocRules.listed`: the commands that a part of a document names.
* `DocRules.commandLists`: the lists of commands of `docs/`, compared with the front end.

* `DocRules.checks`: the checks, each with its name.
* `DocRules.run`: runs them and gives the names of those that do not hold.
-/

namespace DocRules

open LeAnTeX LeAnTeX.Backend LeAnTeX.Doc

/-- A document of the class article with the packages of the checks and the given body. -/
def article (body : String) : String :=
  "\\documentclass{article}\\usepackage{amsmath,amsthm,graphicx,xcolor,verbatim}" ++
    "\\begin{document}" ++ body ++ "\\end{document}"

/-- `true` if `s` contains `t`. -/
def has (s t : String) : Bool := (s.splitOn t).length > 1

/-- The number of characters before the first `t` in `s`. -/
def offsetOf (s t : String) : Nat := ((s.splitOn t).headD "").length

/-- The head of a PNG file of 100 × 50 pixels, which is all that the size of an image needs. -/
def widePng : ByteArray := ⟨#[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13,
  0x49, 0x48, 0x44, 0x52, 0, 0, 0, 100, 0, 0, 0, 50, 8, 2, 0, 0, 0, 0, 0, 0, 0]⟩

/-- A document of 9 pages whose page references change for several passes: their widths change
the line breaks before the labels. -/
def slowReferences (lines : Nat) : String :=
  let refs := fun (k : Nat) => String.join (List.replicate 30 s!"\\pageref\{L{k}} ")
  article <| "\\parindent=0pt " ++ String.join (List.replicate 8 "x\\newpage ") ++
    "\n\n".intercalate ((List.range 7).map refs) ++ "\n\n" ++
    String.join (List.replicate lines "y\n\n") ++
    "\n\n".intercalate ((List.range 7).map fun k => s!"z\\label\{L{k}}") ++ "\n\n"

/-- The checks. `fonts` are the fonts of the pages, and `tfms` are the metric files with which the
TeX-rule layout sets the formulas. Without them, the KaTeX-compatible layout sets them. -/
def checks (fonts : Fonts) (tfms : Std.HashMap String TeXMath.Tfm) : Array (String × Bool) :=
  let cfg : Text.Settings := { images := fun p => if p == "wide.png" then some widePng else none }
  let run := fun (src : String) (passes : Nat) => typesetDocument src fonts.resolver cfg passes
  let warnings := fun (body : String) =>
    ((run (article body) defaultPasses).toOption.map (·.warnings)).getD #["no document"]
  let duplicate := fun (body key : String) =>
    (warnings body).filter (has · "multiply defined") == #[s!"Label '{key}' multiply defined"]
  let error := fun (src : String) => match run src defaultPasses with
    | .ok _ => none
    | .error e => some e
  let errorAt := fun (src name : String) =>
    (error src).map (·.pos) == some (offsetOf src name)
  let isError := fun (body : String) => (error (article body)).isSome
  let items := fun (body : String) => match run (article body) defaultPasses with
    | .ok r => r.pages.flatMap fun p => (pageDisplayList r.fonts p).items
    | .error _ => #[]
  let colorOf := fun (body : String) (c : Char) => (items body).findSome? fun
    | .glyph _ d _ _ _ _ _ col _ => if d == c then some col else none
    | _ => none
  let imageSize := fun (options : String) =>
    (items ("\\includegraphics[" ++ options ++ "]{wide.png}")).findSome? fun
      | .image _ _ _ _ w h => some (w.raw.toNat, h.raw.toNat)
      | _ => none
  -- a statement about the glyphs `(character, x, y, color)` and the warnings of a document, in
  -- the two layouts of formulas
  let inBoth := fun (body : String)
      (holds : Array (Char × Int × Int × Option String) → Array String → Bool) =>
    [{}, tfms].all fun t =>
      match typesetDocument (article body) fonts.resolver { cfg with mathTfms := t } with
      | .ok r => holds (r.pages.flatMap fun p =>
          (pageDisplayList r.fonts p).items.filterMap fun
            | .glyph _ c x y _ _ _ col _ => some (c, x.raw, y.raw, col)
            | _ => none) r.warnings
      | .error _ => false
  let left : Int := 8799518
  let right := left + 345 * 65536
  let slow := slowReferences 30
  let deep := String.join (List.replicate 70 "\\mbox{") ++ "LOST" ++
    String.join (List.replicate 70 "}")
  #[("references: each \\pageref prints the page of its label, or a warning says that it can be \
        wrong",
      [slowReferences 30, slowReferences 31].all fun src => match run src defaultPasses with
        | .ok r =>
          let list := fun (p : Page) => (pageDisplayList r.fonts p).items.filterMap fun
            | .glyph _ c .. => if c.isDigit then some c else none
            | _ => none
          -- the page numbers in the feet are digits also
          let digits := String.ofList (r.pages.flatMap list).toList
          let wanted := String.join (r.labels.toList.map fun (_, _, p) =>
            String.join (List.replicate 30 p))
          has digits wanted || r.warnings.any (has · "Label(s) may have changed")
        | .error _ => false),
    ("references: a last pass that changes them gives a warning, and `stable` is false",
      match run slow 2, run slow defaultPasses with
      | .ok a, .ok b =>
        !a.stable && a.warnings.any (has · "not stable after 2 passes") &&
          b.stable == !b.warnings.any (has · "not stable")
      | _, _ => false),
    ("references: an undefined key prints ?? and is named",
      (warnings "See \\ref{nokey}.").contains "Reference 'nokey' undefined"),
    ("labels: a second label of the same key is told, in text, equations and alignments",
      duplicate "\\section{A}\\label{e}\\section{B}\\label{e}" "e" &&
      duplicate "\\begin{equation}\\label{e}a\\end{equation}\\begin{equation}\\label{e}b\
        \\end{equation}" "e" &&
      duplicate "\\begin{align}a&=b\\label{e}\\\\c&=d\\label{e}\\end{align}" "e"),
    ("errors: the position is in the source after a verbatim environment",
      errorAt (article ("\\begin{verbatim}\n" ++ String.join (List.replicate 11 "a_b {c} % ") ++
        "\n\\end{verbatim}\nText \\foo.")) "\\foo"),
    ("errors: the position is in the source after \\verb and \\verb*",
      errorAt (article "A \\verb|a b_c| and \\verb*|a b| and \\foo.") "\\foo"),
    ("errors: `verbatim` in a comment after a line break is in the comment",
      (error (article "a\\\\% \\begin{verbatim}\nb")).isNone),
    ("line ends: a document with CR LF or CR at the ends of its lines has the pages of the \
        document with LF",
      let body := "One\nline. % a comment\nTwo \\verb|a  b| lines.\n\n\
        \\begin{verbatim}\nx  y\n\n z\n\
        \\end{verbatim}\nA new\nparagraph.\n\n\\begin{comment}\nlost\n\\end{comment}\nThe end.\n"
      let pages := fun (lineEnd : String) =>
        (items (lineEnd.intercalate (body.splitOn "\n"))).filterMap fun
          | .glyph _ c x y .. => some (c, x.raw, y.raw)
          | _ => none
      (pages "\n").size > 40 && pages "\r\n" == pages "\n" && pages "\r" == pages "\n"),
    ("errors: one run names every undefined command, at the place of the first",
      let src := article "\\foo a \\baz b \\foo c \\qux"
      match error src with
      | some e => e.pos == offsetOf src "\\foo" &&
          ["\\foo", "\\baz", "\\qux"].all (has e.message ·) &&
          (e.message.splitOn "\\foo").length == 2
      | none => false),
    ("images: keepaspectratio fits the image in the box, and without it the image fills the box",
      -- the factor of graphicx has five decimals, so the sides are not exact to the sp
      (imageSize "width=100pt,height=100pt,keepaspectratio").any (fun (w, h) =>
        w / 1000 == 6554 && h / 1000 == 3277) &&
        imageSize "width=100pt,height=100pt" == some (6553600, 6553600)),
    ("images: a scale that is not a positive number is an error",
      ["-1", "abc", "0", ""].all fun s =>
        isError ("\\includegraphics[scale=" ++ s ++ "]{wide.png}")),
    ("colors: text, formulas and rules have the color, and it ends with its group",
      let body := "\\textcolor{red}{a $q$ \\rule{5pt}{5pt}} {\\color{blue!50}c} d"
      colorOf body 'a' == some (some "#ff0000") &&
        colorOf body 'c' == some (some "#8080ff") &&
        colorOf body 'd' == some none &&
        (items body).any (fun
          | .glyph _ g _ _ _ _ _ col _ => (g == 'q' || g == '𝑞') && col == some "#ff0000"
          | _ => false) &&
        (items body).any (fun
          | .rule _ _ _ _ col _ => col == some "#ff0000"
          | _ => false)),
    ("colors: a part of a formula has its color in the display list, SVG and HTML",
      [{}, tfms].all fun t =>
        match typesetDocument (article "\\definecolor{mine}{HTML}{123456}\
            $a\\textcolor{mine}{x^2}b$ \
            {\\color{blue}$c\\textcolor{mine}{\\frac{d}{e}}$} \\[f\\textcolor{mine}{g}\\]")
            fonts.resolver { cfg with mathTfms := t } with
        | .ok r =>
          let its := r.pages.flatMap fun p => (pageDisplayList r.fonts p).items
          let of := fun (color : Option String) => String.ofList (its.toList.filterMap fun
            | .glyph _ c _ _ _ _ _ col _ => if col != color then none
              else if 0x1D44E ≤ c.toNat && c.toNat ≤ 0x1D467 then
                some (Char.ofNat (c.toNat - 0x1D44E + 97))
              else some c
            | .rule _ _ _ _ col _ => if col == color then some '-' else none
            | _ => none)
          let html := (htmlPages fonts.set r).1
          -- the page number is the last glyph
          (of (some "#123456")).toList.mergeSort (· ≤ ·) == "-2degx".toList &&
            of (some "#0000ff") == "c" && of none == "abf1" &&
            (svgPages fonts.set r).any (has · "fill=\"#123456\"") && has html "fill=\"#123456\""
        | .error _ => false),
    ("colors: a font command and \\normalfont do not end the color",
      ["\\textnormal{a}", "\\normalfont a", "\\bf a", "\\S"].all fun b =>
          colorOf ("\\textcolor{red}{" ++ b ++ "}") (if b == "\\S" then '§' else 'a') ==
            some (some "#ff0000")),
    ("colors: the values of the models",
      (Color.ofModel? "rgb" "1,0.5,0").map (·.toHex) == some "#ff8000" &&
        (Color.ofModel? "RGB" "255,128,0").map (·.toHex) == some "#ff8000" &&
        (Color.ofModel? "HTML" "FF8000").map (·.toHex) == some "#ff8000" &&
        (Color.ofModel? "gray" "0").map (·.toHex) == some "#000000" &&
        (Color.ofModel? "rgb" "1,2,0").isNone && (Color.ofModel? "HTML" "FF80").isNone),
    ("colors: an undefined color is an error", isError "\\textcolor{nocolor}{a}"),
    ("displays: a formula a little wider than the line shrinks to the line, without a warning",
      inBoth "\\[a\\hspace{325pt}+b\\]" fun gs ws => ws.isEmpty && (match gs[0]?, gs[2]? with
        | some (_, a, _), some (_, b, _) => a == left && (b + 281258 - right).natAbs < 1000
        | _, _ => false)),
    ("displays: a number that has no room is below the formula, at the right",
      ["", "\\usepackage{amsmath}"].all fun package =>
        [{}, tfms].all fun t =>
          match typesetDocument ("\\documentclass{article}" ++ package ++ "\\begin{document}\
              \\begin{equation}a\\hspace{325pt}+b\\end{equation}\\end{document}") fonts.resolver
              { cfg with mathTfms := t } with
          | .ok r =>
            let gs := (r.pages.flatMap fun p => (pageDisplayList r.fonts p).items).filterMap fun
              | .glyph _ _ x y .. => some (x.raw, y.raw)
              | _ => none
            r.warnings.isEmpty && (match gs[0]?, gs[2]?, gs[3]? with
              | some (a, _), some (b, y), some (n, y') =>
                a == left && b < right && left < n && n < right && y + 6 * 65536 < y'
              | _, _, _ => false)
          | .error _ => false),
    ("displays: a formula that cannot shrink to the line starts at the left margin and is told",
      inBoth "\\[a\\hspace{340pt}+b\\]" fun gs ws =>
        ws.any (has · "overfull display by") && gs[0]?.any (·.2.1 == left)),
    ("displays: a row of an alignment that is too wide is told",
      ["align", "gather", "multline", "eqnarray"].all fun env =>
        inBoth ("\\begin{" ++ env ++ "}a\\hspace{360pt}+b\\end{" ++ env ++ "}") fun _ ws =>
          ws.any (has · "overfull display by")),
    ("lists: a label wider than its place sticks out to the left",
      inBoth "\\begin{itemize}\\item[A long label] x\\end{itemize}" fun gs _ =>
        match gs[0]?, gs.find? (·.1 == 'x') with
        | some (_, a, _), some (_, x, _) => a < left && x == left + 25 * 65536
        | _, _ => false),
    ("formulas: \\genfrac draws its bars, also in a macro and where \\cong sends the formula to \
        the KaTeX-compatible layout",
      let count := fun (t : Std.HashMap String TeXMath.Tfm) (body : String) =>
        match typesetDocument (article body) fonts.resolver { cfg with mathTfms := t } with
        | .ok r => (r.pages.flatMap fun p => (pageDisplayList r.fonts p).items).size
        | .error _ => 0
      let formula := fun (l r : String) => "\\genfrac{" ++ l ++ "}{" ++ r ++ "}{0pt}{}{n}{k}"
      [{}, tfms].all fun t =>
        let bare := count t ("$" ++ formula "" "" ++ "$")
        let bareCong := count t ("$" ++ formula "" "" ++ "\\cong$")
        bare != 0 && bareCong != 0 && ["|", "\\|"].all fun b =>
          -- the TeX-rule layout builds a bar of more than one piece
          let direct : Nat := count t ("$" ++ formula b b ++ "$")
          (direct == bare + 2 || (!t.isEmpty && direct > bare + 2)) &&
            count t ("\\newcommand{\\qb}{" ++ formula b b ++ "}$\\qb$") == direct &&
            count t ("$" ++ formula b b ++ "\\cong$") == bareCong + 2),
    ("colors: a name that does not exist is the same error in text and in a formula",
      let inFormula := fun (name : String) => article ("$\\textcolor{" ++ name ++ "}{x}$")
      ["nocolor", "Red"].all (fun name =>
        match error (article ("\\textcolor{" ++ name ++ "}{x}")), error (inFormula name) with
        | some a, some b => a.message == s!"Undefined color '{name}'" &&
            b.message == a.message && b.pos == offsetOf (inFormula name) "$"
        | _, _ => false) &&
        (error (article "$\\textcolor{red}{x}\\textcolor{#123456}{y}$")).isNone),
    ("colors: a name that does not exist is an error in a formula also without a package",
      (error ("\\documentclass{article}\\begin{document}$\\textcolor{nocolor}{x}$" ++
        "\\end{document}")).any (·.message == "Undefined color 'nocolor'")),
    ("floats: a float higher than the page has a page of its own and a warning",
      match run (article "Before.\\begin{figure}[h]\\rule{1cm}{700pt}\\caption{Tall.}\\end{figure} \
          After.") defaultPasses with
      | .ok r => r.pages.size == 2 &&
          r.warnings.any fun w => has w "Float too large for page by" && has w "Figure 1"
      | .error _ => false),
    ("floats: a float in a float or a footnote is an error",
      let f := "\\begin{table}x\\end{table}"
      ["\\begin{figure}" ++ f ++ "\\end{figure}", "a\\footnote{" ++ f ++ "}"].all fun b =>
        (error (article b)).any fun e => has e.message "Not in outer par mode"),
    ("floats: with the placement H in a table and in a box, they come after the line, with space",
      let float := fun (s : String) => "\\begin{figure}[H]" ++ s ++ "\\end{figure}"
      let body := "\\begin{tabular}{lp{3cm}}a" ++ float "b" ++ "&c" ++ float "d" ++
        "\\end{tabular}\\mbox{e" ++ float "f" ++ "}"
      match run (article body) defaultPasses with
      | .ok r =>
        let letters := r.pages.flatMap fun p => (pageDisplayList r.fonts p).items.filterMap fun
          | .glyph _ c _ y .. => if c.isAlpha then some (c, y.raw) else none
          | _ => none
        let ys := (letters.map (·.2)).toList.drop 3
        String.ofList (letters.map (·.1)).toList == "acebdf" &&
          (ys.zip (ys.drop 1)).all fun (a, b) => b - a > 24 * 65536
      | .error _ => false),
    ("floats: the warning for the package float says that the placement H is supported",
      match run ("\\documentclass{article}\\usepackage{float}\\begin{document}\\begin{figure}[H]a" ++
          "\\end{figure}\\end{document}") defaultPasses with
      | .ok r => r.warnings == #["Package 'float' is not available: the placement [H] is supported, \
          its other commands are not"]
      | .error _ => false),
    ("floats: every float of a continuous page is where it is given",
      let body := String.join (List.replicate 6 "x\\begin{figure}y\\end{figure}\n\n")
      match typesetDocument (article body) fonts.resolver { cfg with continuous := true } with
      | .ok r =>
        let letters := r.pages.flatMap fun p => (pageDisplayList r.fonts p).items.filterMap fun
          | .glyph _ c .. => if c == 'x' || c == 'y' then some c else none
          | _ => none
        r.pages.size == 1 && String.ofList letters.toList == "xyxyxyxyxyxy"
      | .error _ => false),
    ("footnotes: the text of a footnote in a float is in a warning",
      (warnings "\\begin{figure}a\\footnote{the note}\\end{figure}").any fun w =>
        has w "footnote 1 is not in the output" && has w "the note"),
    ("footnotes: a footnote in a paragraph cell of a table is on the page",
      let letters := (items "\\begin{tabular}{p{3cm}l}a\\footnote{QZQ} & b\\end{tabular}").filterMap
        fun | .glyph _ c .. => some c | _ => none
      has (String.ofList letters.toList) "QZQ"),
    ("pages: the page builder names a float that it cannot place",
      match buildPages #[.hbox 10 20 5 0 #[] {}, .float 2]
          { vsize := 1000, maxDepth := 5, topSkip := {}, inserts := fun _ => none } with
      | .ok _ => false
      | .error e => has e "not on the pages" && has e "float 3"),
    ("counters: a counter within itself is an error",
      isError "\\numberwithin{section}{section}" &&
        isError "\\numberwithin{equation}{section}\\numberwithin{section}{equation}"),
    ("boxes: text in 70 nested boxes is on the page",
      let letters := (items deep).filterMap fun
        | .glyph _ c .. => some c
        | _ => none
      has (String.ofList letters.toList) "LOST"),
    ("fonts: a document names each character of text and formulas that no font has, one time",
      match run (article "B 日本 C 日 \\textbf{日} $\\text{☃}$") defaultPasses with
      | .ok r =>
        let ws := documentWarnings fonts.set r
        ["65E5", "672C", "2603"].all fun u => (ws.filter (has · s!"U+{u}")).size == 1
      | .error _ => false)]

/-- The text of a Markdown document from `start` to the next `stop`. It is empty if the document
does not have `start`. -/
def part (doc start stop : String) : String :=
  match doc.splitOn start with
  | _ :: rest@(_ :: _) => ((start.intercalate rest).splitOn stop).headD ""
  | _ => ""

/-- The control words that stand at the start of a code span of `text` (`` `\\name…` ``), each one
time. Spans between two backquotes on each side are left out. -/
def listed (text : String) : Array String :=
  let single := (text.splitOn "``").toArray.mapIdx fun i s => if i % 2 == 0 then s else ""
  let spans := (String.join single.toList).splitOn "`"
  (spans.toArray.mapIdx fun i s => (i, s)).foldl (fun acc (i, s) =>
    -- the pieces at the odd places are the code spans
    if i % 2 == 0 || !s.startsWith "\\" then acc
    else
      let name := ((s.drop 1).takeWhile Char.isAlpha).toString
      if name.isEmpty || acc.contains name then acc else acc.push name) #[]

/-- The commands that the front end knows only in a place that `commandLists` does not make: in a
row of an alignment, in a theorem, or in the argument of another command. -/
def elsewhere : Array String := #["and", "bibitem", "intertext", "item", "nonumber", "notag",
  "qedhere", "tag", "value"]

/-- The lists of commands in `docs/text.md` and `docs/documents.md`, compared with the front end.
A command that a list names as supported is not an undefined control sequence, and one that a
list names as missing is. -/
def commandLists (fonts : Fonts) : IO (Array (String × Bool)) := do
  let text ← IO.FS.readFile "docs/text.md"
  let documents ← IO.FS.readFile "docs/documents.md"
  let undefinedIn := fun (name : String) (message : Option String) =>
    message.any fun m => has (m ++ " ") s!"Undefined control sequence \\{name} " ||
      has m s!"Undefined control sequence \\{name},"
  let inDocument := fun (name : String) =>
    undefinedIn name <| match typesetDocument ("\\documentclass{article}\\usepackage{\
        amsmath,amsthm,graphicx,xcolor,url,hyperref,verbatim}\\begin{document}\\" ++ name ++
      " \\end{document}")
        fonts.resolver {} with
      | .ok _ => none
      | .error e => some e.message
  let inFragment := fun (name : String) =>
    match Text.typeset ("\\" ++ name ++ " ") fonts.resolver {} with
    | .ok _ => none
    | .error e => some e.message
  let mut out := #[]
  let lists : List (String × Array String × (String → Bool)) := [
    ("docs/text.md, the front end: known in a document",
      listed (part text "## The front end" "\n## "), (!inDocument ·)),
    ("docs/text.md, the front end: known in a fragment",
      listed (part text "## The front end" "\n## "), fun n => !undefinedIn n (inFragment n)),
    ("docs/documents.md, what a document can use: known in a document",
      (listed (part documents "## What a document can use" "\n## ")).filter
        (!elsewhere.contains ·), (!inDocument ·)),
    ("docs/text.md, only in a document: known in a document",
      listed (part text "What needs the class" "\n* **"), (!inDocument ·)),
    ("docs/text.md, only in a document: an error in a fragment",
      listed (part text "What needs the class" "\n* **"), fun n => (inFragment n).isSome),
    ("docs/text.md, commands that are missing: undefined in a document",
      listed (part text "* **Commands that are missing**" "\n* **"), inDocument),
    ("docs/text.md, commands that are missing: undefined in a fragment",
      listed (part text "* **Commands that are missing**" "\n* **"),
      fun n => undefinedIn n (inFragment n))]
  for (name, commands, holds) in lists do
    let wrong := commands.filter (!holds ·)
    out := out.push (s!"lists: {name} ({commands.size} commands; wrong: {wrong.toList})",
      -- a list that is not found is not a list that agrees
      commands.size ≥ 10 && wrong.isEmpty)
  return out

/-- Runs the checks. The result is the names of those that do not hold. -/
def run (fonts : Fonts) : IO (Array String) := do
  let cs := checks fonts (← MathBoxChecks.mathTfms) ++ (← commandLists fonts)
  let bad := cs.filter (!·.2)
  IO.println s!"  rules of documents: {cs.size - bad.size} of {cs.size} hold"
  return bad.map (s!"document rule: " ++ ·.1)

end DocRules
