# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
"""Exercise the release verifier on a small manual and altered copies."""

import hashlib
import json
import os
from pathlib import Path
import runpy
from tempfile import TemporaryDirectory
from unittest.mock import patch

module = runpy.run_path(str(Path(__file__).with_name("check-site-revision.py")))
check = module["check"]
repo = module["REPO"]
rev = "a" * 40
other = "b" * 40
marker = (f'<footer class="ltx-footer"><a class="ltx-revision" '
          f'href="{repo}/commit/{rev}">{rev}</a></footer>')


def docs(name, body):
    """Represent both signature layouts, with independent prose after the signature."""
    layouts = "".join(
        f'<div class="{width}-only"><a><span class="const token" '
        f'data-binding="const-{name}">{name}</span></a></div>'
        for width in ("wide", "narrow"))
    return (f'<div class="namedocs" id="{name}"><pre class="signature">{layouts}</pre>'
            f'<p>{body}</p></div>')


link = (f'<div class="ltx-src"><a href="{repo}/blob/{rev}/Main.lean#L1">'
        '<code>Main.lean:1</code></a></div>' + docs('one', 'First body'))
paths = {("blob", "Main.lean")}


def exercise(site):
    """Each altered manual must fail even when the remaining pages are correct."""
    refs = {"sections": {"contents": {"guide": [{"address": "/Guide/"}]}}}
    (site / "xref.json").write_text(json.dumps(refs))
    wanted = {}
    for name in ["", "Guide", "find", "search"]:
        wanted[(Path(name) / "index.html").as_posix()] = [("Main.lean#L1", "one")]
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
                 marker + link.replace("one", "two"),
                 marker + link.replace("const-one", "const-two", 1),
                 marker + link.replace(">one<", ">two<", 1),
                 marker + link.replace("wide-only", "narrow-only"),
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


def refuse(fn, *args):
    """A negative control must reach an explicit verification failure."""
    try:
        fn(*args)
    except ValueError:
        return
    raise RuntimeError(f"accepted inconsistent evidence in {fn.__name__}")


def source_checks():
    """Exercise the full checker in a disposable repository with a fixed generator double."""
    git = module["git"]
    verify = module["verify"]
    if any(Path.cwd().iterdir()):
        raise ValueError("expected an empty fixture directory")
    git("init", "--template=", "-q", ".")
    source = Path("LeAnTeX.lean")
    text = "def one := 1\ndef two := 2\n"
    source.write_text(text)
    Path(".gitignore").write_text("site/\nmanual/\n")
    git("add", ".")
    rev = git("-c", "user.name=Fixture", "-c", "user.email=fixture@example.invalid",
              "commit-tree", git("write-tree").strip(), "-m", "fixture").strip()
    git("update-ref", "HEAD", rev)
    site = Path("site")
    slug = "API-Reference/LeAnTeX"
    page = site / slug / "index.html"
    page.parent.mkdir(parents=True)
    refs = json.dumps({"doc": {"contents": {"api": [{"address": slug}]}}})
    header = marker.replace("a" * 40, rev)
    first = link.replace("a" * 40, rev).replace("Main", "LeAnTeX")
    second = first.replace("one", "two").replace("First", "Second").replace(
        "#L1", "#L2").replace(":1", ":2")
    top = first.split("#L1")[0] + '"><code>LeAnTeX.lean</code></a></div>'
    original = header + top + first + second
    chapters = {"": [], "find": [], "search": []}
    inventory = Path("manual/.lake/build/manual-inputs/api-links.tsv")
    inventory.parent.mkdir(parents=True)
    digest = hashlib.sha256(source.read_bytes()).hexdigest()
    compiled = (f"{rev}\nLeAnTeX.lean\t{digest}\n"
                "\tone\t1\t0\t1\t12\n\ttwo\t2\t0\t2\t12\n")
    inventory.write_text(compiled)

    def render(out):
        """Generate the pristine pages from known inputs, independent of the tested files."""
        for name in (*chapters, slug):
            target = out / name / "index.html"
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(original if name == slug else header)
        (out / "xref.json").write_text(refs)
        (out / "manual.css").write_text("footer { display: block }")

    def generator(revision, *args):
        """Expose only the two operations used on the release binary."""
        if revision == rev and args == ("--source-inventory",):
            return compiled.encode()
        if revision == rev and len(args) == 2 and args[0] == "--output":
            render(Path(args[1]) / "html-multi")
            return b""
        raise RuntimeError(f"unexpected generator call {args}")

    render(site)
    with patch.dict(verify.__globals__, generator=generator, CHAPTERS=chapters):
        if verify(site, rev) != (4, 3):
            raise RuntimeError("incomplete API control")
        stylesheet = site / "manual.css"
        stylesheet.write_text("footer { display: none }")
        refuse(verify, site, rev)
        render(site)
        with patch.dict(os.environ, {"GIT_EXEC_PATH": "unused", "GIT_TEMPLATE_DIR": "unused",
                                     "GIT_CONFIG_PARAMETERS": "'color.ui=never'"}):
            if verify(site, rev) != (4, 3):
                raise RuntimeError("unrelated settings blocked a clean checkout")
        source.write_text(text.replace(":= 1", ":= 3"))
        git("add", str(source))
        source.write_text(text)
        refuse(verify, site, rev)
        git("add", str(source))
        source.chmod(0o755)
        refuse(verify, site, rev)
        source.chmod(0o644)
        attributes = Path(".git/info/attributes")
        attributes.parent.mkdir(exist_ok=True)
        attributes.write_text("LeAnTeX.lean filter=fixture\n")
        git("config", "--local", "filter.fixture.clean", "echo ran >.git/called; sed 's/:= 3/:= 1/'")
        source.write_text(text.replace(":= 1", ":= 3"))
        refuse(verify, site, rev)
        if Path(".git/called").exists():
            raise RuntimeError("checkout verification ran a clean filter")
        attributes.unlink()
        source.write_text(text)
        for flag in ("assume-unchanged", "skip-worktree"):
            git("update-index", "--" + flag, str(source))
            source.write_text(text.replace(":= 1", ":= 3"))
            if git("status", "--porcelain"):
                raise RuntimeError("index flag did not conceal the source edit")
            refuse(verify, site, rev)
            source.write_text(text)
            git("update-index", "--no-" + flag, str(source))
        source.write_text(text.replace(":= 2", ":= 4"))
        refuse(verify, site, rev)
        source.write_text(text)
        refuse(verify, site, rev[:12])
        for altered in [
                original.replace("one", "temp").replace("two", "one").replace("temp", "two"),
                original.replace("First", "Temp").replace("Second", "First").replace("Temp", "Second"),
                original.replace(first, ""), original.replace(first, first * 2)]:
            page.write_text(altered)
            refuse(verify, site, rev)
        page.write_text(original.replace("#L1", "#L2").replace(":1", ":2"))
        inventory.write_text(compiled.replace("one\t1\t0\t1", "one\t2\t0\t2"))
        refuse(verify, site, rev)
        page.write_text(original)
        inventory.write_text(compiled.replace(rev, other))
        refuse(verify, site, rev)
        inventory.write_text(compiled)
        with patch.dict(verify.__globals__, generator=lambda *_: compiled.replace(
                rev, other).encode()):
            refuse(verify, site, rev)
        page.rename(page.with_suffix(".copy"))
        page.symlink_to("index.copy")
        refuse(verify, site, rev)


def redirected_checks():
    """Even the first fixture command must leave an unrelated private repository unchanged."""
    git = module["git"]
    with TemporaryDirectory() as tmp:
        outside = Path(tmp).resolve()
        git("init", "--template=", "-q", str(outside))

        def snapshot():
            """Include all refs, objects and indexes in the safety assertion."""
            return {p: p.read_bytes() for p in outside.rglob("*") if p.is_file()}

        initial = snapshot()
        with patch.dict(os.environ, {"GIT_CONFIG_COUNT": "1", "GIT_CONFIG_KEY_0": "core.worktree",
                                     "GIT_CONFIG_VALUE_0": str(outside),
                                     "GIT_CONFIG_GLOBAL": str(outside / "config")}):
            child = module["inputs"]["git_environment"]()
            if (str(outside) in str(child) or child.get("GIT_ALLOW_PROTOCOL") != "" or
                    child.get("GIT_NO_LAZY_FETCH") != "1"):
                raise RuntimeError("unsafe Git child environment")
        for key in ["GIT_DIR", "GIT_COMMON_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE",
                    "GIT_OBJECT_DIRECTORY", "GIT_NAMESPACE"]:
            with patch.dict(os.environ, {key: str(outside / ".git")}):
                refuse(source_checks)
        if initial != snapshot() or any(Path.cwd().iterdir()):
            raise RuntimeError("redirected fixture modified a repository")


if __name__ == "__main__":
    module["inputs"]["git_environment"]()
    with TemporaryDirectory() as tmp:
        exercise(Path(tmp))
    cwd = Path.cwd()
    with TemporaryDirectory() as tmp:
        try:
            os.chdir(tmp)
            redirected_checks()
            source_checks()
        finally:
            os.chdir(cwd)
