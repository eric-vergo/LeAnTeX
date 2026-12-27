/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Doc.VList
import LeAnTeX.Doc.Color
import LeAnTeX.Doc.PageBuilder
import LeAnTeX.Doc.State
import LeAnTeX.Doc.Class
import LeAnTeX.Doc.Counters
import LeAnTeX.Doc.Lists
import LeAnTeX.Doc.Tables
import LeAnTeX.Doc.Blocks
import LeAnTeX.Doc.Graphics
import LeAnTeX.Doc.Commands
import LeAnTeX.Doc.Environments
import LeAnTeX.Doc.Output
import LeAnTeX.Doc.Front
import LeAnTeX.Doc.Proofs

/-!
# The document layer

This layer changes LaTeX documents (the `article` class) into pages. It contains:

* vertical lists
* TeX's page builder
* LaTeX's output routine
* structure, counters, references and environments.

The design is in `docs/documents.md`.
-/
