/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeXManual.ApiMeta
import LeAnTeX

/-!
# Expected API source links

Run `lake env lean SourceInventory.lean` in the manual package after the release build.
The release check compares the generated pages to the declaration ranges from the Lean
environment. Each module and its SHA-256 precede the names and ranges of its declarations.
-/

open Lean LeAnTeXManual

run_cmd Lean.Elab.Command.liftTermElabM do
  IO.FS.writeFile ".lake/build/manual-inputs/api-links.tsv" (← sourceInventory)
