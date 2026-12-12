/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Parse.Lexer
import LeAnTeX.Parse.Node
import LeAnTeX.Parse.Tables

/-!
# Parser state

The state that the macro expander and the parser share during the parse of one formula, and the
monad that they run in. The state has the main lexer, the token stack, and the macro namespace with
its group nesting. It also has the expansion count, the mode, the lookahead token and the
strict-mode warnings.

## Main definitions

* `MacroDef`: a macro definition (string, token list, built-in function, or the closures that
  the `braket` macros install).
* `Namespace`: macro definitions with the grouping of TeX (`beginGroup`, `endGroup`, and a
  global `set`).
* `State`, `M`: the state and the monad (`EStateM` with `KError`).

## Implementation notes

The macro expander and the parser of KaTeX are two objects that share one lexer. Here they are
one state record, and the `mode` of the parser is the mode of the expander (KaTeX keeps the two
equal). Macro definitions that KaTeX writes as JavaScript closures are data here. `native` names
a built-in macro, and `braketMid` holds the values that the inner closure of `braketHelper`
captures.

## References

* KaTeX's `src/Namespace.ts`, `src/defineMacro.ts`, `src/MacroExpander.ts` and `src/Parser.ts`
  (MIT license, see `LICENSE-KaTeX`).
-/

namespace LeAnTeX

open Std

/-- A macro definition. -/
inductive MacroDef where
  /-- A string body, which is lexed at each expansion. `#1`…`#9` are its parameters. -/
  | str (body : String)
  /-- A token list (in reverse order), with the parameter count and the delimiters of a `\def`
  parameter text. It also has a flag that is `true` if `\let` made the macro unexpandable. -/
  | exp (tokens : Array Token) (numArgs : Nat) (delimiters : Option (Array (Array String)))
      (unexpandable : Bool)
  /-- A built-in macro that KaTeX writes as a function, by name. -/
  | native (name : String)
  /-- The `|` (or `\|`) macro that `\bra@ket` or `\bra@set` installs. -/
  | braketMid (one : Bool) (double : Bool) (middle : Array Token) (middleDouble : Array Token)
      (oldMiddle : Option MacroDef) (oldMiddleDouble : Option MacroDef)
  deriving Inhabited

/-- `true` if a definition counts as true in JavaScript (`if (macros.get(name))`): each
definition except the empty string. -/
def MacroDef.truthy : MacroDef → Bool
  | .str s => !s.isEmpty
  | _ => true

/-- Macro definitions with the grouping of TeX (KaTeX's `Namespace`). -/
structure Namespace where
  /-- The current definitions (user macros and each definition made during the parse). -/
  current : HashMap String MacroDef := {}
  /-- For each open group, the values to restore at its end (`none` means delete). -/
  undefStack : Array (HashMap String (Option MacroDef)) := #[]
  deriving Inhabited

namespace Namespace

/-- The built-in definition of a name. -/
def builtin (name : String) : Option MacroDef :=
  match Tables.builtinStringMacros[name]? with
  | some body => some (.str body)
  | none => if Tables.nativeMacros.contains name then some (.native name) else none

/-- The current definition of a name. -/
def get (ns : Namespace) (name : String) : Option MacroDef :=
  ns.current[name]?.orElse fun _ => builtin name

/-- `true` if a name has a definition. -/
def has (ns : Namespace) (name : String) : Bool := (ns.get name).isSome

/-- Opens a group. -/
def beginGroup (ns : Namespace) : Namespace := { ns with undefStack := ns.undefStack.push {} }

/-- Closes the innermost group and restores the definitions that the group changed. At top
level, it does nothing. -/
def closeGroup (ns : Namespace) : Namespace :=
  match ns.undefStack.back? with
  | none => ns
  | some undefs =>
    let cur := undefs.fold (init := ns.current) fun cur k v =>
      match v with
      | none => cur.erase k
      | some d => cur.insert k d
    { current := cur, undefStack := ns.undefStack.pop }

/-- Closes a group and restores the definitions that the group changed. At top level, it gives
an error. -/
def endGroup (ns : Namespace) : Except KError Namespace :=
  if ns.undefStack.isEmpty then
    throw (.parse ("Unbalanced namespace destruction: attempt to pop global " ++
      "namespace; please report this as a bug") .absent)
  else return ns.closeGroup

/-- Closes all open groups. -/
def endGroups (ns : Namespace) : Namespace :=
  ns.undefStack.foldr (init := { ns with undefStack := #[] }) fun undefs acc =>
    { acc with current := undefs.fold (init := acc.current) fun cur k v =>
        match v with
        | none => cur.erase k
        | some d => cur.insert k d }

/-- Sets a definition (or, with `none`, deletes it), locally or globally (KaTeX's
`Namespace.set`). -/
def set (ns : Namespace) (name : String) (value : Option MacroDef) (global : Bool := false) :
    Namespace :=
  let stack :=
    if global then
      let st := ns.undefStack.map (·.erase name)
      if st.isEmpty then st else st.modify (st.size - 1) (·.insert name value)
    else
      match ns.undefStack.back? with
      | some top =>
        if top.contains name then ns.undefStack
        else ns.undefStack.modify (ns.undefStack.size - 1) (·.insert name ns.current[name]?)
      | none => ns.undefStack
  let cur := match value with
    | none => ns.current.erase name
    | some v => ns.current.insert name v
  { current := cur, undefStack := stack }

end Namespace

/-- The shared state of the expander and the parser during the parse of one formula. -/
structure State where
  /-- The options. -/
  settings : Settings
  /-- The lexer of the formula. -/
  lexer : Lexer
  /-- The next free source id. Each macro body that is lexed gets one. -/
  nextSrcId : Nat := 1
  /-- Tokens pushed back or produced by expansion, with the top at the end. -/
  stack : Array Token := #[]
  /-- The macro definitions. -/
  macros : Namespace := {}
  /-- The number of expansions so far, compared with `Settings.maxExpand`. -/
  expansionCount : Nat := 0
  /-- The number of tokens that the expansions produced so far, compared with
  `Settings.maxTokens`. -/
  tokenCount : Nat := 0
  /-- The number of tokens read as arguments so far, compared with `argumentReadFactor` times
  `Settings.maxTokens`. -/
  argumentCount : Nat := 0
  /-- The nesting depth of the groups that the parser reads now, compared with
  `Settings.maxNesting`. -/
  depth : Nat := 0
  /-- The current mode. -/
  mode : Mode := .math
  /-- The nesting depth of `\left`, for `\middle`. -/
  leftrightDepth : Nat := 0
  /-- The lookahead token of the parser. -/
  nextToken : Option Token := none
  /-- The location of the last token that the parser consumed, spaces excepted
  (`Settings.nodeRanges`). -/
  lastLoc : OLoc := .absent
  /-- The strict-mode warnings raised so far. -/
  warnings : Array Warning := #[]
  deriving Inhabited

/-- The monad of the expander and the parser. -/
abbrev M := EStateM KError State

/-- Raises a `ParseError` with no location. -/
def perr {α : Type} (msg : String) : M α := throw (.parse msg .absent)

/-- Raises a `ParseError` at a token. -/
def perrAt {α : Type} (msg : String) (tok : Token) : M α := throw (.parse msg tok.loc)

/-- Raises a `ParseError` at a location. -/
def perrLoc {α : Type} (msg : String) (loc : OLoc) : M α := throw (.parse msg loc)

/-- Raises an error that KaTeX raises as a plain JavaScript `Error`. -/
def ierr {α : Type} (msg : String) : M α := throw (.internal "Error" msg)

/-- Runs an `Except` computation in `M`. -/
def liftE {α : Type} (x : Except KError α) : M α :=
  match x with
  | .ok a => pure a
  | .error e => throw e

/-- KaTeX's `handleStrict` with `report: true`, at `loc`. -/
def reportStrict (code msg : String) (loc : OLoc := .absent) : M Unit := do
  let w ← liftE (strictReport (← get).settings.strict code msg loc)
  if let some w := w then modify fun s => { s with warnings := s.warnings.push w }

/-- KaTeX's `handleStrict` with `report: false`: `true` if the parser applies the strict
behavior of LaTeX. This occurs only under `error`. Under `warn`, the function records a warning
and gives `false`. -/
def useStrictBehavior (code msg : String) : M Bool := do
  match (← get).settings.strict with
  | .error => return true
  | .ignore => return false
  | .warn =>
    let w := "LaTeX-incompatible input and strict mode is set to 'warn': " ++ s!"{msg} [{code}]"
    modify fun s => { s with warnings := s.warnings.push w }
    return false

/-- Updates the macro namespace. -/
def modifyMacros (f : Namespace → Namespace) : M Unit :=
  modify fun s => { s with macros := f s.macros }

/-- Sets a macro (KaTeX's `macros.set`). -/
def setMacro (name : String) (value : Option MacroDef) (global : Bool := false) : M Unit :=
  modifyMacros (·.set name value global)

/-- The current definition of a macro. -/
def getMacro (name : String) : M (Option MacroDef) := return (← get).macros.get name

/-- Opens a macro group. -/
def beginGroup : M Unit := modifyMacros Namespace.beginGroup

/-- Closes a macro group. The function changes the namespace of the state in place and never
copies it out. Thus the close of a group costs the same at each depth. -/
def endGroup : M Unit := do
  if (← get).macros.undefStack.isEmpty then
    let _ ← liftE (← get).macros.endGroup
  else modifyMacros Namespace.closeGroup

/-- Closes all macro groups. -/
def endGroups : M Unit := modifyMacros Namespace.endGroups

/-- A new source for a macro body or for other text that is lexed separately. -/
def freshSource (text : String) : M Source := do
  let s ← get
  set { s with nextSrcId := s.nextSrcId + 1 }
  return ⟨s.nextSrcId, text⟩

end LeAnTeX
