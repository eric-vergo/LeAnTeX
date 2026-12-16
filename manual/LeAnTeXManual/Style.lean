/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/

/-!
# The manual's stylesheet

The rules for the manual's own elements (`LeAnTeXManual.Meta`): samples on a white sheet (the
pictures are black on transparent, as TeX's output is black on paper), quoted sections of the
repository's documents in a frame that names the file, their tables (the heading cells with
their own dark text on their light ground, so that they read in a dark theme too), the licence
texts and the footer; inline code in prose and tables may break anywhere, so that a long path
does not widen a narrow screen.
-/

namespace LeAnTeXManual

/-- The stylesheet `Main.lean` adds to every page. -/
def css : String := r#"
.ltx-sample { margin: 1.25em 0; }
.ltx-sample .ltx-paper {
  color: #1f2328; background: #fff; border: 1px solid #d0d0d0; border-radius: 4px; padding: 0.75em;
  display: flex; flex-wrap: wrap; gap: 1em; align-items: flex-start; overflow-x: auto;
}
.ltx-sample.ltx-pages .ltx-paper { background: #ececec; }
.ltx-sample.ltx-pages .ltx-picture { background: #fff; box-shadow: 0 1px 3px rgba(0,0,0,.25);
  max-width: min(100%, 460px); height: auto; }
.ltx-picture { max-width: 100%; height: auto; }
.ltx-sample figcaption { font-size: 0.9em; color: var(--verso-muted-color); margin-top: 0.4em; }
.ltx-frame { width: 100%; border: 1px solid #d0d0d0; border-radius: 4px; background: #fff; }
.ltx-quote { border-left: 3px solid #b8c4d6; padding: 0.2em 0 0.2em 1em; margin: 1.25em 0; }
.ltx-quote-source { font-size: 0.85em; color: var(--verso-muted-color); margin-bottom: 0.5em; }
.ltx-font-sets, .ltx-font-scroll { display: contents; }
.ltx-font-cue { display: none; }
@media screen {
  @container main (max-width: 42rem) {
    .ltx-font-sets { display: block; }
    .ltx-font-cue { display: block; color: var(--verso-muted-color);
      font: 0.9em var(--verso-text-font-family); }
    .ltx-font-scroll { display: block; overflow-x: auto; margin-block: 0.5em 1em; }
    .ltx-font-scroll:focus-visible { outline: 2px solid var(--verso-link-color);
      outline-offset: 2px; }
    .ltx-font-scroll table { min-width: 43rem; }
    .ltx-font-scroll th p { overflow-wrap: normal; }
    .ltx-font-scroll th:nth-child(3) { min-width: 12em; }
    .ltx-font-scroll th:last-child { min-width: 6em; }
    .ltx-font-scroll td code, .ltx-font-scroll td:last-child p { white-space: nowrap; }
  }
}
.ltx-table-wrap { overflow-x: auto; }
.ltx-quote-table { border-collapse: collapse; font-size: 0.9em; }
.ltx-quote-table th, .ltx-quote-table td { border: 1px solid #ccc; padding: 0.3em 0.5em;
  vertical-align: top; text-align: left; }
.ltx-quote-table th { background: #f2f4f7; color: #1f2328; }
p code, li code, td code, .ltx-src code, .ltx-licence summary code { overflow-wrap: anywhere; }
.ltx-quote-code, .ltx-licence pre { overflow-x: auto; font-size: 0.85em; }
.ltx-licence { margin: 0.75em 0; }
.ltx-licence summary { cursor: pointer; }
.ltx-licence pre { white-space: pre-wrap; overflow-wrap: anywhere; padding: 0.75em;
  background: #f7f7f7; color: #1f2328; }
.ltx-footer { font-size: 0.85em; color: var(--verso-muted-color); margin: 3em 0 1em; }
.ltx-revision { overflow-wrap: anywhere; }
.ltx-run { font-size: 0.85em; }
@media print {
  .ltx-quote-code, .ltx-licence pre { white-space: pre-wrap; overflow-wrap: anywhere; }
  .ltx-quote-code, .ltx-licence pre, .ltx-table-wrap, .ltx-sample .ltx-paper { overflow: visible; }
  .ltx-quote-table { overflow-wrap: anywhere; }
  .ltx-picture { break-inside: avoid; }
}
"#

end LeAnTeXManual
