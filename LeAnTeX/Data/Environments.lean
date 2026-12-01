/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Spec

/-!
# KaTeX's environment table

Each environment that KaTeX 0.19.1 defines (`defineEnvironment`), with its argument count and the
key of its handler. The key is the first name of its definition. `tools/gen-tables.mjs` generates
this file from KaTeX 0.19.1. Do not edit it by hand.

## References

* KaTeX (MIT license, see `LICENSE-KaTeX`): <https://github.com/KaTeX/KaTeX>.
-/

namespace LeAnTeX.Data

/-- KaTeX's environments, by name. -/
def environmentList : Array (String × EnvSpec) := #[
  ("array", { type := "array", numArgs := 1, handler := "array" }),
  ("darray", { type := "array", numArgs := 1, handler := "array" }),
  ("matrix", { type := "array", numArgs := 0, handler := "matrix" }),
  ("pmatrix", { type := "array", numArgs := 0, handler := "matrix" }),
  ("bmatrix", { type := "array", numArgs := 0, handler := "matrix" }),
  ("Bmatrix", { type := "array", numArgs := 0, handler := "matrix" }),
  ("vmatrix", { type := "array", numArgs := 0, handler := "matrix" }),
  ("Vmatrix", { type := "array", numArgs := 0, handler := "matrix" }),
  ("matrix*", { type := "array", numArgs := 0, handler := "matrix" }),
  ("pmatrix*", { type := "array", numArgs := 0, handler := "matrix" }),
  ("bmatrix*", { type := "array", numArgs := 0, handler := "matrix" }),
  ("Bmatrix*", { type := "array", numArgs := 0, handler := "matrix" }),
  ("vmatrix*", { type := "array", numArgs := 0, handler := "matrix" }),
  ("Vmatrix*", { type := "array", numArgs := 0, handler := "matrix" }),
  ("smallmatrix", { type := "array", numArgs := 0, handler := "smallmatrix" }),
  ("subarray", { type := "array", numArgs := 1, handler := "subarray" }),
  ("cases", { type := "array", numArgs := 0, handler := "cases" }),
  ("dcases", { type := "array", numArgs := 0, handler := "cases" }),
  ("rcases", { type := "array", numArgs := 0, handler := "cases" }),
  ("drcases", { type := "array", numArgs := 0, handler := "cases" }),
  ("align", { type := "array", numArgs := 0, handler := "align" }),
  ("align*", { type := "array", numArgs := 0, handler := "align" }),
  ("aligned", { type := "array", numArgs := 0, handler := "align" }),
  ("split", { type := "array", numArgs := 0, handler := "align" }),
  ("gathered", { type := "array", numArgs := 0, handler := "gathered" }),
  ("gather", { type := "array", numArgs := 0, handler := "gathered" }),
  ("gather*", { type := "array", numArgs := 0, handler := "gathered" }),
  ("alignat", { type := "array", numArgs := 1, handler := "alignat" }),
  ("alignat*", { type := "array", numArgs := 1, handler := "alignat" }),
  ("alignedat", { type := "array", numArgs := 1, handler := "alignat" }),
  ("equation", { type := "array", numArgs := 0, handler := "equation" }),
  ("equation*", { type := "array", numArgs := 0, handler := "equation" }),
  ("CD", { type := "array", numArgs := 0, handler := "CD" })
]

end LeAnTeX.Data
