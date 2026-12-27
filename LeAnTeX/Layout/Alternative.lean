/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Layout.Build

/-!
# Visible TeX from a layout's expanded parse tree

Keep literal spelling checks separate from the visible structure of a derived formula.

## References

* The types of KaTeX's functions (`src/functions/`) and the names of its built-in macros
  (`src/macros.ts`) (MIT license, see `LICENSE-KaTeX`).
-/

namespace LeAnTeX.MathAlternative

/-- Visible parser handlers and symbols can contribute their TeX to an alternative.
Expansion primitives are opaque. Admit only known visible built-in aliases, since a
string macro can branch or skip an argument just as a native macro can. -/
private def visibleCommand (name : String) (custom : Bool) : Bool := Id.run do
  if Tables.nativeMacros.contains name || Tables.builtinStringMacros.contains name then
    return ["\\dots", "\\dotso", "\\dotsc", "\\cdots", "\\ldots", "\\vdots", "\\ddots",
      "\\limsup", "\\liminf", "\\injlim", "\\projlim", "\\argmin", "\\argmax", "\\plim",
      "\\varlimsup", "\\varliminf", "\\varinjlim", "\\varprojlim", "\\imath", "\\jmath",
      "\\varGamma", "\\varDelta", "\\varTheta", "\\varLambda", "\\varXi", "\\varPi",
      "\\varSigma", "\\varUpsilon", "\\varPhi", "\\varPsi", "\\varOmega", "\\Bbbk",
      "\\ulcorner", "\\urcorner", "\\llcorner", "\\lrcorner", "\\notni", "\\coloneqq",
      "\\operatorname", "\\boxed", "\\substack", "\\underbar", "\\dddot", "\\ddddot",
      "\\bra", "\\ket", "\\braket", "\\Bra", "\\Ket", "\\llap", "\\rlap", "\\clap",
      "\\mod", "\\pod", "\\pmod", "\\bmod", "\\not", "\\ne", "\\neq", "\\notin",
      "\\N", "\\R", "\\Z", "\\Q", "\\C", "\\Complex", "\\Reals", "\\TeX", "\\LaTeX",
      "\\KaTeX", "\\colon", "\\iff", "\\implies", "\\impliedby", "\\to", "\\gets",
      "\\,", "\\:", "\\;", "\\!", "\\ ", "\\quad", "\\qquad", "\\enspace",
      "\\thinspace", "\\medspace", "\\thickspace", "\\lbrace", "\\rbrace",
      "\\lvertneqq", "\\gvertneqq", "\\ngeqq", "\\ngeqslant", "\\nleqq", "\\nleqslant",
      "\\nshortmid", "\\nshortparallel", "\\nsubseteqq", "\\nsupseteqq", "\\varsubsetneq",
      "\\varsubsetneqq", "\\varsupsetneq", "\\varsupsetneqq",
      "\\{", "\\}", "\\%", "\\&", "\\#", "\\_", "\\$"].contains name
  if let some fn := Tables.functions[name]? then
    return ["accent", "accentUnder", "xArrow", "mclass", "pmb", "cr", "delimsizing",
      "leftright-right", "leftright", "middle", "text", "environment", "font", "genfrac",
      "infix", "horizBrace", "hbox", "kern", "lap", "styling", "op", "operatorname",
      "overline", "raisebox", "reflectbox", "rule", "sizing", "smash", "sqrt", "underline",
      "vcenter", "color", "enclose"].contains fn.type
  if Tables.mathSymbols.contains name || Tables.textSymbols.contains name then return true
  -- Reconstructed TeX can also have internal names produced by the selected layout.
  -- Never grant literal permission or publish a raw title on this basis.
  return ["\\textsc", "\\textsl", "\\[", "\\]", "\\(", "\\)", "\\limits",
    "\\nolimits", "\\displaystyle"].contains name || custom

/-- Whether an external definition can shadow a parser control, including one reached
through a built-in alias. Fresh names such as the document counters cannot change any
approved built-in. Their direct use still fails the public spelling check. -/
def shadowsControl (name : String) : Bool :=
  !name.startsWith "\\" || Tables.functions.contains name || Tables.nativeMacros.contains name ||
    Tables.builtinStringMacros.contains name || Tables.mathSymbols.contains name ||
    Tables.textSymbols.contains name || visibleCommand name false

/-- Keep exact token spellings, including spaces consumed after a control word. Read a
percent token ourselves so we can omit the entire comment while retaining the original
spelling of escaped percent and verbatim tokens. Fail closed on lexer errors. -/
def alternativeTeX (source : String) (custom verbatim : Bool) : Option String := Id.run do
  let mut lx := (Lexer.ofSource ⟨0, source⟩).setCatcode "%" 12
  let mut start := 0
  let mut out := ""
  for _ in [0:lx.chars.size + 1] do
    if lx.pos == lx.chars.size then
      if start == 0 then return some source
      return some (out ++ String.ofList (lx.chars.extract start lx.pos).toList)
    let .ok (token, next, _) := lx.lex .ignore | return none
    let name := token.text
    if name == "%" || (!verbatim && lx.chars[lx.pos]? == some '%') then
      out := out ++ String.ofList (lx.chars.extract start lx.pos).toList
      start := next.pos
      for i in [start:lx.chars.size] do
        start := i + 1
        if lx.chars[i]? == some '\n' then break
      lx := { next with pos := start }
    else
      if name.startsWith "\\" then
        let verb := name.startsWith "\\verb" && name.length ≥ 7 &&
          !(name.toList[5]?.any Char.isAlpha)
        if verb then
          if !verbatim then return none
        else if !visibleCommand name custom then return none
      lx := next
  return none

/-- A group around a visible TeX argument. -/
private def group (body : String) : String := "{" ++ body ++ "}"

/-- Canonical TeX for the visible part of an expanded math list. No source slices, macro
definitions, hidden branches or HTML attributes are read. The style transitions agree with
the layout and MathML writers. An unknown construct or excess depth fails the entire row. -/
private def row (st : MathStyle) : Nat → Array Node → Option String
  | 0, _ => none
  | fuel + 1, ns => do
    let pieces ← ns.mapM (node st fuel)
    return String.join pieces.toList
where
  /-- One expanded node, selecting the HTML arm used by the drawing back end. -/
  node (st : MathStyle) : Nat → Node → Option String
    | 0, _ => none
    | fuel + 1, n => do
      let arg := fun (style : MathStyle) (x : Node) => match x with
        | .ordgroup _ _ b _ => group <$> row style fuel b
        | x => group <$> row style fuel #[x]
      let word := fun (s : String) =>
        if s.startsWith "\\" && s.toList.getLast?.any Char.isAlpha then s ++ " " else s
      match n with
      | .sym _ _ .spacing "\\nobreakspace" => return "~"
      | .sym .text _ .spacing t => return if t == "\\ " || t == "~" then t else " "
      | .sym _ _ .spacing _ => return ""
      | .sym _ _ _ "⋯" => return "\\cdots "
      | .sym _ _ _ "…" => return "\\ldots "
      | .sym _ _ _ "𝕜" => return "\\Bbbk "
      -- Recognize the actual slash overlay, regardless of its input alias. Only the
      -- drawing branch is authoritative. A different MathML branch is never inspected.
      | .mclass _ _ "mrel" #[.ordgroup _ _ #[.sym _ _ _ "\\in"] _,
          .lap _ _ "llap" (.ordgroup _ _ #[.sym _ _ _ "/", .kern _ _ k] _)] _ =>
        guard (k.unit == "mu" && k.number == 1)
        return "\\notin "
      | .mclass _ _ "mrel" #[.lap _ _ "rlap" (.ordgroup _ _ #[.sym _ _ _ "\\@not"] _)] _ =>
        return "\\not "
      | .htmlmathml _ _ #[.htmlmathml _ _ #[
          .mclass _ _ "mrel" #[.lap _ _ "rlap" (.ordgroup _ _ #[.sym _ _ _ "\\@not"] _)] _,
          .sym _ _ .spacing "\\nobreak"] _, .sym _ _ _ "\\ni"] _ => return "\\notni "
      -- a symbol that the parser knows by an internal name (`\@not`, `\@nleqq`)
      | .sym _ _ _ t => return word (if t.startsWith "\\@" then "\\" ++ (t.drop 2).toString else t)
      | .ordgroup _ _ b _ =>
        let body ← row st fuel b
        return if body.isEmpty then "" else group body
      | .color _ _ _ b | .mclass _ _ _ b _ | .html _ _ _ b
      | .pmb _ _ _ b | .href _ _ _ b | .htmlmathml _ _ b _ => row st fuel b
      | .hbox _ _ b => return "\\hbox" ++ group (← row .text fuel b)
      | .kern .text _ dim => return "\\kern" ++ group (toString dim.number ++ dim.unit)
      | .styling .text _ "text" (some true) b =>
        return "\\(" ++ (← row .text fuel b) ++ "\\)"
      | .styling _ _ s _ b => row (MathStyle.ofName s) fuel b
      | .sizing _ _ _ b => row st.textOf fuel b
      | .tag _ _ b t => return (← row st fuel b) ++ "\\tag" ++ group (← row st fuel t)
      | .text _ _ b font =>
        let text ← row st fuel b
        return if text.isEmpty then "" else font.getD "\\text" ++ group text
      | .verb _ _ b _ =>
        let c ← ['|', '!', '/'].find? fun c => !b.contains c
        return "\\verb" ++ c.toString ++ b ++ c.toString
      | .operatorname _ _ b _ _ _ => return "\\operatorname" ++ group (← row st fuel b)
      | .font _ _ f b => return "\\" ++ f ++ (← arg st b)
      | .supsub _ _ base sup sub =>
        let mut out := ""
        if let some x := base then out := ← row st fuel #[x]
        if let some x := sub then out := out ++ "_" ++ (← arg st.sub x)
        if let some x := sup then out := out ++ "^" ++ (← arg st.sup x)
        return out
      | .genfrac _ _ _ num den bar l r _ =>
        let a ← arg st.fracNum num
        let b ← arg st.fracDen den
        if !bar && l == some "(" && r == some ")" then return "\\binom" ++ a ++ b
        if !bar then failure
        return (l.getD "") ++ "\\frac" ++ a ++ b ++ (r.getD "")
      | .sqrt _ _ b i =>
        let mut root := "\\sqrt"
        if let some idx := i then root := root ++ "[" ++ (← row .scriptscript fuel #[idx]) ++ "]"
        return root ++ (← arg st.cramp b)
      | .leftright _ _ b l r _ =>
        return "\\left" ++ word l ++ (← row st fuel b) ++ "\\right" ++ word r
      | .middle _ _ d | .delimsizing _ _ _ _ d => return word d
      | .op _ _ _ _ _ _ _ (some nm) _ => return word nm
      | .op _ _ _ _ _ _ _ none (some b) => return "\\mathop" ++ group (← row st fuel b)
      | .accent _ _ l _ _ b | .accentUnder _ _ l b => return l ++ (← arg st b)
      | .horizBrace _ _ l _ b => return l ++ (← arg .display b)
      | .overline _ _ b => return "\\overline" ++ (← arg st.cramp b)
      | .underline _ _ b =>
        let u ← arg st b
        return if u == "{}" then "" else "\\underline" ++ u
      | .array _ _ _ _ _ _ _ body _ _ none _ =>
        let rows ← body.mapM fun cells => do
          let values ← cells.mapM (arg st)
          return "&".intercalate values.toList
        return "\\begin{matrix}" ++ "\\\\".intercalate rows.toList ++ "\\end{matrix}"
      | .phantom .. | .vphantom .. | .kern .. | .rule .. => return ""
      | .enclose _ _ "\\fbox" _ _ (.styling .text _ "text" (some true)
          #[.ordgroup _ _ #[.styling .text _ "text" (some true)
            #[.styling .math _ "display" _ #[x]]] _]) =>
        return "\\boxed" ++ (← arg .display x)
      | .enclose _ _ label (some fill) border (.styling .text _ "text" (some true) #[x]) =>
        -- An arbitrary name can be accepted as a color without painting anything.
        -- Only reconstruct named colors known to represent a visible fill.
        let colors := ["black", "silver", "gray", "white", "maroon", "red", "purple",
          "fuchsia", "green", "lime", "olive", "yellow", "navy", "blue", "teal", "aqua"]
        guard (colors.contains fill)
        let body ← arg .text x
        match label, border with
        | "\\colorbox", none => return label ++ group fill ++ body
        | "\\fcolorbox", some edge =>
          guard (colors.contains edge)
          return label ++ group edge ++ group fill ++ body
        | _, _ => none
      | .enclose _ _ label none none b =>
        guard (["\\cancel", "\\bcancel", "\\xcancel", "\\phase", "\\sout", "\\angl",
          "\\fbox"].contains label)
        let body := match b with
          | .styling .text _ "text" (some true) #[x] => x
          | x => x
        return label ++ (← arg st body)
      | .lap _ _ align b =>
        guard (["llap", "rlap", "clap"].contains align)
        return "\\math" ++ align ++ (← arg st b)
      | .reflectbox _ _ (.styling .text _ "text" (some true) #[x]) =>
        return "\\reflectbox" ++ (← arg .text x)
      | .reflectbox _ _ b => return "\\mathreflectbox" ++ (← arg st b)
      | .xArrow _ _ label (some above) below =>
        let mut arrow := label
        if let some x := below.join then arrow := arrow ++ "[" ++ (← arg st.sub x) ++ "]"
        return arrow ++ (← arg st.sup above)
      | .smash _ _ b _ _ | .vcenter _ _ b | .raisebox _ _ _ b
      | .cdlabelparent _ _ b => row st fuel #[b]
      | .mathchoice _ _ d t s ss =>
        row st fuel (match st.size with | 0 => d | 1 => t | 2 => s | _ => ss)
      | _ => none

/-- Inert ASCII input cannot invoke a redefined control sequence. Active characters,
Unicode aliases and every control must go through the full check. -/
def inert (src : String) : Bool :=
  src.toList.all fun c => c.val < 128 && c != '\\' && c != '~'

/-- Prefer a verified public spelling. Under user macro definitions even a built-in alias
can invoke a redefined control. In that case use only the already expanded tree. -/
def spelling (src : String) (settings : Settings) (tree : Array Node) : String := Id.run do
  if settings.macros.isEmpty || (inert src && settings.macros.all (·.1.startsWith "\\")) ||
      !settings.macros.any (fun m => shadowsControl m.1) then
    if let some safe := alternativeTeX src false true then return safe
  let style := if settings.displayMode then MathStyle.display else MathStyle.text
  let some text := row style 400 tree | return "Formula"
  let text := text.trimAscii.toString
  return if text.isEmpty then "Formula" else text

end LeAnTeX.MathAlternative
