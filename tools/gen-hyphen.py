# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
#
# Writes the hyphenation data modules from a TeX Live tree, the patterns and exceptions copied
# verbatim with each source file's notice:
#   * LeAnTeX/Data/HyphenEnglish.lean from tex/generic/hyphen/hyphen.tex, Knuth's plain TeX
#     patterns: TeX Live's language `english` (language 0, LaTeX's default). Its terms allow
#     unlimited copying and redistribution, and modified copies under another name.
#   * LeAnTeX/Data/HyphenEnUs.lean from the hyph-utf8 package's hyph-en-us (`usenglishmax`):
#     Knuth's patterns with Gerard Kuiken's additions. Its licence permits copying and
#     distribution with or without modification, the copyright notice and licence preserved.
#
# Usage, from the repository root:
#   python3 -I tools/gen-hyphen.py [TEXMF-DIST]
# (default: the first of /usr/local/texlive/*/texmf-dist and /usr/share/texlive/texmf-dist, where
# Debian and Ubuntu put TeX Live, that has the files)

import glob
import textwrap
import os
import sys

NL = chr(10)
BS = chr(92)
SUB = "tex/generic/hyph-utf8/patterns"


def find_root():
    """The texmf-dist directory given on the command line, or the first TeX Live one found."""
    if len(sys.argv) > 1:
        return sys.argv[1]
    for d in (sorted(glob.glob("/usr/local/texlive/*/texmf-dist"))
              + ["/usr/share/texlive/texmf-dist"]):
        if os.path.exists(os.path.join(d, SUB, "txt", "hyph-en-us.pat.txt")):
            return d
    sys.exit("gen-hyphen: no TeX Live tree with hyph-en-us found")


def notice(tex):
    """The header of hyph-en-us.tex up to its `changes:` field: title, copyright, notice,
    licence and hyphen minima, without TeX's comment signs."""
    out = []
    for line in tex.splitlines():
        if not line.startswith("%"):
            break
        body = line[1:].rstrip()
        if body.strip().startswith("changes:") or body.lstrip().startswith("\\"):
            break
        out.append(body)
    return "\n".join(out)


def chunks(s, width=90):
    """A long literal written over several lines with Lean's string gaps (a backslash at the
    end of a line skips the newline and the next line's indentation)."""
    pieces, cur = [], ""
    for ln in s.split(NL):
        add = ln + NL
        if len(cur) + len(add) > width - 10 and cur:
            pieces.append(cur)
            cur = ""
        cur += add
    if cur:
        pieces.append(cur)
    escaped = [p.replace(NL, BS + "n") for p in pieces]
    body = (BS + NL + "    ").join(escaped)
    assert all(c.isalnum() or c in ".-" + BS + NL + " " for c in body), "unexpected character"
    return '"' + body + '"'


def module(name, title, doc, note, pats, hyps):
    """The text of one data module: `name` its Lean suffix, `doc` the paragraph on its
    source, `note` the source's notice."""
    return f"""/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/

/-!
# {title}

{textwrap.fill(doc + f" `tools/gen-hyphen.py` copied {len(pats)} patterns and "
                f"{len(hyps)} exceptions.", 96, break_on_hyphens=False)}

The notice of the source file follows. The copy keeps it, as its terms ask:

```
{note}
```
-/

namespace LeAnTeX.Data

/-- The patterns, one per line, as in the source. -/
def hyphen{name}Patterns : String :=
  {chunks(chr(10).join(pats))}

/-- The exceptions, one per line, hyphens at the allowed points, as in the source. -/
def hyphen{name}Exceptions : String :=
  {chunks(chr(10).join(hyps))}

end LeAnTeX.Data
"""


def tex_lists(tex):
    """The words of a TeX file's \\patterns{{…}} and \\hyphenation{{…}}, comments removed."""
    def words(key):
        body = tex.split("\\" + key + "{", 1)[1].split("}", 1)[0]
        return [w for ln in body.splitlines() for w in ln.split("%", 1)[0].split()]
    return words("patterns"), words("hyphenation")


def write(path, text):
    """Writes one module."""
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def main():
    """Reads the sources and writes the two modules."""
    root = find_root()
    base = os.path.join(root, SUB)
    pat = open(os.path.join(base, "txt", "hyph-en-us.pat.txt"), encoding="utf-8").read().split()
    hyp = open(os.path.join(base, "txt", "hyph-en-us.hyp.txt"), encoding="utf-8").read().split()
    tex = open(os.path.join(base, "tex", "hyph-en-us.tex"), encoding="utf-8").read()
    write("LeAnTeX/Data/HyphenEnUs.lean", module(
        "EnUs", "US English hyphenation patterns (`usenglishmax`)",
        "The hyphenation patterns and exceptions for American English of the hyph-utf8 package, "
        "as TeX Live supplies them\n(`tex/generic/hyph-utf8/patterns/txt/hyph-en-us.pat.txt` and "
        "`hyph-en-us.hyp.txt`, the data of\n`hyph-en-us.tex`). These are the patterns of Knuth "
        "with the additions of Gerard Kuiken\n(`ushyphmax.tex`), the language `usenglishmax` of "
        "TeX Live.",
        notice(tex), pat, hyp))
    knuth_path = os.path.join(root, "tex/generic/hyphen/hyphen.tex")
    knuth = open(knuth_path, encoding="utf-8").read()
    kp, kh = tex_lists(knuth)
    write("LeAnTeX/Data/HyphenEnglish.lean", module(
        "English", "English hyphenation patterns (plain TeX's)",
        "The hyphenation patterns and exceptions of Knuth for English, from `hyphen.tex` of plain "
        "TeX, as TeX\nLive supplies it (`tex/generic/hyphen/hyphen.tex`). This is the language "
        "`english` of TeX Live,\nthe language 0 of the LaTeX formats. Thus, LaTeX uses this "
        "hyphenation by default.",
        notice(knuth), kp, kh))
    print(f"gen-hyphen: usenglishmax {len(pat)}/{len(hyp)}, english {len(kp)}/{len(kh)}")


if __name__ == "__main__":
    main()
