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
environment. Each row names the source module and lists its declaration lines in order.
-/

open Lean LeAnTeXManual

run_cmd Lean.Elab.Command.liftTermElabM do
  let mut text := LeAnTeXManualInputs.revision ++ "\n"
  for mod in libraryModules (← getEnv) do
    let lines := (← publicDecls mod).map fun (_, line) => toString line
    text := text ++ "\t".intercalate (modulePath mod :: lines.toList) ++ "\n"
  IO.FS.writeFile ".lake/build/manual-inputs/api-links.tsv" text
