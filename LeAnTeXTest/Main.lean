/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX
import LeAnTeXTest.Layout
import LeAnTeXTest.Cases
import LeAnTeXTest.DisplayChecks
import LeAnTeXTest.Font
import LeAnTeXTest.TextFixtures
import LeAnTeXTest.LineBreakChecks
import LeAnTeXTest.HyphenChecks
import LeAnTeXTest.FrontChecks
import LeAnTeXTest.TypesetChecks
import LeAnTeXTest.FontFiles
import LeAnTeXTest.BackendChecks
import LeAnTeXTest.DocChecks
import LeAnTeXTest.MathColorChecks
import LeAnTeXTest.TeXMathChecks
import LeAnTeXTest.Bounds
import LeAnTeXTest.Required
import LeAnTeXTest.PureChecks
import LeAnTeXTest.ConsumerChecks
import LeAnTeXTest.ParserChecks
import LeAnTeXTest.LossChecks

/-!
# The differential test and the parity report

`lake test` runs this from the repository root. For every case of every corpus
(`corpus/*.jsonl`) it parses the formula with LeAnTeX and compares the result with KaTeX's
recorded answer (`fixtures/*.jsonl`, written by `tools/record.mjs`): the parse tree as JSON, or
the error (class, raw message, position, length), and the strict-mode warnings. It then builds
the parity report over KaTeX's name list (`parity/names.tsv`).

It then lays out every formula and compares the box tree with KaTeX's
(`LeAnTeXTest.Layout`, fixtures in `fixtures/layout/`, report `parity/LAYOUT.md`).

* `lake test` (no arguments): fail if a case that matched in the committed baselines
  (`parity/baseline.tsv`, `parity/layout-baseline.tsv`) no longer matches, or if a corpus or
  fixture is missing (`parity/required.txt`, `LeAnTeXTest.Required`), malformed or holds a case
  twice.
* `lake exe leantex-test --bench`, `--bench-matrix`: the speed over the corpora, and of a
  10 × 10 matrix.
* `lake exe leantex-test --update`: rewrite the baselines, `parity/REPORT.md`,
  `parity/LAYOUT.md` and `parity/names-status.tsv` from the current results.
* `lake exe leantex-test --show ID-PREFIX`: print the cases whose id starts with the prefix that
  do not match, with both answers.
* `lake exe leantex-test --show-layout ID-PREFIX`: the same for the layout, with the first
  difference of the trees.
* `lake exe leantex-test --text`: only the text-mode fixtures and the font reader
  (`LeAnTeXTest.TextFixtures`, `LeAnTeXTest.Font`), which `lake test` also runs.
* `lake exe leantex-test --parser`: only the checks of the parser on single formulas
  (`LeAnTeXTest.ParserChecks`), which `lake test` also runs.
* `lake exe leantex-test --backend`: only the back ends' goldens and checks
  (`LeAnTeXTest.BackendChecks`), which `lake test` also runs.
* `lake exe leantex-test --loss COUNT SEED`: only the check that no word of a random document is
  lost, for `COUNT` documents from the seed `SEED` (`LeAnTeXTest.LossChecks`), which `lake test`
  also runs. `--loss-source SEED` prints the document of a seed.
* `lake exe leantex-test --tex-math`: only the checks of the TeX-rule layout
  (`LeAnTeXTest.TeXMathChecks`), which `lake test` also runs.
* `lake exe leantex-test --consumer`: only the checks of what a program that depends on LeAnTeX
  gets (`LeAnTeXTest.ConsumerChecks`: refused commands, the font library, the license texts,
  the README's Lean blocks), which `lake test` also runs.
* `lake exe leantex-test --bounds`: only the bounded-work checks (`LeAnTeXTest.Bounds`: the
  command-line programs on hostile sources under CPU and memory limits), which `lake test` also
  runs.
-/

open LeAnTeX

/-- How a case compares with KaTeX. -/
inductive Outcome where
  /-- Both accept with the same tree and warnings. -/
  | same
  /-- Both reject with the same error. -/
  | sameError
  /-- Both accept, with different trees. -/
  | treeDiffers
  /-- Both accept with the same tree, or both reject with the same error, but the warnings
  differ. -/
  | warningsDiffer
  /-- Both reject, with different errors. -/
  | errorDiffers
  /-- KaTeX accepts, LeAnTeX rejects. -/
  | leanRejects
  /-- KaTeX rejects, LeAnTeX accepts. -/
  | leanAccepts
  deriving BEq

/-- The outcome's name in reports. -/
def Outcome.name : Outcome → String
  | .same => "same" | .sameError => "same-error" | .treeDiffers => "tree-differs"
  | .warningsDiffer => "warnings-differ" | .errorDiffers => "error-differs"
  | .leanRejects => "lean-rejects" | .leanAccepts => "lean-accepts"

/-- Whether the outcome is parity. -/
def Outcome.ok (o : Outcome) : Bool := o == .same || o == .sameError

/-- Whether two errors are the same: the same class, and every field KaTeX's recorded error
has (for a `ParseError` the raw and full message, position and length; for any other class the
message) equal in LeAnTeX's; a `ParseError` without a position on one side has none on the
other. -/
def sameError (k l : Json) : Bool :=
  let kind := (k.get? "kind").bind Json.getStr?
  let fields := match k with
    | .obj kvs => kvs.toList.map (fun (p : String × Json) => p.1)
    | _ => []
  kind.isSome && kind == (l.get? "kind").bind Json.getStr? &&
    fields.all (fun f => match k.get? f, l.get? f with
      | some a, some b => a.sameAs b
      | _, _ => false) &&
    (kind != some "ParseError" || ["rawMessage", "position", "length", "message"].all fun f =>
      (k.get? f).isSome == (l.get? f).isSome)

/-- LeAnTeX's answer for a case, in the fixture's shape. -/
def leanAnswer (c : Case) : Json :=
  let r := parse c.tex c.settings
  let warnings := Json.arr (r.warnings.map Json.str)
  match r.result with
  | .ok t => .obj #[("tree", nodesToJson t), ("warnings", warnings)]
  | .error e => .obj #[("error", e.toJson), ("warnings", warnings)]

/-- Compare LeAnTeX's answer with KaTeX's. -/
def compare (katex lean : Json) : Outcome :=
  let warnSame := match katex.get? "warnings", lean.get? "warnings" with
    | some a, some b => a.sameAs b
    | _, _ => false
  match katex.get? "tree", katex.get? "error", lean.get? "tree", lean.get? "error" with
  | some kt, _, some lt, _ => if kt.sameAs lt then (if warnSame then .same else .warningsDiffer)
      else .treeDiffers
  | some _, _, none, _ => .leanRejects
  | none, some ke, _, some le =>
    if sameError ke le then (if warnSame then .sameError else .warningsDiffer)
    else .errorDiffers
  | _, _, _, _ => .leanAccepts

/-- The checks of the error comparison (`sameError`, `compare`) on made-up answers: each pair is
`(name, holds)`. Each would catch a field or the warnings of a failed parse left unread. -/
def errorChecks : List (String × Bool) :=
  let j := fun (s : String) => (Json.parse s).toOption.getD .null
  let pe := "{\"kind\":\"ParseError\",\"rawMessage\":\"x\",\"position\":1,\"length\":2,\
    \"message\":\"KaTeX parse error: x\"}"
  [("a ParseError's fields are compared", sameError (j pe) (j pe) &&
      !sameError (j pe) (j (pe.replace "\"position\":1" "\"position\":2"))),
   ("another class's message is compared",
     !sameError (j "{\"kind\":\"TypeError\",\"message\":\"a\"}")
       (j "{\"kind\":\"TypeError\",\"message\":\"b\"}")),
   ("the warnings of a failed parse are compared",
     compare (j s!"\{\"error\":{pe},\"warnings\":[\"w\"]}")
       (j s!"\{\"error\":{pe},\"warnings\":[]}") == .warningsDiffer)]

/-- The result of one case. -/
structure Result where
  /-- The corpus. -/
  corpus : String
  /-- The case. -/
  case : Case
  /-- How it compares. -/
  outcome : Outcome
  /-- KaTeX's answer. -/
  katex : Json
  /-- LeAnTeX's answer. -/
  lean : Json

/-- The corpora that `.gitignore` lists as `corpus/NAME.jsonl`: local files that are not part of
the repository. -/
def ignoredCorpora : IO (Array String) := do
  let some lines := (← IO.FS.lines ".gitignore" |>.toBaseIO).toOption | return #[]
  return lines.filterMap fun l =>
    let l := l.trimAscii.toString
    if l.startsWith "corpus/" && l.endsWith ".jsonl" then
      some ((l.drop 7).dropEnd 6).toString
    else none

/-- The corpora: every `corpus/*.jsonl`, sorted. When the environment variable
`LEANTEX_COMMITTED_CORPORA` is set, a corpus that `.gitignore` lists is left out, so that the
totals are those of a clean clone. -/
def corpora : IO (Array String) := do
  let entries ← System.FilePath.readDir "corpus"
  let names := entries.filterMap fun e =>
    if e.fileName.endsWith ".jsonl" then some (e.fileName.dropEnd 6).toString else none
  let skip ← if (← IO.getEnv "LEANTEX_COMMITTED_CORPORA").isSome then ignoredCorpora
    else pure #[]
  return (names.filter (!skip.contains ·)).qsort (· < ·)

/-- The cases left out of the comparison because the recorder marked them unrepresentable (a
formula with a lone surrogate has no Lean string), counted over the run. -/
initialize unrepresentable : IO.Ref Nat ← IO.mkRef 0

/-- Run every case of a corpus against its fixture. A case id given twice, in the corpus or the
fixture, a case without a fixture and a fixture of the wrong shape (neither a tree nor an
error, or no list of warnings) are errors. -/
def runCorpus (name : String) : IO (Array Result) := do
  let cases ← readJsonLines s!"corpus/{name}.jsonl"
  let fixtures ← readJsonLines s!"fixtures/{name}.jsonl"
  let mut byId : Std.HashMap String Json := {}
  for f in fixtures do
    let some id := (f.get? "id").bind Json.getStr? | continue
    if byId.contains id then throw (IO.userError s!"fixtures/{name}.jsonl: {id} twice")
    byId := byId.insert id f
  let mut seen : Std.HashSet String := {}
  let mut out := #[]
  for j in cases do
    let some id := (j.get? "id").bind Json.getStr? | continue
    if seen.contains id then throw (IO.userError s!"corpus/{name}.jsonl: {id} twice")
    seen := seen.insert id
    let tex := ((j.get? "tex").bind Json.getStr?).getD ""
    let c : Case := { id, tex, settings := caseSettings j }
    let some k := byId[id]? | throw (IO.userError s!"no fixture for {id}; run tools/record.mjs")
    -- a formula with a lone surrogate has no Lean string; the recorder marks it
    if k.get? "unrepresentable" |>.isSome then
      unrepresentable.modify (· + 1)
      continue
    let shapeOk := ((k.get? "tree").isSome != (k.get? "error").isSome) &&
      ((k.get? "warnings").bind Json.getArr?).isSome
    if !shapeOk then
      throw (IO.userError s!"fixtures/{name}.jsonl: {id}: neither a tree nor an error, or no \
        warnings")
    let l := leanAnswer c
    out := out.push { corpus := name, case := c, outcome := compare k l, katex := k, lean := l }
  return out

/-- Unescape a field of `parity/names.tsv`. -/
def unescapeTsv (s : String) : String := Id.run do
  let mut out := ""
  let mut esc := false
  for c in s.toList do
    if esc then
      out := out.push (match c with | 't' => '\t' | 'n' => '\n' | c => c)
      esc := false
    else if c == '\\' then esc := true
    else out := out.push c
  return out

/-- The names a formula uses: the texts of its tokens and its environment names. -/
def namesUsed (tex : String) : List String := Id.run do
  let lx := Lexer.ofSource ⟨0, tex⟩
  let mut toks : Array String := #[]
  let mut lx := lx
  for _ in [0:tex.length + 1] do
    match lx.lex .ignore with
    | .ok (t, lx', _) =>
      if t.text == "EOF" then break
      toks := toks.push t.text
      lx := lx'
    | .error _ => break
  let mut envs := #[]
  for i in [0:toks.size] do
    if toks[i]! == "\\begin" && toks[i + 1]? == some "{" then
      let name := (toks.extract (i + 2) toks.size).toList.takeWhile (· != "}")
      envs := envs.push ("env:" ++ String.join name)
  return toks.toList ++ envs.toList

/-- Whether LeAnTeX implements a name of the given kind. -/
def implemented (kind name : String) : Bool :=
  match kind with
  | "function" => match Tables.functions[name]? with
    | some spec => spec.handler == "\\begin" || (functionHandler spec.handler).isSome
    | none => false
  | "environment" => match Tables.environments[name]? with
    | some spec => (environmentHandler spec.handler).isSome
    | none => false
  | "macro" => Tables.builtinStringMacros.contains name || implementedNatives.contains name
  | _ => true

/-- The per-name parity rows (kind, name, status, cases using it, cases differing) and the
counts per kind and status. -/
def nameParity (results : Array Result) :
    IO (Array (String × String × String × Nat × Nat)) := do
  let lines ← IO.FS.lines "parity/names.tsv"
  let mut used : Std.HashMap String (Nat × Nat) := {}
  for r in results do
    for n in (namesUsed r.case.tex).eraseDups do
      let (a, b) := used.getD n (0, 0)
      used := used.insert n (a + 1, if r.outcome.ok then b else b + 1)
  let mut rows := #[]
  for l in lines.toList.drop 2 do
    match l.splitOn "\t" with
    | kind :: name :: _ =>
      let name := unescapeTsv name
      let key := if kind == "environment" then "env:" ++ name else name
      let (n, bad) := used.getD key (0, 0)
      let status :=
        if !implemented kind name then "not yet"
        else if n == 0 && (name.startsWith "\\\\" ||
            (kind == "symbol-text" && name.length > 1 && !name.startsWith "\\")) then
          -- `\\…` names cannot be typed and the text ligatures are not tokens: the parser
          -- reaches them from other commands (`\atop`, `\global`, `{CD}`) or by merging tokens
          "internal"
        else if n == 0 then "untested"
        else if bad == 0 then "parsed identically"
        else "differs"
      rows := rows.push (kind, name, status, n, bad)
    | _ => pure ()
  return rows

/-- The Markdown parity report. -/
def report (results : Array Result) (rows : Array (String × String × String × Nat × Nat)) :
    String := Id.run do
  let mut s := "# Parity report\n\n" ++
    "Generated by `lake exe leantex-test --update`; do not edit by hand. LeAnTeX's parser " ++
    "against KaTeX 0.19.1's `__parse`: the parse tree (as JSON), or for a formula KaTeX " ++
    "rejects the error (class, raw and full message, position and length), and the " ++
    "strict-mode warnings, of an accepted and of a rejected formula alike. A recorded case " ++
    "whose formula has a lone surrogate is left out: it has no Lean string.\n\n" ++
    "## Corpora\n\n| Corpus | Cases | Accepted, same tree | Rejected, same error | " ++
    "Mismatched |\n|---|---:|---:|---:|---:|\n"
  let names := (results.map (·.corpus)).toList.eraseDups
  for c in names do
    let rs := results.filter (·.corpus == c)
    let same := (rs.filter (·.outcome == .same)).size
    let se := (rs.filter (·.outcome == .sameError)).size
    s := s ++ s!"| {c} | {rs.size} | {same} | {se} | {rs.size - same - se} |\n"
  let total := results.size
  let ok := (results.filter (·.outcome.ok)).size
  s := s ++ s!"| all | {total} | {(results.filter (·.outcome == .same)).size} | " ++
    s!"{(results.filter (·.outcome == .sameError)).size} | {total - ok} |\n\n"
  s := s ++ "## Mismatches by kind\n\n| Kind | Cases |\n|---|---:|\n"
  for o in [Outcome.treeDiffers, .warningsDiffer, .errorDiffers, .leanRejects, .leanAccepts] do
    s := s ++ s!"| {o.name} | {(results.filter (·.outcome == o)).size} |\n"
  s := s ++ "\n## KaTeX's names\n\nStatus of every name KaTeX defines (`parity/names.tsv`): " ++
    "*parsed identically* when every corpus case that uses it matches, *differs* when one " ++
    "does not, *internal* for names that cannot be typed (`\\\\atopfrac`, the `{CD}` arrows, " ++
    "the text ligatures `--`, `---`, ` `` `, `''`), which the parser reaches from other " ++
    "commands, " ++
    "*untested* when no case uses it, *not yet* when LeAnTeX has no implementation. " ++
    "Per-name rows: `parity/names-status.tsv`.\n\n| Kind | Names | Parsed identically | " ++
    "Differs | Internal | Untested | Not yet |\n|---|---:|---:|---:|---:|---:|---:|\n"
  for k in ["function", "environment", "macro", "symbol-math", "symbol-text"] do
    let rs := rows.filter (·.1 == k)
    let cnt (st : String) := (rs.filter (·.2.2.1 == st)).size
    s := s ++ s!"| {k} | {rs.size} | {cnt "parsed identically"} | {cnt "differs"} | " ++
      s!"{cnt "internal"} | {cnt "untested"} | {cnt "not yet"} |\n"
  let differ := rows.filter (·.2.2.1 == "differs")
  if !differ.isEmpty then
    s := s ++ "\n### Names that differ\n\n"
    for (k, n, _, u, b) in differ do
      s := s ++ s!"* `{n}` ({k}): {b} of {u} cases\n"
  let notYet := rows.filter (·.2.2.1 == "not yet")
  if !notYet.isEmpty then
    s := s ++ "\n### Not yet implemented\n\n"
    for (k, n, _, _, _) in notYet do
      s := s ++ s!"* `{n}` ({k})\n"
  let bad := results.filter (!·.outcome.ok)
  if !bad.isEmpty then
    s := s ++ "\n## Mismatched cases\n\n| Case | Kind |\n|---|---|\n"
    for r in bad do
      s := s ++ s!"| `{r.case.id.replace "|" "\\|"}` | {r.outcome.name} |\n"
  return s

/-- The baseline: per case, `ok` or `mismatch`. -/
def baselineText (results : Array Result) : String :=
  "# corpus\tcase id\tstatus (written by lake exe leantex-test --update)\n" ++
  String.join (results.toList.map fun r =>
    s!"{r.corpus}\t{r.case.id}\t{if r.outcome.ok then "ok" else "mismatch"}\n")

/-- Lay out every case of every corpus against the layout fixtures, and print the throughput. -/
def runLayout (results : Array Result) : IO (Array LayoutTest.LayoutResult) := do
  let mut out := #[]
  let t0 ← IO.monoNanosNow
  for c in (results.map (·.corpus)).toList.eraseDups do
    let cases := (results.filter (·.corpus == c)).map fun r =>
      (r.case.id, r.case.tex, r.case.settings)
    out := out ++ (← LayoutTest.runLayoutCorpus c cases)
  let t1 ← IO.monoNanosNow
  IO.println s!"layout test: {out.size} cases in {(t1 - t0).toFloat / 1e9} s"
  return out

/-- Lines of a baseline file as (corpus, id, status). -/
def readBaseline (path : System.FilePath) : IO (Array (String × String × String)) := do
  let lines ← IO.FS.lines path
  return lines.toList.drop 1 |>.toArray.filterMap fun l => match l.splitOn "\t" with
    | [c, id, st] => some (c, id, st)
    | _ => none

/-- Parse, lay out and draw an `n × n` matrix of subscripted entries `reps` times, each stage
timed on its own; the times per formula in µs. -/
def benchMatrixOf (n reps : Nat) : IO (Float × Float × Float × Int) := do
  let row (i : Nat) : String :=
    " & ".intercalate ((List.range n).map fun j => s!"a_\{{i + 1}{j + 1}}")
  let matrix := "\\begin{pmatrix}" ++ " \\\\ ".intercalate ((List.range n).map row) ++
    "\\end{pmatrix}"
  -- results feed a checksum, so that no stage is optimised away
  let mut check : Int := 0
  let a ← IO.monoNanosNow
  for _ in [0:reps] do
    match (parse matrix).result with
    | .ok t => check := check + t.size
    | .error _ => check := check - 1
  let b ← IO.monoNanosNow
  let mut box : Box := {}
  for _ in [0:reps] do
    match (layout matrix).result with
    | .ok bx =>
      check := check + bx.height.raw
      box := bx
    | .error _ => check := check - 1
  let c ← IO.monoNanosNow
  for _ in [0:reps] do
    check := check + (DisplayList.ofBox box).items.size
  let d ← IO.monoNanosNow
  let us (ns : Nat) : Float := ns.toFloat / reps.toFloat / 1e3
  return (us (b - a), us (c - b), us (d - c), check)

/-- The worst case of the performance budget, a 10 × 10 matrix, with 5 × 5 and 20 × 20 to show
how the time grows. -/
def benchMatrix : IO Unit := do
  for (n, reps) in [(5, 2000), (10, 500), (20, 100)] do
    let (p, l, d, check) ← benchMatrixOf n reps
    IO.println s!"{n} × {n} matrix: parse {p} µs, parse + layout {l} µs, display list {d} µs \
      (checksum {check})"

/-- The bounded-work checks (`LeAnTeXTest.Bounds`): their failures. -/
def boundsFailures : IO (Array String) := do
  let r := LeAnTeXTest.Bounds.checks ++ (← LeAnTeXTest.Bounds.ioChecks)
  IO.println s!"  bounds: {(r.filter (·.2)).size} of {r.size} hold"
  return r.filterMap fun (n, ok) => if ok then none else some s!"FAIL {n}"

/-- The random documents that lose a word (`LeAnTeXTest.LossChecks`), or fail. -/
def lossFailures (count : Nat := 300) (first : Nat := 1) : IO (Array String) := do
  let some resolve ← FrontChecks.newComputerModern
    | return #["random documents: the New Computer Modern fonts are missing"]
  LossChecks.run resolve count first

/-- The text-mode checks and the font reader's: their failures. -/
def textChecks : IO (Array String) := do
  return (← TextFixtures.run) ++ (← LineBreakChecks.run) ++ (← HyphenChecks.run) ++
    (← FrontChecks.run) ++ (← TypesetChecks.run) ++ (← FontTest.run) ++ (← FontFiles.run) ++
    (← BackendChecks.run) ++ (← DocChecks.run) ++ (← TeXMathChecks.run) ++
    (← MathColorChecks.run) ++ (← lossFailures) ++ (← PureChecks.run) ++
    (← ConsumerChecks.run) ++ (← boundsFailures)

/-- The checks of the parser on single formulas that do not hold (`ParserChecks`). -/
def parserFailures : Array String :=
  ParserChecks.checks.filterMap fun (n, ok) => if ok then none else some s!"FAIL parser: {n}"

/-- Run everything; see the module docstring for the modes. -/
def main (args : List String) : IO UInt32 := do
  if args == ["--parser"] then
    for f in parserFailures do IO.println f
    IO.println s!"parser checks: {ParserChecks.checks.size} run"
    return if parserFailures.isEmpty then 0 else 1
  if args == ["--consumer"] then
    let fails ← ConsumerChecks.run
    for f in fails do IO.println s!"FAIL {f}"
    return if fails.isEmpty then 0 else 1
  if args == ["--bench-matrix"] then
    benchMatrix
    return 0
  if args == ["--update-typeset"] then
    let fails ← TypesetChecks.run true
    return if fails.isEmpty then 0 else 1
  if args == ["--update-examples"] then
    let fails ← BackendChecks.run true
    return if fails.isEmpty then 0 else 1
  if args == ["--backend"] then
    let fails ← BackendChecks.run false
    for f in fails do IO.println s!"FAIL {f}"
    return if fails.isEmpty then 0 else 1
  if args == ["--tex-math"] then
    let fails := (← TeXMathChecks.run false) ++ (← MathColorChecks.run)
    for f in fails do IO.println s!"FAIL {f}"
    return if fails.isEmpty then 0 else 1
  if args == ["--doc"] then
    let fails ← DocChecks.run false
    for f in fails do IO.println s!"FAIL {f}"
    return if fails.isEmpty then 0 else 1
  if let "--loss" :: rest := args then
    let count := (rest[0]?.bind String.toNat?).getD 300
    let first := (rest[1]?.bind String.toNat?).getD 1
    let fails ← lossFailures count first
    for f in fails do IO.println s!"FAIL {f}"
    return if fails.isEmpty then 0 else 1
  if let ["--loss-source", seed] := args then
    IO.print (LossChecks.document (seed.toNat?.getD 1)).1
    return 0
  if args == ["--update-doc"] then
    let _ ← DocChecks.run true
    let _ ← TeXMathChecks.run true
    return 0
  if let ["--show-doc", name] := args then
    let _ ← DocChecks.run false (some name)
    return 0
  if args == ["--math-boxes-detail"] then
    match ← MathBoxChecks.boxes with
    | .ok bs =>
      for b in bs do
        IO.println s!"{b.construct} {b.style} {b.size}pt {b.formula} ours {repr b.ours} \
          tex {repr b.theirs} {b.diff.getD ""}{(b.drawn.map (" drawn " ++ ·)).getD ""}"
    | .error e => IO.println e
    return 0
  if args == ["--math-boxes"] then
    IO.println (← MathBoxChecks.run true)
    return 0
  if args == ["--probes"] then
    let some resolve ← FrontChecks.newComputerModern | return 1
    for d in ← DocChecks.probeDiffs resolve do IO.println d
    return 0
  if args == ["--doc-table"] then
    DocChecks.table "doc"
    return 0
  if args == ["--doc-table", "heldout"] then
    DocChecks.table "doc-heldout"
    return 0
  if args == ["--doc-table", "heldout-2"] then
    DocChecks.table "doc-heldout-2"
    return 0
  if let ["--show-paragraphs", name] := args then
    DocChecks.showParagraphs name
    return 0
  if let ["--dump-vlist", name] := args then
    DocChecks.showVList name (full := true)
    return 0
  if let ["--show-vlist", name] := args then
    DocChecks.showVList name
    return 0
  if args == ["--bounds"] then
    let fails ← boundsFailures
    for f in fails do IO.eprintln s!"  {f}"
    return if fails.isEmpty then 0 else 1
  if args == ["--text"] then
    let fails ← textChecks
    for f in fails do IO.eprintln s!"  {f}"
    return if fails.isEmpty then 0 else 1
  let mut results := #[]
  for c in ← corpora do
    results := results ++ (← runCorpus c)
  match args with
  | ["--bench"] =>
    -- parse and layout, and the display list, of every formula KaTeX lays out, several times
    let cases := results.filter (·.case.tex.length > 0)
    let rounds := 5
    let mut n := 0
    -- results feed a checksum, so that no layout is optimised away
    let mut check : Int := 0
    let mut longest : Nat × String := (0, "")
    let t0 ← IO.monoNanosNow
    for _ in [0:rounds] do
      for r in cases do
        n := n + 1
        match (layout r.case.tex r.case.settings).result with
        | .ok b => check := check + b.height.raw
        | .error _ => check := check + 1
    let t1 ← IO.monoNanosNow
    let mut m := 0
    for _ in [0:rounds] do
      for r in cases do
        match (layout r.case.tex r.case.settings).result with
        | .ok b => m := m + (DisplayList.ofBox b).items.size
        | .error _ => pure ()
    let t2 ← IO.monoNanosNow
    -- the slowest single formula laid out
    for r in cases do
      let a ← IO.monoNanosNow
      for _ in [0:20] do
        match (layout r.case.tex r.case.settings).result with
        | .ok b => check := check + b.depth.raw
        | .error _ => check := check - 1
      let b ← IO.monoNanosNow
      if (b - a) / 20 > longest.1 then longest := ((b - a) / 20, r.case.id)
    let perSec (k : Nat) (ns : Nat) : Float := k.toFloat / (ns.toFloat / 1e9)
    for c in (cases.map (·.corpus)).toList.eraseDups do
      let cs := cases.filter (·.corpus == c)
      let a ← IO.monoNanosNow
      for _ in [0:rounds] do
        for r in cs do
          match (layout r.case.tex r.case.settings).result with
          | .ok b => check := check + (DisplayList.ofBox b).width.raw
          | .error _ => check := check + 1
      let b ← IO.monoNanosNow
      for _ in [0:rounds] do
        for r in cs do
          match (parse r.case.tex r.case.settings).result with
          | .ok t => check := check + t.size
          | .error _ => check := check + 1
      let e ← IO.monoNanosNow
      IO.println s!"  {c}: {cs.size} formulas, {perSec (rounds * cs.size) (b - a)} formulas/s \
        (parse, layout, display list); parse alone {perSec (rounds * cs.size) (e - b)}/s"
    IO.println s!"parse + layout: {n} formulas in {(t1 - t0).toFloat / 1e9} s, \
      {perSec n (t1 - t0)} formulas/s"
    IO.println s!"parse + layout + display list: {perSec n (t2 - t1)} formulas/s ({m} items)"
    IO.println s!"slowest formula: {longest.1.toFloat / 1e3} µs ({longest.2}); checksum {check}"
    benchMatrix
    return 0
  | ["--worst-layout"] =>
    let lres ← runLayout results
    let sorted := (lres.filter (·.outcome == .same)).qsort (·.deviation.raw > ·.deviation.raw)
    for r in sorted.extract 0 10 do
      IO.println s!"{r.deviation.raw} {r.deviation.css} {r.id}: {r.tex.take 80}"
    return 0
  | ["--show-layout", pre] =>
    let lres ← runLayout (results.filter (·.case.id.startsWith pre))
    for r in lres do
      if !r.outcome.ok && r.outcome != .notYet then
        IO.println s!"== {r.id} [{r.outcome.name}]\ntex: {r.tex}\n{r.detail}"
        IO.println s!"katex: {r.katex.compress}"
        IO.println s!"lean:  {r.lean.compress}"
    return 0
  | ["--show", pre] =>
    for r in results do
      if r.case.id.startsWith pre && !r.outcome.ok then
        IO.println s!"== {r.case.id} [{r.outcome.name}]\ntex: {r.case.tex}"
        IO.println s!"katex: {r.katex.compress}"
        IO.println s!"lean:  {r.lean.compress}"
    return 0
  | ["--update"] =>
    let rows ← nameParity results
    IO.FS.writeFile "parity/REPORT.md" (report results rows)
    IO.FS.writeFile "parity/baseline.tsv" (baselineText results)
    IO.FS.writeFile "parity/names-status.tsv" ("# kind\tname\tstatus\tcases\tcases differing\n" ++
      String.join (rows.toList.map fun (k, n, st, u, b) => s!"{k}\t{n}\t{st}\t{u}\t{b}\n"))
    let ok := (results.filter (·.outcome.ok)).size
    IO.println s!"parity: {ok} of {results.size} cases match; report written"
    let lres ← runLayout results
    IO.FS.writeFile "parity/LAYOUT.md" (LayoutTest.layoutReport lres 0)
    IO.FS.writeFile "parity/layout-baseline.tsv" (LayoutTest.layoutBaselineText lres)
    let same := (lres.filter (·.outcome == .same)).size
    IO.println s!"layout: {same} of {lres.size} cases laid out as KaTeX does; report written"
    return 0
  | [] =>
    let baseline ← IO.FS.lines "parity/baseline.tsv"
    let now : Std.HashMap String Bool := Std.HashMap.ofList (results.toList.map fun r =>
      (r.corpus ++ "\t" ++ r.case.id, r.outcome.ok))
    let mut regressions := #[]
    let mut improved := 0
    -- a baselined corpus that is missing is reported once
    let mut gone : Std.HashSet String := {}
    for l in baseline.toList.drop 1 do
      match l.splitOn "\t" with
      | [c, id, st] =>
        if !(← System.FilePath.pathExists s!"corpus/{c}.jsonl") then
          if !gone.contains c then
            regressions := regressions.push s!"{c}: corpus/{c}.jsonl is missing"
            gone := gone.insert c
          continue
        match now[c ++ "\t" ++ id]? with
        | some true => if st == "mismatch" then improved := improved + 1
        | some false => if st == "ok" then regressions := regressions.push s!"{c}: {id}"
        | none => if st == "ok" then regressions := regressions.push s!"{c}: {id} (missing)"
      | _ => pure ()
    let ok := (results.filter (·.outcome.ok)).size
    let recorded := results.size + (← unrepresentable.get)
    IO.println s!"parity: {ok} of {results.size} cases match KaTeX ({results.size} representable \
      of {recorded} recorded: a formula with a lone surrogate has no Lean string)"
    IO.println s!"figure parser.match {ok}\nfigure parser.cases {results.size}\n\
      figure parser.recorded {recorded}"
    -- the layout baseline: a case laid out identically must stay so
    let lres ← runLayout results
    let lnow : Std.HashMap String String := Std.HashMap.ofList (lres.toList.map fun r =>
      (r.corpus ++ "\t" ++ r.id, if r.outcome.ok then "ok" else if r.outcome == .notYet then
        "not-yet" else "mismatch"))
    let lpath : System.FilePath := "parity/layout-baseline.tsv"
    if ← lpath.pathExists then
      for (c, id, st) in ← readBaseline lpath do
        if !(← System.FilePath.pathExists s!"corpus/{c}.jsonl") then
          if !gone.contains c then
            regressions := regressions.push s!"layout {c}: corpus/{c}.jsonl is missing"
            gone := gone.insert c
          continue
        let now := lnow[c ++ "\t" ++ id]?
        if st == "ok" && now != some "ok" then
          regressions := regressions.push s!"layout {c}: {id} ({now.getD "missing"})"
        else if st != "ok" && now == some "ok" then improved := improved + 1
    else regressions := regressions.push "parity/layout-baseline.tsv is missing"
    let lsame := (lres.filter (·.outcome == .same)).size
    IO.println s!"layout: {lsame} of {lres.size} cases laid out as KaTeX does"
    IO.println s!"figure layout.same {lsame}\nfigure layout.cases {lres.size}\n\
      figure layout.bothReject {(lres.filter (·.outcome == .bothReject)).size}"
    -- the files the comparisons read are all there (`parity/required.txt`)
    let missing ← LeAnTeXTest.Required.check
    for m in missing do regressions := regressions.push s!"required files: {m}"
    let said := if missing.isEmpty then "every one listed is present, none unlisted"
      else s!"{missing.size} problems"
    IO.println s!"required files: {said}"
    -- the comparisons' own checks
    let comparators := errorChecks ++ LayoutTest.comparatorChecks
    for (name, ok) in comparators do
      if !ok then regressions := regressions.push s!"comparison: {name}"
    IO.println s!"comparison checks: {(comparators.filter (·.2)).length} of \
      {comparators.length} hold"
    -- the parser on single formulas
    for f in parserFailures do regressions := regressions.push f
    IO.println s!"parser checks: {ParserChecks.checks.size - parserFailures.size} of \
      {ParserChecks.checks.size} hold"
    -- the display-list checks
    let failed := DisplayChecks.displayChecks.filter (!·.2)
    for (name, _) in failed do regressions := regressions.push s!"display list: {name}"
    IO.println s!"display list: {DisplayChecks.displayChecks.size - failed.size} of \
      {DisplayChecks.displayChecks.size} checks hold"
    -- the text-mode fixtures and the font reader
    IO.println "text mode and fonts:"
    for f in ← textChecks do regressions := regressions.push f
    if improved > 0 then
      IO.println s!"{improved} cases match that the baseline lists as mismatched; record them \
        with `lake exe leantex-test --update`"
    if regressions.isEmpty then
      IO.println "no regression against parity/baseline.tsv and parity/layout-baseline.tsv"
      return 0
    IO.eprintln s!"{regressions.size} failures (regressions against the committed baselines, \
      missing or unlisted files, failed checks):"
    for r in regressions do IO.eprintln s!"  {r}"
    return 1
  | _ =>
    IO.eprintln "usage: leantex-test [--update | --show ID-PREFIX | --show-layout ID-PREFIX]"
    return 2
