# Formula boxes against TeX

Written by `lake exe leantex-test --update-doc` (`LeAnTeXTest/MathBoxChecks.lean`): every formula of `corpus/math-box/formulas.tsv` in text and display style, in the `article` class at 10, 11 and 12 points, laid out by the TeX-rule layout (`docs/math-boxes.md`) and compared with the box LuaLaTeX made for it (`fixtures/math-box/boxes-*pt.jsonl`, `tools/math-box-reference.sh`). A box counts in a column when its width, height and depth are all within that much of TeX's; *drawn same* counts the boxes whose characters (font, size, code) and rules are all at TeX's places, within 2 sp (`drawnDiff`); *lists same* counts the boxes whose whole node list is TeX's in every field the recorder writes (every node's kind and subtype, a character's font, size and code, every dimension, glue's orders, a box's glue setting, the ratio within one part in a million; `sameNode`); a formula the TeX-rule layout refuses is laid out by the KaTeX-compatible layout and counted only in the columns of dimensions. The last column is the KaTeX-compatible layout's own boxes the same to the sp.

| Construct (style) | Boxes | TeX-rule layout | Same to the sp | Within 0.1 pt | Within 1 pt | Drawn same | Lists same | KaTeX layout same |
|---|---|---|---|---|---|---|---|---|
| ord (text) | 75 | 75 | 75 | 75 | 75 | 75 | 75 | 0 |
| ord (display) | 75 | 75 | 75 | 75 | 75 | 75 | 75 | 0 |
| bin-rel (text) | 60 | 60 | 60 | 60 | 60 | 60 | 60 | 0 |
| bin-rel (display) | 60 | 60 | 60 | 60 | 60 | 60 | 60 | 0 |
| sup (text) | 45 | 45 | 45 | 45 | 45 | 45 | 45 | 0 |
| sup (display) | 45 | 45 | 45 | 45 | 45 | 45 | 45 | 0 |
| sub (text) | 30 | 30 | 30 | 30 | 30 | 30 | 30 | 0 |
| sub (display) | 30 | 30 | 30 | 30 | 30 | 30 | 30 | 0 |
| subsup (text) | 24 | 24 | 24 | 24 | 24 | 24 | 24 | 0 |
| subsup (display) | 24 | 24 | 24 | 24 | 24 | 24 | 24 | 0 |
| frac (text) | 45 | 45 | 45 | 45 | 45 | 45 | 39 | 0 |
| frac (display) | 45 | 45 | 45 | 45 | 45 | 45 | 39 | 0 |
| sum-int (text) | 45 | 45 | 45 | 45 | 45 | 45 | 36 | 0 |
| sum-int (display) | 45 | 45 | 45 | 45 | 45 | 45 | 36 | 0 |
| limits-op (text) | 45 | 45 | 45 | 45 | 45 | 45 | 0 | 0 |
| limits-op (display) | 45 | 45 | 45 | 45 | 45 | 45 | 0 | 0 |
| sqrt (text) | 24 | 24 | 24 | 24 | 24 | 24 | 18 | 0 |
| sqrt (display) | 24 | 24 | 24 | 24 | 24 | 24 | 18 | 0 |
| delim (text) | 45 | 45 | 45 | 45 | 45 | 45 | 39 | 0 |
| delim (display) | 45 | 45 | 45 | 45 | 45 | 45 | 39 | 0 |
| accent (text) | 30 | 30 | 30 | 30 | 30 | 30 | 30 | 0 |
| accent (display) | 30 | 30 | 30 | 30 | 30 | 30 | 30 | 0 |
| font (text) | 30 | 30 | 30 | 30 | 30 | 30 | 30 | 0 |
| font (display) | 30 | 30 | 30 | 30 | 30 | 30 | 30 | 0 |
| text-in-math (text) | 12 | 12 | 12 | 12 | 12 | 12 | 12 | 0 |
| text-in-math (display) | 12 | 12 | 12 | 12 | 12 | 12 | 12 | 0 |
| spacing (text) | 24 | 24 | 24 | 24 | 24 | 24 | 6 | 0 |
| spacing (display) | 24 | 24 | 24 | 24 | 24 | 24 | 6 | 0 |
| matrix (text) | 18 | 18 | 18 | 18 | 18 | 18 | 0 | 0 |
| matrix (display) | 18 | 18 | 18 | 18 | 18 | 18 | 0 | 0 |
| mixed (text) | 75 | 75 | 75 | 75 | 75 | 75 | 45 | 0 |
| mixed (display) | 75 | 75 | 75 | 75 | 75 | 75 | 45 | 0 |
| gen-spacing (text) | 342 | 342 | 342 | 342 | 342 | 342 | 324 | 0 |
| gen-spacing (display) | 342 | 342 | 342 | 342 | 342 | 342 | 324 | 0 |
| gen-scripts (text) | 495 | 495 | 495 | 495 | 495 | 495 | 483 | 0 |
| gen-scripts (display) | 495 | 495 | 495 | 495 | 495 | 495 | 483 | 0 |
| gen-frac (text) | 225 | 225 | 225 | 225 | 225 | 225 | 165 | 0 |
| gen-frac (display) | 225 | 225 | 225 | 225 | 225 | 225 | 165 | 0 |
| gen-radical (text) | 186 | 186 | 186 | 186 | 186 | 186 | 132 | 0 |
| gen-radical (display) | 186 | 186 | 186 | 186 | 186 | 186 | 132 | 0 |
| gen-op (text) | 933 | 918 | 918 | 918 | 919 | 918 | 306 | 0 |
| gen-op (display) | 933 | 918 | 918 | 918 | 919 | 918 | 306 | 0 |
| gen-accent (text) | 834 | 798 | 798 | 798 | 803 | 798 | 729 | 0 |
| gen-accent (display) | 834 | 798 | 798 | 798 | 803 | 798 | 729 | 0 |
| gen-delim (text) | 1230 | 1230 | 1230 | 1230 | 1230 | 1230 | 1095 | 1 |
| gen-delim (display) | 1230 | 1230 | 1230 | 1230 | 1230 | 1230 | 1095 | 1 |
| gen-font (text) | 339 | 327 | 327 | 335 | 339 | 327 | 327 | 0 |
| gen-font (display) | 339 | 327 | 327 | 335 | 339 | 327 | 327 | 0 |
| gen-misc (text) | 990 | 834 | 836 | 850 | 894 | 834 | 555 | 4 |
| gen-misc (display) | 990 | 834 | 836 | 856 | 891 | 834 | 555 | 4 |
| doc (text) | 222 | 222 | 222 | 222 | 222 | 222 | 192 | 0 |
| doc (display) | 222 | 222 | 222 | 222 | 222 | 222 | 192 | 0 |
| tall-radical (text) | 60 | 60 | 60 | 60 | 60 | 60 | 9 | 0 |
| tall-radical (display) | 60 | 60 | 60 | 60 | 60 | 60 | 9 | 0 |
| tall-delim (text) | 105 | 105 | 105 | 105 | 105 | 105 | 6 | 0 |
| tall-delim (display) | 105 | 105 | 105 | 105 | 105 | 105 | 6 | 0 |
| operator (text) | 39 | 36 | 36 | 36 | 36 | 36 | 15 | 0 |
| operator (display) | 39 | 36 | 36 | 36 | 36 | 36 | 15 | 0 |
| neg-space (text) | 15 | 15 | 15 | 15 | 15 | 15 | 0 | 0 |
| neg-space (display) | 15 | 15 | 15 | 15 | 15 | 15 | 0 | 0 |
| dots (text) | 120 | 120 | 120 | 120 | 120 | 120 | 33 | 0 |
| dots (display) | 120 | 120 | 120 | 120 | 120 | 120 | 33 | 0 |
| greek (text) | 51 | 51 | 51 | 51 | 51 | 51 | 45 | 0 |
| greek (display) | 51 | 51 | 51 | 51 | 51 | 51 | 45 | 0 |
| relation (text) | 78 | 78 | 78 | 78 | 78 | 78 | 66 | 0 |
| relation (display) | 78 | 78 | 78 | 78 | 78 | 78 | 66 | 0 |
| **all** | 13782 | 13338 | 13342 | 13392 | 13491 | 13338 | 9942 | 10 |

The boxes the same to the sp: 13338 of the 13338 the TeX-rule layout builds, 4 of the 444 it refuses (those set by the KaTeX-compatible layout).

## Lists that differ inside a box of TeX's size

Of the 13338 boxes that the TeX-rule layout builds and that are TeX's to the sp, 3396 differ from TeX's in some field of their lists. The kinds of the first differences:

| Boxes | First difference |
|---|---|
| 1836 | the subtype of a kern |
| 670 | the size or the content of a box |
| 480 | the subtype of a glue |
| 312 | structure (glue for math) |
| 30 | structure (kern for glue) |
| 18 | structure (char for kern) |
| 18 | structure (glue for kern) |
| 12 | structure (math for nothing) |
| 8 | structure (char for hbox) |
| 6 | structure (hbox for kern) |
| 6 | the size of a glue |

Of these boxes, 0 are drawn differently: a character or a rule is at another place. Of all 13338 boxes that the TeX-rule layout builds, 0 have a character that is not TeX's.

## Held-out formulas

1113 formulas from the sources of other projects (`corpus/math-box/heldout.tsv`, `tools/math-box-heldout.py`), at 10 points in both styles. No formula of this list is in `formulas.tsv`. The TeX-rule layout builds 2200 of the 2226 boxes. 2200 of these are TeX's to the sp, 2200 are drawn as TeX draws them, and 1848 have TeX's whole list.

| Formula | Style | Difference | First mark that differs, or why the layout refused it |
|---|---|---|---|
| `M \cong \bigoplus_{P} M(P).` | text | 45790 | not supported by the TeX-rule layout: symbol \cong |
| `M \cong \bigoplus_{P} M(P).` | display | 438 | not supported by the TeX-rule layout: symbol \cong |
| `(d + 1) (1 + y)^d - (d + 1)y^d = \sum_{i = 0}^d {d + 1 \choose i} \cdot i \cdot y^{i - 1}.` | text | 395573 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `(d + 1) (1 + y)^d - (d + 1)y^d = \sum_{i = 0}^d {d + 1 \choose i} \cdot i \cdot y^{i - 1}.` | display | 180075 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `(M/W)^* \cong \operatorname{ann}(W)` | text | 39372 | not supported by the TeX-rule layout: symbol \cong |
| `(M/W)^* \cong \operatorname{ann}(W)` | display | 39372 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{Fun}(G^n, A) \cong \mathrm{Hom}(\bigoplus_{G^n} k[G], A)` | text | 187288 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{Fun}(G^n, A) \cong \mathrm{Hom}(\bigoplus_{G^n} k[G], A)` | display | 47830 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{H}^n(G, A) \cong \mathrm{Ext}^n(k, A),` | text | 96454 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{H}^n(G, A) \cong \mathrm{Ext}^n(k, A),` | display | 96454 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{H}^n(G, A) \cong \mathrm{Ext}^n(k, A)` | text | 96599 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{H}^n(G, A) \cong \mathrm{Ext}^n(k, A)` | display | 96599 | not supported by the TeX-rule layout: symbol \cong |
| `\bigoplus_{G^n} A \cong (A \otimes_k \left(\bigoplus_{G^n} k[G]\right))_G` | text | 361760 | not supported by the TeX-rule layout: symbol \cong |
| `\bigoplus_{G^n} A \cong (A \otimes_k \left(\bigoplus_{G^n} k[G]\right))_G` | display | 82554 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{H}_n(G, A) \cong \mathrm{Tor}_n(A, k),` | text | 96454 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{H}_n(G, A) \cong \mathrm{Tor}_n(A, k),` | display | 96454 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{H}_n(G, A) \cong \mathrm{Tor}_n(A, k)` | text | 96599 | not supported by the TeX-rule layout: symbol \cong |
| `\mathrm{H}_n(G, A) \cong \mathrm{Tor}_n(A, k)` | display | 96599 | not supported by the TeX-rule layout: symbol \cong |
| `K(S, n) := \{x(K^\times)^n \in K^\times / (K^\times)^n \ \mid \ \forall v \notin S, \ \mathrm{ord}_v(x) \equiv 0 \pmod n\}.` | text | 383560 | not supported by the TeX-rule layout: \notin |
| `K(S, n) := \{x(K^\times)^n \in K^\times / (K^\times)^n \ \mid \ \forall v \notin S, \ \mathrm{ord}_v(x) \equiv 0 \pmod n\}.` | display | 19471 | not supported by the TeX-rule layout: \notin |
| `R[X] / \langle X - x \rangle \cong R` | text | 53 | not supported by the TeX-rule layout: symbol \cong |
| `R[X] / \langle X - x \rangle \cong R` | display | 53 | not supported by the TeX-rule layout: symbol \cong |
| `R[X] / \langle x, X - y \rangle \cong R / \langle x \rangle` | text | 470 | not supported by the TeX-rule layout: symbol \cong |
| `R[X] / \langle x, X - y \rangle \cong R / \langle x \rangle` | display | 470 | not supported by the TeX-rule layout: symbol \cong |
| `R[X, Y] / \langle X - x, Y - y(X) \rangle \cong R` | text | 37138 | not supported by the TeX-rule layout: symbol \cong |
| `R[X, Y] / \langle X - x, Y - y(X) \rangle \cong R` | display | 37138 | not supported by the TeX-rule layout: symbol \cong |

## Boxes that are not TeX's

The formula, style and size, the largest difference in sp, and the first node that differs (path of indices into the box's list) or why the TeX-rule layout refused it.

| Formula | Style | Size | Difference | First difference |
|---|---|---|---|---|
| `\frac{\sin x}{x}` | text | 10 | 0 | 1.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\frac{\sin x}{x}` | display | 10 | 0 | 1.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\frac{a}{\frac{b}{c}}` | text | 10 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -114688 set 0 0 0.000000 (0), TeX hbox 370090 403671 157909 shift 0 set 0 0 0 (3) |
| `\frac{a}{\frac{b}{c}}` | display | 10 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 391495 576613 225995 shift 0 set 0 0 0 (3) |
| `\int_a^b g(x)\,dx` | text | 10 | 0 | 9: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int_a^b g(x)\,dx` | display | 10 | 0 | 9: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-x}\,dx` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-x}\,dx` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\iint_D` | text | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iint_D` | display | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\lim_{n\to\infty} a_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty} a_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to 0} \frac{\sin x}{x}` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to 0} \frac{\sin x}{x}` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{i} x_i` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{i} x_i` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min(a,b)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min(a,b)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in A} f(x)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in A} f(x)` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf S` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf S` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n} a_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n} a_n` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det A` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det A` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd(a,b)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd(a,b)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\theta` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\theta` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp(x)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp(x)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Var}(X)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Var}(X)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sqrt[3]{2}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{2}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\bigl(x\bigr)` | text | 10 | 0 | 1.1: hbox 300375 26213 760226 shift -530846 set 0 0 0.000000 (1), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (3) |
| `\bigl(x\bigr)` | display | 10 | 0 | 1.1: hbox 300375 26213 760226 shift -530846 set 0 0 0.000000 (1), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (3) |
| `\Bigl(x\Bigr)` | text | 10 | 0 | 1.1: hbox 391396 26213 1153446 shift -727456 set 0 0 0.000000 (1), TeX hbox 391396 753669 425990 shift 0 set 0 0 0 (3) |
| `\Bigl(x\Bigr)` | display | 10 | 0 | 1.1: hbox 391396 26213 1153446 shift -727456 set 0 0 0.000000 (1), TeX hbox 391396 753669 425990 shift 0 set 0 0 0 (3) |
| `a\,b` | text | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\,b` | display | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\;b` | text | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 182040 0 0 0 subtype 0 |
| `a\;b` | display | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 182040 0 0 0 subtype 0 |
| `a\!b` | text | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a\!b` | display | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a\ b` | text | 10 | 0 | 2: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `a\ b` | display | 10 | 0 | 2: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `\,dx` | text | 10 | 0 | 1: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\,dx` | display | 10 | 0 | 1: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `f(x)\,dx` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `f(x)\,dx` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{bmatrix}1&0\\0&1\end{bmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 983041 422343 0 shift 0 set 0 0 0.000000 (7), TeX hbox 983041 550500 235932 shift 0 set 0 0 0 (10) |
| `\begin{bmatrix}1&0\\0&1\end{bmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 983041 422343 0 shift 0 set 0 0 0.000000 (7), TeX hbox 983041 550500 235932 shift 0 set 0 0 0 (10) |
| `\begin{vmatrix}a&b\\c&d\end{vmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{vmatrix}a&b\\c&d\end{vmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\binom{n}{k}` | text | 10 | 0 | 1.0: hbox 924716 557059 229380 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\binom{n}{k}` | display | 10 | 0 | 1.0: hbox 1358210 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\binom{2n}{n}` | text | 10 | 0 | 1.0: hbox 1185951 586443 229380 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\binom{2n}{n}` | display | 10 | 0 | 1.0: hbox 1685891 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\begin{cases}1 & x>0\\0 & x\le 0\end{cases}` | text | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}1 & x>0\\0 & x\le 0\end{cases}` | display | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\mathbb{P}(\|X-\mu\|\ge t)\le \frac{\operatorname{Var}(X)}{t^2}` | text | 10 | 0 | 19.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\mathbb{P}(\|X-\mu\|\ge t)\le \frac{\operatorname{Var}(X)}{t^2}` | display | 10 | 0 | 19.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 (n!) = n\log_2 n - n\log_2 e + O(\log n)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 (n!) = n\log_2 n - n\log_2 e + O(\log n)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x \equiv 3 \pmod{11}` | text | 10 | 0 | 7: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `x \equiv 3 \pmod{11}` | display | 10 | 0 | 7: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `f\colon A\to B` | text | 10 | 0 | 4: kern 72816 subtype 1, TeX glue 72816 0 0 0 0 subtype 0 |
| `f\colon A\to B` | display | 10 | 0 | 4: kern 72816 subtype 1, TeX glue 72816 0 0 0 0 subtype 0 |
| `\forall \varepsilon>0\ \exists \delta>0` | text | 10 | 0 | 7: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `\forall \varepsilon>0\ \exists \delta>0` | display | 10 | 0 | 7: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `\overline{\lim} a_n` | text | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\overline{\lim} a_n` | display | 10 | 0 | 1.3.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\int_{-\infty}^{\infty} e^{-x^2}\,dx=\sqrt{\pi}` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int_{-\infty}^{\infty} e^{-x^2}\,dx=\sqrt{\pi}` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `(1+x)^n=\sum_{k=0}^n \binom{n}{k}x^k` | text | 10 | 0 | 15.0: hbox 924716 557059 229380 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `(1+x)^n=\sum_{k=0}^n \binom{n}{k}x^k` | display | 10 | 0 | 14.0: hbox 1358210 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `O(n\log n)` | text | 10 | 0 | 6.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `O(n\log n)` | display | 10 | 0 | 6.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det(A-\lambda I)=0` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det(A-\lambda I)=0` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a,\ b` | text | 10 | 0 | 3: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `a,\ b` | display | 10 | 0 | 3: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `a\lim b` | text | 10 | 0 | 3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a\lim b` | display | 10 | 0 | 3.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\sum` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\sum` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sum\lim` | text | 10 | 0 | 3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sum\lim` | display | 10 | 0 | 3.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x_{a\lim b}` | text | 10 | 0 | 2.2.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x_{a\lim b}` | display | 10 | 0 | 2.2.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x_{\binom{n}{k}}` | text | 10 | 0 | 2.0.0: char cmr10 655360 40 254863 491520 163840, TeX hbox 254863 491520 163840 shift 0 set 0 0 0 (3) |
| `x_{\binom{n}{k}}` | display | 10 | 0 | 2.0.0: char cmr10 655360 40 254863 491520 163840, TeX hbox 254863 491520 163840 shift 0 set 0 0 0 (3) |
| `x^{\sqrt{\frac12}}_{\frac{\frac12}{3}}` | text | 10 | 0 | 2.2.1.0.0: hbox 78643 0 0 shift -81920 set 0 0 0.000000 (0), TeX hbox 380294 338135 174295 shift 0 set 0 0 0 (3) |
| `x^{\sqrt{\frac12}}_{\frac{\frac12}{3}}` | display | 10 | 0 | 2.2.1.0.0: hbox 78643 0 0 shift -81920 set 0 0 0.000000 (0), TeX hbox 380294 338135 174295 shift 0 set 0 0 0 (3) |
| `\lim_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty}x_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `F_{\mu\nu}^{\ \ \alpha}` | text | 10 | 0 | 2.0.0: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `F_{\mu\nu}^{\ \ \alpha}` | display | 10 | 0 | 2.0.0: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `\dbinom{n}{k}` | text | 10 | 0 | 1.0: hbox 1358210 950279 622600 shift 0 set 0 0 0.000000 (1), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\dbinom{n}{k}` | display | 10 | 0 | 1.0: hbox 1358210 950279 622600 shift 0 set 0 0 0.000000 (1), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\tbinom{n}{k}` | text | 10 | 0 | 1.0: hbox 924716 557059 229380 shift 0 set 0 0 0.000000 (1), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\tbinom{n}{k}` | display | 10 | 0 | 1.0: hbox 924716 557059 229380 shift 0 set 0 0 0.000000 (1), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\binom{n+1}{k-1}` | text | 10 | 0 | 1.0: hbox 1588271 586443 280609 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\binom{n+1}{k-1}` | display | 10 | 0 | 1.0: hbox 2486881 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\dbinom{n+1}{k-1}` | text | 10 | 0 | 1.0: hbox 2486881 950279 622600 shift 0 set 0 0 0.000000 (1), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\dbinom{n+1}{k-1}` | display | 10 | 0 | 1.0: hbox 2486881 950279 622600 shift 0 set 0 0 0.000000 (1), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\tbinom{n+1}{k-1}` | text | 10 | 0 | 1.0: hbox 1588271 586443 280609 shift 0 set 0 0 0.000000 (1), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\tbinom{n+1}{k-1}` | display | 10 | 0 | 1.0: hbox 1588271 586443 280609 shift 0 set 0 0 0.000000 (1), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\binom{\frac12}{k}` | text | 10 | 0 | 1.0: hbox 981044 697254 245159 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\binom{\frac12}{k}` | display | 10 | 0 | 1.0: hbox 1383361 997032 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\binom{n}{\frac{k}{2}}` | text | 10 | 0 | 1.0: hbox 1011763 557059 383904 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\binom{n}{\frac{k}{2}}` | display | 10 | 0 | 1.0: hbox 1411806 950279 675540 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\binom{a}{b}^2` | text | 10 | 0 | 1.0: hbox 885022 557059 229380 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\binom{a}{b}^2` | display | 10 | 0 | 1.0: hbox 1311256 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\binom{n}{k}_q` | text | 10 | 0 | 1.0: hbox 924716 557059 229380 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\binom{n}{k}_q` | display | 10 | 0 | 1.0: hbox 1358210 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0pt}{}{n}{k}` | text | 10 | 0 | 1.0: hbox 924716 557059 229380 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0pt}{}{n}{k}` | display | 10 | 0 | 1.0: hbox 1358210 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0.4pt}{}{n}{k}` | text | 10 | 0 | 1.0: hbox 924716 557059 229380 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0.4pt}{}{n}{k}` | display | 10 | 0 | 1.0: hbox 1358210 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\genfrac{[}{]}{1pt}{0}{a}{b}` | text | 10 | 0 | 1.0: hbox 1038188 950279 622600 shift 0 set 0 0 0.000000 (1), TeX hbox 345886 950279 622600 shift 0 set 0 0 0 (1) |
| `\genfrac{[}{]}{1pt}{0}{a}{b}` | display | 10 | 0 | 1.0: hbox 1038188 950279 622600 shift 0 set 0 0 0.000000 (1), TeX hbox 345886 950279 622600 shift 0 set 0 0 0 (1) |
| `\genfrac{\{}{\}}{0pt}{1}{a}{b}` | text | 10 | 0 | 1.0: hbox 1048862 557059 229380 shift 0 set 0 0 0.000000 (1), TeX hbox 382295 557059 229380 shift 0 set 0 0 0 (1) |
| `\genfrac{\{}{\}}{0pt}{1}{a}{b}` | display | 10 | 0 | 1.0: hbox 1048862 557059 229380 shift 0 set 0 0 0.000000 (1), TeX hbox 382295 557059 229380 shift 0 set 0 0 0 (1) |
| `\genfrac{\langle}{\rangle}{0pt}{2}{a}{b}` | text | 10 | 0 | 1.0: hbox 763491 491520 163840 shift 0 set 0 0 0.000000 (1), TeX hbox 254863 491520 163840 shift 0 set 0 0 0 (1) |
| `\genfrac{\langle}{\rangle}{0pt}{2}{a}{b}` | display | 10 | 0 | 1.0: hbox 763491 491520 163840 shift 0 set 0 0 0.000000 (1), TeX hbox 254863 491520 163840 shift 0 set 0 0 0 (1) |
| `\genfrac{\|}{\|}{0.8pt}{3}{x+1}{y}` | text | 10 | 0 | 1.0: hbox 1183301 491520 238010 shift 0 set 0 0 0.000000 (1), TeX hbox 182045 491520 163840 shift 0 set 0 0 0 (1) |
| `\genfrac{\|}{\|}{0.8pt}{3}{x+1}{y}` | display | 10 | 0 | 1.0: hbox 1183301 491520 238010 shift 0 set 0 0 0.000000 (1), TeX hbox 182045 491520 163840 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{]}{0pt}{}{a}{b}` | text | 10 | 0 | 1.0: hbox 857715 557059 229380 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{]}{0pt}{}{a}{b}` | display | 10 | 0 | 1.0: hbox 1174722 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\frac{1}{\frac{1}{\frac{1}{x}}}` | text | 10 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -114688 set 0 0 0.000000 (0), TeX hbox 573987 387287 431164 shift 0 set 0 0 0 (3) |
| `\frac{1}{\frac{1}{\frac{1}{x}}}` | display | 10 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 573987 553676 420676 shift 0 set 0 0 0 (3) |
| `\frac{\frac{a}{b}}{\frac{c}{d}}` | text | 10 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -114688 set 0 0 0.000000 (0), TeX hbox 411051 317200 157909 shift 0 set 0 0 0 (3) |
| `\frac{\frac{a}{b}}{\frac{c}{d}}` | display | 10 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 441558 455554 225995 shift 0 set 0 0 0 (3) |
| `\frac{\frac{\frac{a}{b}}{c}}{d}` | text | 10 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -114688 set 0 0 0.000000 (0), TeX hbox 568337 590453 157909 shift 0 set 0 0 0 (3) |
| `\frac{\frac{\frac{a}{b}}{c}}{d}` | display | 10 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 568337 678269 225995 shift 0 set 0 0 0 (3) |
| `\frac{a}{\frac{b}{\frac{c}{d}}}` | text | 10 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -114688 set 0 0 0.000000 (0), TeX hbox 556958 403671 361077 shift 0 set 0 0 0 (3) |
| `\frac{a}{\frac{b}{\frac{c}{d}}}` | display | 10 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 556958 576613 383904 shift 0 set 0 0 0 (3) |
| `\sqrt{\frac{\frac12}{3}}` | text | 10 | 0 | 1.1.3.1.0.0: hbox 78643 0 0 shift -114688 set 0 0 0.000000 (0), TeX hbox 380294 387287 157909 shift 0 set 0 0 0 (3) |
| `\sqrt{\frac{\frac12}{3}}` | display | 10 | 0 | 1.1.3.1.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 418521 553676 225995 shift 0 set 0 0 0 (3) |
| `\sqrt{\binom{n}{k}}` | text | 10 | 0 | 1.1.3.0: hbox 300375 26213 760226 shift -530846 set 0 0 0.000000 (1), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\sqrt{\binom{n}{k}}` | display | 10 | 0 | 1.1.3.0: hbox 482420 26213 1546666 shift -924066 set 0 0 0.000000 (1), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\sqrt[3]{x}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{x}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{x}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{x}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{a+b}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{a+b}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[10]{x}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[10]{x}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\frac12}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\frac12}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\frac{a}{b}}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\frac{a}{b}}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{\sum_i x_i}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{\sum_i x_i}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\frac12]{x}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\frac12]{x}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\sqrt[3]{x}}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\sqrt[3]{x}}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[a]{\sqrt[b]{\sqrt[c]{x}}}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[a]{\sqrt[b]{\sqrt[c]{x}}}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x^n}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x^n}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[m+n]{y}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[m+n]{y}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\beta]{x}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\beta]{x}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{x_{i_j}}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{x_{i_j}}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x^{\sqrt[3]{y}}` | text | 10 | 0 | 2.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x^{\sqrt[3]{y}}` | display | 10 | 0 | 2.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt{2}\,\pi` | text | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\sqrt{2}\,\pi` | display | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\iint` | text | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iint` | display | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iint_a^b` | text | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iint_a^b` | display | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iint_{i=1}^{n}x_i` | text | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iint_{i=1}^{n}x_i` | display | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iint\limits_a^b` | text | 10 | 100415 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint\limits_a^b` | display | 10 | 90589 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint\nolimits_a^b` | text | 10 | 134079 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint\nolimits_a^b` | display | 10 | 124253 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint_{\frac12}^{\frac34}x` | text | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iint_{\frac12}^{\frac34}x` | display | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iiint` | text | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iiint` | display | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iiint_a^b` | text | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iiint_a^b` | display | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iiint_{i=1}^{n}x_i` | text | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iiint_{i=1}^{n}x_i` | display | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iiint\limits_a^b` | text | 10 | 200688 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint\limits_a^b` | display | 10 | 194579 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint\nolimits_a^b` | text | 10 | 234352 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint\nolimits_a^b` | display | 10 | 228243 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint_{\frac12}^{\frac34}x` | text | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\iiint_{\frac12}^{\frac34}x` | display | 10 | 0 | 2: kern -218448 subtype 1, TeX kern -218448 subtype 3 |
| `\sum_{\substack{i<j\\ j<n}}x_{ij}` | text | 10 | 184170 | not supported by the TeX-rule layout: array cells in script style |
| `\sum_{\substack{i<j\\ j<n}}x_{ij}` | display | 10 | 85544 | not supported by the TeX-rule layout: array cells in script style |
| `\prod_{\sqrt{n}}^{\binom{n}{k}}` | text | 10 | 0 | 2.0.0.0: char cmr10 655360 40 254863 491520 163840, TeX hbox 254863 491520 163840 shift 0 set 0 0 0 (3) |
| `\prod_{\sqrt{n}}^{\binom{n}{k}}` | display | 10 | 0 | 1.1.1.0: char cmr10 655360 40 254863 491520 163840, TeX hbox 254863 491520 163840 shift 0 set 0 0 0 (3) |
| `\int\limits_0^1 f\,dx` | text | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int\limits_0^1 f\,dx` | display | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int\nolimits_0^1 f\,dx` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int\nolimits_0^1 f\,dx` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\sum_{k}\binom{n}{k}` | text | 10 | 0 | 4.0: hbox 924716 557059 229380 shift 0 set 0 0 0.000000 (3), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (1) |
| `\sum_{k}\binom{n}{k}` | display | 10 | 0 | 3.0: hbox 1358210 950279 622600 shift 0 set 0 0 0.000000 (3), TeX hbox 482420 950279 622600 shift 0 set 0 0 0 (1) |
| `\lim x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty}x_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n\to\infty}x_n` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n\to\infty}x_n` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n\to\infty}x_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n\to\infty}x_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n\to\infty}x_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n\to\infty}x_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n\to\infty}x_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n\to\infty}x_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n\to\infty}x_n` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr^2x` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr\left(x\right)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n\to\infty}x_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n\to\infty}x_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth^2x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth^2x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth\left(x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth\left(x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}(x)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}(x)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Hom}_R(M,N)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Hom}_R(M,N)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{rank}A` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{rank}A` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}A^2` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}A^2` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Re}z` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Re}z` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Im}z` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Im}z` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{id}_X` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{id}_X` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{span}\{v\}` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{span}\{v\}` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{argmax}_x f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{argmax}_x f` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmax}_x f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmax}_x f` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmin}_{x\in X}f(x)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmin}_{x\in X}f(x)` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{ess\,sup}_{x}f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{ess\,sup}_{x}f` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{Res}_{z=0}f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{Res}_{z=0}f` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{lim\,inf}_{n}a_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{lim\,inf}_{n}a_n` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}_{\frac12}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}_{\frac12}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}_{\frac12}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}_{\frac12}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}^{a}_{b}` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}^{a}_{b}` | display | 10 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}^{a}_{b}` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}^{a}_{b}` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{a b}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{a b}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Aut}(G)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Aut}(G)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{GL}_n(\mathbb{R})` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{GL}_n(\mathbb{R})` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to0}\frac{\sin x}{x}` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to0}\frac{\sin x}{x}` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{1\le i\le n}x_i` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{1\le i\le n}x_i` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in\frac12}f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in\frac12}f` | display | 10 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{\sum}f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{\sum}f` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\limits_{n}x` | text | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\limits_{n}x` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\nolimits_{n}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\nolimits_{n}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^{-1}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^{-1}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{\frac12}x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{\frac12}x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\ln x` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\ln x` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\cos\tan` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\cos\tan` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(-x\right)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(-x\right)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\begin{pmatrix}a&b\\c&d\end{pmatrix}` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\begin{pmatrix}a&b\\c&d\end{pmatrix}` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dddot x` | text | 10 | 132690 | not supported by the TeX-rule layout: \dddot |
| `\dddot x` | display | 10 | 132690 | not supported by the TeX-rule layout: \dddot |
| `\dddot{x}^2` | text | 10 | 141109 | not supported by the TeX-rule layout: \dddot |
| `\dddot{x}^2` | display | 10 | 141109 | not supported by the TeX-rule layout: \dddot |
| `\hat{\hat{x}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\hat{\hat{x}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\hat{\tilde{x}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\hat{\tilde{x}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\tilde{\hat{x}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\tilde{\hat{x}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\bar{\bar{x}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\bar{\bar{x}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\dot{\hat{x}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\dot{\hat{x}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\ddot{\vec{x}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\ddot{\vec{x}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\vec{\dot{x}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\vec{\dot{x}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\hat{\bar{A}}` | text | 10 | 0 | 1.2.2.1: kern 182050 subtype 0, TeX kern 182050 subtype 1 |
| `\hat{\bar{A}}` | display | 10 | 0 | 1.2.2.1: kern 182050 subtype 0, TeX kern 182050 subtype 1 |
| `\acute{\grave{x}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\acute{\grave{x}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\check{\breve{y}}` | text | 10 | 0 | 1.2.2.1: kern 72820 subtype 0, TeX kern 72820 subtype 1 |
| `\check{\breve{y}}` | display | 10 | 0 | 1.2.2.1: kern 72820 subtype 0, TeX kern 72820 subtype 1 |
| `\vec{\vec{v}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\vec{\vec{v}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\dot{\dot{x}}` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\dot{\dot{x}}` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\tilde{\tilde{f}}` | text | 10 | 0 | 1.2.2.1: kern 218460 subtype 0, TeX kern 218460 subtype 1 |
| `\tilde{\tilde{f}}` | display | 10 | 0 | 1.2.2.1: kern 218460 subtype 0, TeX kern 218460 subtype 1 |
| `\overrightarrow{AB}` | text | 10 | 101662 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\overrightarrow{AB}` | display | 10 | 101662 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\overleftarrow{AB}` | text | 10 | 101662 | not supported by the TeX-rule layout: accent \overleftarrow |
| `\overleftarrow{AB}` | display | 10 | 101662 | not supported by the TeX-rule layout: accent \overleftarrow |
| `\overrightarrow{x}` | text | 10 | 101667 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\overrightarrow{x}` | display | 10 | 101667 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\underrightarrow{AB}` | text | 10 | 16466 | not supported by the TeX-rule layout: \underrightarrow |
| `\underrightarrow{AB}` | display | 10 | 16466 | not supported by the TeX-rule layout: \underrightarrow |
| `\overbrace{a+b+c}^{3}` | text | 10 | 112724 | not supported by the TeX-rule layout: \overbrace |
| `\overbrace{a+b+c}^{3}` | display | 10 | 112724 | not supported by the TeX-rule layout: \overbrace |
| `\underbrace{a+b+c}_{3}` | text | 10 | 90878 | not supported by the TeX-rule layout: \underbrace |
| `\underbrace{a+b+c}_{3}` | display | 10 | 90878 | not supported by the TeX-rule layout: \underbrace |
| `\overbrace{x}` | text | 10 | 131084 | not supported by the TeX-rule layout: \overbrace |
| `\overbrace{x}` | display | 10 | 131084 | not supported by the TeX-rule layout: \overbrace |
| `\underbrace{x}` | text | 10 | 131084 | not supported by the TeX-rule layout: \underbrace |
| `\underbrace{x}` | display | 10 | 131084 | not supported by the TeX-rule layout: \underbrace |
| `\overset{a}{=}` | text | 10 | 0 | 1.0.3.0: char cmr10 655360 61 509726 240435 -87245, TeX kern 0 subtype 1 |
| `\overset{a}{=}` | display | 10 | 0 | 1.0.3.0: char cmr10 655360 61 509726 240435 -87245, TeX kern 0 subtype 1 |
| `\underset{a}{=}` | text | 10 | 0 | 1.0.0.0: char cmr10 655360 61 509726 240435 -87245, TeX kern 0 subtype 1 |
| `\underset{a}{=}` | display | 10 | 0 | 1.0.0.0: char cmr10 655360 61 509726 240435 -87245, TeX kern 0 subtype 1 |
| `\xrightarrow{a}` | text | 10 | 260762 | not supported by the TeX-rule layout: \xrightarrow |
| `\xrightarrow{a}` | display | 10 | 260762 | not supported by the TeX-rule layout: \xrightarrow |
| `\xleftarrow[b]{a}` | text | 10 | 260762 | not supported by the TeX-rule layout: \xleftarrow |
| `\xleftarrow[b]{a}` | display | 10 | 260762 | not supported by the TeX-rule layout: \xleftarrow |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right)` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right)` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left( \frac{\frac12}{\frac34}\right)` | text | 10 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -114688 set 0 0 0.000000 (0), TeX hbox 380294 387287 157909 shift 0 set 0 0 0 (3) |
| `\left( \frac{\frac12}{\frac34}\right)` | display | 10 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 418521 553676 225995 shift 0 set 0 0 0 (3) |
| `\left[ \begin{matrix}a&b\\c&d\end{matrix}\right]` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left[ \begin{matrix}a&b\\c&d\end{matrix}\right]` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left[ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right]` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left[ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right]` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left[ \frac{\frac12}{\frac34}\right]` | text | 10 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -114688 set 0 0 0.000000 (0), TeX hbox 380294 387287 157909 shift 0 set 0 0 0 (3) |
| `\left[ \frac{\frac12}{\frac34}\right]` | display | 10 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 418521 553676 225995 shift 0 set 0 0 0 (3) |
| `\left\{ \begin{matrix}a&b\\c&d\end{matrix}\right\}` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\{ \begin{matrix}a&b\\c&d\end{matrix}\right\}` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\{ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\}` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\{ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\}` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\langle \begin{matrix}a&b\\c&d\end{matrix}\right\rangle` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\langle \begin{matrix}a&b\\c&d\end{matrix}\right\rangle` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\langle \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rangle` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\langle \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rangle` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\| \begin{matrix}a&b\\c&d\end{matrix}\right\|` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\| \begin{matrix}a&b\\c&d\end{matrix}\right\|` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\|` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\|` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\\| \begin{matrix}a&b\\c&d\end{matrix}\right\\|` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\\| \begin{matrix}a&b\\c&d\end{matrix}\right\\|` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\\|` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\\|` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lfloor \begin{matrix}a&b\\c&d\end{matrix}\right\rfloor` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lfloor \begin{matrix}a&b\\c&d\end{matrix}\right\rfloor` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lfloor \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rfloor` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lfloor \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rfloor` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lceil \begin{matrix}a&b\\c&d\end{matrix}\right\rceil` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lceil \begin{matrix}a&b\\c&d\end{matrix}\right\rceil` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lceil \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rceil` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lceil \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rceil` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left/ \begin{matrix}a&b\\c&d\end{matrix}\right\backslash` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left/ \begin{matrix}a&b\\c&d\end{matrix}\right\backslash` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left/ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\backslash` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left/ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\backslash` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\downarrow` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\downarrow` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\downarrow` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\downarrow` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\Uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\updownarrow` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\Uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\updownarrow` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\Uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\updownarrow` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\Uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\updownarrow` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right)` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right)` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right.` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right.` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left( \frac{\frac12}{\frac34}\right.` | text | 10 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -114688 set 0 0 0.000000 (0), TeX hbox 380294 387287 157909 shift 0 set 0 0 0 (3) |
| `\left( \frac{\frac12}{\frac34}\right.` | display | 10 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 418521 553676 225995 shift 0 set 0 0 0 (3) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right.` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right.` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\Downarrow \begin{matrix}a&b\\c&d\end{matrix}\right\Updownarrow` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\Downarrow \begin{matrix}a&b\\c&d\end{matrix}\right\Updownarrow` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\Downarrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\Updownarrow` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\Downarrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\Updownarrow` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\backslash \begin{matrix}a&b\\c&d\end{matrix}\right/` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\backslash \begin{matrix}a&b\\c&d\end{matrix}\right/` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\backslash \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right/` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\backslash \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right/` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lvert \begin{matrix}a&b\\c&d\end{matrix}\right\rvert` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lvert \begin{matrix}a&b\\c&d\end{matrix}\right\rvert` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lvert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rvert` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lvert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rvert` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lVert \begin{matrix}a&b\\c&d\end{matrix}\right\rVert` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lVert \begin{matrix}a&b\\c&d\end{matrix}\right\rVert` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lVert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rVert` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lVert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rVert` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lbrace \begin{matrix}a&b\\c&d\end{matrix}\right\rbrace` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lbrace \begin{matrix}a&b\\c&d\end{matrix}\right\rbrace` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lbrace \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrace` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lbrace \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrace` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lbrack \begin{matrix}a&b\\c&d\end{matrix}\right\rbrack` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lbrack \begin{matrix}a&b\\c&d\end{matrix}\right\rbrack` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\lbrack \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrack` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left\lbrack \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrack` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\left(\begin{array}{cc}a&b\\c&d\end{array}\right)` | text | 10 | 0 | 1.1.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left(\begin{array}{cc}a&b\\c&d\end{array}\right)` | display | 10 | 0 | 1.1.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\left\{\begin{array}{ll}a&b\\c&d\end{array}\right.` | text | 10 | 0 | 1.1.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.913208 (6), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.913208 (9) |
| `\left\{\begin{array}{ll}a&b\\c&d\end{array}\right.` | display | 10 | 0 | 1.1.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.913208 (6), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.913208 (9) |
| `\text{\textbf{a}}` | text | 10 | 5610 | not supported by the TeX-rule layout: text that is not plain characters |
| `\text{\textbf{a}}` | display | 10 | 5610 | not supported by the TeX-rule layout: text that is not plain characters |
| `\text{a$x$b}` | text | 10 | 7209 | not supported by the TeX-rule layout: text that is not plain characters |
| `\text{a$x$b}` | display | 10 | 7209 | not supported by the TeX-rule layout: text that is not plain characters |
| `\boldsymbol{\alpha}` | text | 10 | 233 | not supported by the TeX-rule layout: \boldsymbol |
| `\boldsymbol{\alpha}` | display | 10 | 233 | not supported by the TeX-rule layout: \boldsymbol |
| `\boldsymbol{x}` | text | 10 | 18 | not supported by the TeX-rule layout: \boldsymbol |
| `\boldsymbol{x}` | display | 10 | 18 | not supported by the TeX-rule layout: \boldsymbol |
| `a\hphantom{b}c` | text | 10 | 0 | 2.0: math 0, TeX nothing |
| `a\hphantom{b}c` | display | 10 | 0 | 2.0: math 0, TeX nothing |
| `\smash{\frac12}` | text | 10 | 0 | 1: hbox 418521 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash{\frac12}` | display | 10 | 0 | 1: hbox 484967 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\smash{b}c` | text | 10 | 0 | 2: hbox 281258 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\smash{b}c` | display | 10 | 0 | 2: hbox 281258 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash{x_i}` | text | 10 | 0 | 1: hbox 592744 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash{x_i}` | display | 10 | 0 | 1: hbox 592744 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\hphantom{\frac12}` | text | 10 | 0 | 1.0: math 0, TeX nothing |
| `\hphantom{\frac12}` | display | 10 | 0 | 1.0: math 0, TeX nothing |
| `\smash[t]{\frac12}` | text | 10 | 0 | 1: hbox 418521 0 225995 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash[t]{\frac12}` | display | 10 | 0 | 1: hbox 484967 0 449545 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash[b]{\frac12}` | text | 10 | 0 | 1: hbox 418521 553676 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash[b]{\frac12}` | display | 10 | 0 | 1: hbox 484967 865699 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\:b` | text | 10 | 0 | 2: glue 145632 72816 0 145632 0 subtype 99, TeX glue 145632 72816 0 145632 0 subtype 0 |
| `a\:b` | display | 10 | 0 | 2: glue 145632 72816 0 145632 0 subtype 99, TeX glue 145632 72816 0 145632 0 subtype 0 |
| `a~b` | text | 10 | 0 | 3: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `a~b` | display | 10 | 0 | 3: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `a\mkern18mu b` | text | 10 | 0 | 2: kern 655344 subtype 1, TeX kern 655344 subtype 3 |
| `a\mkern18mu b` | display | 10 | 0 | 2: kern 655344 subtype 1, TeX kern 655344 subtype 3 |
| `a\mkern-3mu b` | text | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX kern -109224 subtype 3 |
| `a\mkern-3mu b` | display | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX kern -109224 subtype 3 |
| `a\kern2pt b` | text | 10 | 0 | 2: glue 131072 0 0 0 0 subtype 0, TeX kern 131072 subtype 1 |
| `a\kern2pt b` | display | 10 | 0 | 2: glue 131072 0 0 0 0 subtype 0, TeX kern 131072 subtype 1 |
| `a\hskip 3pt plus 1pt b` | text | 10 | 2114141 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\hskip 3pt plus 1pt b` | display | 10 | 2114141 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\negthinspace b` | text | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a\negthinspace b` | display | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a\thinspace b` | text | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\thinspace b` | display | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\medspace b` | text | 10 | 0 | 2: glue 145632 72816 0 145632 0 subtype 99, TeX glue 145632 72816 0 145632 0 subtype 0 |
| `a\medspace b` | display | 10 | 0 | 2: glue 145632 72816 0 145632 0 subtype 99, TeX glue 145632 72816 0 145632 0 subtype 0 |
| `a\thickspace b` | text | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 182040 0 0 0 subtype 0 |
| `a\thickspace b` | display | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 182040 0 0 0 subtype 0 |
| `a\negmedspace b` | text | 10 | 0 | 2: glue -145632 -72816 0 -145632 0 subtype 99, TeX glue -145632 -72816 0 -145632 0 subtype 0 |
| `a\negmedspace b` | display | 10 | 0 | 2: glue -145632 -72816 0 -145632 0 subtype 99, TeX glue -145632 -72816 0 -145632 0 subtype 0 |
| `a\negthickspace b` | text | 10 | 0 | 2: glue -182040 -182040 0 0 0 subtype 99, TeX glue -182040 -182040 0 0 0 subtype 0 |
| `a\negthickspace b` | display | 10 | 0 | 2: glue -182040 -182040 0 0 0 subtype 99, TeX glue -182040 -182040 0 0 0 subtype 0 |
| `a\mskip 5mu b` | text | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 0 0 0 0 subtype 0 |
| `a\mskip 5mu b` | display | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 0 0 0 0 subtype 0 |
| `\int f\,dx` | text | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int f\,dx` | display | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int\!f\,dx` | text | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `\int\!f\,dx` | display | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `f\!\left(x\right)` | text | 10 | 0 | 3: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `f\!\left(x\right)` | display | 10 | 0 | 3: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a\enspace b` | text | 10 | 0 | 2: glue 327680 0 0 0 0 subtype 0, TeX kern 327680 subtype 1 |
| `a\enspace b` | display | 10 | 0 | 2: glue 327680 0 0 0 0 subtype 0, TeX kern 327680 subtype 1 |
| `\cdots` | text | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\cdots` | display | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\dots` | text | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\dots` | display | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\dotsb` | text | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\dotsb` | display | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\dotsc` | text | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\dotsc` | display | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\dotsm` | text | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\dotsm` | display | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\dotsi` | text | 10 | 0 | 1: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `\dotsi` | display | 10 | 0 | 1: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `\vdots` | text | 10 | 19661 | not supported by the TeX-rule layout: symbol \varvdots |
| `\vdots` | display | 10 | 19661 | not supported by the TeX-rule layout: symbol \varvdots |
| `\ddots` | text | 10 | 447611 | not supported by the TeX-rule layout: symbol \ddots |
| `\ddots` | display | 10 | 447611 | not supported by the TeX-rule layout: symbol \ddots |
| `1,2,\dots` | text | 10 | 0 | 8: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `1,2,\dots` | display | 10 | 0 | 8: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int\dotsi\int` | text | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `\int\dotsi\int` | display | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a_1,\dots` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a_1,\dots` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `1+2+\dots` | text | 10 | 0 | 10: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `1+2+\dots` | display | 10 | 0 | 10: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `x=\dots` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `x=\dots` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\vdots+x` | text | 10 | 3932 | not supported by the TeX-rule layout: symbol \varvdots |
| `\vdots+x` | display | 10 | 3932 | not supported by the TeX-rule layout: symbol \varvdots |
| `a_{1},\dots,a_{n}=\cdots` | text | 10 | 0 | 15: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a_{1},\dots,a_{n}=\cdots` | display | 10 | 0 | 15: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\pmod{n}` | text | 10 | 0 | 3: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\pmod{n}` | display | 10 | 0 | 3: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\bmod n` | text | 10 | 0 | 2: kern 36408 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\bmod n` | display | 10 | 0 | 2: kern 36408 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\pod{n}` | text | 10 | 0 | 3: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\pod{n}` | display | 10 | 0 | 3: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\equiv b\pmod{n}` | text | 10 | 0 | 7: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\equiv b\pmod{n}` | display | 10 | 0 | 7: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\equiv b\pmod n` | text | 10 | 0 | 7: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\equiv b\pmod n` | display | 10 | 0 | 7: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\equiv b\pod{n}` | text | 10 | 0 | 7: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\equiv b\pod{n}` | display | 10 | 0 | 7: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\equiv b \mod n` | text | 10 | 0 | 7: kern 436896 subtype 1, TeX kern 436896 subtype 3 |
| `a\equiv b \mod n` | display | 10 | 0 | 7: kern 436896 subtype 1, TeX kern 436896 subtype 3 |
| `a\bmod{n+1}` | text | 10 | 0 | 2: kern 36408 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\bmod{n+1}` | display | 10 | 0 | 2: kern 36408 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `x\pmod{\frac12}` | text | 10 | 0 | 3: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `x\pmod{\frac12}` | display | 10 | 0 | 3: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `\pmod{n}` | text | 10 | 0 | 2: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `\pmod{n}` | display | 10 | 0 | 2: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `\pod{n}` | text | 10 | 0 | 2: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `\pod{n}` | display | 10 | 0 | 2: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\bmod b\bmod c` | text | 10 | 0 | 2: kern 36408 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\bmod b\bmod c` | display | 10 | 0 | 2: kern 36408 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `x\equiv y\pmod{m+n}` | text | 10 | 0 | 8: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `x\equiv y\pmod{m+n}` | display | 10 | 0 | 8: kern 291264 subtype 1, TeX kern 291264 subtype 3 |
| `a\notin B` | text | 10 | 138217 | not supported by the TeX-rule layout: \notin |
| `a\notin B` | display | 10 | 138217 | not supported by the TeX-rule layout: \notin |
| `a\longrightarrow b` | text | 10 | 0 | 3.0: hbox 509726 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\longrightarrow b` | display | 10 | 0 | 3.0: hbox 509726 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\Longrightarrow b` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\Longrightarrow b` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\iff b` | text | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 182040 0 0 0 subtype 0 |
| `a\iff b` | display | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 182040 0 0 0 subtype 0 |
| `a\implies b` | text | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 182040 0 0 0 subtype 0 |
| `a\implies b` | display | 10 | 0 | 2: glue 182040 182040 0 0 0 subtype 99, TeX glue 182040 182040 0 0 0 subtype 0 |
| `a\hookrightarrow b` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\hookrightarrow b` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\longleftarrow b` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\longleftarrow b` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\Longleftarrow b` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\Longleftarrow b` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\longmapsto b` | text | 10 | 0 | 4.0: hbox 509726 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\longmapsto b` | display | 10 | 0 | 4.0: hbox 509726 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\longleftrightarrow b` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\longleftrightarrow b` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\Longleftrightarrow b` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\Longleftrightarrow b` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\hookleftarrow b` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\hookleftarrow b` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `f\colon X\hookrightarrow Y` | text | 10 | 0 | 4: kern 72816 subtype 1, TeX glue 72816 0 0 0 0 subtype 0 |
| `f\colon X\hookrightarrow Y` | display | 10 | 0 | 4: kern 72816 subtype 1, TeX glue 72816 0 0 0 0 subtype 0 |
| `x\xrightarrow{f}y` | text | 10 | 238192 | not supported by the TeX-rule layout: \xrightarrow |
| `x\xrightarrow{f}y` | display | 10 | 238192 | not supported by the TeX-rule layout: \xrightarrow |
| `x\xrightarrow[g]{f}y` | text | 10 | 238192 | not supported by the TeX-rule layout: \xrightarrow |
| `x\xrightarrow[g]{f}y` | display | 10 | 238192 | not supported by the TeX-rule layout: \xrightarrow |
| `x\overset{f}{\longrightarrow}y` | text | 10 | 0 | 3.0.3.0: hbox 509726 0 0 shift 0 set 0 0 0.000000 (1), TeX kern 0 subtype 1 |
| `x\overset{f}{\longrightarrow}y` | display | 10 | 0 | 3.0.3.0: hbox 509726 0 0 shift 0 set 0 0 0.000000 (1), TeX kern 0 subtype 1 |
| `A\xleftarrow{\frac12}B` | text | 10 | 165067 | not supported by the TeX-rule layout: \xleftarrow |
| `A\xleftarrow{\frac12}B` | display | 10 | 165067 | not supported by the TeX-rule layout: \xleftarrow |
| `a\cong b` | text | 10 | 32768 | not supported by the TeX-rule layout: symbol \cong |
| `a\cong b` | display | 10 | 32768 | not supported by the TeX-rule layout: symbol \cong |
| `a\models b` | text | 10 | 14326 | not supported by the TeX-rule layout: symbol \models |
| `a\models b` | display | 10 | 14326 | not supported by the TeX-rule layout: symbol \models |
| `\hbar` | text | 10 | 0 | 1.1: kern -327672 subtype 1, TeX kern -327672 subtype 3 |
| `\hbar` | display | 10 | 0 | 1.1: kern -327672 subtype 1, TeX kern -327672 subtype 3 |
| `\checkmark` | text | 10 | 220 | not supported by the TeX-rule layout: symbol \checkmark |
| `\checkmark` | display | 10 | 220 | not supported by the TeX-rule layout: symbol \checkmark |
| `\begin{matrix}a&b\\c&d\end{matrix}` | text | 10 | 0 | 2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{matrix}a&b\\c&d\end{matrix}` | display | 10 | 0 | 2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{bmatrix}a&b\\c&d\end{bmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{bmatrix}a&b\\c&d\end{bmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{Bmatrix}a&b\\c&d\end{Bmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{Bmatrix}a&b\\c&d\end{Bmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{Vmatrix}a&b\\c&d\end{Vmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{Vmatrix}a&b\\c&d\end{Vmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{smallmatrix}a&b\\c&d\end{smallmatrix}` | text | 10 | 221415 | not supported by the TeX-rule layout: this array environment |
| `\begin{smallmatrix}a&b\\c&d\end{smallmatrix}` | display | 10 | 221415 | not supported by the TeX-rule layout: this array environment |
| `\left(\begin{smallmatrix}a&b\\c&d\end{smallmatrix}\right)` | text | 10 | 196617 | not supported by the TeX-rule layout: this array environment |
| `\left(\begin{smallmatrix}a&b\\c&d\end{smallmatrix}\right)` | display | 10 | 196617 | not supported by the TeX-rule layout: this array environment |
| `\begin{pmatrix}1&0&0\\0&1&0\\0&0&1\end{pmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 983041 422343 0 shift 0 set 0 0 0.000000 (7), TeX hbox 983041 550500 235932 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}1&0&0\\0&1&0\\0&0&1\end{pmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 983041 422343 0 shift 0 set 0 0 0.000000 (7), TeX hbox 983041 550500 235932 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}a\\b\end{pmatrix}` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{pmatrix}a\\b\end{pmatrix}` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{pmatrix}a&b\end{pmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 936618 455111 0 shift 0 set 0 0 0.000000 (7), TeX hbox 936618 550500 235932 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}a&b\end{pmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 936618 455111 0 shift 0 set 0 0 0.000000 (7), TeX hbox 936618 550500 235932 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}\frac12&\frac34\\x&y\end{pmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 1073881 553676 225995 shift 0 set 0 0 0.000000 (7), TeX hbox 1073881 553676 235932 shift 0 set 0 0 0 (10) |
| `\begin{pmatrix}\frac12&\frac34\\x&y\end{pmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 1073881 553676 225995 shift 0 set 0 0 0.000000 (7), TeX hbox 1073881 553676 235932 shift 0 set 0 0 0 (10) |
| `\begin{bmatrix}x^2&\sum_i y_i\\\sqrt{z}&w\end{bmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 2214042 491524 196611 shift 0 set 0 0 0.000000 (11), TeX hbox 2214042 550500 235932 shift 0 set 0 0 0 (14) |
| `\begin{bmatrix}x^2&\sum_i y_i\\\sqrt{z}&w\end{bmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 2214042 491524 196611 shift 0 set 0 0 0.000000 (11), TeX hbox 2214042 550500 235932 shift 0 set 0 0 0 (14) |
| `\begin{pmatrix}1&\cdots&n\\\vdots&\ddots&\vdots\\m&\cdots&mn\end{pmatrix}` | text | 10 | 33809 | not supported by the TeX-rule layout: symbol \varvdots |
| `\begin{pmatrix}1&\cdots&n\\\vdots&\ddots&\vdots\\m&\cdots&mn\end{pmatrix}` | display | 10 | 33809 | not supported by the TeX-rule layout: symbol \varvdots |
| `\begin{vmatrix}a&b&c\\d&e&f\\g&h&i\end{vmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\begin{vmatrix}a&b&c\\d&e&f\\g&h&i\end{vmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 1032951 455111 0 shift 0 set 1 2 0.734962 (7), TeX hbox 1032951 550500 235932 shift 0 set 1 2 0.734962 (7) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}^2` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}^2` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}\begin{pmatrix}x\\y\end{pmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}\begin{pmatrix}x\\y\end{pmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 996466 455111 0 shift 0 set 1 2 0.456604 (7), TeX hbox 996466 550500 235932 shift 0 set 1 2 0.456604 (10) |
| `\begin{matrix}abc&d\\e&fghij\end{matrix}` | text | 10 | 0 | 2.0.3: hbox 2293624 455111 0 shift 0 set 1 2 9.896530 (7), TeX hbox 2293624 550500 235932 shift 0 set 1 2 9.896530 (10) |
| `\begin{matrix}abc&d\\e&fghij\end{matrix}` | display | 10 | 0 | 2.0.3: hbox 2293624 455111 0 shift 0 set 1 2 9.896530 (7), TeX hbox 2293624 550500 235932 shift 0 set 1 2 9.896530 (10) |
| `\begin{cases}a&x>0\\b&x\le0\end{cases}` | text | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}a&x>0\\b&x\le0\end{cases}` | display | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `f(x)=\begin{cases}1&x>0\\0&\text{otherwise}\end{cases}` | text | 10 | 0 | 9.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `f(x)=\begin{cases}1&x>0\\0&\text{otherwise}\end{cases}` | display | 10 | 0 | 9.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}\frac12&a\\\sqrt{x}&b\\c&d\end{cases}` | text | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}\frac12&a\\\sqrt{x}&b\\c&d\end{cases}` | display | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}a\end{cases}` | text | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}a\end{cases}` | display | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}x&\text{if }x\ge0,\\-x&\text{if }x<0\end{cases}` | text | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}x&\text{if }x\ge0,\\-x&\text{if }x<0\end{cases}` | display | 10 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{array}{lcr}a&b&c\\dd&ee&ff\end{array}` | text | 10 | 0 | 1.0.3: hbox 1265666 455111 0 shift 0 set 1 2 2.510437 (7), TeX hbox 1265666 550500 235932 shift 0 set 1 2 2.510437 (7) |
| `\begin{array}{lcr}a&b&c\\dd&ee&ff\end{array}` | display | 10 | 0 | 1.0.3: hbox 1265666 455111 0 shift 0 set 1 2 2.510437 (7), TeX hbox 1265666 550500 235932 shift 0 set 1 2 2.510437 (7) |
| `\begin{array}{c}a\\b\end{array}` | text | 10 | 0 | 1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{c}a\\b\end{array}` | display | 10 | 0 | 1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{l}a\\bbb\end{array}` | text | 10 | 0 | 1.0.1.5: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{l}a\\bbb\end{array}` | display | 10 | 0 | 1.0.1.5: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{r}a\\bbb\end{array}` | text | 10 | 0 | 1.0.1.6: glue 327680 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{array}{r}a\\bbb\end{array}` | display | 10 | 0 | 1.0.1.6: glue 327680 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{array}{cc}a&b\end{array}` | text | 10 | 0 | 1.0.3: hbox 936618 455111 0 shift 0 set 0 0 0.000000 (7), TeX hbox 936618 550500 235932 shift 0 set 0 0 0 (7) |
| `\begin{array}{cc}a&b\end{array}` | display | 10 | 0 | 1.0.3: hbox 936618 455111 0 shift 0 set 0 0 0.000000 (7), TeX hbox 936618 550500 235932 shift 0 set 0 0 0 (7) |
| `\begin{array}{rl}x&=1\\yyy&=2\end{array}` | text | 10 | 0 | 1.0.3: hbox 1674807 422343 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1674807 550500 235932 shift 0 set 0 0 0 (11) |
| `\begin{array}{rl}x&=1\\yyy&=2\end{array}` | display | 10 | 0 | 1.0.3: hbox 1674807 422343 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1674807 550500 235932 shift 0 set 0 0 0 (11) |
| `\begin{array}{c\|c}a&b\\\hline c&d\end{array}` | text | 10 | 13107 | not supported by the TeX-rule layout: array rules |
| `\begin{array}{c\|c}a&b\\\hline c&d\end{array}` | display | 10 | 13107 | not supported by the TeX-rule layout: array rules |
| `\begin{array}{ccc}\frac12&x&\sum\\a&\sqrt{b}&c\end{array}` | text | 10 | 0 | 1.0.3: hbox 1482753 282168 0 shift 0 set 1 2 3.454872 (7), TeX hbox 1482753 553676 235932 shift 0 set 1 2 3.454872 (7) |
| `\begin{array}{ccc}\frac12&x&\sum\\a&\sqrt{b}&c\end{array}` | display | 10 | 0 | 1.0.3: hbox 1482753 282168 0 shift 0 set 1 2 3.454872 (7), TeX hbox 1482753 553676 235932 shift 0 set 1 2 3.454872 (7) |
| `\begin{array}{lcr}1&22&333\\4444&55&6\end{array}` | text | 10 | 0 | 1.0.3: hbox 1310722 422343 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1310722 550500 235932 shift 0 set 0 0 0 (8) |
| `\begin{array}{lcr}1&22&333\\4444&55&6\end{array}` | display | 10 | 0 | 1.0.3: hbox 1310722 422343 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1310722 550500 235932 shift 0 set 0 0 0 (8) |
| `\begin{array}[t]{c}a\\b\end{array}` | text | 10 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲t]{c}a\\b\end{a… |
| `\begin{array}[t]{c}a\\b\end{array}` | display | 10 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲t]{c}a\\b\end{a… |
| `\begin{array}[b]{c}a\\b\end{array}` | text | 10 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲b]{c}a\\b\end{a… |
| `\begin{array}[b]{c}a\\b\end{array}` | display | 10 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲b]{c}a\\b\end{a… |
| `\begin{array}{@{}c@{}}a\end{array}` | text | 10 | none | KaTeX parse error: Unknown column alignment: @ at position 15: \begin{array}{@̲{}c@{}}a\end{ar… |
| `\begin{array}{@{}c@{}}a\end{array}` | display | 10 | none | KaTeX parse error: Unknown column alignment: @ at position 15: \begin{array}{@̲{}c@{}}a\end{ar… |
| `\begin{array}{c@{\,}c}a&b\end{array}` | text | 10 | none | KaTeX parse error: Unknown column alignment: @ at position 16: \begin{array}{c@̲{\,}c}a&b\end{a… |
| `\begin{array}{c@{\,}c}a&b\end{array}` | display | 10 | none | KaTeX parse error: Unknown column alignment: @ at position 16: \begin{array}{c@̲{\,}c}a&b\end{a… |
| `\substack{a\\b}` | text | 10 | 123410 | not supported by the TeX-rule layout: array cells in script style |
| `\substack{a\\b}` | display | 10 | 123410 | not supported by the TeX-rule layout: array cells in script style |
| `\sum_{\substack{a\\b}}` | text | 10 | 81888 | not supported by the TeX-rule layout: array cells in script style |
| `\sum_{\substack{a\\b}}` | display | 10 | 97874 | not supported by the TeX-rule layout: array cells in script style |
| `\begin{aligned}a&=b\\c&=d\end{aligned}` | text | 10 | 102 | not supported by the TeX-rule layout: this array environment |
| `\begin{aligned}a&=b\\c&=d\end{aligned}` | display | 10 | 102 | not supported by the TeX-rule layout: this array environment |
| `\begin{gathered}a\\bb\end{gathered}` | text | 10 | 218 | not supported by the TeX-rule layout: this array environment |
| `\begin{gathered}a\\bb\end{gathered}` | display | 10 | 218 | not supported by the TeX-rule layout: this array environment |
| `\overset{\mathrm{def}}{=}` | text | 10 | 0 | 1.0.3.1: char cmr10 655360 61 509726 240435 -87245, TeX kern 0 subtype 1 |
| `\overset{\mathrm{def}}{=}` | display | 10 | 0 | 1.0.3.1: char cmr10 655360 61 509726 240435 -87245, TeX kern 0 subtype 1 |
| `\boxed{x}` | text | 10 | 52118 | not supported by the TeX-rule layout: \boxed |
| `\boxed{x}` | display | 10 | 52118 | not supported by the TeX-rule layout: \boxed |
| `\boxed{\frac12}` | text | 10 | 52429 | not supported by the TeX-rule layout: \boxed |
| `\boxed{\frac12}` | display | 10 | 52429 | not supported by the TeX-rule layout: \boxed |
| `\fbox{x}` | text | 10 | 52428 | not supported by the TeX-rule layout: \fbox |
| `\fbox{x}` | display | 10 | 52428 | not supported by the TeX-rule layout: \fbox |
| `\tfrac{1}{2}\,\cdot\,x` | text | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\tfrac{1}{2}\,\cdot\,x` | display | 10 | 0 | 2: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\left(a\atop b\right)` | text | 10 | 42032 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `\left(a\atop b\right)` | display | 10 | 32 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\over b` | text | 10 | 41592 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\over b` | display | 10 | 223582 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\over b}` | text | 10 | 41592 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\over b}` | display | 10 | 327 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\choose b}` | text | 10 | 42032 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\choose b}` | display | 10 | 119 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\above 1pt b}` | text | 10 | 41592 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\above 1pt b}` | display | 10 | 327 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\overwithdelims() b}` | text | 10 | none | KaTeX parse error: Undefined control sequence: \overwithdelims at position 3: {a\̲o̲v̲e̲r̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲() b} |
| `{a\overwithdelims() b}` | display | 10 | none | KaTeX parse error: Undefined control sequence: \overwithdelims at position 3: {a\̲o̲v̲e̲r̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲() b} |
| `{a\atopwithdelims[] b}` | text | 10 | none | KaTeX parse error: Undefined control sequence: \atopwithdelims at position 3: {a\̲a̲t̲o̲p̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲[] b} |
| `{a\atopwithdelims[] b}` | display | 10 | none | KaTeX parse error: Undefined control sequence: \atopwithdelims at position 3: {a\̲a̲t̲o̲p̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲[] b} |
| `{a\brace b}` | text | 10 | 42032 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\brace b}` | display | 10 | 267 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\brack b}` | text | 10 | 41158 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\brack b}` | display | 10 | 557 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `\mathchar"7141` | text | 10 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"7141 |
| `\mathchar"7141` | display | 10 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"7141 |
| `\delimiter"4266308` | text | 10 | none | KaTeX parse error: Undefined control sequence: \delimiter at position 1: \̲d̲e̲l̲i̲m̲i̲t̲e̲r̲"4266308 |
| `\delimiter"4266308` | display | 10 | none | KaTeX parse error: Undefined control sequence: \delimiter at position 1: \̲d̲e̲l̲i̲m̲i̲t̲e̲r̲"4266308 |
| `\radical"270370{x}` | text | 10 | none | KaTeX parse error: Undefined control sequence: \radical at position 1: \̲r̲a̲d̲i̲c̲a̲l̲"270370{x} |
| `\radical"270370{x}` | display | 10 | none | KaTeX parse error: Undefined control sequence: \radical at position 1: \̲r̲a̲d̲i̲c̲a̲l̲"270370{x} |
| `\skew{3}\hat{x}` | text | 10 | none | KaTeX parse error: Undefined control sequence: \skew at position 1: \̲s̲k̲e̲w̲{3}\hat{x} |
| `\skew{3}\hat{x}` | display | 10 | none | KaTeX parse error: Undefined control sequence: \skew at position 1: \̲s̲k̲e̲w̲{3}\hat{x} |
| `\vcenter{\hbox{x}}` | text | 10 | 144 | not supported by the TeX-rule layout: \vcenter |
| `\vcenter{\hbox{x}}` | display | 10 | 144 | not supported by the TeX-rule layout: \vcenter |
| `\raise2pt\hbox{x}` | text | 10 | none | KaTeX parse error: Undefined control sequence: \raise at position 1: \̲r̲a̲i̲s̲e̲2pt\hbox{x} |
| `\raise2pt\hbox{x}` | display | 10 | none | KaTeX parse error: Undefined control sequence: \raise at position 1: \̲r̲a̲i̲s̲e̲2pt\hbox{x} |
| `\lower2pt\hbox{x}` | text | 10 | none | KaTeX parse error: Undefined control sequence: \lower at position 1: \̲l̲o̲w̲e̲r̲2pt\hbox{x} |
| `\lower2pt\hbox{x}` | display | 10 | none | KaTeX parse error: Undefined control sequence: \lower at position 1: \̲l̲o̲w̲e̲r̲2pt\hbox{x} |
| `\mathsurround=3pt a` | text | 10 | none | KaTeX parse error: Undefined control sequence: \mathsurround at position 1: \̲m̲a̲t̲h̲s̲u̲r̲r̲o̲u̲n̲d̲=3pt a |
| `\mathsurround=3pt a` | display | 10 | none | KaTeX parse error: Undefined control sequence: \mathsurround at position 1: \̲m̲a̲t̲h̲s̲u̲r̲r̲o̲u̲n̲d̲=3pt a |
| `\rule{1pt}{1em}` | text | 10 | 0 | not supported by the TeX-rule layout: \rule |
| `\rule{1pt}{1em}` | display | 10 | 0 | not supported by the TeX-rule layout: \rule |
| `\rule[-2pt]{3pt}{2pt}` | text | 10 | 0 | not supported by the TeX-rule layout: \rule |
| `\rule[-2pt]{3pt}{2pt}` | display | 10 | 0 | not supported by the TeX-rule layout: \rule |
| `x\hbox to 10pt{\hfil a}y` | text | 10 | none | KaTeX parse error: Undefined control sequence: \hfil at position 16: x\hbox to 10pt{\̲h̲f̲i̲l̲ ̲a}y |
| `x\hbox to 10pt{\hfil a}y` | display | 10 | none | KaTeX parse error: Undefined control sequence: \hfil at position 16: x\hbox to 10pt{\̲h̲f̲i̲l̲ ̲a}y |
| `\mathchar"0161` | text | 10 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"0161 |
| `\mathchar"0161` | display | 10 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"0161 |
| `\fam1 a` | text | 10 | none | KaTeX parse error: Undefined control sequence: \fam at position 1: \̲f̲a̲m̲1 a |
| `\fam1 a` | display | 10 | none | KaTeX parse error: Undefined control sequence: \fam at position 1: \̲f̲a̲m̲1 a |
| `\hbox{$x^2$}` | text | 10 | 31549 | not supported by the TeX-rule layout: a box that is not plain text |
| `\hbox{$x^2$}` | display | 10 | 31549 | not supported by the TeX-rule layout: a box that is not plain text |
| `\vrule` | text | 10 | none | KaTeX parse error: Undefined control sequence: \vrule at position 1: \̲v̲r̲u̲l̲e̲ |
| `\vrule` | display | 10 | none | KaTeX parse error: Undefined control sequence: \vrule at position 1: \̲v̲r̲u̲l̲e̲ |
| `a\nonscript\mskip 4mu b` | text | 10 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 2: a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip 4mu b |
| `a\nonscript\mskip 4mu b` | display | 10 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 2: a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip 4mu b |
| `x_{a\nonscript\mskip4mu b}` | text | 10 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 5: x_{a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip4mu b} |
| `x_{a\nonscript\mskip4mu b}` | display | 10 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 5: x_{a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip4mu b} |
| `\mathbin{\ }` | text | 10 | 0 | 1.0: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `\mathbin{\ }` | display | 10 | 0 | 1.0: glue 218235 109117 0 72745 0 subtype 0, TeX glue 218235 109117 0 72745 0 subtype 13 |
| `\int_0^1 f(x)\,dx` | text | 10 | 0 | 9: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int_0^1 f(x)\,dx` | display | 10 | 0 | 9: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-\lambda t}\,dt = 1/\lambda` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-\lambda t}\,dt = 1/\lambda` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int_0^{\infty} \sum_{k=0}^{\infty} e^{-(k+1)\lambda t}\,dt = \sum_{k=1}^{\infty} \frac{1}{k\lambda},` | text | 10 | 0 | 9: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\int_0^{\infty} \sum_{k=0}^{\infty} e^{-(k+1)\lambda t}\,dt = \sum_{k=1}^{\infty} \frac{1}{k\lambda},` | display | 10 | 0 | 8: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\log_2 (n!)` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 (n!)` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Omega(n \log n)` | text | 10 | 0 | 5.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Omega(n \log n)` | display | 10 | 0 | 5.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `Q(t) = c\rho \int_0^L u(x,t)\,dx` | text | 10 | 0 | 21: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `Q(t) = c\rho \int_0^L u(x,t)\,dx` | display | 10 | 0 | 21: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `n = 1, 2, \dots` | text | 10 | 0 | 12: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `n = 1, 2, \dots` | display | 10 | 0 | 12: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `u(x,t) = \sum_{n=1}^{\infty} b_n \sin\frac{n\pi x}{L}\, e^{-\kappa n^2\pi^2 t/L^2},` | text | 10 | 0 | 17.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `u(x,t) = \sum_{n=1}^{\infty} b_n \sin\frac{n\pi x}{L}\, e^{-\kappa n^2\pi^2 t/L^2},` | display | 10 | 0 | 16.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_n = \frac{2}{L}\int_0^L u(x,0)\sin\frac{n\pi x}{L}\,dx.` | text | 10 | 0 | 19.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_n = \frac{2}{L}\int_0^L u(x,0)\sin\frac{n\pi x}{L}\,dx.` | display | 10 | 0 | 19.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_1 \sin(\pi x/L)` | text | 10 | 0 | 4.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_1 \sin(\pi x/L)` | display | 10 | 0 | 4.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a+\cdots.` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a+\cdots.` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\left(a,\dots\right)` | text | 10 | 0 | 1.5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\left(a,\dots\right)` | display | 10 | 0 | 1.5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\sqrt{\begin{matrix}a\\b\\c\end{matrix}}` | text | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\end{matrix}}` | display | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\end{matrix}}` | text | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\end{matrix}}` | display | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}` | text | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}` | display | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\end{matrix}}` | text | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\end{matrix}}` | display | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\end{matrix}}` | text | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\end{matrix}}` | display | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}}` | text | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}}` | display | 10 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\sqrt{\sqrt{\dfrac{\dfrac ab}{c}}}}` | text | 10 | 0 | 1.1.3.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\sqrt{\sqrt{\sqrt{\dfrac{\dfrac ab}{c}}}}` | display | 10 | 0 | 1.1.3.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\sqrt{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | text | 10 | 0 | 1.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\sqrt{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | display | 10 | 0 | 1.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\sqrt[3]{\sum_{i=1}^{n} x_i^3}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\sum_{i=1}^{n} x_i^3}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\begin{matrix}a\\b\\c\\d\end{matrix}}` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\begin{matrix}a\\b\\c\\d\end{matrix}}` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}` | text | 10 | 0 | 2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}` | display | 10 | 0 | 2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x^{y^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}}` | text | 10 | 0 | 2.2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x^{y^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}}` | display | 10 | 0 | 2.2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x_{\sqrt{\dfrac{\dfrac ab}{c}}}` | text | 10 | 0 | 2.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `x_{\sqrt{\dfrac{\dfrac ab}{c}}}` | display | 10 | 0 | 2.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\sqrt{\int_0^1 \dfrac{\dfrac ab}{c}\,dx}+1` | text | 10 | 0 | 1.1.3.3.0.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\sqrt{\int_0^1 \dfrac{\dfrac ab}{c}\,dx}+1` | display | 10 | 0 | 1.1.3.3.0.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\frac{1}{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | text | 10 | 0 | 1.0.1.4.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\frac{1}{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | display | 10 | 0 | 1.0.1.4.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\left(\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}\right)^2` | text | 10 | 0 | 1.1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}\right)^2` | display | 10 | 0 | 1.1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}^{2}_{i}` | text | 10 | 0 | 1.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}^{2}_{i}` | display | 10 | 0 | 1.1.3.0.1.0.0.0: hbox 78643 0 0 shift -163840 set 0 0 0.000000 (0), TeX hbox 503702 725524 449545 shift 0 set 0 0 0 (3) |
| `\left(\begin{matrix}a\\b\\c\end{matrix}\right)` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\end{matrix}\right)` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right)` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right)` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right)` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right)` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\end{matrix}\right]` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\end{matrix}\right]` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right]` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right]` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right]` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right]` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\end{matrix}\right\}` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\end{matrix}\right\}` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\}` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\}` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\}` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\}` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\end{matrix}\right\|` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\end{matrix}\right\|` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\|` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\|` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\|` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\|` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\end{matrix}\right\\|` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\end{matrix}\right\\|` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\\|` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\\|` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\\|` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\\|` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\end{matrix}\right\rfloor` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\end{matrix}\right\rfloor` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rfloor` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rfloor` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rfloor` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rfloor` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\end{matrix}\right\downarrow` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\end{matrix}\right\downarrow` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\downarrow` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\downarrow` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\downarrow` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\downarrow` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\end{matrix}\right\Updownarrow` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\end{matrix}\right\Updownarrow` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\Updownarrow` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\Updownarrow` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\Updownarrow` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\Updownarrow` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\end{matrix}\right\rmoustache` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\end{matrix}\right\rmoustache` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rmoustache` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rmoustache` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rmoustache` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rmoustache` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\end{matrix}\right\rgroup` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\end{matrix}\right\rgroup` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rgroup` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rgroup` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rgroup` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rgroup` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\end{matrix}\right\rangle` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\end{matrix}\right\rangle` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rangle` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rangle` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rangle` | text | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rangle` | display | 10 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\operatorname{max}_x f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{max}_x f` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{lim}_{n} a_n` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{lim}_{n} a_n` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sup}_x^y f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sup}_x^y f` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{max}_x f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{max}_x f` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{det}_n A` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{det}_n A` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_x f` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_x f` | display | 10 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}_n A` | text | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}_n A` | display | 10 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a\negthickspace b` | text | 10 | 0 | 2: glue -182040 -182040 0 0 0 subtype 99, TeX glue -182040 -182040 0 0 0 subtype 0 |
| `a\negthickspace b` | display | 10 | 0 | 2: glue -182040 -182040 0 0 0 subtype 99, TeX glue -182040 -182040 0 0 0 subtype 0 |
| `a\negmedspace b` | text | 10 | 0 | 2: glue -145632 -72816 0 -145632 0 subtype 99, TeX glue -145632 -72816 0 -145632 0 subtype 0 |
| `a\negmedspace b` | display | 10 | 0 | 2: glue -145632 -72816 0 -145632 0 subtype 99, TeX glue -145632 -72816 0 -145632 0 subtype 0 |
| `a\negthinspace b` | text | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a\negthinspace b` | display | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a\negthickspace\negmedspace b` | text | 10 | 0 | 2: glue -182040 -182040 0 0 0 subtype 99, TeX glue -182040 -182040 0 0 0 subtype 0 |
| `a\negthickspace\negmedspace b` | display | 10 | 0 | 2: glue -182040 -182040 0 0 0 subtype 99, TeX glue -182040 -182040 0 0 0 subtype 0 |
| `x_{a\negthickspace b}` | text | 10 | 0 | 2.1: glue -149175 -149175 0 0 0 subtype 99, TeX glue -149175 -149175 0 0 0 subtype 0 |
| `x_{a\negthickspace b}` | display | 10 | 0 | 2.1: glue -149175 -149175 0 0 0 subtype 99, TeX glue -149175 -149175 0 0 0 subtype 0 |
| `\sqrt[3]{a\cdots b}+(c\cdots)` | text | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{a\cdots b}+(c\cdots)` | display | 10 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x_{a\cdots b}^{(c\cdots)}` | text | 10 | 0 | 2.0.3: glue 89505 0 0 0 0 subtype 99, TeX glue 89505 0 0 0 0 subtype 0 |
| `x_{a\cdots b}^{(c\cdots)}` | display | 10 | 0 | 2.0.3: glue 89505 0 0 0 0 subtype 99, TeX glue 89505 0 0 0 0 subtype 0 |
| `a\cdots\, b` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots\, b` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `(a\ldots\,)` | text | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `(a\ldots\,)` | display | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots\,` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots\,` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a+\cdots` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a+\cdots` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dots` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dots` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `(a\dots)` | text | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `(a\dots)` | display | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `[a,\cdots]` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `[a,\cdots]` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\{a,\dotsc\}` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\{a,\dotsc\}` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\langle a,\dotso\rangle` | text | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\langle a,\dotso\rangle` | display | 10 | 0 | 6: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\lfloor a\cdots\rfloor^2` | text | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\lfloor a\cdots\rfloor^2` | display | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\left(a\cdots\right)+\cdots` | text | 10 | 0 | 1.4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\left(a\cdots\right)+\cdots` | display | 10 | 0 | 1.4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\{a\cdots\}_i` | text | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\{a\cdots\}_i` | display | 10 | 0 | 5: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots\rbrace` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots\rbrace` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots\bigr)` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots\bigr)` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots\bigl(b` | text | 10 | 0 | 5.1: hbox 300375 26213 760226 shift -530846 set 0 0 0.000000 (1), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (3) |
| `a\cdots\bigl(b` | display | 10 | 0 | 5.1: hbox 300375 26213 760226 shift -530846 set 0 0 0.000000 (1), TeX hbox 300375 557059 229380 shift 0 set 0 0 0 (3) |
| `a\cdots,b` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots,b` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dotso,b` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dotso,b` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dotsc;b` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dotsc;b` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dotsb.` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dotsb.` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dotsm)` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dotsm)` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\dotsi)` | text | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a\dotsi)` | display | 10 | 0 | 2: glue -109224 0 0 0 0 subtype 99, TeX glue -109224 0 0 0 0 subtype 0 |
| `a\cdots)^2` | text | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\cdots)^2` | display | 10 | 0 | 4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\frac{a\cdots}{(b\cdots)}` | text | 10 | 0 | 1.0.1.4.3: glue 89505 0 0 0 0 subtype 99, TeX glue 89505 0 0 0 0 subtype 0 |
| `\frac{a\cdots}{(b\cdots)}` | display | 10 | 0 | 1.0.1.4.4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\left[\displaystyle a\cdots\right]` | text | 10 | 0 | 1.4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\left[\displaystyle a\cdots\right]` | display | 10 | 0 | 1.4: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `\begin{pmatrix}a&\cdots\\ \cdots&b\end{pmatrix}` | text | 10 | 0 | 1.2.0.3: hbox 1419943 291271 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1419943 550500 235932 shift 0 set 0 0 0 (10) |
| `\begin{pmatrix}a&\cdots\\ \cdots&b\end{pmatrix}` | display | 10 | 0 | 1.2.0.3: hbox 1419943 291271 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1419943 550500 235932 shift 0 set 0 0 0 (10) |
| `a_1\cdots a_n\cdots` | text | 10 | 0 | 10: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a_1\cdots a_n\cdots` | display | 10 | 0 | 10: glue 109224 0 0 0 0 subtype 99, TeX glue 109224 0 0 0 0 subtype 0 |
| `a\longleftrightarrow b` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `a\longleftrightarrow b` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `x\longmapsto y` | text | 10 | 0 | 4.0: hbox 509726 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `x\longmapsto y` | display | 10 | 0 | 4.0: hbox 509726 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `x\hookrightarrow y` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `x\hookrightarrow y` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `x\hookleftarrow y` | text | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `x\hookleftarrow y` | display | 10 | 0 | 4.0: kern -109224 subtype 1, TeX kern -109224 subtype 3 |
| `\hat{\hat{AB}}` | text | 10 | 0 | 1.2.2.1: kern 109230 subtype 0, TeX kern 109230 subtype 1 |
| `\hat{\hat{AB}}` | display | 10 | 0 | 1.2.2.1: kern 109230 subtype 0, TeX kern 109230 subtype 1 |
| `\hat{\hat{x}}^2` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\hat{\hat{x}}^2` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\bar{\hat{x}}_i` | text | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\bar{\hat{x}}_i` | display | 10 | 0 | 1.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `e^{\hat{\hat{x}}}` | text | 10 | 0 | 2.0.2.2.1: kern 28216 subtype 0, TeX kern 28216 subtype 1 |
| `e^{\hat{\hat{x}}}` | display | 10 | 0 | 2.0.2.2.1: kern 28216 subtype 0, TeX kern 28216 subtype 1 |
| `\hat{\bar{\dot{x}}}` | text | 10 | 0 | 1.2.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\hat{\bar{\dot{x}}}` | display | 10 | 0 | 1.2.2.2.1: kern 36410 subtype 0, TeX kern 36410 subtype 1 |
| `\hat{\bar{\mathbf{x}}}` | text | 10 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hat{\bar{\mathbf{x}}}` | display | 10 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hat{\bar{\mathcal{A}}}` | text | 10 | 0 | 1.2.2.1: kern 254870 subtype 0, TeX kern 254870 subtype 1 |
| `\hat{\bar{\mathcal{A}}}` | display | 10 | 0 | 1.2.2.1: kern 254870 subtype 0, TeX kern 254870 subtype 1 |
| `\hat{\hat{x_1}}` | text | 10 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hat{\hat{x_1}}` | display | 10 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ointop_C f` | text | 10 | none | KaTeX parse error: Undefined control sequence: \ointop at position 1: \̲o̲i̲n̲t̲o̲p̲_C f |
| `\ointop_C f` | display | 10 | none | KaTeX parse error: Undefined control sequence: \ointop at position 1: \̲o̲i̲n̲t̲o̲p̲_C f |
| `\hbar\omega` | text | 10 | 0 | 1.1: kern -327672 subtype 1, TeX kern -327672 subtype 3 |
| `\hbar\omega` | display | 10 | 0 | 1.1: kern -327672 subtype 1, TeX kern -327672 subtype 3 |
| `x^{\hbar}` | text | 10 | 0 | 2.1: kern -268515 subtype 1, TeX kern -268515 subtype 3 |
| `x^{\hbar}` | display | 10 | 0 | 2.1: kern -268515 subtype 1, TeX kern -268515 subtype 3 |
| `\frac{\sin x}{x}` | text | 11 | 0 | 1.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\frac{\sin x}{x}` | display | 11 | 0 | 1.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\frac{a}{\frac{b}{c}}` | text | 11 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 377150 487413 205608 shift 0 set 0 0 0 (3) |
| `\frac{a}{\frac{b}{c}}` | display | 11 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 398559 646638 247464 shift 0 set 0 0 0 (3) |
| `\int_a^b g(x)\,dx` | text | 11 | 0 | 9: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int_a^b g(x)\,dx` | display | 11 | 0 | 9: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-x}\,dx` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-x}\,dx` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\iint_D` | text | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iint_D` | display | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\lim_{n\to\infty} a_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty} a_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to 0} \frac{\sin x}{x}` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to 0} \frac{\sin x}{x}` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{i} x_i` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{i} x_i` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min(a,b)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min(a,b)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in A} f(x)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in A} f(x)` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf S` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf S` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n} a_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n} a_n` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det A` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det A` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd(a,b)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd(a,b)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\theta` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\theta` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp(x)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp(x)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Var}(X)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Var}(X)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sqrt[3]{2}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{2}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\bigl(x\bigr)` | text | 11 | 0 | 1.1: hbox 328910 28704 832447 shift -581275 set 0 0 0.000000 (1), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (3) |
| `\bigl(x\bigr)` | display | 11 | 0 | 1.1: hbox 328910 28704 832447 shift -581275 set 0 0 0.000000 (1), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (3) |
| `\Bigl(x\Bigr)` | text | 11 | 0 | 1.1: hbox 428579 28704 1263023 shift -796563 set 0 0 0.000000 (1), TeX hbox 428579 825267 466460 shift 0 set 0 0 0 (3) |
| `\Bigl(x\Bigr)` | display | 11 | 0 | 1.1: hbox 428579 28704 1263023 shift -796563 set 0 0 0.000000 (1), TeX hbox 428579 825267 466460 shift 0 set 0 0 0 (3) |
| `a\,b` | text | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\,b` | display | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\;b` | text | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 199335 0 0 0 subtype 0 |
| `a\;b` | display | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 199335 0 0 0 subtype 0 |
| `a\!b` | text | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a\!b` | display | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a\ b` | text | 11 | 0 | 2: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `a\ b` | display | 11 | 0 | 2: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `\,dx` | text | 11 | 0 | 1: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\,dx` | display | 11 | 0 | 1: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `f(x)\,dx` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `f(x)\,dx` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{bmatrix}1&0\\0&1\end{bmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1014170 462465 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1014170 623900 267389 shift 0 set 0 0 0 (10) |
| `\begin{bmatrix}1&0\\0&1\end{bmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1014170 462465 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1014170 623900 267389 shift 0 set 0 0 0 (10) |
| `\begin{vmatrix}a&b\\c&d\end{vmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{vmatrix}a&b\\c&d\end{vmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\binom{n}{k}` | text | 11 | 0 | 1.0: hbox 995820 609979 251172 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\binom{n}{k}` | display | 11 | 0 | 1.0: hbox 1487238 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\binom{2n}{n}` | text | 11 | 0 | 1.0: hbox 1274352 656305 251172 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\binom{2n}{n}` | display | 11 | 0 | 1.0: hbox 1846048 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\begin{cases}1 & x>0\\0 & x\le 0\end{cases}` | text | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}1 & x>0\\0 & x\le 0\end{cases}` | display | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\mathbb{P}(\|X-\mu\|\ge t)\le \frac{\operatorname{Var}(X)}{t^2}` | text | 11 | 0 | 19.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\mathbb{P}(\|X-\mu\|\ge t)\le \frac{\operatorname{Var}(X)}{t^2}` | display | 11 | 0 | 19.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 (n!) = n\log_2 n - n\log_2 e + O(\log n)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 (n!) = n\log_2 n - n\log_2 e + O(\log n)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x \equiv 3 \pmod{11}` | text | 11 | 0 | 7: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `x \equiv 3 \pmod{11}` | display | 11 | 0 | 7: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `f\colon A\to B` | text | 11 | 0 | 4: kern 79734 subtype 1, TeX glue 79734 0 0 0 0 subtype 0 |
| `f\colon A\to B` | display | 11 | 0 | 4: kern 79734 subtype 1, TeX glue 79734 0 0 0 0 subtype 0 |
| `\forall \varepsilon>0\ \exists \delta>0` | text | 11 | 0 | 7: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `\forall \varepsilon>0\ \exists \delta>0` | display | 11 | 0 | 7: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `\overline{\lim} a_n` | text | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\overline{\lim} a_n` | display | 11 | 0 | 1.3.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\int_{-\infty}^{\infty} e^{-x^2}\,dx=\sqrt{\pi}` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int_{-\infty}^{\infty} e^{-x^2}\,dx=\sqrt{\pi}` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `(1+x)^n=\sum_{k=0}^n \binom{n}{k}x^k` | text | 11 | 0 | 15.0: hbox 995820 609979 251172 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `(1+x)^n=\sum_{k=0}^n \binom{n}{k}x^k` | display | 11 | 0 | 14.0: hbox 1487238 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `O(n\log n)` | text | 11 | 0 | 6.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `O(n\log n)` | display | 11 | 0 | 6.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det(A-\lambda I)=0` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det(A-\lambda I)=0` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a,\ b` | text | 11 | 0 | 3: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `a,\ b` | display | 11 | 0 | 3: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `a\lim b` | text | 11 | 0 | 3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a\lim b` | display | 11 | 0 | 3.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\sum` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\sum` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sum\lim` | text | 11 | 0 | 3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sum\lim` | display | 11 | 0 | 3.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x_{a\lim b}` | text | 11 | 0 | 2.2.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x_{a\lim b}` | display | 11 | 0 | 2.2.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x_{\binom{n}{k}}` | text | 11 | 0 | 2.0: hbox 279075 538214 179404 shift 1 set 0 0 0.000000 (1), TeX hbox 279075 538213 179405 shift 0 set 0 0 0 (1) |
| `x_{\binom{n}{k}}` | display | 11 | 0 | 2.0: hbox 279075 538214 179404 shift 1 set 0 0 0.000000 (1), TeX hbox 279075 538213 179405 shift 0 set 0 0 0 (1) |
| `x^{\sqrt{\frac12}}_{\frac{\frac12}{3}}` | text | 11 | 0 | 2.2.1.0.0: hbox 78643 0 0 shift -98304 set 0 0 0.000000 (0), TeX hbox 397581 407675 183748 shift 0 set 0 0 0 (3) |
| `x^{\sqrt{\frac12}}_{\frac{\frac12}{3}}` | display | 11 | 0 | 2.2.1.0.0: hbox 78643 0 0 shift -98304 set 0 0 0.000000 (0), TeX hbox 397581 407675 183748 shift 0 set 0 0 0 (3) |
| `\lim_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty}x_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `F_{\mu\nu}^{\ \ \alpha}` | text | 11 | 0 | 2.0.0: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `F_{\mu\nu}^{\ \ \alpha}` | display | 11 | 0 | 2.0.0: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `\dbinom{n}{k}` | text | 11 | 0 | 1.0: hbox 1487238 1040555 681748 shift 0 set 0 0 0.000000 (1), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\dbinom{n}{k}` | display | 11 | 0 | 1.0: hbox 1487238 1040555 681748 shift 0 set 0 0 0.000000 (1), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\tbinom{n}{k}` | text | 11 | 0 | 1.0: hbox 995820 609979 251172 shift 0 set 0 0 0.000000 (1), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\tbinom{n}{k}` | display | 11 | 0 | 1.0: hbox 995820 609979 251172 shift 0 set 0 0 0.000000 (1), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\binom{n+1}{k-1}` | text | 11 | 0 | 1.0: hbox 1707624 656305 302080 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\binom{n+1}{k-1}` | display | 11 | 0 | 1.0: hbox 2723134 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\dbinom{n+1}{k-1}` | text | 11 | 0 | 1.0: hbox 2723134 1040555 681748 shift 0 set 0 0 0.000000 (1), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\dbinom{n+1}{k-1}` | display | 11 | 0 | 1.0: hbox 2723134 1040555 681748 shift 0 set 0 0 0.000000 (1), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\tbinom{n+1}{k-1}` | text | 11 | 0 | 1.0: hbox 1707624 656305 302080 shift 0 set 0 0 0.000000 (1), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\tbinom{n+1}{k-1}` | display | 11 | 0 | 1.0: hbox 1707624 656305 302080 shift 0 set 0 0 0.000000 (1), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\binom{\frac12}{k}` | text | 11 | 0 | 1.0: hbox 1055401 831139 292422 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\binom{\frac12}{k}` | display | 11 | 0 | 1.0: hbox 1492316 1105898 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\binom{n}{\frac{k}{2}}` | text | 11 | 0 | 1.0: hbox 1083164 609979 456888 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\binom{n}{\frac{k}{2}}` | display | 11 | 0 | 1.0: hbox 1517802 1040555 739715 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\binom{a}{b}^2` | text | 11 | 0 | 1.0: hbox 953707 609979 251172 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\binom{a}{b}^2` | display | 11 | 0 | 1.0: hbox 1435824 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\binom{n}{k}_q` | text | 11 | 0 | 1.0: hbox 995820 609979 251172 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\binom{n}{k}_q` | display | 11 | 0 | 1.0: hbox 1487238 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0pt}{}{n}{k}` | text | 11 | 0 | 1.0: hbox 995820 609979 251172 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0pt}{}{n}{k}` | display | 11 | 0 | 1.0: hbox 1487238 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0.4pt}{}{n}{k}` | text | 11 | 0 | 1.0: hbox 995820 609979 251172 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0.4pt}{}{n}{k}` | display | 11 | 0 | 1.0: hbox 1487238 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\genfrac{[}{]}{1pt}{0}{a}{b}` | text | 11 | 0 | 1.0: hbox 1136816 1040555 681748 shift 0 set 0 0 0.000000 (1), TeX hbox 378745 1040555 681748 shift 0 set 0 0 0 (1) |
| `\genfrac{[}{]}{1pt}{0}{a}{b}` | display | 11 | 0 | 1.0: hbox 1136816 1040555 681748 shift 0 set 0 0 0.000000 (1), TeX hbox 378745 1040555 681748 shift 0 set 0 0 0 (1) |
| `\genfrac{\{}{\}}{0pt}{1}{a}{b}` | text | 11 | 0 | 1.0: hbox 1133111 609979 251172 shift 0 set 0 0 0.000000 (1), TeX hbox 418612 609979 251172 shift 0 set 0 0 0 (1) |
| `\genfrac{\{}{\}}{0pt}{1}{a}{b}` | display | 11 | 0 | 1.0: hbox 1133111 609979 251172 shift 0 set 0 0 0.000000 (1), TeX hbox 418612 609979 251172 shift 0 set 0 0 0 (1) |
| `\genfrac{\langle}{\rangle}{0pt}{2}{a}{b}` | text | 11 | 0 | 1.0: hbox 823525 538213 205608 shift 0 set 0 0 0.000000 (1), TeX hbox 279075 538213 179405 shift 0 set 0 0 0 (1) |
| `\genfrac{\langle}{\rangle}{0pt}{2}{a}{b}` | display | 11 | 0 | 1.0: hbox 823525 538213 205608 shift 0 set 0 0 0.000000 (1), TeX hbox 279075 538213 179405 shift 0 set 0 0 0 (1) |
| `\genfrac{\|}{\|}{0.8pt}{3}{x+1}{y}` | text | 11 | 0 | 1.0: hbox 1281130 538213 245291 shift 0 set 0 0 0.000000 (1), TeX hbox 199339 538213 179405 shift 0 set 0 0 0 (1) |
| `\genfrac{\|}{\|}{0.8pt}{3}{x+1}{y}` | display | 11 | 0 | 1.0: hbox 1281130 538213 245291 shift 0 set 0 0 0.000000 (1), TeX hbox 199339 538213 179405 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{]}{0pt}{}{a}{b}` | text | 11 | 0 | 1.0: hbox 923806 609979 251172 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{]}{0pt}{}{a}{b}` | display | 11 | 0 | 1.0: hbox 1286320 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\frac{1}{\frac{1}{\frac{1}{x}}}` | text | 11 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 589003 467751 480825 shift 0 set 0 0 0 (3) |
| `\frac{1}{\frac{1}{\frac{1}{x}}}` | display | 11 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 589003 620424 537011 shift 0 set 0 0 0 (3) |
| `\frac{\frac{a}{b}}{\frac{c}{d}}` | text | 11 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 422661 383646 205608 shift 0 set 0 0 0 (3) |
| `\frac{\frac{a}{b}}{\frac{c}{d}}` | display | 11 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 453173 508284 247464 shift 0 set 0 0 0 (3) |
| `\frac{\frac{\frac{a}{b}}{c}}{d}` | text | 11 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 579947 693442 205608 shift 0 set 0 0 0 (3) |
| `\frac{\frac{\frac{a}{b}}{c}}{d}` | display | 11 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 579947 811714 247464 shift 0 set 0 0 0 (3) |
| `\frac{a}{\frac{b}{\frac{c}{d}}}` | text | 11 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 567203 487413 431298 shift 0 set 0 0 0 (3) |
| `\frac{a}{\frac{b}{\frac{c}{d}}}` | display | 11 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 567203 646638 453072 shift 0 set 0 0 0 (3) |
| `\sqrt{\frac{\frac12}{3}}` | text | 11 | 0 | 1.1.3.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 397581 467751 205608 shift 0 set 0 0 0 (3) |
| `\sqrt{\frac{\frac12}{3}}` | display | 11 | 0 | 1.1.3.1.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 435818 620424 247464 shift 0 set 0 0 0 (3) |
| `\sqrt{\binom{n}{k}}` | text | 11 | 0 | 1.1.3.0: hbox 328910 28704 832447 shift -581275 set 0 0 0.000000 (1), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\sqrt{\binom{n}{k}}` | display | 11 | 0 | 1.1.3.0: hbox 528249 28704 1693599 shift -1011851 set 0 0 0.000000 (1), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\sqrt[3]{x}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{x}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{x}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{x}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{a+b}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{a+b}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[10]{x}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[10]{x}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\frac12}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\frac12}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\frac{a}{b}}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\frac{a}{b}}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{\sum_i x_i}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{\sum_i x_i}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\frac12]{x}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\frac12]{x}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\sqrt[3]{x}}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\sqrt[3]{x}}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[a]{\sqrt[b]{\sqrt[c]{x}}}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[a]{\sqrt[b]{\sqrt[c]{x}}}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x^n}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x^n}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[m+n]{y}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[m+n]{y}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\beta]{x}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\beta]{x}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{x_{i_j}}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{x_{i_j}}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x^{\sqrt[3]{y}}` | text | 11 | 0 | 2.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x^{\sqrt[3]{y}}` | display | 11 | 0 | 2.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt{2}\,\pi` | text | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\sqrt{2}\,\pi` | display | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\iint` | text | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iint` | display | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iint_a^b` | text | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iint_a^b` | display | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iint_{i=1}^{n}x_i` | text | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iint_{i=1}^{n}x_i` | display | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iint\limits_a^b` | text | 11 | 109954 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint\limits_a^b` | display | 11 | 99193 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint\nolimits_a^b` | text | 11 | 129640 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint\nolimits_a^b` | display | 11 | 118880 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint_{\frac12}^{\frac34}x` | text | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iint_{\frac12}^{\frac34}x` | display | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iiint` | text | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iiint` | display | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iiint_a^b` | text | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iiint_a^b` | display | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iiint_{i=1}^{n}x_i` | text | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iiint_{i=1}^{n}x_i` | display | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iiint\limits_a^b` | text | 11 | 219752 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint\limits_a^b` | display | 11 | 213061 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint\nolimits_a^b` | text | 11 | 239438 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint\nolimits_a^b` | display | 11 | 232747 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint_{\frac12}^{\frac34}x` | text | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\iiint_{\frac12}^{\frac34}x` | display | 11 | 0 | 2: kern -239202 subtype 1, TeX kern -239202 subtype 3 |
| `\sum_{\substack{i<j\\ j<n}}x_{ij}` | text | 11 | 128092 | not supported by the TeX-rule layout: array cells in script style |
| `\sum_{\substack{i<j\\ j<n}}x_{ij}` | display | 11 | 110403 | not supported by the TeX-rule layout: array cells in script style |
| `\prod_{\sqrt{n}}^{\binom{n}{k}}` | text | 11 | 0 | 2.0.0: hbox 279075 538214 179404 shift 1 set 0 0 0.000000 (1), TeX hbox 279075 538213 179405 shift 0 set 0 0 0 (1) |
| `\prod_{\sqrt{n}}^{\binom{n}{k}}` | display | 11 | 0 | 1.1.1: hbox 279075 538214 179404 shift 1 set 0 0 0.000000 (1), TeX hbox 279075 538213 179405 shift 0 set 0 0 0 (1) |
| `\int\limits_0^1 f\,dx` | text | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int\limits_0^1 f\,dx` | display | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int\nolimits_0^1 f\,dx` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int\nolimits_0^1 f\,dx` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\sum_{k}\binom{n}{k}` | text | 11 | 0 | 4.0: hbox 995820 609979 251172 shift 0 set 0 0 0.000000 (3), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (1) |
| `\sum_{k}\binom{n}{k}` | display | 11 | 0 | 3.0: hbox 1487238 1040555 681748 shift 0 set 0 0 0.000000 (3), TeX hbox 528249 1040555 681748 shift 0 set 0 0 0 (1) |
| `\lim x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty}x_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n\to\infty}x_n` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n\to\infty}x_n` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n\to\infty}x_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n\to\infty}x_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n\to\infty}x_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n\to\infty}x_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n\to\infty}x_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n\to\infty}x_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n\to\infty}x_n` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr^2x` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr\left(x\right)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n\to\infty}x_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n\to\infty}x_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth^2x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth^2x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth\left(x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth\left(x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}(x)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}(x)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Hom}_R(M,N)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Hom}_R(M,N)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{rank}A` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{rank}A` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}A^2` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}A^2` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Re}z` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Re}z` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Im}z` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Im}z` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{id}_X` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{id}_X` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{span}\{v\}` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{span}\{v\}` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{argmax}_x f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{argmax}_x f` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmax}_x f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmax}_x f` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmin}_{x\in X}f(x)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmin}_{x\in X}f(x)` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{ess\,sup}_{x}f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{ess\,sup}_{x}f` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{Res}_{z=0}f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{Res}_{z=0}f` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{lim\,inf}_{n}a_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{lim\,inf}_{n}a_n` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}_{\frac12}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}_{\frac12}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}_{\frac12}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}_{\frac12}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}^{a}_{b}` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}^{a}_{b}` | display | 11 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}^{a}_{b}` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}^{a}_{b}` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{a b}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{a b}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Aut}(G)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Aut}(G)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{GL}_n(\mathbb{R})` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{GL}_n(\mathbb{R})` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to0}\frac{\sin x}{x}` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to0}\frac{\sin x}{x}` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{1\le i\le n}x_i` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{1\le i\le n}x_i` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in\frac12}f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in\frac12}f` | display | 11 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{\sum}f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{\sum}f` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\limits_{n}x` | text | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\limits_{n}x` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\nolimits_{n}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\nolimits_{n}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^{-1}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^{-1}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{\frac12}x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{\frac12}x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\ln x` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\ln x` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\cos\tan` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\cos\tan` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(-x\right)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(-x\right)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\begin{pmatrix}a&b\\c&d\end{pmatrix}` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\begin{pmatrix}a&b\\c&d\end{pmatrix}` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dddot x` | text | 11 | 142002 | not supported by the TeX-rule layout: \dddot |
| `\dddot x` | display | 11 | 142002 | not supported by the TeX-rule layout: \dddot |
| `\dddot{x}^2` | text | 11 | 143880 | not supported by the TeX-rule layout: \dddot |
| `\dddot{x}^2` | display | 11 | 143880 | not supported by the TeX-rule layout: \dddot |
| `\hat{\hat{x}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\hat{\hat{x}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\hat{\tilde{x}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\hat{\tilde{x}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\tilde{\hat{x}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\tilde{\hat{x}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\bar{\bar{x}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\bar{\bar{x}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\dot{\hat{x}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\dot{\hat{x}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\ddot{\vec{x}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\ddot{\vec{x}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\vec{\dot{x}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\vec{\dot{x}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\hat{\bar{A}}` | text | 11 | 0 | 1.2.2.1: kern 199344 subtype 0, TeX kern 199344 subtype 1 |
| `\hat{\bar{A}}` | display | 11 | 0 | 1.2.2.1: kern 199344 subtype 0, TeX kern 199344 subtype 1 |
| `\acute{\grave{x}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\acute{\grave{x}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\check{\breve{y}}` | text | 11 | 0 | 1.2.2.1: kern 79736 subtype 0, TeX kern 79736 subtype 1 |
| `\check{\breve{y}}` | display | 11 | 0 | 1.2.2.1: kern 79736 subtype 0, TeX kern 79736 subtype 1 |
| `\vec{\vec{v}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\vec{\vec{v}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\dot{\dot{x}}` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\dot{\dot{x}}` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\tilde{\tilde{f}}` | text | 11 | 0 | 1.2.2.1: kern 239212 subtype 0, TeX kern 239212 subtype 1 |
| `\tilde{\tilde{f}}` | display | 11 | 0 | 1.2.2.1: kern 239212 subtype 0, TeX kern 239212 subtype 1 |
| `\overrightarrow{AB}` | text | 11 | 111320 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\overrightarrow{AB}` | display | 11 | 111320 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\overleftarrow{AB}` | text | 11 | 111320 | not supported by the TeX-rule layout: accent \overleftarrow |
| `\overleftarrow{AB}` | display | 11 | 111320 | not supported by the TeX-rule layout: accent \overleftarrow |
| `\overrightarrow{x}` | text | 11 | 111325 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\overrightarrow{x}` | display | 11 | 111325 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\underrightarrow{AB}` | text | 11 | 21088 | not supported by the TeX-rule layout: \underrightarrow |
| `\underrightarrow{AB}` | display | 11 | 21088 | not supported by the TeX-rule layout: \underrightarrow |
| `\overbrace{a+b+c}^{3}` | text | 11 | 100227 | not supported by the TeX-rule layout: \overbrace |
| `\overbrace{a+b+c}^{3}` | display | 11 | 100227 | not supported by the TeX-rule layout: \overbrace |
| `\underbrace{a+b+c}_{3}` | text | 11 | 76307 | not supported by the TeX-rule layout: \underbrace |
| `\underbrace{a+b+c}_{3}` | display | 11 | 76307 | not supported by the TeX-rule layout: \underbrace |
| `\overbrace{x}` | text | 11 | 143534 | not supported by the TeX-rule layout: \overbrace |
| `\overbrace{x}` | display | 11 | 143534 | not supported by the TeX-rule layout: \overbrace |
| `\underbrace{x}` | text | 11 | 143534 | not supported by the TeX-rule layout: \underbrace |
| `\underbrace{x}` | display | 11 | 143534 | not supported by the TeX-rule layout: \underbrace |
| `\overset{a}{=}` | text | 11 | 0 | 1.0.3.0: char cmr10 717619 61 558150 263276 -95534, TeX kern 0 subtype 1 |
| `\overset{a}{=}` | display | 11 | 0 | 1.0.3.0: char cmr10 717619 61 558150 263276 -95534, TeX kern 0 subtype 1 |
| `\underset{a}{=}` | text | 11 | 0 | 1.0.0.0: char cmr10 717619 61 558150 263276 -95534, TeX kern 0 subtype 1 |
| `\underset{a}{=}` | display | 11 | 0 | 1.0.0.0: char cmr10 717619 61 558150 263276 -95534, TeX kern 0 subtype 1 |
| `\xrightarrow{a}` | text | 11 | 325023 | not supported by the TeX-rule layout: \xrightarrow |
| `\xrightarrow{a}` | display | 11 | 325023 | not supported by the TeX-rule layout: \xrightarrow |
| `\xleftarrow[b]{a}` | text | 11 | 325023 | not supported by the TeX-rule layout: \xleftarrow |
| `\xleftarrow[b]{a}` | display | 11 | 325023 | not supported by the TeX-rule layout: \xleftarrow |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right)` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right)` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left( \frac{\frac12}{\frac34}\right)` | text | 11 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 397581 467751 205608 shift 0 set 0 0 0 (3) |
| `\left( \frac{\frac12}{\frac34}\right)` | display | 11 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 435818 620424 247464 shift 0 set 0 0 0 (3) |
| `\left[ \begin{matrix}a&b\\c&d\end{matrix}\right]` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left[ \begin{matrix}a&b\\c&d\end{matrix}\right]` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left[ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right]` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left[ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right]` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left[ \frac{\frac12}{\frac34}\right]` | text | 11 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 397581 467751 205608 shift 0 set 0 0 0 (3) |
| `\left[ \frac{\frac12}{\frac34}\right]` | display | 11 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 435818 620424 247464 shift 0 set 0 0 0 (3) |
| `\left\{ \begin{matrix}a&b\\c&d\end{matrix}\right\}` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\{ \begin{matrix}a&b\\c&d\end{matrix}\right\}` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\{ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\}` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\{ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\}` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\langle \begin{matrix}a&b\\c&d\end{matrix}\right\rangle` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\langle \begin{matrix}a&b\\c&d\end{matrix}\right\rangle` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\langle \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rangle` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\langle \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rangle` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\| \begin{matrix}a&b\\c&d\end{matrix}\right\|` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\| \begin{matrix}a&b\\c&d\end{matrix}\right\|` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\|` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\|` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\\| \begin{matrix}a&b\\c&d\end{matrix}\right\\|` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\\| \begin{matrix}a&b\\c&d\end{matrix}\right\\|` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\\|` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\\|` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lfloor \begin{matrix}a&b\\c&d\end{matrix}\right\rfloor` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lfloor \begin{matrix}a&b\\c&d\end{matrix}\right\rfloor` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lfloor \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rfloor` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lfloor \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rfloor` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lceil \begin{matrix}a&b\\c&d\end{matrix}\right\rceil` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lceil \begin{matrix}a&b\\c&d\end{matrix}\right\rceil` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lceil \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rceil` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lceil \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rceil` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left/ \begin{matrix}a&b\\c&d\end{matrix}\right\backslash` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left/ \begin{matrix}a&b\\c&d\end{matrix}\right\backslash` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left/ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\backslash` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left/ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\backslash` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\downarrow` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\downarrow` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\downarrow` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\downarrow` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\Uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\updownarrow` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\Uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\updownarrow` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\Uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\updownarrow` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\Uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\updownarrow` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right)` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right)` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right.` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right.` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left( \frac{\frac12}{\frac34}\right.` | text | 11 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 397581 467751 205608 shift 0 set 0 0 0 (3) |
| `\left( \frac{\frac12}{\frac34}\right.` | display | 11 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 435818 620424 247464 shift 0 set 0 0 0 (3) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right.` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right.` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\Downarrow \begin{matrix}a&b\\c&d\end{matrix}\right\Updownarrow` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\Downarrow \begin{matrix}a&b\\c&d\end{matrix}\right\Updownarrow` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\Downarrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\Updownarrow` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\Downarrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\Updownarrow` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\backslash \begin{matrix}a&b\\c&d\end{matrix}\right/` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\backslash \begin{matrix}a&b\\c&d\end{matrix}\right/` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\backslash \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right/` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\backslash \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right/` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lvert \begin{matrix}a&b\\c&d\end{matrix}\right\rvert` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lvert \begin{matrix}a&b\\c&d\end{matrix}\right\rvert` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lvert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rvert` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lvert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rvert` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lVert \begin{matrix}a&b\\c&d\end{matrix}\right\rVert` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lVert \begin{matrix}a&b\\c&d\end{matrix}\right\rVert` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lVert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rVert` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lVert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rVert` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lbrace \begin{matrix}a&b\\c&d\end{matrix}\right\rbrace` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lbrace \begin{matrix}a&b\\c&d\end{matrix}\right\rbrace` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lbrace \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrace` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lbrace \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrace` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lbrack \begin{matrix}a&b\\c&d\end{matrix}\right\rbrack` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lbrack \begin{matrix}a&b\\c&d\end{matrix}\right\rbrack` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\lbrack \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrack` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left\lbrack \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrack` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\left(\begin{array}{cc}a&b\\c&d\end{array}\right)` | text | 11 | 0 | 1.1.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left(\begin{array}{cc}a&b\\c&d\end{array}\right)` | display | 11 | 0 | 1.1.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\left\{\begin{array}{ll}a&b\\c&d\end{array}\right.` | text | 11 | 0 | 1.1.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.999954 (6), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.999954 (9) |
| `\left\{\begin{array}{ll}a&b\\c&d\end{array}\right.` | display | 11 | 0 | 1.1.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.999954 (6), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.999954 (9) |
| `\text{\textbf{a}}` | text | 11 | 6143 | not supported by the TeX-rule layout: text that is not plain characters |
| `\text{\textbf{a}}` | display | 11 | 6143 | not supported by the TeX-rule layout: text that is not plain characters |
| `\text{a$x$b}` | text | 11 | 7894 | not supported by the TeX-rule layout: text that is not plain characters |
| `\text{a$x$b}` | display | 11 | 7894 | not supported by the TeX-rule layout: text that is not plain characters |
| `\boldsymbol{\alpha}` | text | 11 | 255 | not supported by the TeX-rule layout: \boldsymbol |
| `\boldsymbol{\alpha}` | display | 11 | 255 | not supported by the TeX-rule layout: \boldsymbol |
| `\boldsymbol{x}` | text | 11 | 19 | not supported by the TeX-rule layout: \boldsymbol |
| `\boldsymbol{x}` | display | 11 | 19 | not supported by the TeX-rule layout: \boldsymbol |
| `a\hphantom{b}c` | text | 11 | 0 | 2.0: math 0, TeX nothing |
| `a\hphantom{b}c` | display | 11 | 0 | 2.0: math 0, TeX nothing |
| `\smash{\frac12}` | text | 11 | 0 | 1: hbox 435818 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash{\frac12}` | display | 11 | 0 | 1: hbox 516096 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\smash{b}c` | text | 11 | 0 | 2: hbox 307978 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\smash{b}c` | display | 11 | 0 | 2: hbox 307978 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash{x_i}` | text | 11 | 0 | 1: hbox 632565 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash{x_i}` | display | 11 | 0 | 1: hbox 632565 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\hphantom{\frac12}` | text | 11 | 0 | 1.0: math 0, TeX nothing |
| `\hphantom{\frac12}` | display | 11 | 0 | 1.0: math 0, TeX nothing |
| `\smash[t]{\frac12}` | text | 11 | 0 | 1: hbox 435818 0 247464 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash[t]{\frac12}` | display | 11 | 0 | 1: hbox 516096 0 492251 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash[b]{\frac12}` | text | 11 | 0 | 1: hbox 435818 620424 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash[b]{\frac12}` | display | 11 | 0 | 1: hbox 516096 947939 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\:b` | text | 11 | 0 | 2: glue 159468 79734 0 159468 0 subtype 99, TeX glue 159468 79734 0 159468 0 subtype 0 |
| `a\:b` | display | 11 | 0 | 2: glue 159468 79734 0 159468 0 subtype 99, TeX glue 159468 79734 0 159468 0 subtype 0 |
| `a~b` | text | 11 | 0 | 3: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `a~b` | display | 11 | 0 | 3: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `a\mkern18mu b` | text | 11 | 0 | 2: kern 717606 subtype 1, TeX kern 717606 subtype 3 |
| `a\mkern18mu b` | display | 11 | 0 | 2: kern 717606 subtype 1, TeX kern 717606 subtype 3 |
| `a\mkern-3mu b` | text | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX kern -119601 subtype 3 |
| `a\mkern-3mu b` | display | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX kern -119601 subtype 3 |
| `a\kern2pt b` | text | 11 | 0 | 2: glue 131072 0 0 0 0 subtype 0, TeX kern 131072 subtype 1 |
| `a\kern2pt b` | display | 11 | 0 | 2: glue 131072 0 0 0 0 subtype 0, TeX kern 131072 subtype 1 |
| `a\hskip 3pt plus 1pt b` | text | 11 | 2333660 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\hskip 3pt plus 1pt b` | display | 11 | 2333660 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\negthinspace b` | text | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a\negthinspace b` | display | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a\thinspace b` | text | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\thinspace b` | display | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\medspace b` | text | 11 | 0 | 2: glue 159468 79734 0 159468 0 subtype 99, TeX glue 159468 79734 0 159468 0 subtype 0 |
| `a\medspace b` | display | 11 | 0 | 2: glue 159468 79734 0 159468 0 subtype 99, TeX glue 159468 79734 0 159468 0 subtype 0 |
| `a\thickspace b` | text | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 199335 0 0 0 subtype 0 |
| `a\thickspace b` | display | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 199335 0 0 0 subtype 0 |
| `a\negmedspace b` | text | 11 | 0 | 2: glue -159468 -79734 0 -159468 0 subtype 99, TeX glue -159468 -79734 0 -159468 0 subtype 0 |
| `a\negmedspace b` | display | 11 | 0 | 2: glue -159468 -79734 0 -159468 0 subtype 99, TeX glue -159468 -79734 0 -159468 0 subtype 0 |
| `a\negthickspace b` | text | 11 | 0 | 2: glue -199335 -199335 0 0 0 subtype 99, TeX glue -199335 -199335 0 0 0 subtype 0 |
| `a\negthickspace b` | display | 11 | 0 | 2: glue -199335 -199335 0 0 0 subtype 99, TeX glue -199335 -199335 0 0 0 subtype 0 |
| `a\mskip 5mu b` | text | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 0 0 0 0 subtype 0 |
| `a\mskip 5mu b` | display | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 0 0 0 0 subtype 0 |
| `\int f\,dx` | text | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int f\,dx` | display | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int\!f\,dx` | text | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `\int\!f\,dx` | display | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `f\!\left(x\right)` | text | 11 | 0 | 3: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `f\!\left(x\right)` | display | 11 | 0 | 3: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a\enspace b` | text | 11 | 0 | 2: glue 358809 0 0 0 0 subtype 0, TeX kern 358809 subtype 1 |
| `a\enspace b` | display | 11 | 0 | 2: glue 358809 0 0 0 0 subtype 0, TeX kern 358809 subtype 1 |
| `\cdots` | text | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\cdots` | display | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\dots` | text | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\dots` | display | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\dotsb` | text | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\dotsb` | display | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\dotsc` | text | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\dotsc` | display | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\dotsm` | text | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\dotsm` | display | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\dotsi` | text | 11 | 0 | 1: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `\dotsi` | display | 11 | 0 | 1: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `\vdots` | text | 11 | 82857 | not supported by the TeX-rule layout: symbol \varvdots |
| `\vdots` | display | 11 | 82857 | not supported by the TeX-rule layout: symbol \varvdots |
| `\ddots` | text | 11 | 402972 | not supported by the TeX-rule layout: symbol \ddots |
| `\ddots` | display | 11 | 402972 | not supported by the TeX-rule layout: symbol \ddots |
| `1,2,\dots` | text | 11 | 0 | 8: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `1,2,\dots` | display | 11 | 0 | 8: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int\dotsi\int` | text | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `\int\dotsi\int` | display | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a_1,\dots` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a_1,\dots` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `1+2+\dots` | text | 11 | 0 | 10: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `1+2+\dots` | display | 11 | 0 | 10: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `x=\dots` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `x=\dots` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\vdots+x` | text | 11 | 82857 | not supported by the TeX-rule layout: symbol \varvdots |
| `\vdots+x` | display | 11 | 82857 | not supported by the TeX-rule layout: symbol \varvdots |
| `a_{1},\dots,a_{n}=\cdots` | text | 11 | 0 | 15: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a_{1},\dots,a_{n}=\cdots` | display | 11 | 0 | 15: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\pmod{n}` | text | 11 | 0 | 3: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\pmod{n}` | display | 11 | 0 | 3: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\bmod n` | text | 11 | 0 | 2: kern 39867 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\bmod n` | display | 11 | 0 | 2: kern 39867 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\pod{n}` | text | 11 | 0 | 3: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\pod{n}` | display | 11 | 0 | 3: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\equiv b\pmod{n}` | text | 11 | 0 | 7: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\equiv b\pmod{n}` | display | 11 | 0 | 7: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\equiv b\pmod n` | text | 11 | 0 | 7: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\equiv b\pmod n` | display | 11 | 0 | 7: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\equiv b\pod{n}` | text | 11 | 0 | 7: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\equiv b\pod{n}` | display | 11 | 0 | 7: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\equiv b \mod n` | text | 11 | 0 | 7: kern 478404 subtype 1, TeX kern 478404 subtype 3 |
| `a\equiv b \mod n` | display | 11 | 0 | 7: kern 478404 subtype 1, TeX kern 478404 subtype 3 |
| `a\bmod{n+1}` | text | 11 | 0 | 2: kern 39867 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\bmod{n+1}` | display | 11 | 0 | 2: kern 39867 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `x\pmod{\frac12}` | text | 11 | 0 | 3: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `x\pmod{\frac12}` | display | 11 | 0 | 3: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `\pmod{n}` | text | 11 | 0 | 2: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `\pmod{n}` | display | 11 | 0 | 2: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `\pod{n}` | text | 11 | 0 | 2: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `\pod{n}` | display | 11 | 0 | 2: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\bmod b\bmod c` | text | 11 | 0 | 2: kern 39867 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\bmod b\bmod c` | display | 11 | 0 | 2: kern 39867 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `x\equiv y\pmod{m+n}` | text | 11 | 0 | 8: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `x\equiv y\pmod{m+n}` | display | 11 | 0 | 8: kern 318936 subtype 1, TeX kern 318936 subtype 3 |
| `a\notin B` | text | 11 | 151348 | not supported by the TeX-rule layout: \notin |
| `a\notin B` | display | 11 | 151348 | not supported by the TeX-rule layout: \notin |
| `a\longrightarrow b` | text | 11 | 0 | 3.0: hbox 558150 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\longrightarrow b` | display | 11 | 0 | 3.0: hbox 558150 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\Longrightarrow b` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\Longrightarrow b` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\iff b` | text | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 199335 0 0 0 subtype 0 |
| `a\iff b` | display | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 199335 0 0 0 subtype 0 |
| `a\implies b` | text | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 199335 0 0 0 subtype 0 |
| `a\implies b` | display | 11 | 0 | 2: glue 199335 199335 0 0 0 subtype 99, TeX glue 199335 199335 0 0 0 subtype 0 |
| `a\hookrightarrow b` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\hookrightarrow b` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\longleftarrow b` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\longleftarrow b` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\Longleftarrow b` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\Longleftarrow b` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\longmapsto b` | text | 11 | 0 | 4.0: hbox 558150 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\longmapsto b` | display | 11 | 0 | 4.0: hbox 558150 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\longleftrightarrow b` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\longleftrightarrow b` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\Longleftrightarrow b` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\Longleftrightarrow b` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\hookleftarrow b` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\hookleftarrow b` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `f\colon X\hookrightarrow Y` | text | 11 | 0 | 4: kern 79734 subtype 1, TeX glue 79734 0 0 0 0 subtype 0 |
| `f\colon X\hookrightarrow Y` | display | 11 | 0 | 4: kern 79734 subtype 1, TeX glue 79734 0 0 0 0 subtype 0 |
| `x\xrightarrow{f}y` | text | 11 | 295648 | not supported by the TeX-rule layout: \xrightarrow |
| `x\xrightarrow{f}y` | display | 11 | 295648 | not supported by the TeX-rule layout: \xrightarrow |
| `x\xrightarrow[g]{f}y` | text | 11 | 295648 | not supported by the TeX-rule layout: \xrightarrow |
| `x\xrightarrow[g]{f}y` | display | 11 | 295648 | not supported by the TeX-rule layout: \xrightarrow |
| `x\overset{f}{\longrightarrow}y` | text | 11 | 0 | 3.0.3.0: hbox 558150 0 0 shift 0 set 0 0 0.000000 (1), TeX kern 0 subtype 1 |
| `x\overset{f}{\longrightarrow}y` | display | 11 | 0 | 3.0.3.0: hbox 558150 0 0 shift 0 set 0 0 0.000000 (1), TeX kern 0 subtype 1 |
| `A\xleftarrow{\frac12}B` | text | 11 | 223686 | not supported by the TeX-rule layout: \xleftarrow |
| `A\xleftarrow{\frac12}B` | display | 11 | 223686 | not supported by the TeX-rule layout: \xleftarrow |
| `a\cong b` | text | 11 | 32768 | not supported by the TeX-rule layout: symbol \cong |
| `a\cong b` | display | 11 | 32768 | not supported by the TeX-rule layout: symbol \cong |
| `a\models b` | text | 11 | 15690 | not supported by the TeX-rule layout: symbol \models |
| `a\models b` | display | 11 | 15690 | not supported by the TeX-rule layout: symbol \models |
| `\hbar` | text | 11 | 0 | 1.1: kern -358803 subtype 1, TeX kern -358803 subtype 3 |
| `\hbar` | display | 11 | 0 | 1.1: kern -358803 subtype 1, TeX kern -358803 subtype 3 |
| `\checkmark` | text | 11 | 240 | not supported by the TeX-rule layout: symbol \checkmark |
| `\checkmark` | display | 11 | 240 | not supported by the TeX-rule layout: symbol \checkmark |
| `\begin{matrix}a&b\\c&d\end{matrix}` | text | 11 | 0 | 2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{matrix}a&b\\c&d\end{matrix}` | display | 11 | 0 | 2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{bmatrix}a&b\\c&d\end{bmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{bmatrix}a&b\\c&d\end{bmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{Bmatrix}a&b\\c&d\end{Bmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{Bmatrix}a&b\\c&d\end{Bmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{Vmatrix}a&b\\c&d\end{Vmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{Vmatrix}a&b\\c&d\end{Vmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{smallmatrix}a&b\\c&d\end{smallmatrix}` | text | 11 | 214955 | not supported by the TeX-rule layout: this array environment |
| `\begin{smallmatrix}a&b\\c&d\end{smallmatrix}` | display | 11 | 214955 | not supported by the TeX-rule layout: this array environment |
| `\left(\begin{smallmatrix}a&b\\c&d\end{smallmatrix}\right)` | text | 11 | 215295 | not supported by the TeX-rule layout: this array environment |
| `\left(\begin{smallmatrix}a&b\\c&d\end{smallmatrix}\right)` | display | 11 | 215295 | not supported by the TeX-rule layout: this array environment |
| `\begin{pmatrix}1&0&0\\0&1&0\\0&0&1\end{pmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1014170 462465 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1014170 623900 267389 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}1&0&0\\0&1&0\\0&0&1\end{pmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1014170 462465 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1014170 623900 267389 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}a\\b\end{pmatrix}` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{pmatrix}a\\b\end{pmatrix}` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{pmatrix}a&b\end{pmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 963338 498346 0 shift 0 set 0 0 0.000000 (7), TeX hbox 963338 623900 267389 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}a&b\end{pmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 963338 498346 0 shift 0 set 0 0 0.000000 (7), TeX hbox 963338 623900 267389 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}\frac12&\frac34\\x&y\end{pmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1091178 620424 247464 shift 0 set 0 0 0.000000 (7), TeX hbox 1091178 623900 267389 shift 0 set 0 0 0 (10) |
| `\begin{pmatrix}\frac12&\frac34\\x&y\end{pmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1091178 620424 247464 shift 0 set 0 0 0.000000 (7), TeX hbox 1091178 623900 267389 shift 0 set 0 0 0 (10) |
| `\begin{bmatrix}x^2&\sum_i y_i\\\sqrt{z}&w\end{bmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 2329137 538218 212178 shift 0 set 0 0 0.000000 (11), TeX hbox 2329137 623900 267389 shift 0 set 0 0 0 (14) |
| `\begin{bmatrix}x^2&\sum_i y_i\\\sqrt{z}&w\end{bmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 2329137 538218 212178 shift 0 set 0 0 0.000000 (11), TeX hbox 2329137 623900 267389 shift 0 set 0 0 0 (14) |
| `\begin{pmatrix}1&\cdots&n\\\vdots&\ddots&\vdots\\m&\cdots&mn\end{pmatrix}` | text | 11 | 87496 | not supported by the TeX-rule layout: symbol \varvdots |
| `\begin{pmatrix}1&\cdots&n\\\vdots&\ddots&\vdots\\m&\cdots&mn\end{pmatrix}` | display | 11 | 87496 | not supported by the TeX-rule layout: symbol \varvdots |
| `\begin{vmatrix}a&b&c\\d&e&f\\g&h&i\end{vmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\begin{vmatrix}a&b&c\\d&e&f\\g&h&i\end{vmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1068822 498346 0 shift 0 set 1 2 0.804779 (7), TeX hbox 1068822 623900 267389 shift 0 set 1 2 0.804779 (7) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}^2` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}^2` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}\begin{pmatrix}x\\y\end{pmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}\begin{pmatrix}x\\y\end{pmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1028871 498346 0 shift 0 set 1 2 0.499977 (7), TeX hbox 1028871 623900 267389 shift 0 set 1 2 0.499977 (10) |
| `\begin{matrix}abc&d\\e&fghij\end{matrix}` | text | 11 | 0 | 2.0.3: hbox 2449257 498346 0 shift 0 set 1 2 10.836685 (7), TeX hbox 2449257 623900 267389 shift 0 set 1 2 10.836685 (10) |
| `\begin{matrix}abc&d\\e&fghij\end{matrix}` | display | 11 | 0 | 2.0.3: hbox 2449257 498346 0 shift 0 set 1 2 10.836685 (7), TeX hbox 2449257 623900 267389 shift 0 set 1 2 10.836685 (10) |
| `\begin{cases}a&x>0\\b&x\le0\end{cases}` | text | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}a&x>0\\b&x\le0\end{cases}` | display | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `f(x)=\begin{cases}1&x>0\\0&\text{otherwise}\end{cases}` | text | 11 | 0 | 9.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `f(x)=\begin{cases}1&x>0\\0&\text{otherwise}\end{cases}` | display | 11 | 0 | 9.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}\frac12&a\\\sqrt{x}&b\\c&d\end{cases}` | text | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}\frac12&a\\\sqrt{x}&b\\c&d\end{cases}` | display | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}a\end{cases}` | text | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}a\end{cases}` | display | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}x&\text{if }x\ge0,\\-x&\text{if }x<0\end{cases}` | text | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}x&\text{if }x\ge0,\\-x&\text{if }x<0\end{cases}` | display | 11 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{array}{lcr}a&b&c\\dd&ee&ff\end{array}` | text | 11 | 0 | 1.0.3: hbox 1323644 498346 0 shift 0 set 1 2 2.748917 (7), TeX hbox 1323644 623900 267389 shift 0 set 1 2 2.748917 (7) |
| `\begin{array}{lcr}a&b&c\\dd&ee&ff\end{array}` | display | 11 | 0 | 1.0.3: hbox 1323644 498346 0 shift 0 set 1 2 2.748917 (7), TeX hbox 1323644 623900 267389 shift 0 set 1 2 2.748917 (7) |
| `\begin{array}{c}a\\b\end{array}` | text | 11 | 0 | 1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{c}a\\b\end{array}` | display | 11 | 0 | 1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{l}a\\bbb\end{array}` | text | 11 | 0 | 1.0.1.5: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{l}a\\bbb\end{array}` | display | 11 | 0 | 1.0.1.5: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{r}a\\bbb\end{array}` | text | 11 | 0 | 1.0.1.6: glue 327680 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{array}{r}a\\bbb\end{array}` | display | 11 | 0 | 1.0.1.6: glue 327680 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{array}{cc}a&b\end{array}` | text | 11 | 0 | 1.0.3: hbox 963338 498346 0 shift 0 set 0 0 0.000000 (7), TeX hbox 963338 623900 267389 shift 0 set 0 0 0 (7) |
| `\begin{array}{cc}a&b\end{array}` | display | 11 | 0 | 1.0.3: hbox 963338 498346 0 shift 0 set 0 0 0.000000 (7), TeX hbox 963338 623900 267389 shift 0 set 0 0 0 (7) |
| `\begin{array}{rl}x&=1\\yyy&=2\end{array}` | text | 11 | 0 | 1.0.3: hbox 1771655 462465 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1771655 623900 267389 shift 0 set 0 0 0 (11) |
| `\begin{array}{rl}x&=1\\yyy&=2\end{array}` | display | 11 | 0 | 1.0.3: hbox 1771655 462465 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1771655 623900 267389 shift 0 set 0 0 0 (11) |
| `\begin{array}{c\|c}a&b\\\hline c&d\end{array}` | text | 11 | 124463 | not supported by the TeX-rule layout: array rules |
| `\begin{array}{c\|c}a&b\\\hline c&d\end{array}` | display | 11 | 124463 | not supported by the TeX-rule layout: array rules |
| `\begin{array}{ccc}\frac12&x&\sum\\a&\sqrt{b}&c\end{array}` | text | 11 | 0 | 1.0.3: hbox 1561355 308974 0 shift 0 set 1 2 3.783081 (7), TeX hbox 1561355 623900 267389 shift 0 set 1 2 3.783081 (7) |
| `\begin{array}{ccc}\frac12&x&\sum\\a&\sqrt{b}&c\end{array}` | display | 11 | 0 | 1.0.3: hbox 1561355 308974 0 shift 0 set 1 2 3.783081 (7), TeX hbox 1561355 623900 267389 shift 0 set 1 2 3.783081 (7) |
| `\begin{array}{lcr}1&22&333\\4444&55&6\end{array}` | text | 11 | 0 | 1.0.3: hbox 1372980 462465 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1372980 623900 267389 shift 0 set 0 0 0 (8) |
| `\begin{array}{lcr}1&22&333\\4444&55&6\end{array}` | display | 11 | 0 | 1.0.3: hbox 1372980 462465 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1372980 623900 267389 shift 0 set 0 0 0 (8) |
| `\begin{array}[t]{c}a\\b\end{array}` | text | 11 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲t]{c}a\\b\end{a… |
| `\begin{array}[t]{c}a\\b\end{array}` | display | 11 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲t]{c}a\\b\end{a… |
| `\begin{array}[b]{c}a\\b\end{array}` | text | 11 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲b]{c}a\\b\end{a… |
| `\begin{array}[b]{c}a\\b\end{array}` | display | 11 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲b]{c}a\\b\end{a… |
| `\begin{array}{@{}c@{}}a\end{array}` | text | 11 | none | KaTeX parse error: Unknown column alignment: @ at position 15: \begin{array}{@̲{}c@{}}a\end{ar… |
| `\begin{array}{@{}c@{}}a\end{array}` | display | 11 | none | KaTeX parse error: Unknown column alignment: @ at position 15: \begin{array}{@̲{}c@{}}a\end{ar… |
| `\begin{array}{c@{\,}c}a&b\end{array}` | text | 11 | none | KaTeX parse error: Unknown column alignment: @ at position 16: \begin{array}{c@̲{\,}c}a&b\end{a… |
| `\begin{array}{c@{\,}c}a&b\end{array}` | display | 11 | none | KaTeX parse error: Unknown column alignment: @ at position 16: \begin{array}{c@̲{\,}c}a&b\end{a… |
| `\substack{a\\b}` | text | 11 | 118705 | not supported by the TeX-rule layout: array cells in script style |
| `\substack{a\\b}` | display | 11 | 118705 | not supported by the TeX-rule layout: array cells in script style |
| `\sum_{\substack{a\\b}}` | text | 11 | 74535 | not supported by the TeX-rule layout: array cells in script style |
| `\sum_{\substack{a\\b}}` | display | 11 | 74312 | not supported by the TeX-rule layout: array cells in script style |
| `\begin{aligned}a&=b\\c&=d\end{aligned}` | text | 11 | 20808 | not supported by the TeX-rule layout: this array environment |
| `\begin{aligned}a&=b\\c&=d\end{aligned}` | display | 11 | 20808 | not supported by the TeX-rule layout: this array environment |
| `\begin{gathered}a\\bb\end{gathered}` | text | 11 | 20808 | not supported by the TeX-rule layout: this array environment |
| `\begin{gathered}a\\bb\end{gathered}` | display | 11 | 20808 | not supported by the TeX-rule layout: this array environment |
| `\overset{\mathrm{def}}{=}` | text | 11 | 0 | 1.0.3.1: char cmr10 717619 61 558150 263276 -95534, TeX kern 0 subtype 1 |
| `\overset{\mathrm{def}}{=}` | display | 11 | 0 | 1.0.3.1: char cmr10 717619 61 558150 263276 -95534, TeX kern 0 subtype 1 |
| `\boxed{x}` | text | 11 | 21172 | not supported by the TeX-rule layout: \boxed |
| `\boxed{x}` | display | 11 | 21172 | not supported by the TeX-rule layout: \boxed |
| `\boxed{\frac12}` | text | 11 | 21520 | not supported by the TeX-rule layout: \boxed |
| `\boxed{\frac12}` | display | 11 | 21520 | not supported by the TeX-rule layout: \boxed |
| `\fbox{x}` | text | 11 | 21168 | not supported by the TeX-rule layout: \fbox |
| `\fbox{x}` | display | 11 | 21168 | not supported by the TeX-rule layout: \fbox |
| `\tfrac{1}{2}\,\cdot\,x` | text | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\tfrac{1}{2}\,\cdot\,x` | display | 11 | 0 | 2: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\left(a\atop b\right)` | text | 11 | 15691 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `\left(a\atop b\right)` | display | 11 | 14915 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\over b` | text | 11 | 15210 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\over b` | display | 11 | 244823 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\over b}` | text | 11 | 15210 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\over b}` | display | 11 | 15236 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\choose b}` | text | 11 | 30633 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\choose b}` | display | 11 | 131 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\above 1pt b}` | text | 11 | 15210 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\above 1pt b}` | display | 11 | 21787 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\overwithdelims() b}` | text | 11 | none | KaTeX parse error: Undefined control sequence: \overwithdelims at position 3: {a\̲o̲v̲e̲r̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲() b} |
| `{a\overwithdelims() b}` | display | 11 | none | KaTeX parse error: Undefined control sequence: \overwithdelims at position 3: {a\̲o̲v̲e̲r̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲() b} |
| `{a\atopwithdelims[] b}` | text | 11 | none | KaTeX parse error: Undefined control sequence: \atopwithdelims at position 3: {a\̲a̲t̲o̲p̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲[] b} |
| `{a\atopwithdelims[] b}` | display | 11 | none | KaTeX parse error: Undefined control sequence: \atopwithdelims at position 3: {a\̲a̲t̲o̲p̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲[] b} |
| `{a\brace b}` | text | 11 | 30632 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\brace b}` | display | 11 | 292 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\brack b}` | text | 11 | 29676 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\brack b}` | display | 11 | 609 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `\mathchar"7141` | text | 11 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"7141 |
| `\mathchar"7141` | display | 11 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"7141 |
| `\delimiter"4266308` | text | 11 | none | KaTeX parse error: Undefined control sequence: \delimiter at position 1: \̲d̲e̲l̲i̲m̲i̲t̲e̲r̲"4266308 |
| `\delimiter"4266308` | display | 11 | none | KaTeX parse error: Undefined control sequence: \delimiter at position 1: \̲d̲e̲l̲i̲m̲i̲t̲e̲r̲"4266308 |
| `\radical"270370{x}` | text | 11 | none | KaTeX parse error: Undefined control sequence: \radical at position 1: \̲r̲a̲d̲i̲c̲a̲l̲"270370{x} |
| `\radical"270370{x}` | display | 11 | none | KaTeX parse error: Undefined control sequence: \radical at position 1: \̲r̲a̲d̲i̲c̲a̲l̲"270370{x} |
| `\skew{3}\hat{x}` | text | 11 | none | KaTeX parse error: Undefined control sequence: \skew at position 1: \̲s̲k̲e̲w̲{3}\hat{x} |
| `\skew{3}\hat{x}` | display | 11 | none | KaTeX parse error: Undefined control sequence: \skew at position 1: \̲s̲k̲e̲w̲{3}\hat{x} |
| `\vcenter{\hbox{x}}` | text | 11 | 157 | not supported by the TeX-rule layout: \vcenter |
| `\vcenter{\hbox{x}}` | display | 11 | 157 | not supported by the TeX-rule layout: \vcenter |
| `\raise2pt\hbox{x}` | text | 11 | none | KaTeX parse error: Undefined control sequence: \raise at position 1: \̲r̲a̲i̲s̲e̲2pt\hbox{x} |
| `\raise2pt\hbox{x}` | display | 11 | none | KaTeX parse error: Undefined control sequence: \raise at position 1: \̲r̲a̲i̲s̲e̲2pt\hbox{x} |
| `\lower2pt\hbox{x}` | text | 11 | none | KaTeX parse error: Undefined control sequence: \lower at position 1: \̲l̲o̲w̲e̲r̲2pt\hbox{x} |
| `\lower2pt\hbox{x}` | display | 11 | none | KaTeX parse error: Undefined control sequence: \lower at position 1: \̲l̲o̲w̲e̲r̲2pt\hbox{x} |
| `\mathsurround=3pt a` | text | 11 | none | KaTeX parse error: Undefined control sequence: \mathsurround at position 1: \̲m̲a̲t̲h̲s̲u̲r̲r̲o̲u̲n̲d̲=3pt a |
| `\mathsurround=3pt a` | display | 11 | none | KaTeX parse error: Undefined control sequence: \mathsurround at position 1: \̲m̲a̲t̲h̲s̲u̲r̲r̲o̲u̲n̲d̲=3pt a |
| `\rule{1pt}{1em}` | text | 11 | 6226 | not supported by the TeX-rule layout: \rule |
| `\rule{1pt}{1em}` | display | 11 | 6226 | not supported by the TeX-rule layout: \rule |
| `\rule[-2pt]{3pt}{2pt}` | text | 11 | 18678 | not supported by the TeX-rule layout: \rule |
| `\rule[-2pt]{3pt}{2pt}` | display | 11 | 18678 | not supported by the TeX-rule layout: \rule |
| `x\hbox to 10pt{\hfil a}y` | text | 11 | none | KaTeX parse error: Undefined control sequence: \hfil at position 16: x\hbox to 10pt{\̲h̲f̲i̲l̲ ̲a}y |
| `x\hbox to 10pt{\hfil a}y` | display | 11 | none | KaTeX parse error: Undefined control sequence: \hfil at position 16: x\hbox to 10pt{\̲h̲f̲i̲l̲ ̲a}y |
| `\mathchar"0161` | text | 11 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"0161 |
| `\mathchar"0161` | display | 11 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"0161 |
| `\fam1 a` | text | 11 | none | KaTeX parse error: Undefined control sequence: \fam at position 1: \̲f̲a̲m̲1 a |
| `\fam1 a` | display | 11 | none | KaTeX parse error: Undefined control sequence: \fam at position 1: \̲f̲a̲m̲1 a |
| `\hbox{$x^2$}` | text | 11 | 23913 | not supported by the TeX-rule layout: a box that is not plain text |
| `\hbox{$x^2$}` | display | 11 | 23913 | not supported by the TeX-rule layout: a box that is not plain text |
| `\vrule` | text | 11 | none | KaTeX parse error: Undefined control sequence: \vrule at position 1: \̲v̲r̲u̲l̲e̲ |
| `\vrule` | display | 11 | none | KaTeX parse error: Undefined control sequence: \vrule at position 1: \̲v̲r̲u̲l̲e̲ |
| `a\nonscript\mskip 4mu b` | text | 11 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 2: a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip 4mu b |
| `a\nonscript\mskip 4mu b` | display | 11 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 2: a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip 4mu b |
| `x_{a\nonscript\mskip4mu b}` | text | 11 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 5: x_{a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip4mu b} |
| `x_{a\nonscript\mskip4mu b}` | display | 11 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 5: x_{a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip4mu b} |
| `\mathbin{\ }` | text | 11 | 0 | 1.0: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `\mathbin{\ }` | display | 11 | 0 | 1.0: glue 238967 119484 0 79656 0 subtype 0, TeX glue 238967 119484 0 79656 0 subtype 13 |
| `\int_0^1 f(x)\,dx` | text | 11 | 0 | 9: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int_0^1 f(x)\,dx` | display | 11 | 0 | 9: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-\lambda t}\,dt = 1/\lambda` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-\lambda t}\,dt = 1/\lambda` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int_0^{\infty} \sum_{k=0}^{\infty} e^{-(k+1)\lambda t}\,dt = \sum_{k=1}^{\infty} \frac{1}{k\lambda},` | text | 11 | 0 | 9: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\int_0^{\infty} \sum_{k=0}^{\infty} e^{-(k+1)\lambda t}\,dt = \sum_{k=1}^{\infty} \frac{1}{k\lambda},` | display | 11 | 0 | 8: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\log_2 (n!)` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 (n!)` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Omega(n \log n)` | text | 11 | 0 | 5.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Omega(n \log n)` | display | 11 | 0 | 5.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `Q(t) = c\rho \int_0^L u(x,t)\,dx` | text | 11 | 0 | 21: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `Q(t) = c\rho \int_0^L u(x,t)\,dx` | display | 11 | 0 | 21: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `n = 1, 2, \dots` | text | 11 | 0 | 12: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `n = 1, 2, \dots` | display | 11 | 0 | 12: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `u(x,t) = \sum_{n=1}^{\infty} b_n \sin\frac{n\pi x}{L}\, e^{-\kappa n^2\pi^2 t/L^2},` | text | 11 | 0 | 17.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `u(x,t) = \sum_{n=1}^{\infty} b_n \sin\frac{n\pi x}{L}\, e^{-\kappa n^2\pi^2 t/L^2},` | display | 11 | 0 | 16.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_n = \frac{2}{L}\int_0^L u(x,0)\sin\frac{n\pi x}{L}\,dx.` | text | 11 | 0 | 19.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_n = \frac{2}{L}\int_0^L u(x,0)\sin\frac{n\pi x}{L}\,dx.` | display | 11 | 0 | 19.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_1 \sin(\pi x/L)` | text | 11 | 0 | 4.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_1 \sin(\pi x/L)` | display | 11 | 0 | 4.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a+\cdots.` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a+\cdots.` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\left(a,\dots\right)` | text | 11 | 0 | 1.5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\left(a,\dots\right)` | display | 11 | 0 | 1.5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\sqrt{\begin{matrix}a\\b\\c\end{matrix}}` | text | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\end{matrix}}` | display | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\end{matrix}}` | text | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\end{matrix}}` | display | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}` | text | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}` | display | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\end{matrix}}` | text | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\end{matrix}}` | display | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\end{matrix}}` | text | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\end{matrix}}` | display | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}}` | text | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}}` | display | 11 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\sqrt{\sqrt{\dfrac{\dfrac ab}{c}}}}` | text | 11 | 0 | 1.1.3.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\sqrt{\sqrt{\sqrt{\dfrac{\dfrac ab}{c}}}}` | display | 11 | 0 | 1.1.3.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\sqrt{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | text | 11 | 0 | 1.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\sqrt{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | display | 11 | 0 | 1.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\sqrt[3]{\sum_{i=1}^{n} x_i^3}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\sum_{i=1}^{n} x_i^3}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\begin{matrix}a\\b\\c\\d\end{matrix}}` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\begin{matrix}a\\b\\c\\d\end{matrix}}` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}` | text | 11 | 0 | 2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}` | display | 11 | 0 | 2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x^{y^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}}` | text | 11 | 0 | 2.2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x^{y^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}}` | display | 11 | 0 | 2.2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x_{\sqrt{\dfrac{\dfrac ab}{c}}}` | text | 11 | 0 | 2.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `x_{\sqrt{\dfrac{\dfrac ab}{c}}}` | display | 11 | 0 | 2.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\sqrt{\int_0^1 \dfrac{\dfrac ab}{c}\,dx}+1` | text | 11 | 0 | 1.1.3.3.0.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\sqrt{\int_0^1 \dfrac{\dfrac ab}{c}\,dx}+1` | display | 11 | 0 | 1.1.3.3.0.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\frac{1}{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | text | 11 | 0 | 1.0.1.4.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\frac{1}{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | display | 11 | 0 | 1.0.1.4.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\left(\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}\right)^2` | text | 11 | 0 | 1.1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}\right)^2` | display | 11 | 0 | 1.1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}^{2}_{i}` | text | 11 | 0 | 1.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}^{2}_{i}` | display | 11 | 0 | 1.1.3.0.1.0.0.0: hbox 78643 0 0 shift -179404 set 0 0 0.000000 (0), TeX hbox 536612 794448 492251 shift 0 set 0 0 0 (3) |
| `\left(\begin{matrix}a\\b\\c\end{matrix}\right)` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\end{matrix}\right)` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right)` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right)` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right)` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right)` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\end{matrix}\right]` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\end{matrix}\right]` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right]` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right]` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right]` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right]` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\end{matrix}\right\}` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\end{matrix}\right\}` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\}` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\}` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\}` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\}` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\end{matrix}\right\|` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\end{matrix}\right\|` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\|` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\|` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\|` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\|` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\end{matrix}\right\\|` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\end{matrix}\right\\|` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\\|` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\\|` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\\|` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\\|` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\end{matrix}\right\rfloor` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\end{matrix}\right\rfloor` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rfloor` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rfloor` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rfloor` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rfloor` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\end{matrix}\right\downarrow` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\end{matrix}\right\downarrow` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\downarrow` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\downarrow` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\downarrow` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\downarrow` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\end{matrix}\right\Updownarrow` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\end{matrix}\right\Updownarrow` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\Updownarrow` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\Updownarrow` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\Updownarrow` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\Updownarrow` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\end{matrix}\right\rmoustache` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\end{matrix}\right\rmoustache` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rmoustache` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rmoustache` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rmoustache` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rmoustache` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\end{matrix}\right\rgroup` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\end{matrix}\right\rgroup` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rgroup` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rgroup` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rgroup` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rgroup` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\end{matrix}\right\rangle` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\end{matrix}\right\rangle` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rangle` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rangle` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rangle` | text | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rangle` | display | 11 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\operatorname{max}_x f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{max}_x f` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{lim}_{n} a_n` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{lim}_{n} a_n` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sup}_x^y f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sup}_x^y f` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{max}_x f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{max}_x f` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{det}_n A` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{det}_n A` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_x f` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_x f` | display | 11 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}_n A` | text | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}_n A` | display | 11 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a\negthickspace b` | text | 11 | 0 | 2: glue -199335 -199335 0 0 0 subtype 99, TeX glue -199335 -199335 0 0 0 subtype 0 |
| `a\negthickspace b` | display | 11 | 0 | 2: glue -199335 -199335 0 0 0 subtype 99, TeX glue -199335 -199335 0 0 0 subtype 0 |
| `a\negmedspace b` | text | 11 | 0 | 2: glue -159468 -79734 0 -159468 0 subtype 99, TeX glue -159468 -79734 0 -159468 0 subtype 0 |
| `a\negmedspace b` | display | 11 | 0 | 2: glue -159468 -79734 0 -159468 0 subtype 99, TeX glue -159468 -79734 0 -159468 0 subtype 0 |
| `a\negthinspace b` | text | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a\negthinspace b` | display | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a\negthickspace\negmedspace b` | text | 11 | 0 | 2: glue -199335 -199335 0 0 0 subtype 99, TeX glue -199335 -199335 0 0 0 subtype 0 |
| `a\negthickspace\negmedspace b` | display | 11 | 0 | 2: glue -199335 -199335 0 0 0 subtype 99, TeX glue -199335 -199335 0 0 0 subtype 0 |
| `x_{a\negthickspace b}` | text | 11 | 0 | 2.1: glue -154740 -154740 0 0 0 subtype 99, TeX glue -154740 -154740 0 0 0 subtype 0 |
| `x_{a\negthickspace b}` | display | 11 | 0 | 2.1: glue -154740 -154740 0 0 0 subtype 99, TeX glue -154740 -154740 0 0 0 subtype 0 |
| `\sqrt[3]{a\cdots b}+(c\cdots)` | text | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{a\cdots b}+(c\cdots)` | display | 11 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x_{a\cdots b}^{(c\cdots)}` | text | 11 | 0 | 2.0.3: glue 92844 0 0 0 0 subtype 99, TeX glue 92844 0 0 0 0 subtype 0 |
| `x_{a\cdots b}^{(c\cdots)}` | display | 11 | 0 | 2.0.3: glue 92844 0 0 0 0 subtype 99, TeX glue 92844 0 0 0 0 subtype 0 |
| `a\cdots\, b` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots\, b` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `(a\ldots\,)` | text | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `(a\ldots\,)` | display | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots\,` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots\,` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a+\cdots` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a+\cdots` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dots` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dots` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `(a\dots)` | text | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `(a\dots)` | display | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `[a,\cdots]` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `[a,\cdots]` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\{a,\dotsc\}` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\{a,\dotsc\}` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\langle a,\dotso\rangle` | text | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\langle a,\dotso\rangle` | display | 11 | 0 | 6: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\lfloor a\cdots\rfloor^2` | text | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\lfloor a\cdots\rfloor^2` | display | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\left(a\cdots\right)+\cdots` | text | 11 | 0 | 1.4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\left(a\cdots\right)+\cdots` | display | 11 | 0 | 1.4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\{a\cdots\}_i` | text | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\{a\cdots\}_i` | display | 11 | 0 | 5: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots\rbrace` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots\rbrace` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots\bigr)` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots\bigr)` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots\bigl(b` | text | 11 | 0 | 5.1: hbox 328910 28704 832447 shift -581275 set 0 0 0.000000 (1), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (3) |
| `a\cdots\bigl(b` | display | 11 | 0 | 5.1: hbox 328910 28704 832447 shift -581275 set 0 0 0.000000 (1), TeX hbox 328910 609979 251172 shift 0 set 0 0 0 (3) |
| `a\cdots,b` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots,b` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dotso,b` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dotso,b` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dotsc;b` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dotsc;b` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dotsb.` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dotsb.` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dotsm)` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dotsm)` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\dotsi)` | text | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a\dotsi)` | display | 11 | 0 | 2: glue -119601 0 0 0 0 subtype 99, TeX glue -119601 0 0 0 0 subtype 0 |
| `a\cdots)^2` | text | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\cdots)^2` | display | 11 | 0 | 4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\frac{a\cdots}{(b\cdots)}` | text | 11 | 0 | 1.0.1.4.3: glue 92844 0 0 0 0 subtype 99, TeX glue 92844 0 0 0 0 subtype 0 |
| `\frac{a\cdots}{(b\cdots)}` | display | 11 | 0 | 1.0.1.4.4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\left[\displaystyle a\cdots\right]` | text | 11 | 0 | 1.4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\left[\displaystyle a\cdots\right]` | display | 11 | 0 | 1.4: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `\begin{pmatrix}a&\cdots\\ \cdots&b\end{pmatrix}` | text | 11 | 0 | 1.2.0.3: hbox 1492579 318942 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1492579 623900 267389 shift 0 set 0 0 0 (10) |
| `\begin{pmatrix}a&\cdots\\ \cdots&b\end{pmatrix}` | display | 11 | 0 | 1.2.0.3: hbox 1492579 318942 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1492579 623900 267389 shift 0 set 0 0 0 (10) |
| `a_1\cdots a_n\cdots` | text | 11 | 0 | 10: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a_1\cdots a_n\cdots` | display | 11 | 0 | 10: glue 119601 0 0 0 0 subtype 99, TeX glue 119601 0 0 0 0 subtype 0 |
| `a\longleftrightarrow b` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `a\longleftrightarrow b` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `x\longmapsto y` | text | 11 | 0 | 4.0: hbox 558150 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `x\longmapsto y` | display | 11 | 0 | 4.0: hbox 558150 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `x\hookrightarrow y` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `x\hookrightarrow y` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `x\hookleftarrow y` | text | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `x\hookleftarrow y` | display | 11 | 0 | 4.0: kern -119601 subtype 1, TeX kern -119601 subtype 3 |
| `\hat{\hat{AB}}` | text | 11 | 0 | 1.2.2.1: kern 119606 subtype 0, TeX kern 119606 subtype 1 |
| `\hat{\hat{AB}}` | display | 11 | 0 | 1.2.2.1: kern 119606 subtype 0, TeX kern 119606 subtype 1 |
| `\hat{\hat{x}}^2` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\hat{\hat{x}}^2` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\bar{\hat{x}}_i` | text | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\bar{\hat{x}}_i` | display | 11 | 0 | 1.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `e^{\hat{\hat{x}}}` | text | 11 | 0 | 2.0.2.2.1: kern 30948 subtype 0, TeX kern 30948 subtype 1 |
| `e^{\hat{\hat{x}}}` | display | 11 | 0 | 2.0.2.2.1: kern 30948 subtype 0, TeX kern 30948 subtype 1 |
| `\hat{\bar{\dot{x}}}` | text | 11 | 0 | 1.2.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\hat{\bar{\dot{x}}}` | display | 11 | 0 | 1.2.2.2.1: kern 39868 subtype 0, TeX kern 39868 subtype 1 |
| `\hat{\bar{\mathbf{x}}}` | text | 11 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hat{\bar{\mathbf{x}}}` | display | 11 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hat{\bar{\mathcal{A}}}` | text | 11 | 0 | 1.2.2.1: kern 279082 subtype 0, TeX kern 279082 subtype 1 |
| `\hat{\bar{\mathcal{A}}}` | display | 11 | 0 | 1.2.2.1: kern 279082 subtype 0, TeX kern 279082 subtype 1 |
| `\hat{\hat{x_1}}` | text | 11 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hat{\hat{x_1}}` | display | 11 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ointop_C f` | text | 11 | none | KaTeX parse error: Undefined control sequence: \ointop at position 1: \̲o̲i̲n̲t̲o̲p̲_C f |
| `\ointop_C f` | display | 11 | none | KaTeX parse error: Undefined control sequence: \ointop at position 1: \̲o̲i̲n̲t̲o̲p̲_C f |
| `\hbar\omega` | text | 11 | 0 | 1.1: kern -358803 subtype 1, TeX kern -358803 subtype 3 |
| `\hbar\omega` | display | 11 | 0 | 1.1: kern -358803 subtype 1, TeX kern -358803 subtype 3 |
| `x^{\hbar}` | text | 11 | 0 | 2.1: kern -278532 subtype 1, TeX kern -278532 subtype 3 |
| `x^{\hbar}` | display | 11 | 0 | 2.1: kern -278532 subtype 1, TeX kern -278532 subtype 3 |
| `\frac{\sin x}{x}` | text | 12 | 0 | 1.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\frac{\sin x}{x}` | display | 12 | 0 | 1.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\frac{a}{\frac{b}{c}}` | text | 12 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 377150 487413 205608 shift 0 set 0 0 0 (3) |
| `\frac{a}{\frac{b}{c}}` | display | 12 | 0 | 1.0.1.4.1: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 398559 673732 271194 shift 0 set 0 0 0 (3) |
| `\int_a^b g(x)\,dx` | text | 12 | 0 | 9: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int_a^b g(x)\,dx` | display | 12 | 0 | 9: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-x}\,dx` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-x}\,dx` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\iint_D` | text | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iint_D` | display | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\lim_{n\to\infty} a_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty} a_n` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to 0} \frac{\sin x}{x}` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to 0} \frac{\sin x}{x}` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{i} x_i` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{i} x_i` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min(a,b)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min(a,b)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in A} f(x)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in A} f(x)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf S` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf S` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n} a_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n} a_n` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det A` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det A` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd(a,b)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd(a,b)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\theta` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\theta` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp(x)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp(x)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Var}(X)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Var}(X)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sqrt[3]{2}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{2}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\bigl(x\bigr)` | text | 12 | 0 | 1.1: hbox 360450 31456 912271 shift -637015 set 0 0 0.000000 (1), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (3) |
| `\bigl(x\bigr)` | display | 12 | 0 | 1.1: hbox 360450 31456 912271 shift -637015 set 0 0 0.000000 (1), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (3) |
| `\Bigl(x\Bigr)` | text | 12 | 0 | 1.1: hbox 469676 31456 1384135 shift -872947 set 0 0 0.000000 (1), TeX hbox 469676 904403 511188 shift 0 set 0 0 0 (3) |
| `\Bigl(x\Bigr)` | display | 12 | 0 | 1.1: hbox 469676 31456 1384135 shift -872947 set 0 0 0.000000 (1), TeX hbox 469676 904403 511188 shift 0 set 0 0 0 (3) |
| `a\,b` | text | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\,b` | display | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\;b` | text | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 218450 0 0 0 subtype 0 |
| `a\;b` | display | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 218450 0 0 0 subtype 0 |
| `a\!b` | text | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a\!b` | display | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a\ b` | text | 12 | 0 | 2: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `a\ b` | display | 12 | 0 | 2: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `\,dx` | text | 12 | 0 | 1: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\,dx` | display | 12 | 0 | 1: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `f(x)\,dx` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `f(x)\,dx` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{bmatrix}1&0\\0&1\end{bmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1040380 506811 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1040380 665187 285084 shift 0 set 0 0 0 (10) |
| `\begin{bmatrix}1&0\\0&1\end{bmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1040380 506811 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1040380 665187 285084 shift 0 set 0 0 0 (10) |
| `\begin{vmatrix}a&b\\c&d\end{vmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{vmatrix}a&b\\c&d\end{vmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\binom{n}{k}` | text | 12 | 0 | 1.0: hbox 1058900 668471 275256 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\binom{n}{k}` | display | 12 | 0 | 1.0: hbox 1617465 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\binom{2n}{n}` | text | 12 | 0 | 1.0: hbox 1337432 686839 275256 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\binom{2n}{n}` | display | 12 | 0 | 1.0: hbox 2002485 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\begin{cases}1 & x>0\\0 & x\le 0\end{cases}` | text | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}1 & x>0\\0 & x\le 0\end{cases}` | display | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\mathbb{P}(\|X-\mu\|\ge t)\le \frac{\operatorname{Var}(X)}{t^2}` | text | 12 | 0 | 19.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\mathbb{P}(\|X-\mu\|\ge t)\le \frac{\operatorname{Var}(X)}{t^2}` | display | 12 | 0 | 19.0.1.0.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 (n!) = n\log_2 n - n\log_2 e + O(\log n)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 (n!) = n\log_2 n - n\log_2 e + O(\log n)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x \equiv 3 \pmod{11}` | text | 12 | 0 | 7: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `x \equiv 3 \pmod{11}` | display | 12 | 0 | 7: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `f\colon A\to B` | text | 12 | 0 | 4: kern 87380 subtype 1, TeX glue 87380 0 0 0 0 subtype 0 |
| `f\colon A\to B` | display | 12 | 0 | 4: kern 87380 subtype 1, TeX glue 87380 0 0 0 0 subtype 0 |
| `\forall \varepsilon>0\ \exists \delta>0` | text | 12 | 0 | 7: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `\forall \varepsilon>0\ \exists \delta>0` | display | 12 | 0 | 7: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `\overline{\lim} a_n` | text | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\overline{\lim} a_n` | display | 12 | 0 | 1.3.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\int_{-\infty}^{\infty} e^{-x^2}\,dx=\sqrt{\pi}` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int_{-\infty}^{\infty} e^{-x^2}\,dx=\sqrt{\pi}` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `(1+x)^n=\sum_{k=0}^n \binom{n}{k}x^k` | text | 12 | 0 | 15.0: hbox 1058900 668471 275256 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `(1+x)^n=\sum_{k=0}^n \binom{n}{k}x^k` | display | 12 | 0 | 14.0: hbox 1617465 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `O(n\log n)` | text | 12 | 0 | 6.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `O(n\log n)` | display | 12 | 0 | 6.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det(A-\lambda I)=0` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det(A-\lambda I)=0` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a,\ b` | text | 12 | 0 | 3: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `a,\ b` | display | 12 | 0 | 3: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `a\lim b` | text | 12 | 0 | 3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a\lim b` | display | 12 | 0 | 3.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\sum` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\sum` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sum\lim` | text | 12 | 0 | 3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sum\lim` | display | 12 | 0 | 3.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x_{a\lim b}` | text | 12 | 0 | 2.2.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x_{a\lim b}` | display | 12 | 0 | 2.2.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `x_{\binom{n}{k}}` | text | 12 | 0 | 2.0.0: char cmr12 786432 40 299460 589824 196608, TeX hbox 299460 589824 196608 shift 0 set 0 0 0 (3) |
| `x_{\binom{n}{k}}` | display | 12 | 0 | 2.0.0: char cmr12 786432 40 299460 589824 196608, TeX hbox 299460 589824 196608 shift 0 set 0 0 0 (3) |
| `x^{\sqrt{\frac12}}_{\frac{\frac12}{3}}` | text | 12 | 0 | 2.2.1.0.0: hbox 78643 0 0 shift -98304 set 0 0 0.000000 (0), TeX hbox 397581 407675 183748 shift 0 set 0 0 0 (3) |
| `x^{\sqrt{\frac12}}_{\frac{\frac12}{3}}` | display | 12 | 0 | 2.2.1.0.0: hbox 78643 0 0 shift -98304 set 0 0 0.000000 (0), TeX hbox 397581 407675 183748 shift 0 set 0 0 0 (3) |
| `\lim_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty}x_n` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `F_{\mu\nu}^{\ \ \alpha}` | text | 12 | 0 | 2.0.0: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `F_{\mu\nu}^{\ \ \alpha}` | display | 12 | 0 | 2.0.0: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `\dbinom{n}{k}` | text | 12 | 0 | 1.0: hbox 1617465 1140335 747120 shift 0 set 0 0 0.000000 (1), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\dbinom{n}{k}` | display | 12 | 0 | 1.0: hbox 1617465 1140335 747120 shift 0 set 0 0 0.000000 (1), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\tbinom{n}{k}` | text | 12 | 0 | 1.0: hbox 1058900 668471 275256 shift 0 set 0 0 0.000000 (1), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\tbinom{n}{k}` | display | 12 | 0 | 1.0: hbox 1058900 668471 275256 shift 0 set 0 0 0.000000 (1), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\binom{n+1}{k-1}` | text | 12 | 0 | 1.0: hbox 1770704 686839 325810 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\binom{n+1}{k-1}` | display | 12 | 0 | 1.0: hbox 2950925 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\dbinom{n+1}{k-1}` | text | 12 | 0 | 1.0: hbox 2950925 1140335 747120 shift 0 set 0 0 0.000000 (1), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\dbinom{n+1}{k-1}` | display | 12 | 0 | 1.0: hbox 2950925 1140335 747120 shift 0 set 0 0 0.000000 (1), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\tbinom{n+1}{k-1}` | text | 12 | 0 | 1.0: hbox 1770704 686839 325810 shift 0 set 0 0 0.000000 (1), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\tbinom{n+1}{k-1}` | display | 12 | 0 | 1.0: hbox 1770704 686839 325810 shift 0 set 0 0 0.000000 (1), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\binom{\frac12}{k}` | text | 12 | 0 | 1.0: hbox 1118481 838669 293148 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\binom{\frac12}{k}` | display | 12 | 0 | 1.0: hbox 1593626 1179545 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\binom{n}{\frac{k}{2}}` | text | 12 | 0 | 1.0: hbox 1146244 668471 476802 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\binom{n}{\frac{k}{2}}` | display | 12 | 0 | 1.0: hbox 1619112 1140335 810648 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\binom{a}{b}^2` | text | 12 | 0 | 1.0: hbox 1016787 668471 275256 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\binom{a}{b}^2` | display | 12 | 0 | 1.0: hbox 1562033 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\binom{n}{k}_q` | text | 12 | 0 | 1.0: hbox 1058900 668471 275256 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\binom{n}{k}_q` | display | 12 | 0 | 1.0: hbox 1617465 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0pt}{}{n}{k}` | text | 12 | 0 | 1.0: hbox 1058900 668471 275256 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0pt}{}{n}{k}` | display | 12 | 0 | 1.0: hbox 1617465 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0.4pt}{}{n}{k}` | text | 12 | 0 | 1.0: hbox 1058900 668471 275256 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{)}{0.4pt}{}{n}{k}` | display | 12 | 0 | 1.0: hbox 1617465 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\genfrac{[}{]}{1pt}{0}{a}{b}` | text | 12 | 0 | 1.0: hbox 1234351 1140335 747120 shift 0 set 0 0 0.000000 (1), TeX hbox 415063 1140335 747120 shift 0 set 0 0 0 (1) |
| `\genfrac{[}{]}{1pt}{0}{a}{b}` | display | 12 | 0 | 1.0: hbox 1234351 1140335 747120 shift 0 set 0 0 0.000000 (1), TeX hbox 415063 1140335 747120 shift 0 set 0 0 0 (1) |
| `\genfrac{\{}{\}}{0pt}{1}{a}{b}` | text | 12 | 0 | 1.0: hbox 1213395 668471 275256 shift 0 set 0 0 0.000000 (1), TeX hbox 458754 668471 275256 shift 0 set 0 0 0 (1) |
| `\genfrac{\{}{\}}{0pt}{1}{a}{b}` | display | 12 | 0 | 1.0: hbox 1213395 668471 275256 shift 0 set 0 0 0.000000 (1), TeX hbox 458754 668471 275256 shift 0 set 0 0 0 (1) |
| `\genfrac{\langle}{\rangle}{0pt}{2}{a}{b}` | text | 12 | 0 | 1.0: hbox 877045 589824 205608 shift 0 set 0 0 0.000000 (1), TeX hbox 305835 589824 196608 shift 0 set 0 0 0 (1) |
| `\genfrac{\langle}{\rangle}{0pt}{2}{a}{b}` | display | 12 | 0 | 1.0: hbox 877045 589824 205608 shift 0 set 0 0 0.000000 (1), TeX hbox 305835 589824 196608 shift 0 set 0 0 0 (1) |
| `\genfrac{\|}{\|}{0.8pt}{3}{x+1}{y}` | text | 12 | 0 | 1.0: hbox 1319360 589824 245291 shift 0 set 0 0 0.000000 (1), TeX hbox 218454 589824 196608 shift 0 set 0 0 0 (1) |
| `\genfrac{\|}{\|}{0.8pt}{3}{x+1}{y}` | display | 12 | 0 | 1.0: hbox 1319360 589824 245291 shift 0 set 0 0 0.000000 (1), TeX hbox 218454 589824 196608 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{]}{0pt}{}{a}{b}` | text | 12 | 0 | 1.0: hbox 984018 668471 275256 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\genfrac{(}{]}{0pt}{}{a}{b}` | display | 12 | 0 | 1.0: hbox 1398192 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\frac{1}{\frac{1}{\frac{1}{x}}}` | text | 12 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 589003 467751 480825 shift 0 set 0 0 0 (3) |
| `\frac{1}{\frac{1}{\frac{1}{x}}}` | display | 12 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 589003 647518 523935 shift 0 set 0 0 0 (3) |
| `\frac{\frac{a}{b}}{\frac{c}{d}}` | text | 12 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 422661 383646 205608 shift 0 set 0 0 0 (3) |
| `\frac{\frac{a}{b}}{\frac{c}{d}}` | display | 12 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 453173 535378 271194 shift 0 set 0 0 0 (3) |
| `\frac{\frac{\frac{a}{b}}{c}}{d}` | text | 12 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 579947 693442 205608 shift 0 set 0 0 0 (3) |
| `\frac{\frac{\frac{a}{b}}{c}}{d}` | display | 12 | 0 | 1.0.1.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 579947 833046 271194 shift 0 set 0 0 0 (3) |
| `\frac{a}{\frac{b}{\frac{c}{d}}}` | text | 12 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 567203 487413 431298 shift 0 set 0 0 0 (3) |
| `\frac{a}{\frac{b}{\frac{c}{d}}}` | display | 12 | 0 | 1.0.1.4.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 567203 673732 476802 shift 0 set 0 0 0 (3) |
| `\sqrt{\frac{\frac12}{3}}` | text | 12 | 0 | 1.1.3.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 397581 467751 205608 shift 0 set 0 0 0 (3) |
| `\sqrt{\frac{\frac12}{3}}` | display | 12 | 0 | 1.1.3.1.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 435818 647518 271194 shift 0 set 0 0 0 (3) |
| `\sqrt{\binom{n}{k}}` | text | 12 | 0 | 1.1.3.0: hbox 360450 31456 912271 shift -637015 set 0 0 0.000000 (1), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\sqrt{\binom{n}{k}}` | display | 12 | 0 | 1.1.3.0: hbox 578904 31456 1855999 shift -1108879 set 0 0 0.000000 (1), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\sqrt[3]{x}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{x}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{x}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{x}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{a+b}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{a+b}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[10]{x}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[10]{x}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\frac12}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\frac12}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\frac{a}{b}}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\frac{a}{b}}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{\sum_i x_i}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[k+1]{\sum_i x_i}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\frac12]{x}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\frac12]{x}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\sqrt[3]{x}}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\sqrt[3]{x}}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[a]{\sqrt[b]{\sqrt[c]{x}}}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[a]{\sqrt[b]{\sqrt[c]{x}}}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x^n}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{x^n}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[m+n]{y}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[m+n]{y}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\beta]{x}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[\beta]{x}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{x_{i_j}}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{x_{i_j}}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x^{\sqrt[3]{y}}` | text | 12 | 0 | 2.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x^{\sqrt[3]{y}}` | display | 12 | 0 | 2.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt{2}\,\pi` | text | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\sqrt{2}\,\pi` | display | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\iint` | text | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iint` | display | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iint_a^b` | text | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iint_a^b` | display | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iint_{i=1}^{n}x_i` | text | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iint_{i=1}^{n}x_i` | display | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iint\limits_a^b` | text | 12 | 120498 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint\limits_a^b` | display | 12 | 108706 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint\nolimits_a^b` | text | 12 | 116080 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint\nolimits_a^b` | display | 12 | 104288 | not supported by the TeX-rule layout: \iint with \limits or \nolimits |
| `\iint_{\frac12}^{\frac34}x` | text | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iint_{\frac12}^{\frac34}x` | display | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iiint` | text | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iiint` | display | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iiint_a^b` | text | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iiint_a^b` | display | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iiint_{i=1}^{n}x_i` | text | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iiint_{i=1}^{n}x_i` | display | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iiint\limits_a^b` | text | 12 | 240825 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint\limits_a^b` | display | 12 | 233492 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint\nolimits_a^b` | text | 12 | 236407 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint\nolimits_a^b` | display | 12 | 229074 | not supported by the TeX-rule layout: \iiint with \limits or \nolimits |
| `\iiint_{\frac12}^{\frac34}x` | text | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\iiint_{\frac12}^{\frac34}x` | display | 12 | 0 | 2: kern -262140 subtype 1, TeX kern -262140 subtype 3 |
| `\sum_{\substack{i<j\\ j<n}}x_{ij}` | text | 12 | 27935 | not supported by the TeX-rule layout: array cells in script style |
| `\sum_{\substack{i<j\\ j<n}}x_{ij}` | display | 12 | 28179 | not supported by the TeX-rule layout: array cells in script style |
| `\prod_{\sqrt{n}}^{\binom{n}{k}}` | text | 12 | 0 | 2.0.0.0: char cmr12 786432 40 299460 589824 196608, TeX hbox 299460 589824 196608 shift 0 set 0 0 0 (3) |
| `\prod_{\sqrt{n}}^{\binom{n}{k}}` | display | 12 | 0 | 1.1.1.0: char cmr12 786432 40 299460 589824 196608, TeX hbox 299460 589824 196608 shift 0 set 0 0 0 (3) |
| `\int\limits_0^1 f\,dx` | text | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int\limits_0^1 f\,dx` | display | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int\nolimits_0^1 f\,dx` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int\nolimits_0^1 f\,dx` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\sum_{k}\binom{n}{k}` | text | 12 | 0 | 4.0: hbox 1058900 668471 275256 shift 0 set 0 0 0.000000 (3), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (1) |
| `\sum_{k}\binom{n}{k}` | display | 12 | 0 | 3.0: hbox 1617465 1140335 747120 shift 0 set 0 0 0.000000 (3), TeX hbox 578904 1140335 747120 shift 0 set 0 0 0 (1) |
| `\lim x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{n\to\infty}x_n` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup_{n\to\infty}x_n` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\limsup\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf_{n\to\infty}x_n` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\liminf\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{n\to\infty}x_n` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min_{n\to\infty}x_n` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\min\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{n\to\infty}x_n` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{n\to\infty}x_n` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det_{n\to\infty}x_n` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd_{n\to\infty}x_n` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\gcd\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr_{n\to\infty}x_n` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr^2x` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Pr\left(x\right)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cos\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tan\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arg\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\deg\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dim\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hom\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ker\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sec\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\csc\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cot\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sinh\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\cosh\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\tanh\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arcsin\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arccos\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\arctan\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lg\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n\to\infty}x_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth_{n\to\infty}x_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth^2x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth^2x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth\left(x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\coth\left(x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}(x)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sgn}(x)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Hom}_R(M,N)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Hom}_R(M,N)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{rank}A` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{rank}A` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}A^2` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}A^2` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Re}z` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Re}z` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Im}z` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Im}z` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{id}_X` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{id}_X` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{span}\{v\}` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{span}\{v\}` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{argmax}_x f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{argmax}_x f` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmax}_x f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmax}_x f` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmin}_{x\in X}f(x)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{argmin}_{x\in X}f(x)` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{ess\,sup}_{x}f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{ess\,sup}_{x}f` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{Res}_{z=0}f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{Res}_{z=0}f` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{lim\,inf}_{n}a_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{lim\,inf}_{n}a_n` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}_{\frac12}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}_{\frac12}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}_{\frac12}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}_{\frac12}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}^{a}_{b}` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{op}^{a}_{b}` | display | 12 | 0 | 1.3.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}^{a}_{b}` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{op}^{a}_{b}` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{a b}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{a b}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Aut}(G)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{Aut}(G)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{GL}_n(\mathbb{R})` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{GL}_n(\mathbb{R})` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to0}\frac{\sin x}{x}` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim_{x\to0}\frac{\sin x}{x}` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{1\le i\le n}x_i` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_{1\le i\le n}x_i` | display | 12 | 0 | 1.0.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in\frac12}f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sup_{x\in\frac12}f` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{\sum}f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\inf_{\sum}f` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\limits_{n}x` | text | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\limits_{n}x` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\nolimits_{n}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\lim\nolimits_{n}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^{-1}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin^{-1}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{\frac12}x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_{\frac12}x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\ln x` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ln\ln x` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\cos\tan` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\sin\cos\tan` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(-x\right)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\exp\left(-x\right)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\begin{pmatrix}a&b\\c&d\end{pmatrix}` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\det\begin{pmatrix}a&b\\c&d\end{pmatrix}` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\dddot x` | text | 12 | 151402 | not supported by the TeX-rule layout: \dddot |
| `\dddot x` | display | 12 | 151402 | not supported by the TeX-rule layout: \dddot |
| `\dddot{x}^2` | text | 12 | 160832 | not supported by the TeX-rule layout: \dddot |
| `\dddot{x}^2` | display | 12 | 127827 | not supported by the TeX-rule layout: \dddot |
| `\hat{\hat{x}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\hat{\hat{x}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\hat{\tilde{x}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\hat{\tilde{x}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\tilde{\hat{x}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\tilde{\hat{x}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\bar{\bar{x}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\bar{\bar{x}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\dot{\hat{x}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\dot{\hat{x}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\ddot{\vec{x}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\ddot{\vec{x}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\vec{\dot{x}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\vec{\dot{x}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\hat{\bar{A}}` | text | 12 | 0 | 1.2.2.1: kern 213900 subtype 0, TeX kern 213900 subtype 1 |
| `\hat{\bar{A}}` | display | 12 | 0 | 1.2.2.1: kern 213900 subtype 0, TeX kern 213900 subtype 1 |
| `\acute{\grave{x}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\acute{\grave{x}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\check{\breve{y}}` | text | 12 | 0 | 1.2.2.1: kern 85560 subtype 0, TeX kern 85560 subtype 1 |
| `\check{\breve{y}}` | display | 12 | 0 | 1.2.2.1: kern 85560 subtype 0, TeX kern 85560 subtype 1 |
| `\vec{\vec{v}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\vec{\vec{v}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\dot{\dot{x}}` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\dot{\dot{x}}` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\tilde{\tilde{f}}` | text | 12 | 0 | 1.2.2.1: kern 256680 subtype 0, TeX kern 256680 subtype 1 |
| `\tilde{\tilde{f}}` | display | 12 | 0 | 1.2.2.1: kern 256680 subtype 0, TeX kern 256680 subtype 1 |
| `\overrightarrow{AB}` | text | 12 | 121993 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\overrightarrow{AB}` | display | 12 | 121993 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\overleftarrow{AB}` | text | 12 | 121993 | not supported by the TeX-rule layout: accent \overleftarrow |
| `\overleftarrow{AB}` | display | 12 | 121993 | not supported by the TeX-rule layout: accent \overleftarrow |
| `\overrightarrow{x}` | text | 12 | 121999 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\overrightarrow{x}` | display | 12 | 121999 | not supported by the TeX-rule layout: accent \overrightarrow |
| `\underrightarrow{AB}` | text | 12 | 27025 | not supported by the TeX-rule layout: \underrightarrow |
| `\underrightarrow{AB}` | display | 12 | 27025 | not supported by the TeX-rule layout: \underrightarrow |
| `\overbrace{a+b+c}^{3}` | text | 12 | 56753 | not supported by the TeX-rule layout: \overbrace |
| `\overbrace{a+b+c}^{3}` | display | 12 | 56753 | not supported by the TeX-rule layout: \overbrace |
| `\underbrace{a+b+c}_{3}` | text | 12 | 56753 | not supported by the TeX-rule layout: \underbrace |
| `\underbrace{a+b+c}_{3}` | display | 12 | 56753 | not supported by the TeX-rule layout: \underbrace |
| `\overbrace{x}` | text | 12 | 157301 | not supported by the TeX-rule layout: \overbrace |
| `\overbrace{x}` | display | 12 | 157301 | not supported by the TeX-rule layout: \overbrace |
| `\underbrace{x}` | text | 12 | 157301 | not supported by the TeX-rule layout: \underbrace |
| `\underbrace{x}` | display | 12 | 157301 | not supported by the TeX-rule layout: \underbrace |
| `\overset{a}{=}` | text | 12 | 0 | 1.0.3.0: char cmr12 786432 61 598920 283824 -109392, TeX kern 0 subtype 1 |
| `\overset{a}{=}` | display | 12 | 0 | 1.0.3.0: char cmr12 786432 61 598920 283824 -109392, TeX kern 0 subtype 1 |
| `\underset{a}{=}` | text | 12 | 0 | 1.0.0.0: char cmr12 786432 61 598920 283824 -109392, TeX kern 0 subtype 1 |
| `\underset{a}{=}` | display | 12 | 0 | 1.0.0.0: char cmr12 786432 61 598920 283824 -109392, TeX kern 0 subtype 1 |
| `\xrightarrow{a}` | text | 12 | 368824 | not supported by the TeX-rule layout: \xrightarrow |
| `\xrightarrow{a}` | display | 12 | 368824 | not supported by the TeX-rule layout: \xrightarrow |
| `\xleftarrow[b]{a}` | text | 12 | 368824 | not supported by the TeX-rule layout: \xleftarrow |
| `\xleftarrow[b]{a}` | display | 12 | 368824 | not supported by the TeX-rule layout: \xleftarrow |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right)` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right)` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left( \frac{\frac12}{\frac34}\right)` | text | 12 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 397581 467751 205608 shift 0 set 0 0 0 (3) |
| `\left( \frac{\frac12}{\frac34}\right)` | display | 12 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 435818 647518 271194 shift 0 set 0 0 0 (3) |
| `\left[ \begin{matrix}a&b\\c&d\end{matrix}\right]` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left[ \begin{matrix}a&b\\c&d\end{matrix}\right]` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left[ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right]` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left[ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right]` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left[ \frac{\frac12}{\frac34}\right]` | text | 12 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 397581 467751 205608 shift 0 set 0 0 0 (3) |
| `\left[ \frac{\frac12}{\frac34}\right]` | display | 12 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 435818 647518 271194 shift 0 set 0 0 0 (3) |
| `\left\{ \begin{matrix}a&b\\c&d\end{matrix}\right\}` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\{ \begin{matrix}a&b\\c&d\end{matrix}\right\}` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\{ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\}` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\{ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\}` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\langle \begin{matrix}a&b\\c&d\end{matrix}\right\rangle` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\langle \begin{matrix}a&b\\c&d\end{matrix}\right\rangle` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\langle \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rangle` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\langle \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rangle` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\| \begin{matrix}a&b\\c&d\end{matrix}\right\|` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\| \begin{matrix}a&b\\c&d\end{matrix}\right\|` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\|` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\|` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\\| \begin{matrix}a&b\\c&d\end{matrix}\right\\|` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\\| \begin{matrix}a&b\\c&d\end{matrix}\right\\|` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\\|` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\\| \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\\|` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lfloor \begin{matrix}a&b\\c&d\end{matrix}\right\rfloor` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lfloor \begin{matrix}a&b\\c&d\end{matrix}\right\rfloor` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lfloor \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rfloor` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lfloor \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rfloor` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lceil \begin{matrix}a&b\\c&d\end{matrix}\right\rceil` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lceil \begin{matrix}a&b\\c&d\end{matrix}\right\rceil` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lceil \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rceil` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lceil \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rceil` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left/ \begin{matrix}a&b\\c&d\end{matrix}\right\backslash` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left/ \begin{matrix}a&b\\c&d\end{matrix}\right\backslash` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left/ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\backslash` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left/ \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\backslash` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\downarrow` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\downarrow` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\downarrow` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\downarrow` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\Uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\updownarrow` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\Uparrow \begin{matrix}a&b\\c&d\end{matrix}\right\updownarrow` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\Uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\updownarrow` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\Uparrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\updownarrow` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right)` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right)` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right)` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right.` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left( \begin{matrix}a&b\\c&d\end{matrix}\right.` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left( \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left( \frac{\frac12}{\frac34}\right.` | text | 12 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -131072 set 0 0 0.000000 (0), TeX hbox 397581 467751 205608 shift 0 set 0 0 0 (3) |
| `\left( \frac{\frac12}{\frac34}\right.` | display | 12 | 0 | 1.1.0.1.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 435818 647518 271194 shift 0 set 0 0 0 (3) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right.` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left. \begin{matrix}a&b\\c&d\end{matrix}\right.` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left. \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right.` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\Downarrow \begin{matrix}a&b\\c&d\end{matrix}\right\Updownarrow` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\Downarrow \begin{matrix}a&b\\c&d\end{matrix}\right\Updownarrow` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\Downarrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\Updownarrow` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\Downarrow \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\Updownarrow` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\backslash \begin{matrix}a&b\\c&d\end{matrix}\right/` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\backslash \begin{matrix}a&b\\c&d\end{matrix}\right/` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\backslash \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right/` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\backslash \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right/` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lvert \begin{matrix}a&b\\c&d\end{matrix}\right\rvert` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lvert \begin{matrix}a&b\\c&d\end{matrix}\right\rvert` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lvert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rvert` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lvert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rvert` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lVert \begin{matrix}a&b\\c&d\end{matrix}\right\rVert` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lVert \begin{matrix}a&b\\c&d\end{matrix}\right\rVert` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lVert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rVert` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lVert \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rVert` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lbrace \begin{matrix}a&b\\c&d\end{matrix}\right\rbrace` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lbrace \begin{matrix}a&b\\c&d\end{matrix}\right\rbrace` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lbrace \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrace` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lbrace \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrace` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lbrack \begin{matrix}a&b\\c&d\end{matrix}\right\rbrack` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lbrack \begin{matrix}a&b\\c&d\end{matrix}\right\rbrack` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\lbrack \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrack` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left\lbrack \begin{matrix}a&b&c\\d&e&f\\g&h&i\end{matrix}\right\rbrack` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\left(\begin{array}{cc}a&b\\c&d\end{array}\right)` | text | 12 | 0 | 1.1.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left(\begin{array}{cc}a&b\\c&d\end{array}\right)` | display | 12 | 0 | 1.1.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\left\{\begin{array}{ll}a&b\\c&d\end{array}\right.` | text | 12 | 0 | 1.1.0.3: hbox 1055490 546132 0 shift 0 set 1 2 1.109741 (6), TeX hbox 1055490 665187 285084 shift 0 set 1 2 1.109741 (9) |
| `\left\{\begin{array}{ll}a&b\\c&d\end{array}\right.` | display | 12 | 0 | 1.1.0.3: hbox 1055490 546132 0 shift 0 set 1 2 1.109741 (6), TeX hbox 1055490 665187 285084 shift 0 set 1 2 1.109741 (9) |
| `\text{\textbf{a}}` | text | 12 | 6732 | not supported by the TeX-rule layout: text that is not plain characters |
| `\text{\textbf{a}}` | display | 12 | 6732 | not supported by the TeX-rule layout: text that is not plain characters |
| `\text{a$x$b}` | text | 12 | 12253 | not supported by the TeX-rule layout: text that is not plain characters |
| `\text{a$x$b}` | display | 12 | 12253 | not supported by the TeX-rule layout: text that is not plain characters |
| `\boldsymbol{\alpha}` | text | 12 | 280 | not supported by the TeX-rule layout: \boldsymbol |
| `\boldsymbol{\alpha}` | display | 12 | 280 | not supported by the TeX-rule layout: \boldsymbol |
| `\boldsymbol{x}` | text | 12 | 22 | not supported by the TeX-rule layout: \boldsymbol |
| `\boldsymbol{x}` | display | 12 | 22 | not supported by the TeX-rule layout: \boldsymbol |
| `a\hphantom{b}c` | text | 12 | 0 | 2.0: math 0, TeX nothing |
| `a\hphantom{b}c` | display | 12 | 0 | 2.0: math 0, TeX nothing |
| `\smash{\frac12}` | text | 12 | 0 | 1: hbox 435818 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash{\frac12}` | display | 12 | 0 | 1: hbox 542306 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\smash{b}c` | text | 12 | 0 | 2: hbox 327402 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\smash{b}c` | display | 12 | 0 | 2: hbox 327402 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash{x_i}` | text | 12 | 0 | 1: hbox 660012 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash{x_i}` | display | 12 | 0 | 1: hbox 660012 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\hphantom{\frac12}` | text | 12 | 0 | 1.0: math 0, TeX nothing |
| `\hphantom{\frac12}` | display | 12 | 0 | 1.0: math 0, TeX nothing |
| `\smash[t]{\frac12}` | text | 12 | 0 | 1: hbox 435818 0 271194 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash[t]{\frac12}` | display | 12 | 0 | 1: hbox 542306 0 539454 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash[b]{\frac12}` | text | 12 | 0 | 1: hbox 435818 647518 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `\smash[b]{\frac12}` | display | 12 | 0 | 1: hbox 542306 1038838 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\:b` | text | 12 | 0 | 2: glue 174760 87380 0 174760 0 subtype 99, TeX glue 174760 87380 0 174760 0 subtype 0 |
| `a\:b` | display | 12 | 0 | 2: glue 174760 87380 0 174760 0 subtype 99, TeX glue 174760 87380 0 174760 0 subtype 0 |
| `a~b` | text | 12 | 0 | 3: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `a~b` | display | 12 | 0 | 3: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `a\mkern18mu b` | text | 12 | 0 | 2: kern 786420 subtype 1, TeX kern 786420 subtype 3 |
| `a\mkern18mu b` | display | 12 | 0 | 2: kern 786420 subtype 1, TeX kern 786420 subtype 3 |
| `a\mkern-3mu b` | text | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX kern -131070 subtype 3 |
| `a\mkern-3mu b` | display | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX kern -131070 subtype 3 |
| `a\kern2pt b` | text | 12 | 0 | 2: glue 131072 0 0 0 0 subtype 0, TeX kern 131072 subtype 1 |
| `a\kern2pt b` | display | 12 | 0 | 2: glue 131072 0 0 0 0 subtype 0, TeX kern 131072 subtype 1 |
| `a\hskip 3pt plus 1pt b` | text | 12 | 2597873 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\hskip 3pt plus 1pt b` | display | 12 | 2597873 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\negthinspace b` | text | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a\negthinspace b` | display | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a\thinspace b` | text | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\thinspace b` | display | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\medspace b` | text | 12 | 0 | 2: glue 174760 87380 0 174760 0 subtype 99, TeX glue 174760 87380 0 174760 0 subtype 0 |
| `a\medspace b` | display | 12 | 0 | 2: glue 174760 87380 0 174760 0 subtype 99, TeX glue 174760 87380 0 174760 0 subtype 0 |
| `a\thickspace b` | text | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 218450 0 0 0 subtype 0 |
| `a\thickspace b` | display | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 218450 0 0 0 subtype 0 |
| `a\negmedspace b` | text | 12 | 0 | 2: glue -174760 -87380 0 -174760 0 subtype 99, TeX glue -174760 -87380 0 -174760 0 subtype 0 |
| `a\negmedspace b` | display | 12 | 0 | 2: glue -174760 -87380 0 -174760 0 subtype 99, TeX glue -174760 -87380 0 -174760 0 subtype 0 |
| `a\negthickspace b` | text | 12 | 0 | 2: glue -218450 -218450 0 0 0 subtype 99, TeX glue -218450 -218450 0 0 0 subtype 0 |
| `a\negthickspace b` | display | 12 | 0 | 2: glue -218450 -218450 0 0 0 subtype 99, TeX glue -218450 -218450 0 0 0 subtype 0 |
| `a\mskip 5mu b` | text | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 0 0 0 0 subtype 0 |
| `a\mskip 5mu b` | display | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 0 0 0 0 subtype 0 |
| `\int f\,dx` | text | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int f\,dx` | display | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int\!f\,dx` | text | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `\int\!f\,dx` | display | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `f\!\left(x\right)` | text | 12 | 0 | 3: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `f\!\left(x\right)` | display | 12 | 0 | 3: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a\enspace b` | text | 12 | 0 | 2: glue 393216 0 0 0 0 subtype 0, TeX kern 393216 subtype 1 |
| `a\enspace b` | display | 12 | 0 | 2: glue 393216 0 0 0 0 subtype 0, TeX kern 393216 subtype 1 |
| `\cdots` | text | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\cdots` | display | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\dots` | text | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\dots` | display | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\dotsb` | text | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\dotsb` | display | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\dotsc` | text | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\dotsc` | display | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\dotsm` | text | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\dotsm` | display | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\dotsi` | text | 12 | 0 | 1: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `\dotsi` | display | 12 | 0 | 1: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `\vdots` | text | 12 | 178782 | not supported by the TeX-rule layout: symbol \varvdots |
| `\vdots` | display | 12 | 178782 | not supported by the TeX-rule layout: symbol \varvdots |
| `\ddots` | text | 12 | 353633 | not supported by the TeX-rule layout: symbol \ddots |
| `\ddots` | display | 12 | 353633 | not supported by the TeX-rule layout: symbol \ddots |
| `1,2,\dots` | text | 12 | 0 | 8: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `1,2,\dots` | display | 12 | 0 | 8: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int\dotsi\int` | text | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `\int\dotsi\int` | display | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a_1,\dots` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a_1,\dots` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `1+2+\dots` | text | 12 | 0 | 10: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `1+2+\dots` | display | 12 | 0 | 10: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `x=\dots` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `x=\dots` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\vdots+x` | text | 12 | 178782 | not supported by the TeX-rule layout: symbol \varvdots |
| `\vdots+x` | display | 12 | 178782 | not supported by the TeX-rule layout: symbol \varvdots |
| `a_{1},\dots,a_{n}=\cdots` | text | 12 | 0 | 15: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a_{1},\dots,a_{n}=\cdots` | display | 12 | 0 | 15: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\pmod{n}` | text | 12 | 0 | 3: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\pmod{n}` | display | 12 | 0 | 3: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\bmod n` | text | 12 | 0 | 2: kern 43690 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\bmod n` | display | 12 | 0 | 2: kern 43690 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\pod{n}` | text | 12 | 0 | 3: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\pod{n}` | display | 12 | 0 | 3: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\equiv b\pmod{n}` | text | 12 | 0 | 7: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\equiv b\pmod{n}` | display | 12 | 0 | 7: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\equiv b\pmod n` | text | 12 | 0 | 7: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\equiv b\pmod n` | display | 12 | 0 | 7: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\equiv b\pod{n}` | text | 12 | 0 | 7: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\equiv b\pod{n}` | display | 12 | 0 | 7: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\equiv b \mod n` | text | 12 | 0 | 7: kern 524280 subtype 1, TeX kern 524280 subtype 3 |
| `a\equiv b \mod n` | display | 12 | 0 | 7: kern 524280 subtype 1, TeX kern 524280 subtype 3 |
| `a\bmod{n+1}` | text | 12 | 0 | 2: kern 43690 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\bmod{n+1}` | display | 12 | 0 | 2: kern 43690 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `x\pmod{\frac12}` | text | 12 | 0 | 3: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `x\pmod{\frac12}` | display | 12 | 0 | 3: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `\pmod{n}` | text | 12 | 0 | 2: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `\pmod{n}` | display | 12 | 0 | 2: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `\pod{n}` | text | 12 | 0 | 2: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `\pod{n}` | display | 12 | 0 | 2: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\bmod b\bmod c` | text | 12 | 0 | 2: kern 43690 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `a\bmod b\bmod c` | display | 12 | 0 | 2: kern 43690 subtype 1, TeX glue 0 0 0 0 0 subtype 98 |
| `x\equiv y\pmod{m+n}` | text | 12 | 0 | 8: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `x\equiv y\pmod{m+n}` | display | 12 | 0 | 8: kern 349520 subtype 1, TeX kern 349520 subtype 3 |
| `a\notin B` | text | 12 | 165861 | not supported by the TeX-rule layout: \notin |
| `a\notin B` | display | 12 | 165861 | not supported by the TeX-rule layout: \notin |
| `a\longrightarrow b` | text | 12 | 0 | 3.0: hbox 611671 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\longrightarrow b` | display | 12 | 0 | 3.0: hbox 611671 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\Longrightarrow b` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\Longrightarrow b` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\iff b` | text | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 218450 0 0 0 subtype 0 |
| `a\iff b` | display | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 218450 0 0 0 subtype 0 |
| `a\implies b` | text | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 218450 0 0 0 subtype 0 |
| `a\implies b` | display | 12 | 0 | 2: glue 218450 218450 0 0 0 subtype 99, TeX glue 218450 218450 0 0 0 subtype 0 |
| `a\hookrightarrow b` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\hookrightarrow b` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\longleftarrow b` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\longleftarrow b` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\Longleftarrow b` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\Longleftarrow b` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\longmapsto b` | text | 12 | 0 | 4.0: hbox 611671 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\longmapsto b` | display | 12 | 0 | 4.0: hbox 611671 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `a\longleftrightarrow b` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\longleftrightarrow b` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\Longleftrightarrow b` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\Longleftrightarrow b` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\hookleftarrow b` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\hookleftarrow b` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `f\colon X\hookrightarrow Y` | text | 12 | 0 | 4: kern 87380 subtype 1, TeX glue 87380 0 0 0 0 subtype 0 |
| `f\colon X\hookrightarrow Y` | display | 12 | 0 | 4: kern 87380 subtype 1, TeX glue 87380 0 0 0 0 subtype 0 |
| `x\xrightarrow{f}y` | text | 12 | 390972 | not supported by the TeX-rule layout: \xrightarrow |
| `x\xrightarrow{f}y` | display | 12 | 390972 | not supported by the TeX-rule layout: \xrightarrow |
| `x\xrightarrow[g]{f}y` | text | 12 | 390972 | not supported by the TeX-rule layout: \xrightarrow |
| `x\xrightarrow[g]{f}y` | display | 12 | 390972 | not supported by the TeX-rule layout: \xrightarrow |
| `x\overset{f}{\longrightarrow}y` | text | 12 | 0 | 3.0.3.0: hbox 611671 0 0 shift 0 set 0 0 0.000000 (1), TeX kern 0 subtype 1 |
| `x\overset{f}{\longrightarrow}y` | display | 12 | 0 | 3.0.3.0: hbox 611671 0 0 shift 0 set 0 0 0.000000 (1), TeX kern 0 subtype 1 |
| `A\xleftarrow{\frac12}B` | text | 12 | 348665 | not supported by the TeX-rule layout: \xleftarrow |
| `A\xleftarrow{\frac12}B` | display | 12 | 348665 | not supported by the TeX-rule layout: \xleftarrow |
| `a\cong b` | text | 12 | 32768 | not supported by the TeX-rule layout: symbol \cong |
| `a\cong b` | display | 12 | 32768 | not supported by the TeX-rule layout: symbol \cong |
| `a\models b` | text | 12 | 4388 | not supported by the TeX-rule layout: symbol \models |
| `a\models b` | display | 12 | 4388 | not supported by the TeX-rule layout: symbol \models |
| `\hbar` | text | 12 | 0 | 1.1: kern -393210 subtype 1, TeX kern -393210 subtype 3 |
| `\hbar` | display | 12 | 0 | 1.1: kern -393210 subtype 1, TeX kern -393210 subtype 3 |
| `\checkmark` | text | 12 | 264 | not supported by the TeX-rule layout: symbol \checkmark |
| `\checkmark` | display | 12 | 264 | not supported by the TeX-rule layout: symbol \checkmark |
| `\begin{matrix}a&b\\c&d\end{matrix}` | text | 12 | 0 | 2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{matrix}a&b\\c&d\end{matrix}` | display | 12 | 0 | 2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{bmatrix}a&b\\c&d\end{bmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{bmatrix}a&b\\c&d\end{bmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{Bmatrix}a&b\\c&d\end{Bmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{Bmatrix}a&b\\c&d\end{Bmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{Vmatrix}a&b\\c&d\end{Vmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{Vmatrix}a&b\\c&d\end{Vmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{smallmatrix}a&b\\c&d\end{smallmatrix}` | text | 12 | 179711 | not supported by the TeX-rule layout: this array environment |
| `\begin{smallmatrix}a&b\\c&d\end{smallmatrix}` | display | 12 | 179711 | not supported by the TeX-rule layout: this array environment |
| `\left(\begin{smallmatrix}a&b\\c&d\end{smallmatrix}\right)` | text | 12 | 288924 | not supported by the TeX-rule layout: this array environment |
| `\left(\begin{smallmatrix}a&b\\c&d\end{smallmatrix}\right)` | display | 12 | 288924 | not supported by the TeX-rule layout: this array environment |
| `\begin{pmatrix}1&0&0\\0&1&0\\0&0&1\end{pmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1040380 506811 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1040380 665187 285084 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}1&0&0\\0&1&0\\0&0&1\end{pmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1040380 506811 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1040380 665187 285084 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}a\\b\end{pmatrix}` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{pmatrix}a\\b\end{pmatrix}` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{pmatrix}a&b\end{pmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 982762 546132 0 shift 0 set 0 0 0.000000 (7), TeX hbox 982762 665187 285084 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}a&b\end{pmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 982762 546132 0 shift 0 set 0 0 0.000000 (7), TeX hbox 982762 665187 285084 shift 0 set 0 0 0 (7) |
| `\begin{pmatrix}\frac12&\frac34\\x&y\end{pmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1091178 647518 271194 shift 0 set 0 0 0.000000 (7), TeX hbox 1091178 665187 285084 shift 0 set 0 0 0 (10) |
| `\begin{pmatrix}\frac12&\frac34\\x&y\end{pmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1091178 647518 271194 shift 0 set 0 0 0.000000 (7), TeX hbox 1091178 665187 285084 shift 0 set 0 0 0 (10) |
| `\begin{bmatrix}x^2&\sum_i y_i\\\sqrt{z}&w\end{bmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 2436869 589829 229381 shift 0 set 0 0 0.000000 (11), TeX hbox 2436869 665187 285084 shift 0 set 0 0 0 (14) |
| `\begin{bmatrix}x^2&\sum_i y_i\\\sqrt{z}&w\end{bmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 2436869 589829 229381 shift 0 set 0 0 0.000000 (11), TeX hbox 2436869 665187 285084 shift 0 set 0 0 0 (14) |
| `\begin{pmatrix}1&\cdots&n\\\vdots&\ddots&\vdots\\m&\cdots&mn\end{pmatrix}` | text | 12 | 267837 | not supported by the TeX-rule layout: symbol \varvdots |
| `\begin{pmatrix}1&\cdots&n\\\vdots&\ddots&\vdots\\m&\cdots&mn\end{pmatrix}` | display | 12 | 267837 | not supported by the TeX-rule layout: symbol \varvdots |
| `\begin{vmatrix}a&b&c\\d&e&f\\g&h&i\end{vmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\begin{vmatrix}a&b&c\\d&e&f\\g&h&i\end{vmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1098634 546132 0 shift 0 set 1 2 0.884033 (7), TeX hbox 1098634 665187 285084 shift 0 set 1 2 0.884033 (7) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}^2` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}^2` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}\begin{pmatrix}x\\y\end{pmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{pmatrix}a&b\\c&d\end{pmatrix}\begin{pmatrix}x\\y\end{pmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1055490 546132 0 shift 0 set 1 2 0.554871 (7), TeX hbox 1055490 665187 285084 shift 0 set 1 2 0.554871 (10) |
| `\begin{matrix}abc&d\\e&fghij\end{matrix}` | text | 12 | 0 | 2.0.3: hbox 2584619 546132 0 shift 0 set 1 2 11.666328 (7), TeX hbox 2584619 665187 285084 shift 0 set 1 2 11.666328 (10) |
| `\begin{matrix}abc&d\\e&fghij\end{matrix}` | display | 12 | 0 | 2.0.3: hbox 2584619 546132 0 shift 0 set 1 2 11.666328 (7), TeX hbox 2584619 665187 285084 shift 0 set 1 2 11.666328 (10) |
| `\begin{cases}a&x>0\\b&x\le0\end{cases}` | text | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}a&x>0\\b&x\le0\end{cases}` | display | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `f(x)=\begin{cases}1&x>0\\0&\text{otherwise}\end{cases}` | text | 12 | 0 | 9.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `f(x)=\begin{cases}1&x>0\\0&\text{otherwise}\end{cases}` | display | 12 | 0 | 9.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}\frac12&a\\\sqrt{x}&b\\c&d\end{cases}` | text | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}\frac12&a\\\sqrt{x}&b\\c&d\end{cases}` | display | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}a\end{cases}` | text | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}a\end{cases}` | display | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}x&\text{if }x\ge0,\\-x&\text{if }x<0\end{cases}` | text | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{cases}x&\text{if }x\ge0,\\-x&\text{if }x<0\end{cases}` | display | 12 | 0 | 1.1.0.1.1: glue 0 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{array}{lcr}a&b&c\\dd&ee&ff\end{array}` | text | 12 | 0 | 1.0.3: hbox 1369150 546132 0 shift 0 set 1 2 2.947906 (7), TeX hbox 1369150 665187 285084 shift 0 set 1 2 2.947906 (7) |
| `\begin{array}{lcr}a&b&c\\dd&ee&ff\end{array}` | display | 12 | 0 | 1.0.3: hbox 1369150 546132 0 shift 0 set 1 2 2.947906 (7), TeX hbox 1369150 665187 285084 shift 0 set 1 2 2.947906 (7) |
| `\begin{array}{c}a\\b\end{array}` | text | 12 | 0 | 1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{c}a\\b\end{array}` | display | 12 | 0 | 1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{l}a\\bbb\end{array}` | text | 12 | 0 | 1.0.1.5: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{l}a\\bbb\end{array}` | display | 12 | 0 | 1.0.1.5: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\begin{array}{r}a\\bbb\end{array}` | text | 12 | 0 | 1.0.1.6: glue 327680 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{array}{r}a\\bbb\end{array}` | display | 12 | 0 | 1.0.1.6: glue 327680 0 0 0 0 subtype 0, TeX math 0 |
| `\begin{array}{cc}a&b\end{array}` | text | 12 | 0 | 1.0.3: hbox 982762 546132 0 shift 0 set 0 0 0.000000 (7), TeX hbox 982762 665187 285084 shift 0 set 0 0 0 (7) |
| `\begin{array}{cc}a&b\end{array}` | display | 12 | 0 | 1.0.3: hbox 982762 546132 0 shift 0 set 0 0 0.000000 (7), TeX hbox 982762 665187 285084 shift 0 set 0 0 0 (7) |
| `\begin{array}{rl}x&=1\\yyy&=2\end{array}` | text | 12 | 0 | 1.0.3: hbox 1857750 506811 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1857750 665187 285084 shift 0 set 0 0 0 (11) |
| `\begin{array}{rl}x&=1\\yyy&=2\end{array}` | display | 12 | 0 | 1.0.3: hbox 1857750 506811 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1857750 665187 285084 shift 0 set 0 0 0 (11) |
| `\begin{array}{c\|c}a&b\\\hline c&d\end{array}` | text | 12 | 282755 | not supported by the TeX-rule layout: array rules |
| `\begin{array}{c\|c}a&b\\\hline c&d\end{array}` | display | 12 | 282755 | not supported by the TeX-rule layout: array rules |
| `\begin{array}{ccc}\frac12&x&\sum\\a&\sqrt{b}&c\end{array}` | text | 12 | 0 | 1.0.3: hbox 1638124 338603 0 shift 0 set 1 2 4.159378 (7), TeX hbox 1638124 665187 285084 shift 0 set 1 2 4.159378 (7) |
| `\begin{array}{ccc}\frac12&x&\sum\\a&\sqrt{b}&c\end{array}` | display | 12 | 0 | 1.0.3: hbox 1638124 338603 0 shift 0 set 1 2 4.159378 (7), TeX hbox 1638124 665187 285084 shift 0 set 1 2 4.159378 (7) |
| `\begin{array}{lcr}1&22&333\\4444&55&6\end{array}` | text | 12 | 0 | 1.0.3: hbox 1425400 506811 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1425400 665187 285084 shift 0 set 0 0 0 (8) |
| `\begin{array}{lcr}1&22&333\\4444&55&6\end{array}` | display | 12 | 0 | 1.0.3: hbox 1425400 506811 0 shift 0 set 0 0 0.000000 (8), TeX hbox 1425400 665187 285084 shift 0 set 0 0 0 (8) |
| `\begin{array}[t]{c}a\\b\end{array}` | text | 12 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲t]{c}a\\b\end{a… |
| `\begin{array}[t]{c}a\\b\end{array}` | display | 12 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲t]{c}a\\b\end{a… |
| `\begin{array}[b]{c}a\\b\end{array}` | text | 12 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲b]{c}a\\b\end{a… |
| `\begin{array}[b]{c}a\\b\end{array}` | display | 12 | none | KaTeX parse error: Unknown column alignment: [ at position 14: \begin{array}[̲b]{c}a\\b\end{a… |
| `\begin{array}{@{}c@{}}a\end{array}` | text | 12 | none | KaTeX parse error: Unknown column alignment: @ at position 15: \begin{array}{@̲{}c@{}}a\end{ar… |
| `\begin{array}{@{}c@{}}a\end{array}` | display | 12 | none | KaTeX parse error: Unknown column alignment: @ at position 15: \begin{array}{@̲{}c@{}}a\end{ar… |
| `\begin{array}{c@{\,}c}a&b\end{array}` | text | 12 | none | KaTeX parse error: Unknown column alignment: @ at position 16: \begin{array}{c@̲{\,}c}a&b\end{a… |
| `\begin{array}{c@{\,}c}a&b\end{array}` | display | 12 | none | KaTeX parse error: Unknown column alignment: @ at position 16: \begin{array}{c@̲{\,}c}a&b\end{a… |
| `\substack{a\\b}` | text | 12 | 162267 | not supported by the TeX-rule layout: array cells in script style |
| `\substack{a\\b}` | display | 12 | 162267 | not supported by the TeX-rule layout: array cells in script style |
| `\sum_{\substack{a\\b}}` | text | 12 | 112440 | not supported by the TeX-rule layout: array cells in script style |
| `\sum_{\substack{a\\b}}` | display | 12 | 145798 | not supported by the TeX-rule layout: array cells in script style |
| `\begin{aligned}a&=b\\c&=d\end{aligned}` | text | 12 | 33541 | not supported by the TeX-rule layout: this array environment |
| `\begin{aligned}a&=b\\c&=d\end{aligned}` | display | 12 | 33541 | not supported by the TeX-rule layout: this array environment |
| `\begin{gathered}a\\bb\end{gathered}` | text | 12 | 19954 | not supported by the TeX-rule layout: this array environment |
| `\begin{gathered}a\\bb\end{gathered}` | display | 12 | 19954 | not supported by the TeX-rule layout: this array environment |
| `\overset{\mathrm{def}}{=}` | text | 12 | 0 | 1.0.3.1: char cmr12 786432 61 598920 283824 -109392, TeX kern 0 subtype 1 |
| `\overset{\mathrm{def}}{=}` | display | 12 | 0 | 1.0.3.1: char cmr12 786432 61 598920 283824 -109392, TeX kern 0 subtype 1 |
| `\boxed{x}` | text | 12 | 44568 | not supported by the TeX-rule layout: \boxed |
| `\boxed{x}` | display | 12 | 44568 | not supported by the TeX-rule layout: \boxed |
| `\boxed{\frac12}` | text | 12 | 65868 | not supported by the TeX-rule layout: \boxed |
| `\boxed{\frac12}` | display | 12 | 65868 | not supported by the TeX-rule layout: \boxed |
| `\fbox{x}` | text | 12 | 44564 | not supported by the TeX-rule layout: \fbox |
| `\fbox{x}` | display | 12 | 44564 | not supported by the TeX-rule layout: \fbox |
| `\tfrac{1}{2}\,\cdot\,x` | text | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\tfrac{1}{2}\,\cdot\,x` | display | 12 | 0 | 2: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\left(a\atop b\right)` | text | 12 | 26258 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `\left(a\atop b\right)` | display | 12 | 42902 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\over b` | text | 12 | 26786 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `a\over b` | display | 12 | 268298 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\over b}` | text | 12 | 26786 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\over b}` | display | 12 | 43254 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\choose b}` | text | 12 | 5199 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\choose b}` | display | 12 | 11617 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\above 1pt b}` | text | 12 | 32454 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\above 1pt b}` | display | 12 | 45873 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\overwithdelims() b}` | text | 12 | none | KaTeX parse error: Undefined control sequence: \overwithdelims at position 3: {a\̲o̲v̲e̲r̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲() b} |
| `{a\overwithdelims() b}` | display | 12 | none | KaTeX parse error: Undefined control sequence: \overwithdelims at position 3: {a\̲o̲v̲e̲r̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲() b} |
| `{a\atopwithdelims[] b}` | text | 12 | none | KaTeX parse error: Undefined control sequence: \atopwithdelims at position 3: {a\̲a̲t̲o̲p̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲[] b} |
| `{a\atopwithdelims[] b}` | display | 12 | none | KaTeX parse error: Undefined control sequence: \atopwithdelims at position 3: {a\̲a̲t̲o̲p̲w̲i̲t̲h̲d̲e̲l̲i̲m̲s̲[] b} |
| `{a\brace b}` | text | 12 | 5199 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\brace b}` | display | 12 | 11795 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\brack b}` | text | 12 | 4149 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `{a\brack b}` | display | 12 | 12143 | not supported by the TeX-rule layout: \over, \atop, \choose, \above or glue with plus or minus |
| `\mathchar"7141` | text | 12 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"7141 |
| `\mathchar"7141` | display | 12 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"7141 |
| `\delimiter"4266308` | text | 12 | none | KaTeX parse error: Undefined control sequence: \delimiter at position 1: \̲d̲e̲l̲i̲m̲i̲t̲e̲r̲"4266308 |
| `\delimiter"4266308` | display | 12 | none | KaTeX parse error: Undefined control sequence: \delimiter at position 1: \̲d̲e̲l̲i̲m̲i̲t̲e̲r̲"4266308 |
| `\radical"270370{x}` | text | 12 | none | KaTeX parse error: Undefined control sequence: \radical at position 1: \̲r̲a̲d̲i̲c̲a̲l̲"270370{x} |
| `\radical"270370{x}` | display | 12 | none | KaTeX parse error: Undefined control sequence: \radical at position 1: \̲r̲a̲d̲i̲c̲a̲l̲"270370{x} |
| `\skew{3}\hat{x}` | text | 12 | none | KaTeX parse error: Undefined control sequence: \skew at position 1: \̲s̲k̲e̲w̲{3}\hat{x} |
| `\skew{3}\hat{x}` | display | 12 | none | KaTeX parse error: Undefined control sequence: \skew at position 1: \̲s̲k̲e̲w̲{3}\hat{x} |
| `\vcenter{\hbox{x}}` | text | 12 | 173 | not supported by the TeX-rule layout: \vcenter |
| `\vcenter{\hbox{x}}` | display | 12 | 173 | not supported by the TeX-rule layout: \vcenter |
| `\raise2pt\hbox{x}` | text | 12 | none | KaTeX parse error: Undefined control sequence: \raise at position 1: \̲r̲a̲i̲s̲e̲2pt\hbox{x} |
| `\raise2pt\hbox{x}` | display | 12 | none | KaTeX parse error: Undefined control sequence: \raise at position 1: \̲r̲a̲i̲s̲e̲2pt\hbox{x} |
| `\lower2pt\hbox{x}` | text | 12 | none | KaTeX parse error: Undefined control sequence: \lower at position 1: \̲l̲o̲w̲e̲r̲2pt\hbox{x} |
| `\lower2pt\hbox{x}` | display | 12 | none | KaTeX parse error: Undefined control sequence: \lower at position 1: \̲l̲o̲w̲e̲r̲2pt\hbox{x} |
| `\mathsurround=3pt a` | text | 12 | none | KaTeX parse error: Undefined control sequence: \mathsurround at position 1: \̲m̲a̲t̲h̲s̲u̲r̲r̲o̲u̲n̲d̲=3pt a |
| `\mathsurround=3pt a` | display | 12 | none | KaTeX parse error: Undefined control sequence: \mathsurround at position 1: \̲m̲a̲t̲h̲s̲u̲r̲r̲o̲u̲n̲d̲=3pt a |
| `\rule{1pt}{1em}` | text | 12 | 13107 | not supported by the TeX-rule layout: \rule |
| `\rule{1pt}{1em}` | display | 12 | 13107 | not supported by the TeX-rule layout: \rule |
| `\rule[-2pt]{3pt}{2pt}` | text | 12 | 39322 | not supported by the TeX-rule layout: \rule |
| `\rule[-2pt]{3pt}{2pt}` | display | 12 | 39322 | not supported by the TeX-rule layout: \rule |
| `x\hbox to 10pt{\hfil a}y` | text | 12 | none | KaTeX parse error: Undefined control sequence: \hfil at position 16: x\hbox to 10pt{\̲h̲f̲i̲l̲ ̲a}y |
| `x\hbox to 10pt{\hfil a}y` | display | 12 | none | KaTeX parse error: Undefined control sequence: \hfil at position 16: x\hbox to 10pt{\̲h̲f̲i̲l̲ ̲a}y |
| `\mathchar"0161` | text | 12 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"0161 |
| `\mathchar"0161` | display | 12 | none | KaTeX parse error: Undefined control sequence: \mathchar at position 1: \̲m̲a̲t̲h̲c̲h̲a̲r̲"0161 |
| `\fam1 a` | text | 12 | none | KaTeX parse error: Undefined control sequence: \fam at position 1: \̲f̲a̲m̲1 a |
| `\fam1 a` | display | 12 | none | KaTeX parse error: Undefined control sequence: \fam at position 1: \̲f̲a̲m̲1 a |
| `\hbox{$x^2$}` | text | 12 | 16976 | not supported by the TeX-rule layout: a box that is not plain text |
| `\hbox{$x^2$}` | display | 12 | 16976 | not supported by the TeX-rule layout: a box that is not plain text |
| `\vrule` | text | 12 | none | KaTeX parse error: Undefined control sequence: \vrule at position 1: \̲v̲r̲u̲l̲e̲ |
| `\vrule` | display | 12 | none | KaTeX parse error: Undefined control sequence: \vrule at position 1: \̲v̲r̲u̲l̲e̲ |
| `a\nonscript\mskip 4mu b` | text | 12 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 2: a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip 4mu b |
| `a\nonscript\mskip 4mu b` | display | 12 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 2: a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip 4mu b |
| `x_{a\nonscript\mskip4mu b}` | text | 12 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 5: x_{a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip4mu b} |
| `x_{a\nonscript\mskip4mu b}` | display | 12 | none | KaTeX parse error: Undefined control sequence: \nonscript at position 5: x_{a\̲n̲o̲n̲s̲c̲r̲i̲p̲t̲\mskip4mu b} |
| `\mathbin{\ }` | text | 12 | 0 | 1.0: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `\mathbin{\ }` | display | 12 | 0 | 1.0: glue 261882 130941 0 87294 0 subtype 0, TeX glue 261882 130941 0 87294 0 subtype 13 |
| `\int_0^1 f(x)\,dx` | text | 12 | 0 | 9: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int_0^1 f(x)\,dx` | display | 12 | 0 | 9: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-\lambda t}\,dt = 1/\lambda` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int_0^\infty e^{-\lambda t}\,dt = 1/\lambda` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int_0^{\infty} \sum_{k=0}^{\infty} e^{-(k+1)\lambda t}\,dt = \sum_{k=1}^{\infty} \frac{1}{k\lambda},` | text | 12 | 0 | 9: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\int_0^{\infty} \sum_{k=0}^{\infty} e^{-(k+1)\lambda t}\,dt = \sum_{k=1}^{\infty} \frac{1}{k\lambda},` | display | 12 | 0 | 8: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\log_2 (n!)` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\log_2 (n!)` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Omega(n \log n)` | text | 12 | 0 | 5.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\Omega(n \log n)` | display | 12 | 0 | 5.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `Q(t) = c\rho \int_0^L u(x,t)\,dx` | text | 12 | 0 | 21: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `Q(t) = c\rho \int_0^L u(x,t)\,dx` | display | 12 | 0 | 21: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `n = 1, 2, \dots` | text | 12 | 0 | 12: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `n = 1, 2, \dots` | display | 12 | 0 | 12: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `u(x,t) = \sum_{n=1}^{\infty} b_n \sin\frac{n\pi x}{L}\, e^{-\kappa n^2\pi^2 t/L^2},` | text | 12 | 0 | 17.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `u(x,t) = \sum_{n=1}^{\infty} b_n \sin\frac{n\pi x}{L}\, e^{-\kappa n^2\pi^2 t/L^2},` | display | 12 | 0 | 16.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_n = \frac{2}{L}\int_0^L u(x,0)\sin\frac{n\pi x}{L}\,dx.` | text | 12 | 0 | 19.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_n = \frac{2}{L}\int_0^L u(x,0)\sin\frac{n\pi x}{L}\,dx.` | display | 12 | 0 | 19.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_1 \sin(\pi x/L)` | text | 12 | 0 | 4.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `b_1 \sin(\pi x/L)` | display | 12 | 0 | 4.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a+\cdots.` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a+\cdots.` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\left(a,\dots\right)` | text | 12 | 0 | 1.5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\left(a,\dots\right)` | display | 12 | 0 | 1.5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\sqrt{\begin{matrix}a\\b\\c\end{matrix}}` | text | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\end{matrix}}` | display | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\end{matrix}}` | text | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\end{matrix}}` | display | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}` | text | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}` | display | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\end{matrix}}` | text | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\end{matrix}}` | display | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\end{matrix}}` | text | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\end{matrix}}` | display | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}}` | text | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}}` | display | 12 | 0 | 1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\sqrt{\sqrt{\dfrac{\dfrac ab}{c}}}}` | text | 12 | 0 | 1.1.3.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\sqrt{\sqrt{\sqrt{\dfrac{\dfrac ab}{c}}}}` | display | 12 | 0 | 1.1.3.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\sqrt{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | text | 12 | 0 | 1.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\sqrt{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | display | 12 | 0 | 1.1.3.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\sqrt[3]{\sum_{i=1}^{n} x_i^3}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{\sum_{i=1}^{n} x_i^3}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\begin{matrix}a\\b\\c\\d\end{matrix}}` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[n]{\begin{matrix}a\\b\\c\\d\end{matrix}}` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}` | text | 12 | 0 | 2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}` | display | 12 | 0 | 2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x^{y^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}}` | text | 12 | 0 | 2.2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x^{y^{\sqrt{\begin{matrix}a\\b\\c\end{matrix}}}}` | display | 12 | 0 | 2.2.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `x_{\sqrt{\dfrac{\dfrac ab}{c}}}` | text | 12 | 0 | 2.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `x_{\sqrt{\dfrac{\dfrac ab}{c}}}` | display | 12 | 0 | 2.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\sqrt{\int_0^1 \dfrac{\dfrac ab}{c}\,dx}+1` | text | 12 | 0 | 1.1.3.3.0.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\sqrt{\int_0^1 \dfrac{\dfrac ab}{c}\,dx}+1` | display | 12 | 0 | 1.1.3.3.0.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\frac{1}{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | text | 12 | 0 | 1.0.1.4.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\frac{1}{\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}}` | display | 12 | 0 | 1.0.1.4.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\left(\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}\right)^2` | text | 12 | 0 | 1.1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\sqrt{\begin{matrix}a\\b\\c\\d\\e\end{matrix}}\right)^2` | display | 12 | 0 | 1.1.1.3.1.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}^{2}_{i}` | text | 12 | 0 | 1.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\sqrt{\dfrac{\dfrac ab}{\dfrac cd}}^{2}_{i}` | display | 12 | 0 | 1.1.3.0.1.0.0.0: hbox 78643 0 0 shift -196608 set 0 0 0.000000 (0), TeX hbox 561511 870630 539454 shift 0 set 0 0 0 (3) |
| `\left(\begin{matrix}a\\b\\c\end{matrix}\right)` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\end{matrix}\right)` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right)` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right)` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right)` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left(\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right)` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\end{matrix}\right]` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\end{matrix}\right]` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right]` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right]` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right]` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left[\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right]` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\end{matrix}\right\}` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\end{matrix}\right\}` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\}` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\}` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\}` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\{\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\}` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\end{matrix}\right\|` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\end{matrix}\right\|` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\|` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\|` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\|` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\|` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\end{matrix}\right\\|` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\end{matrix}\right\\|` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\\|` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\\|` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\\|` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\\|\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\\|` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\end{matrix}\right\rfloor` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\end{matrix}\right\rfloor` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rfloor` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rfloor` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rfloor` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lfloor\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rfloor` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\end{matrix}\right\downarrow` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\end{matrix}\right\downarrow` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\downarrow` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\downarrow` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\downarrow` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\downarrow` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\end{matrix}\right\Updownarrow` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\end{matrix}\right\Updownarrow` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\Updownarrow` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\Updownarrow` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\Updownarrow` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\Uparrow\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\Updownarrow` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\end{matrix}\right\rmoustache` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\end{matrix}\right\rmoustache` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rmoustache` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rmoustache` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rmoustache` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lmoustache\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rmoustache` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\end{matrix}\right\rgroup` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\end{matrix}\right\rgroup` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rgroup` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rgroup` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rgroup` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\lgroup\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rgroup` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\end{matrix}\right\rangle` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\end{matrix}\right\rangle` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rangle` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\end{matrix}\right\rangle` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rangle` | text | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\left\langle\begin{matrix}a\\b\\c\\d\\e\\f\\g\\h\end{matrix}\right\rangle` | display | 12 | 0 | 1.2.0.1.6: glue 0 65536 2 0 0 subtype 0, TeX math 0 |
| `\operatorname{max}_x f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{max}_x f` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{lim}_{n} a_n` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{lim}_{n} a_n` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sup}_x^y f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{sup}_x^y f` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{max}_x f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname*{max}_x f` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{det}_n A` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{det}_n A` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_x f` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\max_x f` | display | 12 | 0 | 1.0.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}_n A` | text | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\operatorname{tr}_n A` | display | 12 | 0 | 1.0: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `a\negthickspace b` | text | 12 | 0 | 2: glue -218450 -218450 0 0 0 subtype 99, TeX glue -218450 -218450 0 0 0 subtype 0 |
| `a\negthickspace b` | display | 12 | 0 | 2: glue -218450 -218450 0 0 0 subtype 99, TeX glue -218450 -218450 0 0 0 subtype 0 |
| `a\negmedspace b` | text | 12 | 0 | 2: glue -174760 -87380 0 -174760 0 subtype 99, TeX glue -174760 -87380 0 -174760 0 subtype 0 |
| `a\negmedspace b` | display | 12 | 0 | 2: glue -174760 -87380 0 -174760 0 subtype 99, TeX glue -174760 -87380 0 -174760 0 subtype 0 |
| `a\negthinspace b` | text | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a\negthinspace b` | display | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a\negthickspace\negmedspace b` | text | 12 | 0 | 2: glue -218450 -218450 0 0 0 subtype 99, TeX glue -218450 -218450 0 0 0 subtype 0 |
| `a\negthickspace\negmedspace b` | display | 12 | 0 | 2: glue -218450 -218450 0 0 0 subtype 99, TeX glue -218450 -218450 0 0 0 subtype 0 |
| `x_{a\negthickspace b}` | text | 12 | 0 | 2.1: glue -154740 -154740 0 0 0 subtype 99, TeX glue -154740 -154740 0 0 0 subtype 0 |
| `x_{a\negthickspace b}` | display | 12 | 0 | 2.1: glue -154740 -154740 0 0 0 subtype 99, TeX glue -154740 -154740 0 0 0 subtype 0 |
| `\sqrt[3]{a\cdots b}+(c\cdots)` | text | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `\sqrt[3]{a\cdots b}+(c\cdots)` | display | 12 | 0 | 1.0: kern 0 subtype 1, TeX kern 0 subtype 3 |
| `x_{a\cdots b}^{(c\cdots)}` | text | 12 | 0 | 2.0.3: glue 92844 0 0 0 0 subtype 99, TeX glue 92844 0 0 0 0 subtype 0 |
| `x_{a\cdots b}^{(c\cdots)}` | display | 12 | 0 | 2.0.3: glue 92844 0 0 0 0 subtype 99, TeX glue 92844 0 0 0 0 subtype 0 |
| `a\cdots\, b` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots\, b` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `(a\ldots\,)` | text | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `(a\ldots\,)` | display | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots\,` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots\,` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a+\cdots` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a+\cdots` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dots` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dots` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `(a\dots)` | text | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `(a\dots)` | display | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `[a,\cdots]` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `[a,\cdots]` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\{a,\dotsc\}` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\{a,\dotsc\}` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\langle a,\dotso\rangle` | text | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\langle a,\dotso\rangle` | display | 12 | 0 | 6: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\lfloor a\cdots\rfloor^2` | text | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\lfloor a\cdots\rfloor^2` | display | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\left(a\cdots\right)+\cdots` | text | 12 | 0 | 1.4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\left(a\cdots\right)+\cdots` | display | 12 | 0 | 1.4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\{a\cdots\}_i` | text | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\{a\cdots\}_i` | display | 12 | 0 | 5: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots\rbrace` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots\rbrace` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots\bigr)` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots\bigr)` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots\bigl(b` | text | 12 | 0 | 5.1: hbox 360450 31456 912271 shift -637015 set 0 0 0.000000 (1), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (3) |
| `a\cdots\bigl(b` | display | 12 | 0 | 5.1: hbox 360450 31456 912271 shift -637015 set 0 0 0.000000 (1), TeX hbox 360450 668471 275256 shift 0 set 0 0 0 (3) |
| `a\cdots,b` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots,b` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dotso,b` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dotso,b` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dotsc;b` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dotsc;b` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dotsb.` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dotsb.` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dotsm)` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dotsm)` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\dotsi)` | text | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a\dotsi)` | display | 12 | 0 | 2: glue -131070 0 0 0 0 subtype 99, TeX glue -131070 0 0 0 0 subtype 0 |
| `a\cdots)^2` | text | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\cdots)^2` | display | 12 | 0 | 4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\frac{a\cdots}{(b\cdots)}` | text | 12 | 0 | 1.0.1.4.3: glue 92844 0 0 0 0 subtype 99, TeX glue 92844 0 0 0 0 subtype 0 |
| `\frac{a\cdots}{(b\cdots)}` | display | 12 | 0 | 1.0.1.4.4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\left[\displaystyle a\cdots\right]` | text | 12 | 0 | 1.4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\left[\displaystyle a\cdots\right]` | display | 12 | 0 | 1.4: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `\begin{pmatrix}a&\cdots\\ \cdots&b\end{pmatrix}` | text | 12 | 0 | 1.2.0.3: hbox 1572862 349526 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1572862 665187 285084 shift 0 set 0 0 0 (10) |
| `\begin{pmatrix}a&\cdots\\ \cdots&b\end{pmatrix}` | display | 12 | 0 | 1.2.0.3: hbox 1572862 349526 0 shift 0 set 0 0 0.000000 (7), TeX hbox 1572862 665187 285084 shift 0 set 0 0 0 (10) |
| `a_1\cdots a_n\cdots` | text | 12 | 0 | 10: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a_1\cdots a_n\cdots` | display | 12 | 0 | 10: glue 131070 0 0 0 0 subtype 99, TeX glue 131070 0 0 0 0 subtype 0 |
| `a\longleftrightarrow b` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `a\longleftrightarrow b` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `x\longmapsto y` | text | 12 | 0 | 4.0: hbox 611671 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `x\longmapsto y` | display | 12 | 0 | 4.0: hbox 611671 0 0 shift 0 set 0 0 0.000000 (3), TeX hbox 0 0 0 shift 0 set 0 0 0 (0) |
| `x\hookrightarrow y` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `x\hookrightarrow y` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `x\hookleftarrow y` | text | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `x\hookleftarrow y` | display | 12 | 0 | 4.0: kern -131070 subtype 1, TeX kern -131070 subtype 3 |
| `\hat{\hat{AB}}` | text | 12 | 0 | 1.2.2.1: kern 128340 subtype 0, TeX kern 128340 subtype 1 |
| `\hat{\hat{AB}}` | display | 12 | 0 | 1.2.2.1: kern 128340 subtype 0, TeX kern 128340 subtype 1 |
| `\hat{\hat{x}}^2` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\hat{\hat{x}}^2` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\bar{\hat{x}}_i` | text | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\bar{\hat{x}}_i` | display | 12 | 0 | 1.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `e^{\hat{\hat{x}}}` | text | 12 | 0 | 2.0.2.2.1: kern 30948 subtype 0, TeX kern 30948 subtype 1 |
| `e^{\hat{\hat{x}}}` | display | 12 | 0 | 2.0.2.2.1: kern 30948 subtype 0, TeX kern 30948 subtype 1 |
| `\hat{\bar{\dot{x}}}` | text | 12 | 0 | 1.2.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\hat{\bar{\dot{x}}}` | display | 12 | 0 | 1.2.2.2.1: kern 42780 subtype 0, TeX kern 42780 subtype 1 |
| `\hat{\bar{\mathbf{x}}}` | text | 12 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hat{\bar{\mathbf{x}}}` | display | 12 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hat{\bar{\mathcal{A}}}` | text | 12 | 0 | 1.2.2.1: kern 305844 subtype 0, TeX kern 305844 subtype 1 |
| `\hat{\bar{\mathcal{A}}}` | display | 12 | 0 | 1.2.2.1: kern 305844 subtype 0, TeX kern 305844 subtype 1 |
| `\hat{\hat{x_1}}` | text | 12 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\hat{\hat{x_1}}` | display | 12 | 0 | 1.2.2.1: kern 0 subtype 0, TeX kern 0 subtype 1 |
| `\ointop_C f` | text | 12 | none | KaTeX parse error: Undefined control sequence: \ointop at position 1: \̲o̲i̲n̲t̲o̲p̲_C f |
| `\ointop_C f` | display | 12 | none | KaTeX parse error: Undefined control sequence: \ointop at position 1: \̲o̲i̲n̲t̲o̲p̲_C f |
| `\hbar\omega` | text | 12 | 0 | 1.1: kern -393210 subtype 1, TeX kern -393210 subtype 3 |
| `\hbar\omega` | display | 12 | 0 | 1.1: kern -393210 subtype 1, TeX kern -393210 subtype 3 |
| `x^{\hbar}` | text | 12 | 0 | 2.1: kern -278532 subtype 1, TeX kern -278532 subtype 3 |
| `x^{\hbar}` | display | 12 | 0 | 2.1: kern -278532 subtype 1, TeX kern -278532 subtype 3 |
