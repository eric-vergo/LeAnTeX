#!/usr/bin/env python3
# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
#
# Writes corpus/math-box/heldout.tsv, the held-out formulas of the formula box comparison (a
# construct and a formula per line, as formulas.tsv): every formula of corpus/mathlib.jsonl and
# corpus/blueprint-rokicki.jsonl that formulas.tsv does not have and that LuaLaTeX sets without an
# error or a missing character. The choice looks only at the sources and at LuaLaTeX, never at
# LeAnTeX's result.
# tools/math-box-reference.sh --heldout then records their boxes.
#
# Usage, from the repository root:  python3 -I tools/math-box-heldout.py
# Needs a TeX Live with LuaLaTeX on the PATH or in /Library/TeX/texbin.

import json
import os
import re
import shutil
import subprocess
import tempfile

SOURCES = [("mathlib", "corpus/mathlib.jsonl"), ("blueprint", "corpus/blueprint-rokicki.jsonl")]


def candidates():
    with open("corpus/math-box/formulas.tsv", encoding="utf-8") as f:
        seen = {line.rstrip("\n").split("\t", 1)[1] for line in f if "\t" in line}
    out = []
    for name, path in SOURCES:
        with open(path, encoding="utf-8") as f:
            for line in f:
                tex = json.loads(line).get("tex")
                if tex is None:
                    continue
                tex = " ".join(tex.split())
                # a `$`, `%` or `#` of the formula would end or change the line of the recorder
                if not tex or tex in seen or re.search(r"[$%#]", tex):
                    continue
                seen.add(tex)
                out.append((name, tex))
    return out


def accepted(rows, lualatex):
    """The rows whose formula LuaLaTeX sets in text and display style without an error."""
    with tempfile.TemporaryDirectory(prefix="leantex-heldout.") as work:
        with open(os.path.join(work, "t.tex"), "w", encoding="utf-8") as out:
            out.write("\\documentclass{article}\\usepackage{amsmath,amssymb}\\begin{document}\n"
                      "\\tracinglostchars=1\n")
            for i, (_, tex) in enumerate(rows):
                for style in ("", "\\displaystyle "):
                    out.write(f"\\message{{<{i}>}}\\begingroup\\setbox0\\hbox{{${style}{tex}$}}"
                              f"\\endgroup\\message{{</{i}>}}\n")
            out.write("\\end{document}\n")
        subprocess.run([lualatex, "--interaction=nonstopmode", "t.tex"], cwd=work,
                       stdout=subprocess.DEVNULL, check=False)
        with open(os.path.join(work, "t.log"), encoding="utf-8", errors="replace") as f:
            log = f.read()
    good = set(range(len(rows)))
    seen = set()
    for m in re.finditer(r"<(\d+)>(.*?)(?=<\d+>|\Z)", log, re.S):
        i = int(m.group(1))
        seen.add(i)
        if re.search(r"^!|Missing character", m.group(2), re.M) or f"</{i}>" not in m.group(2):
            good.discard(i)
    return [row for i, row in enumerate(rows) if i in good and i in seen]


def main():
    lualatex = shutil.which("lualatex") or "/Library/TeX/texbin/lualatex"
    rows = candidates()
    good = accepted(rows, lualatex)
    with open("corpus/math-box/heldout.tsv", "w", encoding="utf-8") as out:
        for name, tex in good:
            out.write(f"{name}\t{tex}\n")
    print(f"math-box-heldout: {len(good)} of {len(rows)} formulas")


if __name__ == "__main__":
    main()
