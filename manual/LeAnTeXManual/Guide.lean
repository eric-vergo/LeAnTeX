/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta
import LeAnTeXManual.Guide.Math
import LeAnTeXManual.Guide.Text
import LeAnTeXManual.Guide.Documents
import LeAnTeXManual.Guide.Fonts
import LeAnTeXManual.Guide.Labels
import LeAnTeXManual.Guide.BackEnds
import LeAnTeXManual.Guide.Macros
import LeAnTeXManual.Guide.Untrusted

open Verso.Genre Manual
open LeAnTeXManual

#doc (Manual) "Guide" =>
%%%
tag := "guide"
%%%

This part has one chapter for each part of the library. Each chapter tells the purpose of the
part and how to call it. It shows samples that the library typeset when the manual was built.
It quotes the documents of the repository for the exact lists of supported and unsupported
features.

{include 1 LeAnTeXManual.Guide.Math}

{include 1 LeAnTeXManual.Guide.Text}

{include 1 LeAnTeXManual.Guide.Documents}

{include 1 LeAnTeXManual.Guide.Fonts}

{include 1 LeAnTeXManual.Guide.Labels}

{include 1 LeAnTeXManual.Guide.BackEnds}

{include 1 LeAnTeXManual.Guide.Macros}

{include 1 LeAnTeXManual.Guide.Untrusted}
