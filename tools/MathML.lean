/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX

/-! # Formulas for the browser accessibility check -/

/-- Write one MathML tree per formula, first inline if possible, then in display mode. -/
def main (args : List String) : IO Unit := do
  for src in args do
    for displayMode in [false, true] do
      let cfg : LeAnTeX.Settings := { displayMode }
      if let .error _ := (LeAnTeX.layout src cfg).result then
        if displayMode then throw (IO.userError s!"layout failed for {src}")
        continue
      let .ok m := LeAnTeX.Backend.mathML src cfg | throw (IO.userError s!"no MathML for {src}")
      IO.println m
