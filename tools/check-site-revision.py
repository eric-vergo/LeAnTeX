# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
"""Check a manual release against the clean checkout, from the repository root."""

import hashlib
from html.parser import HTMLParser
import os
import json
import re
import runpy
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from urllib.parse import unquote

inputs = runpy.run_path(str(Path(__file__).with_name("check-manual-inputs.py")))
checkout = inputs["checkout"]
regular = inputs["regular"]
git = inputs["git"]
REPO = "https://github.com/eric-vergo/LeAnTeX"


# The editorial pages and their file references in reading order, including repeated quotes.
# The module pages are computed separately from the source files and Lean declaration ranges.
CHAPTERS = {
    "": [],
    "find": [],
    "search": [],
    "API-Reference": ["manual/api-allow.txt"],
    "Agreement-with-TeX-and-KaTeX": [
        "README.md", "STATUS.md", "docs/display-list.md", "docs/back-ends.md",
        "docs/text.md", "docs/math-boxes.md", "docs/documents.md",
    ],
    "Getting-Started": [
        "lean-toolchain", "lean-toolchain", "fonts/newcomputermodern",
        "docs/font-licence-summary.md",
    ],
    "Guide": [],
    "Guide/Back-Ends": ["docs/back-ends.md"] * 5,
    "Guide/Documents": ["docs/documents.md"] * 3,
    "Guide/Fonts-and-Metrics": [
        "fonts/newcomputermodern", "fonts/MANIFEST.tsv", "docs/opentype.md", "docs/math-boxes.md",
    ],
    "Guide/Labels___-Built-in-Fonts-and-Pieces": [
        "docs/design/pure-fonts-and-parts.md", "fonts/newcomputermodern",
        "fonts/MANIFEST.tsv", "tools/font-tamper-check.sh",
    ],
    "Guide/Macros": [],
    "Guide/Math": ["docs/layout.md", "docs/math-boxes.md"],
    "Guide/Text-and-Line-Breaking": ["docs/text.md"] * 2,
    "Guide/Untrusted-Input": ["docs/documents.md", "docs/opentype.md", "docs/back-ends.md"],
    "Licenses": [
        "THIRD-PARTY.md", "THIRD-PARTY.md", "LICENSE-KaTeX", "THIRD-PARTY.md",
        "THIRD-PARTY.md", "fonts/README.md", *(["THIRD-PARTY.md"] * 6),
        "LICENSE-KaTeX-fonts", "LICENSE", "LICENSE-vscode-lean4",
    ],
    "What-Is-Proved": [],
}


def generator(rev, *args):
    """Run only the checkout's own built manual, never a program in the supplied site."""
    root = Path(__file__).resolve().parents[1]
    if root != Path.cwd():
        raise ValueError("run the checkout's verifier from the repository root")
    manual = root / "manual"
    binary = regular(manual / ".lake/build/bin/leantex-manual")
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(inputs["git_environment"]())
    env["LEANTEX_MANUAL_REVISION"] = rev
    # The agreement driver invokes Lake again in the font fixture. Use the installed
    # toolchain directly so its child cannot select a different version via a shim.
    pin = (root / "lean-toolchain").read_text().strip()
    if not re.fullmatch(r"leanprover/lean4:v[0-9.]+", pin):
        raise ValueError("expected a pinned Lean release")
    elan = Path(env.get("ELAN_HOME", Path.home() / ".elan"))
    installed = elan / "toolchains" / pin.replace("/", "--").replace(":", "---")
    prefix = Path(env.get("LEAN_SYSROOT") or installed)
    if not prefix.is_absolute() or not (prefix / "bin/lake").is_file():
        raise ValueError("set LEAN_SYSROOT to the installed pinned toolchain")
    env["LEAN_SYSROOT"] = str(prefix)
    env["LAKE"] = str(prefix / "bin/lake")
    env["PATH"] = str(prefix / "bin") + os.pathsep + os.environ.get("PATH", os.defpath)
    version = subprocess.check_output([prefix / "bin/lean", "--version"], env=env, text=True)
    if not version.startswith("Lean (version " + pin.split(":v")[1] + ","):
        raise ValueError("wrong Lean toolchain for the manual")
    return subprocess.check_output([binary, *args], cwd=manual, env=env)


def inventory(rev, paths):
    """Bind the elaborated index to the generator's own compiled declarations and source."""
    expected = {(Path(page) / "index.html").as_posix(): links for page, links in CHAPTERS.items()}
    modules = {name for kind, name in paths if kind == "blob" and
               (name == "LeAnTeX.lean" or name.startswith("LeAnTeX/") and name.endswith(".lean"))}
    data = regular(Path("manual/.lake/build/manual-inputs/api-links.tsv")).read_bytes()
    if data != generator(rev, "--source-inventory"):
        raise ValueError("API inventory differs from the compiled manual")
    rows = data.decode("utf-8").splitlines()
    if not rows or rows[0] != rev:
        raise ValueError("missing or stale API inventory")
    seen = set()
    name = None
    for row in rows[1:]:
        if not row.startswith("\t"):
            name, digest = row.split("\t")
            if name not in modules:
                raise ValueError(f"unexpected or duplicate module {name}")
            modules.remove(name)
            raw = regular(Path(name)).read_bytes()
            if hashlib.sha256(raw).hexdigest() != digest:
                raise ValueError(f"incorrect module content for {name}")
            source = raw.decode("utf-8").split("\n")
            slug = name[:-5].replace("/", "___")
            links = [name]
            expected[f"API-Reference/{slug}/index.html"] = links
            continue
        _, decl, line, col, end, stop = row.split("\t")
        if not name or not decl or decl in seen:
            raise ValueError(f"missing module or duplicate declaration {decl}")
        seen.add(decl)
        start, finish = (int(line), int(col)), (int(end), int(stop))
        if not (1 <= start[0] <= finish[0] <= len(source) and start < finish and
                0 <= start[1] < len(source[start[0] - 1]) and
                0 <= finish[1] <= len(source[finish[0] - 1]) and source[start[0] - 1].strip()):
            raise ValueError(f"invalid source range for {decl} in {name}")
        links.append((f"{name}#L{line}", decl))
    if modules:
        raise ValueError(f"missing API modules {sorted(modules)}")
    return expected


class Page(HTMLParser):
    """Read source references and require one unambiguous, exposed footer revision."""

    void = set("area base br col embed hr img input link meta param source track wbr".split())

    def __init__(self):
        """Start a separate inventory for each page."""
        super().__init__()
        self.stack = []
        self.docs = None
        self.layout = None
        self.token = None
        self.pending = None
        self.markers = []
        self.footer_text = []
        self.links = []
        self.label = None
        self.source_links = 0

    def handle_starttag(self, tag, attrs):
        """Track hidden ancestors and the exact containers of release and API links."""
        values = dict(attrs)
        classes = (values.get("class") or "").split()
        roles = set(classes) & {"ltx-footer", "ltx-revision", "ltx-src", "ltx-file", "namedocs"}
        if len(roles) > 1 or (roles and len(attrs) != len(values)):
            raise ValueError("ambiguous manual element")
        if self.pending is not None:
            if "namedocs" not in roles or tag != "div" or self.docs is not None:
                raise ValueError("source link must immediately precede its declaration")
            self.docs, self.pending = self.pending, None
        elif "namedocs" in roles:
            raise ValueError("declaration without a preceding source link")
        if self.docs is not None:
            if "ltx-src" in roles:
                raise ValueError("source link inside a declaration")
            if "signature" in classes and tag == "pre" and "namedocs" in (
                    self.stack[-1][1] if self.stack else set()):
                roles.add("signature")
            if self.stack and "signature" in self.stack[-1][1] and tag == "div":
                roles.add("layout")
                self.layout = values.get("class")
            if self.layout and "const" in classes:
                roles.add("decl-token")
                self.token = [self.layout, values.get("data-binding"), ""]
                self.docs.append(self.token)
                self.layout = None
        parent = self.stack[-1][1] if self.stack else set()
        suppressed = (tag in {"template", "noscript", "dialog", "details", "textarea", "head"}
                      or "hidden" in values or "inert" in values
                      or (values.get("aria-hidden") or "").lower() == "true"
                      or "style" in values)
        if tag not in self.void:
            self.stack.append((tag, roles, suppressed))
        if "ltx-footer" in roles and tag != "footer":
            raise ValueError("incorrect manual footer")
        if "ltx-src" in roles:
            if tag != "div":
                raise ValueError("incorrect API source container")
            self.source_links = 0
        if tag != "a":
            if "ltx-revision" in roles or self.label is not None and self.label in self.markers:
                raise ValueError("expected plain revision text")
            return
        if self.label is not None or len([k for k, _ in attrs if k == "href"]) > 1:
            raise ValueError("nested or duplicate link target")
        href = values.get("href") or ""
        if "ltx-revision" in roles:
            if ({"aria-label", "aria-labelledby", "title"} & values.keys()
                    or "ltx-footer" not in parent or any(hidden for _, _, hidden in self.stack)):
                raise ValueError("hidden or misplaced revision")
            self.label = [href, ""]
            self.markers.append(self.label)
        elif href.startswith(REPO + "/commit/"):
            raise ValueError("competing commit link")
        elif href.startswith((REPO + "/blob/", REPO + "/tree/")):
            api = "ltx-src" in parent
            self.label = [href, "", api]
            self.links.append(self.label)
            if api:
                self.source_links += 1
        elif "ltx-src" in parent or "ltx-file" in roles:
            raise ValueError("missing repository link")

    def handle_data(self, data):
        """Collect each link's text for comparison with the revision or source location."""
        if any("ltx-footer" in roles for _, roles, _ in self.stack):
            self.footer_text.append(data)
        if self.token is not None:
            self.token[2] += data
        if self.label is not None:
            self.label[1] += data

    def handle_endtag(self, tag):
        """A source link and its container must both be closed explicitly."""
        if self.pending is not None:
            raise ValueError("source link and declaration have different parents")
        if tag in self.void:
            return
        if not self.stack or self.stack[-1][0] != tag:
            raise ValueError(f"unbalanced HTML at {tag}")
        _, roles, _ = self.stack.pop()
        if tag == "a":
            self.label = None
        if "ltx-src" in roles:
            if self.source_links != 1:
                raise ValueError("expected one API source link")
            if "#L" in self.links[-1][0]:
                self.pending = []
                self.links[-1].append(self.pending)
        if "decl-token" in roles:
            self.token = None
        if "layout" in roles:
            self.layout = None
        if "namedocs" in roles:
            self.docs = None

    def close(self):
        """Refuse truncated HTML, including an open footer or API source container."""
        super().close()
        if self.stack:
            raise ValueError(f"unclosed element {self.stack[-1][0]}")


def check(site, rev, paths, wanted):
    """Check every indexed page, both utility pages and all source paths in the release."""
    if site.is_symlink() or any(p.is_symlink() for p in site.rglob("*")):
        raise ValueError("linked manual output")
    site = site.resolve()
    refs = json.loads(regular(site / "xref.json").read_text(encoding="utf-8"))
    expected = {"index.html", "find/index.html", "search/index.html"}
    for domain in refs.values():
        for entries in domain["contents"].values():
            for entry in entries:
                expected.add((Path(entry["address"].strip("/")) / "index.html").as_posix())
    actual = {p.relative_to(site).as_posix() for p in site.rglob("*.html")}
    if actual != set(wanted):
        raise ValueError(f"pages differ from source inventory: {sorted(actual ^ set(wanted))}")
    if actual != expected:
        raise ValueError(f"manual page inventory differs: {sorted(actual ^ expected)}")
    count = 0
    for name in sorted(actual):
        page = Page()
        page.feed(regular(site / name).read_text(encoding="utf-8"))
        page.close()
        hashes = re.findall(r"\b[0-9a-fA-F]{7,40}\b", "".join(page.footer_text))
        if hashes != [rev] or page.markers != [[f"{REPO}/commit/{rev}", rev]]:
            raise ValueError(f"{name}: expected one revision link to {rev}")
        found = []
        for href, label, api, *blocks in page.links:
            kind, revision, path = href[len(REPO) + 1:].split("/", 2)
            if blocks:
                tokens = blocks[0]
                if [t[0] for t in tokens] != ["wide-only", "narrow-only"]:
                    raise ValueError(f"{name}: missing declaration signature")
                decl = (tokens[0][1] or "").removeprefix("const-")
                for _, binding, text in tokens:
                    if binding != "const-" + decl or not re.fullmatch(
                            re.escape(decl) + r"(?:\.\{[^{}]+\})?", text):
                        raise ValueError(f"{name}: inconsistent declaration signature")
                found.append((path, decl))
            else:
                found.append(path)
            if name.startswith("API-Reference/LeAnTeX") and not api:
                raise ValueError(f"{name}: missing API source container")
            if api and label != path.replace("#L", ":"):
                raise ValueError(f"{name}: incorrect source label {label}")
            path = unquote(path.split("#")[0])
            if revision != rev or (kind, path) not in paths:
                raise ValueError(f"{name}: incorrect source URL {href}")
            count += 1
        if found != wanted[name]:
            raise ValueError(f"{name}: source links differ from the expected inventory")
    if count == 0:
        raise ValueError("no source links")
    return len(actual), count


def rendered_files(root):
    """List the rendered files excluding Git and GitHub Pages staging metadata."""
    found = set()
    for path in root.rglob("*"):
        if path.is_symlink():
            raise ValueError(f"linked manual output {path}")
        if path.is_dir():
            continue
        name = path.relative_to(root).as_posix()
        if name not in {".git", ".nojekyll"}:
            found.add(name)
    return found


def compare_rendering(site, reference):
    """Bind complete documentation, styles and scripts to the release generator's output."""
    wanted = rendered_files(reference)
    if rendered_files(site) != wanted:
        raise ValueError("manual files differ from the release generator's output")
    for name in sorted(wanted):
        if regular(site / name).read_bytes() != regular(reference / name).read_bytes():
            raise ValueError(f"{name}: differs from a fresh rendering by the release generator")


def verify(site, rev):
    """Independently check the input inventory and re-render in a fresh private directory."""
    paths = checkout(rev)
    wanted = inventory(rev, paths)
    result = check(site, rev, paths, wanted)
    with TemporaryDirectory() as tmp:
        out = Path(tmp).resolve()
        generator(rev, "--output", str(out))
        compare_rendering(site.resolve(), out / "html-multi")
    checkout(rev)
    return result


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("usage: check-site-revision.py SITE REVISION")
    pages, links = verify(Path(sys.argv[1]), sys.argv[2])
    print(f"Manual revision matches on {pages} pages with {links} source links")
