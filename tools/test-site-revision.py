# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
"""Exercise the release verifier on a small manual and altered copies."""

import json
from pathlib import Path
import runpy
from tempfile import TemporaryDirectory

module = runpy.run_path(str(Path(__file__).with_name("check-site-revision.py")))
check = module["check"]
repo = module["REPO"]
rev = "a" * 40
other = "b" * 40
marker = (f'<footer class="ltx-footer"><a class="ltx-revision" '
          f'href="{repo}/commit/{rev}">{rev}</a></footer>')
link = f'<a class="ltx-file" href="{repo}/blob/{rev}/Main.lean#L1">source</a>'
paths = {("blob", "Main.lean")}


def exercise(site):
    """Each altered manual must fail even when the remaining pages are correct."""
    refs = {"sections": {"contents": {"guide": [{"address": "/Guide/"}]}}}
    (site / "xref.json").write_text(json.dumps(refs))
    for name in ["", "Guide", "find", "search"]:
        (site / name).mkdir(exist_ok=True)
        (site / name / "index.html").write_text(marker + link)
    if check(site, rev, paths) != (4, 4):
        raise RuntimeError("incomplete positive control")
    page = site / "Guide/index.html"
    for case in [link, marker + marker + link, marker.replace(rev, other, 1) + link,
                 marker.replace(rev, other) + link, marker + link.replace(rev, "main"),
                 marker + link.replace("Main", "Absent"), marker + link.replace(rev, other),
                 marker + link.replace("href", "title"),
                 marker + link + '<div class="ltx-src"></div>',
                 marker.replace("ltx-footer", "other") + link, None]:
        if case is None:
            page.unlink()
        else:
            page.write_text(case)
        try:
            check(site, rev, paths)
        except ValueError:
            continue
        raise RuntimeError(f"accepted altered page {case!r}")


if __name__ == "__main__":
    with TemporaryDirectory() as tmp:
        exercise(Path(tmp))
