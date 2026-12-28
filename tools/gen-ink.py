#!/usr/bin/env python3
# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
#
# Generates the ink boxes of the symbols of two sets of fonts, to which LeAnTeX fits the glyphs
# of New Computer Modern:
#
#   LeAnTeX/TeXMath/Data/InkBoxes.lean  the Computer Modern and AMS math fonts, by file and slot
#   LeAnTeX/Data/InkBoxes.lean          KaTeX's fonts, by face and code point
#
# An ink box is the smallest rectangle around an outline (curve extrema, not control points), in
# thousandths of the em, rounded to whole numbers. Letters and digits are left out: they are
# drawn at the natural size of the math font.
#
# Usage, from the repository root:
#   python3 -I tools/gen-ink.py TYPE1_DIR KATEX_FONT_DIR
# TYPE1_DIR has the Type 1 files of the AMS fonts in its subdirectories (TeX Live's
# texmf-dist/fonts/type1/public/amsfonts). KATEX_FONT_DIR has KaTeX's fonts (dist/fonts of the
# npm package katex 0.19.1). Needs fontTools.

import logging
import os
import sys

from fontTools.pens.boundsPen import BoundsPen
from fontTools.t1Lib import T1Font
from fontTools.ttLib import TTFont

logging.disable(logging.WARNING)

HEADER = """/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/

"""

LETTERS = set(range(0x30, 0x3A)) | set(range(0x41, 0x5B)) | set(range(0x61, 0x7B))
OT1 = {s for s in range(128) if s not in LETTERS and not (s < 0x12 or 0x19 <= s <= 0x20)}
OML = set(range(0x28, 0x30)) | set(range(0x3A, 0x41)) | set(range(0x5B, 0x60)) | {0x7E, 0x7F}
OMS = set(range(128)) - set(range(0x41, 0x5B))
MSBM = set(range(128)) - set(range(0x41, 0x5B)) - {0x7C}
ALL = set(range(128))

# The metric files LeAnTeX.TeXMath.mathTfmNames lists, but for the Fraktur letters.
SETS = ([("cmr", ("5", "6", "7", "8", "9", "10", "12", "17"), OT1),
         ("cmbx", ("5", "6", "7", "8", "9", "10", "12"), OT1),
         ("cmmi", ("5", "6", "7", "8", "9", "10", "12"), OML),
         ("cmmib", ("5", "6", "7", "8", "9", "10"), OML),
         ("cmsy", ("5", "6", "7", "8", "9", "10"), OMS),
         ("cmbsy", ("5", "6", "7", "8", "9", "10"), OMS),
         ("cmex", ("7", "8", "9", "10"), ALL),
         ("msam", ("5", "7", "10"), ALL),
         ("msbm", ("5", "7", "10"), MSBM)])

KATEX = ["Main-Regular", "Main-Bold", "Math-Italic", "Math-BoldItalic", "AMS-Regular",
         "Size1-Regular", "Size2-Regular", "Size3-Regular", "Size4-Regular"]

# \digamma and \varkappa: the forms of the AMS fonts are wider than the Greek letters.
AMS_LETTERS = (0x3DD, 0x3F0)


def ink(glyphs, name, upem):
    """The ink box of a glyph in thousandths of the em, or None for a glyph without ink."""
    pen = BoundsPen(glyphs)
    glyphs[name].draw(pen)
    if pen.bounds is None:
        return None
    return [int(v * 1000 / upem + 0.5) if v >= 0 else -int(-v * 1000 / upem + 0.5)
            for v in pen.bounds]


def type1_rows(path, slots):
    """(slot, box) for the slots of a Type 1 font's own encoding."""
    font = T1Font(path)
    font.parse()
    encoding = font["Encoding"]
    glyphs = font.getGlyphSet()
    rows = []
    for slot in sorted(slots):
        name = encoding[slot]
        if name == ".notdef" or name not in glyphs:
            continue
        box = ink(glyphs, name, 1000)
        if box:
            rows.append((slot, box))
    return rows


def katex_rows(path):
    """(code point, box) for the characters of a KaTeX font that are no letters or digits, and for
    the symbols of the AMS fonts that Unicode has as letters."""
    font = TTFont(path)
    glyphs = font.getGlyphSet()
    rows = []
    for code, name in sorted(font.getBestCmap().items()):
        # the spacing accents (U+02B0 to U+02FF) are letters for Unicode
        if chr(code).isalnum() and not 0x2B0 <= code <= 0x2FF and not (
                "AMS" in path and code in AMS_LETTERS):
            continue
        box = ink(glyphs, name, font["head"].unitsPerEm)
        if box:
            rows.append((code, box))
    return rows


def arrays(tables, doc):
    out = []
    for i, (name, rows) in enumerate(tables):
        numbers = [str(v) for key, box in rows for v in [key] + box]
        out.append(f"/-- {doc.format(name)} -/\ndef ink{i} : Array Int := #[\n")
        lines = []
        for k in range(0, len(numbers), 15):
            lines.append("  " + ", ".join(numbers[k:k + 15]))
        out.append(",\n".join(lines) + "]\n\n")
    return "".join(out)


def index(tables, doc):
    rows = []
    for i, (name, _) in enumerate(tables):
        rows.append(f'("{name}", ink{i})')
    lines, line = [], " "
    for row in rows:
        if len(line) + len(row) + 2 > 98:
            lines.append(line)
            line = " "
        line += " " + row + ","
    lines.append(line)
    return (f"/-- {doc} -/\ndef inkTables : Array (String × Array Int) := #[\n" +
            "\n".join(lines).rstrip(",") + "]\n\n")


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: python3 -I tools/gen-ink.py TYPE1_DIR KATEX_FONT_DIR")
    files = {}
    for folder, _, names in os.walk(sys.argv[1]):
        for name in names:
            if name.endswith(".pfb"):
                files[name[:-4]] = os.path.join(folder, name)
    tex = [(family + size, type1_rows(files[family + size], slots))
           for family, sizes, slots in SETS for size in sizes]
    katex = [(face, katex_rows(os.path.join(sys.argv[2], f"KaTeX_{face}.ttf")))
             for face in KATEX]
    count = sum(len(rows) for _, rows in tex)
    with open("LeAnTeX/TeXMath/Data/InkBoxes.lean", "w", encoding="utf-8") as out:
        out.write(HEADER + f"""/-!
# The ink boxes of the Computer Modern math fonts

The ink box of {count} symbols of the metric fonts that the TeX-rule layout uses. An ink box is
the smallest rectangle around the outline of a character: left, bottom, right and top, from the
origin of the character, in thousandths of the design size. The drawing of a symbol is fitted to
this box (`LeAnTeX.TeXMath.Data.fitOf`). Letters and digits are not listed.
`tools/gen-ink.py` measured the boxes. Do not edit this file by hand.

## References

* The Computer Modern and AMS fonts in Type 1 form (American Mathematical Society, SIL Open Font
  License 1.1, see `THIRD-PARTY.md`). This file contains numbers measured from the fonts, and no
  font data.
-/

namespace LeAnTeX.TeXMath.Data

""")
        out.write(arrays(tex, "The ink boxes of `{0}`: slot, left, bottom, right, top."))
        out.write(index(tex, "The ink boxes, by metric file."))
        out.write("end LeAnTeX.TeXMath.Data\n")
    count_k = sum(len(rows) for _, rows in katex)
    with open("LeAnTeX/Data/InkBoxes.lean", "w", encoding="utf-8") as out:
        out.write(HEADER + f"""/-!
# The ink boxes of KaTeX's fonts

The ink box of {count_k} symbols of KaTeX's fonts. An ink box is the smallest rectangle around the
outline of a character: left, bottom, right and top, from the origin of the character, in
thousandths of the em. The back ends fit the glyph that they draw for a symbol to this box
(`LeAnTeX.Backend.FontSet.drawn`). Letters and digits are not listed.
`tools/gen-ink.py` measured the boxes. Do not edit this file by hand.

## References

* KaTeX's fonts, version 0.19.1 (Design Science and Khan Academy, SIL Open Font License 1.1,
  Reserved Font Names `KaTeX_*`, see `THIRD-PARTY.md`): <https://github.com/KaTeX/KaTeX>.
  This file contains numbers measured from the fonts, and no font data.
-/

namespace LeAnTeX.Data

""")
        out.write(arrays(katex, "The ink boxes of `{0}`: code point, left, bottom, right, top."))
        out.write(index(katex, "The ink boxes, by face."))
        out.write("end LeAnTeX.Data\n")
    print(f"gen-ink: {count} TeX characters, {count_k} KaTeX characters")


if __name__ == "__main__":
    main()
