# Documents against LuaLaTeX

Written by `lake exe leantex-test --update-doc` (`LeAnTeXTest/DocChecks.lean`). A document agrees when its pages, every line's position (to the sp) and text, its labels, its table of contents and its counter steps are LuaLaTeX's, with these exemptions, counted in the table: a line with a formula is compared by position only (our text of it is its source, LuaLaTeX's the glyphs of the math fonts); a private-use character of either text is replaced by what the fonts' own ligature and small-capital tables say it stands for, and one they do not know matches one character (counted in the driver's line); the bibliography's keys are not compared (the recorder reads `\newlabel` only); the counter steps are compared for the sectioning, equation, float, footnote and list counters; the contents (levels 1 to 3: number, title, page) only in documents that print them. Each held-out page break is checked separately by a source probe in `parity/doc-breaks.txt`. The table also reports a weaker measure of page breaks, matched by line text in input order (lines with the same text by the longest common subsequence; between two such lines, our lines with a formula with LuaLaTeX's other lines, in order, when there are as many of each). A break is confirmed by text when the first lines of the next pages are matched by a text that occurs once on the two pages beside the break in each output; matched by count when they are paired by number only; undetermined when the match rests on a repeated text. The place of the line on the page is not compared in this measure. All four sets are used in regression tests. The fresh and both held-out sets were written without reading this library. See `docs/documents.md` for the measurement limits and the outstanding differences.

| Set | Documents agreeing | Lines at the same place | Of them with a formula (position only) | Within 1 pt | Page breaks confirmed by line text | Matched by count | Undetermined |
|---|---|---|---|---|---|---|---|
| reference documents (tuned on) | 153 / 153 | 5749 / 5749 | 439 | 5749 | 77 / 122 | 0 | 45 |
| fresh documents (written blind) | 10 / 10 | 398 / 398 | 74 | 398 | 8 / 10 | 1 | 1 |
| first held-out set (written blind) | 18 / 20 | 466 / 469 | 195 | 467 | 3 / 3 | 0 | 0 |
| second held-out set (written blind) | 10 / 10 | 400 / 400 | 170 | 400 | 5 / 10 | 3 | 2 |

Formulas the TeX-rule layout refused although the metric files were there, set by the KaTeX-compatible layout instead: 4 (line-ends-amsmath@720, held-13@983, held-20@624, blind-06@1780).

| Feature | Documents agreeing | Lines at the same place | Of them with a formula (position only) | Within 1 pt | Page breaks confirmed by line text | Matched by count | Undetermined |
|---|---|---|---|---|---|---|---|
| structure | 26 / 26 | 580 / 580 | 10 | 580 | 10 / 12 | 0 | 2 |
| environments | 30 / 30 | 922 / 922 | 367 | 922 | 2 / 10 | 0 | 8 |
| combined | 25 / 25 | 473 / 473 | 46 | 473 | 4 / 4 | 0 | 0 |
| bibliographies | 4 / 4 | 77 / 77 | 0 | 77 | 1 / 1 | 0 | 0 |
| colors, images, links and operators | 5 / 5 | 24 / 24 | 8 | 24 | 0 / 0 | 0 | 0 |
| lists | 6 / 6 | 57 / 57 | 1 | 57 | 0 / 0 | 0 | 0 |
| floats | 26 / 26 | 2158 / 2158 | 7 | 2158 | 31 / 56 | 0 | 25 |
| footnotes | 12 / 12 | 841 / 841 | 0 | 841 | 4 / 11 | 0 | 7 |
| fresh (written without reading LeAnTeX) | 10 / 10 | 398 / 398 | 74 | 398 | 8 / 10 | 1 | 1 |
| page breaking | 14 / 14 | 540 / 540 | 0 | 540 | 25 / 28 | 0 | 3 |
| tables | 5 / 5 | 77 / 77 | 0 | 77 | 0 / 0 | 0 | 0 |

## Per document

| Document | Agrees | Lines same | First difference |
|---|---|---|---|
| abstract | yes | 15 / 15 |  |
| accents | yes | 3 / 3 |  |
| align | yes | 15 / 15 |  |
| align-alignat | yes | 29 / 29 |  |
| align-flalign | yes | 40 / 40 |  |
| align-intertext | yes | 28 / 28 |  |
| align-pairs | yes | 23 / 23 |  |
| align-rows | yes | 23 / 23 |  |
| align-tight | yes | 31 / 31 |  |
| appendix | yes | 8 / 8 |  |
| article | yes | 52 / 52 |  |
| bib-labels | yes | 13 / 13 |  |
| bib-long | yes | 40 / 40 |  |
| bib-numbered | yes | 16 / 16 |  |
| bib-space | yes | 8 / 8 |  |
| center | yes | 7 / 7 |  |
| color | yes | 8 / 8 |  |
| comment | yes | 4 / 4 |  |
| counters | yes | 4 / 4 |  |
| description | yes | 5 / 5 |  |
| description-label | yes | 7 / 7 |  |
| description-long | yes | 12 / 12 |  |
| display-starts | yes | 21 / 21 |  |
| display-wide | yes | 81 / 81 |  |
| display-wide-amsmath | yes | 91 / 91 |  |
| display-wide-pages | yes | 289 / 289 |  |
| display-wide-rows | yes | 59 / 59 |  |
| emph | yes | 3 / 3 |  |
| enumerate | yes | 8 / 8 |  |
| env-item-space | yes | 9 / 9 |  |
| eqnarray | yes | 28 / 28 |  |
| equation | yes | 13 / 13 |  |
| float-after-heading | yes | 36 / 36 |  |
| float-bottom | yes | 14 / 14 |  |
| float-clearpage-bottom | yes | 131 / 131 |  |
| float-clearpage-default | yes | 142 / 142 |  |
| float-clearpage-depth | yes | 199 / 199 |  |
| float-clearpage-here | yes | 151 / 151 |  |
| float-default | yes | 50 / 50 |  |
| float-deferred | yes | 5 / 5 |  |
| float-exact-break | yes | 28 / 28 |  |
| float-exact-footnote | yes | 185 / 185 |  |
| float-exact-start | yes | 5 / 5 |  |
| float-exact-text | yes | 28 / 28 |  |
| float-footnote-parameters | yes | 26 / 26 |  |
| float-force | yes | 156 / 156 |  |
| float-here | yes | 17 / 17 |  |
| float-here-vertical | yes | 8 / 8 |  |
| float-list-mixed | yes | 222 / 222 |  |
| float-list-parskip | yes | 125 / 125 |  |
| float-overfull-deferred | yes | 217 / 217 |  |
| float-overfull-here | yes | 156 / 156 |  |
| float-page | yes | 19 / 19 |  |
| float-pagedepth | yes | 8 / 8 |  |
| float-paragraph-end | yes | 26 / 26 |  |
| float-too-tall | yes | 70 / 70 |  |
| float-top | yes | 15 / 15 |  |
| float-types | yes | 119 / 119 |  |
| flush-declarations | yes | 11 / 11 |  |
| footnote-clearpage | yes | 94 / 94 |  |
| footnote-club | yes | 8 / 8 |  |
| footnote-end-float | yes | 110 / 110 |  |
| footnote-end-float-here | yes | 102 / 102 |  |
| footnote-end-float-top | yes | 102 / 102 |  |
| footnote-end-long | yes | 125 / 125 |  |
| footnote-end-rest | yes | 75 / 75 |  |
| footnote-mark-width | yes | 13 / 13 |  |
| footnotes | yes | 14 / 14 |  |
| footnotes-number | yes | 7 / 7 |  |
| footnotes-pages | yes | 67 / 67 |  |
| footnotes-split | yes | 124 / 124 |  |
| fresh-01 | yes | 43 / 43 |  |
| fresh-02 | yes | 37 / 37 |  |
| fresh-03 | yes | 43 / 43 |  |
| fresh-04 | yes | 40 / 40 |  |
| fresh-05 | yes | 32 / 32 |  |
| fresh-06 | yes | 44 / 44 |  |
| fresh-07 | yes | 46 / 46 |  |
| fresh-08 | yes | 37 / 37 |  |
| fresh-09 | yes | 34 / 34 |  |
| fresh-10 | yes | 42 / 42 |  |
| heading-run-in-break | yes | 12 / 12 |  |
| hyphen-hard | yes | 23 / 23 |  |
| hyphen-strut | yes | 6 / 6 |  |
| image-aspect | yes | 3 / 3 |  |
| image-scale | yes | 3 / 3 |  |
| inline-limits | yes | 9 / 9 |  |
| intertext-strut | yes | 24 / 24 |  |
| item-nested | yes | 15 / 15 |  |
| itemize | yes | 10 / 10 |  |
| label-heading | yes | 5 / 5 |  |
| lengths | yes | 18 / 18 |  |
| line-ends | yes | 17 / 17 |  |
| line-ends-amsmath | yes | 18 / 18 |  |
| linebreak | yes | 18 / 18 |  |
| lists-deep | yes | 24 / 24 |  |
| lists-mixed | yes | 26 / 26 |  |
| lists-sizes | yes | 13 / 13 |  |
| math-12pt | yes | 5 / 5 |  |
| math-after-display | yes | 11 / 11 |  |
| math-after-display-wide | yes | 12 / 12 |  |
| math-between-displays | yes | 11 / 11 |  |
| math-display | yes | 14 / 14 |  |
| math-inline-break | yes | 8 / 8 |  |
| math-sizes | yes | 6 / 6 |  |
| math-tags | yes | 18 / 18 |  |
| mixed | yes | 30 / 30 |  |
| mixed-floats | yes | 27 / 27 |  |
| mixed-random | yes | 86 / 86 |  |
| newenvironment | yes | 3 / 3 |  |
| newpage | yes | 21 / 21 |  |
| newpage-heading | yes | 5 / 5 |  |
| newpage-list | yes | 94 / 94 |  |
| nopagebreak | yes | 47 / 47 |  |
| numberwithin | yes | 19 / 19 |  |
| operators | yes | 4 / 4 |  |
| options-11pt | yes | 16 / 16 |  |
| options-12pt | yes | 16 / 16 |  |
| options-12pt-a4 | yes | 37 / 37 |  |
| options-a4 | yes | 34 / 34 |  |
| pagebreak-list | yes | 23 / 23 |  |
| pages-counter | yes | 10 / 10 |  |
| pages-long | yes | 71 / 71 |  |
| pages-numbering | yes | 10 / 10 |  |
| pagestyle-change | yes | 10 / 10 |  |
| pagestyle-empty | yes | 46 / 46 |  |
| part | yes | 22 / 22 |  |
| proof-qed | yes | 26 / 26 |  |
| quote | yes | 23 / 23 |  |
| quote-nested | yes | 16 / 16 |  |
| refs | yes | 31 / 31 |  |
| refs-caption | yes | 14 / 14 |  |
| refs-groups | yes | 17 / 17 |  |
| refs-heading | yes | 13 / 13 |  |
| rules | yes | 3 / 3 |  |
| sections-basic | yes | 15 / 15 |  |
| sections-levels | yes | 14 / 14 |  |
| sections-numbered | yes | 25 / 25 |  |
| sections-pages | yes | 86 / 86 |  |
| skips | yes | 20 / 20 |  |
| tabular | yes | 13 / 13 |  |
| tabular-mixed | yes | 21 / 21 |  |
| tabular-multi | yes | 10 / 10 |  |
| tabular-para | yes | 23 / 23 |  |
| tabular-sloppy | yes | 10 / 10 |  |
| text-symbols | yes | 14 / 14 |  |
| theorem | yes | 6 / 6 |  |
| theorem-amsthm | yes | 6 / 6 |  |
| thispagestyle | yes | 46 / 46 |  |
| title | yes | 15 / 15 |  |
| title-float | yes | 11 / 11 |  |
| title-plain | yes | 7 / 7 |  |
| title-thanks | yes | 8 / 8 |  |
| toc | yes | 19 / 19 |  |
| toc-none | yes | 13 / 13 |  |
| toc-pages | yes | 91 / 91 |  |
| url | yes | 6 / 6 |  |
| verbatim | yes | 5 / 5 |  |
| verbatim-lines | yes | 7 / 7 |  |
| verbatim-mixed | yes | 11 / 11 |  |
| verbatim-star | yes | 4 / 4 |  |
| vspace-line-break | yes | 76 / 76 |  |
| widows | yes | 61 / 61 |  |
| held-01 | yes | 32 / 32 |  |
| held-02 | yes | 21 / 21 |  |
| held-03 | yes | 36 / 36 |  |
| held-04 | yes | 18 / 18 |  |
| held-05 | yes | 26 / 26 |  |
| held-06 | yes | 31 / 31 |  |
| held-07 | yes | 28 / 28 |  |
| held-08 | yes | 45 / 45 |  |
| held-09 | yes | 18 / 18 |  |
| held-10 | yes | 18 / 18 |  |
| held-11 | yes | 15 / 15 |  |
| held-12 | yes | 15 / 15 |  |
| held-13 | no | 21 / 23 | page 1 line 3: (7750942, 15541533) 'January 1, 2000', LuaLaTeX (7750942, 15541533) 'November 15, 2026' (dy 0) |
| held-14 | no | 16 / 17 | page 1 line 5: (6767902, 13838948) 'Biânchi, Hurwitz, and ˘Sevchenko.', LuaLaTeX (6767902, 13838948) 'Biânchi, Hurwitz, and S̆evchenko.' (dy 0) |
| held-15 | yes | 23 / 23 |  |
| held-16 | yes | 27 / 27 |  |
| held-17 | yes | 21 / 21 |  |
| held-18 | yes | 15 / 15 |  |
| held-19 | yes | 21 / 21 |  |
| held-20 | yes | 19 / 19 |  |
| blind-01 | yes | 35 / 35 |  |
| blind-02 | yes | 46 / 46 |  |
| blind-03 | yes | 33 / 33 |  |
| blind-04 | yes | 38 / 38 |  |
| blind-05 | yes | 33 / 33 |  |
| blind-06 | yes | 51 / 51 |  |
| blind-07 | yes | 35 / 35 |  |
| blind-08 | yes | 42 / 42 |  |
| blind-09 | yes | 41 / 41 |  |
| blind-10 | yes | 46 / 46 |  |
