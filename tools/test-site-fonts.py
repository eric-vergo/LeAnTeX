# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
"""Exercise the manual provenance check on a generated site and private mutations."""

from pathlib import Path
import runpy
import sys
from tempfile import TemporaryDirectory


def exercise(site, scratch):
    """Reject omissions and altered provenance even when all three license files agree."""
    module = runpy.run_path(str(Path(__file__).with_name("check-site-fonts.py")))
    check = module["check_notice"]
    check(site / "fonts")
    source = (site / "fonts" / "README.txt").read_bytes()
    for token in [None, b"8.1.1", b"ctan.org", b"newcomputermodern.zip", b"9cc2e558"]:
        if token:
            (scratch / "README.txt").write_bytes(source.replace(token, b"other"))
        try:
            check(scratch)
        except SystemExit:
            continue
        raise RuntimeError(f"accepted incorrect font notice for {token!r}")
    notices = (Path(__file__).resolve().parents[1] / "THIRD-PARTY.md").read_text(encoding="utf-8")
    module["check_vendored"](site, notices)
    # a name of a file that the site does not have, and a file of the site without a name
    for old, new in [("tippy.umd.min.js", "tippy-bundle.umd.min.js"), ("`-verso-data/tippy.css`, ", "")]:
        try:
            module["check_vendored"](site, notices.replace(old, new))
        except SystemExit:
            continue
        raise RuntimeError(f"accepted a table of the website's files without {old}")


if __name__ == "__main__":
    with TemporaryDirectory() as tmp:
        exercise(Path(sys.argv[1]), Path(tmp))
