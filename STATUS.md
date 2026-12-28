# Status

What LeAnTeX does today, and what comes next.

## State

- Parser (done): 11,885 of the 11,885 representable corpus cases (of 11,886 recorded; one holds
  a lone surrogate, which a Lean string cannot) match KaTeX 0.19.1's recorded answers (trees,
  errors, and the warnings of both).
- Layout (done, `docs/layout.md`): every parse node type KaTeX builds is laid out, arrays and
  environments (`Layout/Builders/Array.lean`), `{CD}`, enclosures, extensible arrows and
  horizontal braces (`Layout/Builders/Enclose.lean`) included.
- Layout parity (`parity/LAYOUT.md`): 10,855 of 11,885 cases agree with KaTeX within the
  tolerances of `docs/layout.md` (texts and classes exact; numbers within 1e-4 em, CSS lengths
  within one unit of KaTeX's rounding, SVG data within one SVG unit), 0 differ, none out of
  scope, 1,030 rejected by both with KaTeX's error and warnings. Largest deviation 1.3e-5 em.
- Display list (`Layout/Display.lean`, `docs/display-list.md`): glyphs, rules (dashed rules as
  runs of dashes, box borders and backgrounds), paths (strokes of `\cancel` as outlines),
  regions, parts, lines; mirrored ranges for `\reflectbox`; `DisplayOptions` (line width for
  display mode: centring and the tag at the end of the line; first equation number); equation
  numbers written out; `DisplayOptions.fallbackAdvance` takes a back end's advances for
  characters a face does not have (the font that draws them in their place), as a browser lays
  them out. Placement trees (`Placed`) instead of copying items at every level.
  `lake test` checks invariants on every formula, and features (`LeAnTeXTest/DisplayChecks.lean`).
- Display list against Chromium (`tools/check-display.mjs`; not part of `lake test`, it needs
  KaTeX's built distribution and a headless browser; the figures are its last run's, over
  11,100 formulas of the corpora as they then were, 49,234 glyphs, 719 rules, 648 SVG images):
  no count, face or character differs; glyph x within 0.0049 em (99 % within 0.0003), baseline
  within 0.0002 em, rules and SVG viewports within 0.01 em (one-pixel least width of array
  rules, pixel rounding of borders).
- Settings: KaTeX's `maxSize` (`Settings.maxSize`, in em; `none` by default, as KaTeX's
  `Infinity`): every size a formula writes is cut to it in `calculateSize`, as in KaTeX. LeAnTeX's
  own `maxTokens` (20000 by default, `defaultMaxTokens`; KaTeX has no such limit) bounds the
  tokens all macro expansions produce together and, fifty times over, the tokens read as
  arguments (an argument inside others is read once per level); `maxNesting` (1000 by
  default) bounds the nesting of groups, arguments, environments and the accents on one letter,
  and with it the parser's recursion. Past either, an error. These budget the expansion and the
  nesting; they are not a bound on the cost of every later stage (`docs/text.md`, *Bounds*).
- Box tree JSON (`Layout/BoxJson.lean`): total, by well-founded recursion. `partial` remains in
  the parse stage, `Json.lean`, `Parse/NodeJson.lean` and `TeXMath/Front.lean` (`docs/layout.md`,
  *Termination*).
- Speed, 10 × 10 matrix (`lake exe leantex-test --bench-matrix`), in processor cycles on one
  core of an Apple M2 Ultra: parse 2.4 M cycles, parse + layout 4.7 M, display list 3.6 M;
  about 0.7 ms, 1.3 ms and 1.0 ms at 3.5 GHz. The budget of 1 ms for laying out this formula is
  met by the layout alone (about 0.6 ms) but not with parsing included. The figures are one
  measurement on a machine that was busy with other work.
- Notices: every module derived from KaTeX names its sources under *References* and has a row
  in `THIRD-PARTY.md`; `LICENSE-KaTeX` holds KaTeX's MIT notice; the font-advance table states
  the fonts' SIL Open Font License 1.1 (Reserved Font Names `KaTeX_*`).
- Text-mode reference (`docs/text-reference.md`): `tools/tex-reference.sh` records LuaLaTeX's
  answers for 174 paragraphs (item lists, breaks, line glue and shifts, demerits), 1,691 words
  (hyphenation points) and 80 boxes into `fixtures/text/`; `lake test` keeps them coherent.
- Text mode (`LeAnTeX/Text*`, `docs/text.md`): Liang hyphenation with plain TeX's patterns,
  TeX's line breaker, a LaTeX front end (paragraphs, spacing, fonts and sizes, boxes, formulas
  through the math layout, macros) and the lines as a display list. Against LuaLaTeX: all 2,686
  hyphenation points of the 1,691 words; for all 174 paragraphs the breaks, total demerits, line
  lengths, natural widths and glue settings from TeX's item lists; and the front end gives TeX's
  item lists, lines and paragraph boxes from the corpus source. Theorems: legal and increasing
  breaks and at most the budgeted steps (checked by the line breaker on its result, so true by
  construction), the lines'
  nodes are the input's without the dropped ones, hyphen minima, the badness bound. `lake exe leantex-typeset` with goldens in `fixtures/typeset/`.
- OpenType reader (`LeAnTeX/OpenType*`, `docs/opentype.md`): every table listed there; outlines
  as `LeAnTeX.Path Int` and as display-list path items. Checked against fontTools on every glyph
  of fifteen Latin Modern fonts (when TeX Live is installed) and two committed test fonts, against
  TeX's 80 recorded boxes (glyphs, ligatures, widths, kerns), and by 1,200 mutated fonts per
  run.
- Fonts (`fonts/`, `fonts/README.md`): the 29 files of New Computer Modern 8.1.1 under the GUST
  Font License, unmodified, with the package's `README` and `License.txt` and a manifest of sizes,
  SHA-256 and licences that `lake test` checks; the files under the GPL (`NewCM10-Regular`,
  Uncial, Devanagari) are not in the repository. The text layer chooses them as the package's
  `fontspec` files do (Book weight, 8-point designs up to 8 points, slant and small capitals),
  and with them gives LuaLaTeX's lists, lines and boxes for all 174 paragraphs
  (`fixtures/text/paragraphs-ncm.jsonl`). The reader takes a font's PANOSE proportion for
  monospace, as luaotfload does, and the `MATH` table's size variants.
- Built-in fonts (`LeAnTeXFonts/`, `LeAnTeX/Fonts/`, `docs/design/pure-fonts-and-parts.md`): one
  module for each of the 29 font files, with the bytes as a Base64 string that the build writes
  (`leantex-embed`) after it compares the file with the manifest, on each change of a font file
  or of the manifest; the SHA-256 of the manifest is in the source of each module, and the
  bytes are checked against it when they are first read (a changed text gives an error, never
  fonts). `Fonts.builtin` (six files) and the sets `builtinSmall`, `builtinFigure`,
  `builtinSans`, `builtinMono`, `builtinFull`; the loaders that read files call the same pure
  function (`Fonts.ofBytes`). The library is precompiled, and glyph boxes are found when they
  are used: the default set is ready in 195 ms compiled. `LeAnTeX.Fonts.notice` and the
  license texts for a program that is given to others (`docs/font-licence-summary.md`).
- Labels and pieces (`LeAnTeX/Backend/Label.lean`, `Pieces.lean`, `SvgPath.lean`): `typesetLabel`
  gives the box of a label in sp and its display list, at its natural width or in a paragraph of a
  given width; `typesetMath` sets a formula without `$`; `Label.pieces` gives glyphs and groups
  that follow the source (each symbol a leaf, a number a group) with ids of three kinds (tag from
  `\htmlId`, source text with its number, tree position), boxes and outlines in sp, lookups and the
  matching of two labels. Checked by `lake test` (`LeAnTeXTest/PureChecks.lean`): files and
  built-in fonts give the same result on 2,674 labels (2,329 set, the others errors with both), and
  the invariants of the pieces hold on each that is set and on 400 generated formulas. Not proved.
- Back ends (`LeAnTeX/Backend*`, `docs/back-ends.md`): SVG with glyphs as outlines defined once,
  HTML with text runs at TeX's positions in the web fonts and formulas as inline SVG;
  `leantex-render`; `examples/` (three samples as source, SVG and HTML) checked byte for byte;
  named checks (`LeAnTeXTest/BackendChecks.lean`); the MathML's math style against the layout's for
  67 formulas inline and in display mode, and no nested `mstyle` (known MathML limits:
  `\html@mathml` writes its MathML branch, `\underbrace{…}_{…}^{…}` keeps both notes);
  `leantex-render`'s output folder (`LeAnTeXTest/ExportChecks.lean`: stale pages, only the pages
  that the earlier export's record lists, failures at each step, locks, links, font URLs after a
  move and under a subpath, license files, no local path); the escaping function (no `<`, `>`, `"`
  or `'`; each `&` starts an entity; decoding gives the input back) and the glyph references
  proved, and the writers' use of it tested. Against LuaLaTeX's rendering
  (`tools/tex-render-compare.sh`, not part of `lake test`): text within 9.4 levels on average,
  89.7 % of pixels within 32 levels; formulas within one to three pixels at 4 pixels to the point.
- Gates: `lake build --wfail` and `lake test` pass.

- Documents (`LeAnTeX/Doc*`, `docs/documents.md`): `\documentclass{article}` with its size and
  paper options; vertical lists with TeX's interline glue and penalties, TeX's page builder with
  insertions, LaTeX's output routine (footnotes, top, bottom, here and page floats, deferral,
  `\clearpage`), headings, the table of contents, counters, labels and references resolved in
  repeated passes inside the engine, lists, quotations, centring, verbatim, theorems and
  proofs, equations with amsmath's `\tag`, amsmath's alignments row by row, accents, rules,
  lengths, the title and abstract, `tabular`, `\includegraphics` of PNG and SVG,
  colors, `\part` and `\appendix`, `\numberwithin`, `eqnarray`, `\url` and `\href` as text,
  bibliographies (`thebibliography`, `\bibitem`, `\cite`). Against LuaLaTeX
  (`tools/doc-reference.sh`, `parity/DOC.md`), line by line to the sp: the 149 reference and
  regression documents agree on 5,503 of 5,503 lines. All ten fresh documents agree on
  398 of 398 lines. The two held-out sets are also regression tests. The first matches on
  18 of 20 documents and 466 of 469 lines (195 by position alone). The second matches on
  10 of 10 documents and 400 of 400 lines (170 by position alone). The tests check lines
  with formulas by position alone, including four that use the KaTeX-compatible fallback.
  Separate checks locate all 13 page breaks in these two sets by source offset. See
  `docs/documents.md` for the controls and remaining differences.
  List parameters probed against LuaLaTeX at every level for three sizes
  (`tools/list-params.sh`). Paged SVG and HTML (`leantex-render --document`),
  `examples/article/`. Theorems: the pages' boxes have the sizes of the vertical list's boxes
  in order, and the pages have every footnote's boxes and every float one time (checked by the page
  builder on its result, so true by construction), counters, references, image paths. 300 random
  documents, paged and continuous, have each marked word of their source one time. 954 mutated documents
  end in pages or an error.
- TeX-rule math layout (`LeAnTeX/TeXMath*`, `docs/math-boxes.md`): a TFM reader in pure Lean
  (checked as TeX checks a file, scaled as TeX scales it, fuzzed), TeX's Appendix G with TeX's
  rounding and LuaTeX's six differences, LaTeX's math codes recorded from LuaLaTeX, the
  commands built as LaTeX and amsmath build them, LaTeX's font setup for every size. The
  metric files are read at run time from a TeX installation (none is committed); without one
  formulas fall back to the KaTeX-compatible layout (and `lake test` skips the box checks and
  the baselined documents with formulas, with a note). Against LuaLaTeX (`parity/MATHBOX.md`):
  all 13,338 formula boxes it builds are TeX's to the sp, with TeX's characters and rules at TeX's
  places; the other 444
  recorded boxes are of formulas it refuses (4 of those are TeX's as the KaTeX-compatible layout sets them:
  13,342 of 13,782 in all); `lake test` fails if a box that was TeX's no longer is, or if a box has
  another character than TeX's. Inline
  formulas break after relations and binary operations as in TeX; glyphs drawn with New Computer
  Modern Math at TeX's positions.
  Theorems: the style transitions, where the spacing table has its unconditional thin space
  and where it has none, the script-style rule of the inter-atom glue, `hpack` containing its
  children.

## Next

1. The constructs the TeX-rule layout refuses (`docs/math-boxes.md`): `\over` and its
   relatives (the parser's tree would have to keep them apart), arrays with rules and script
   cells, extensible arrows and braces, `\boldsymbol`, `\notin`; amsmath's
   `split`.
2. Combining marks with font anchors (`docs/documents.md`).
3. Speed: the parser's macro and symbol lookups dominate parsing; in the display list, class
   tests (`Box.hasClass`) and style lookups.

## Choices made

1. Dashed rules use LeAnTeX's own dash pattern (dashes three times the thickness, gaps at least
   twice); browsers each have theirs.
2. Lengths are TeX scaled points (2⁻¹⁶ pt = 1/655360 em); the display list advances glyphs by
   the fonts' own widths.
3. The layout fixtures (`fixtures/layout/`), the text fixtures (`fixtures/text/`) and the
   fontTools references (`fixtures/font/`) are committed, so that `lake test` needs neither KaTeX
   nor TeX; the Latin Modern fonts are not (the tests read them from TeX Live when present).
4. Contour starts of TrueType glyphs follow fontTools (the first on-curve point).

## Reference tools

- KaTeX 0.19.1 source: a checkout of tag `v0.19.1` (the generators take its path, default
  `$KATEX_SOURCE` or `.cache/katex-0.19.1`, which git ignores).
- Reference renderer: a built `katex.min.js` 0.19.1 (with `katex.min.css` and `fonts/` for the
  browser tools), passed to `tools/record.mjs`, `tools/check-display.mjs`,
  `tools/gen-advances.mjs`; Playwright from `$PLAYWRIGHT_MODULE`.
- Browser check: `lake exe leantex-display CORPUS… > dump.jsonl`, then
  `node tools/check-display.mjs KATEX_DIST dump.jsonl` (`--detail ID` for one case).
