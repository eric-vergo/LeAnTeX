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
link = (f'<div class="ltx-src"><a href="{repo}/blob/{rev}/Main.lean#L1">'
        '<code>Main.lean:1</code></a></div>')
paths = {("blob", "Main.lean")}


def exercise(site):
    """Each altered manual must fail even when the remaining pages are correct."""
    refs = {"sections": {"contents": {"guide": [{"address": "/Guide/"}]}}}
    (site / "xref.json").write_text(json.dumps(refs))
    wanted = {}
    for name in ["", "Guide", "find", "search"]:
        wanted[(Path(name) / "index.html").as_posix()] = ["Main.lean#L1"]
        (site / name).mkdir(exist_ok=True)
        (site / name / "index.html").write_text(marker + link)
    if check(site, rev, paths, wanted) != (4, 4):
        raise RuntimeError("incomplete positive control")
    page = site / "Guide/index.html"
    for case in [link, marker + marker + link, marker.replace(rev, other, 1) + link,
                 marker.replace(rev, other) + link, marker + link.replace(rev, "main"),
                 marker + link.replace("Main", "Absent"), marker + link.replace(rev, other),
                 marker + link.replace("href", "title"),
                 marker + link + '<div class="ltx-src"></div>',
                 marker.replace("ltx-footer", "other") + link,
                 marker.replace("<footer", "<footer hidden") + link,
                 f"<template>{marker}</template>" + link,
                 f"<div inert>{marker}</div>" + link,
                 f'<div aria-hidden="true">{marker}</div>' + link,
                 marker.replace("<a ", '<a style="display:none" ') + link,
                 marker + link + f'<a href="{repo}/commit/{other}">old</a>',
                 marker.replace("</footer>", f" {other}</footer>") + link,
                 marker.replace("<a ", f'<a aria-label="{other}" ') + link,
                 marker, marker + link + link, marker + link.replace("</div>", ""),
                 marker + link.replace("#L1", "#L999999").replace(":1", ":999999"),
                 marker + link.replace(":1", ":2"), None]:
        if case is None:
            page.unlink()
        else:
            page.write_text(case)
        try:
            check(site, rev, paths, wanted)
        except ValueError:
            continue
        raise RuntimeError(f"accepted altered page {case!r}")
    (site / "xref.json").write_text("{}")
    try:
        check(site, rev, paths, wanted)
    except ValueError:
        return
    raise RuntimeError("accepted missing chapter and matching index entry")


if __name__ == "__main__":
    with TemporaryDirectory() as tmp:
        exercise(Path(tmp))
