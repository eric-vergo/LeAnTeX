# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
"""Check a manual release against the clean checkout, from the repository root."""

from html.parser import HTMLParser
import json
import re
from pathlib import Path
import subprocess
import sys
from urllib.parse import unquote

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
    "Getting-Started": ["lean-toolchain", "fonts/newcomputermodern"],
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
    "Guide/Math": ["docs/math-boxes.md"],
    "Guide/Text-and-Line-Breaking": ["docs/text.md"] * 2,
    "Guide/Untrusted-Input": ["docs/documents.md", "docs/opentype.md", "docs/back-ends.md"],
    "Licenses": [
        "THIRD-PARTY.md", "THIRD-PARTY.md", "LICENSE-KaTeX", "THIRD-PARTY.md",
        "THIRD-PARTY.md", "fonts/README.md", *(["THIRD-PARTY.md"] * 6),
        "LICENSE-KaTeX-fonts", "LICENSE", "LICENSE-vscode-lean4",
    ],
    "What-Is-Proved": [],
}


def inventory(rev, paths):
    """Build the expected source URL suffixes without using HTML or its index."""
    expected = {(Path(page) / "index.html").as_posix(): links for page, links in CHAPTERS.items()}
    modules = {name for kind, name in paths if kind == "blob" and
               (name == "LeAnTeX.lean" or name.startswith("LeAnTeX/") and name.endswith(".lean"))}
    rows = Path("manual/.lake/build/manual-inputs/api-links.tsv").read_text().splitlines()
    if not rows or rows[0] != rev:
        raise ValueError("missing or stale API inventory")
    for row in rows[1:]:
        name, *lines = row.split("\t")
        if name not in modules:
            raise ValueError(f"unexpected or duplicate module {name}")
        modules.remove(name)
        source = Path(name).read_text(encoding="utf-8").split("\n")
        for line in lines:
            if not 1 <= int(line) <= len(source) or not source[int(line) - 1].strip():
                raise ValueError(f"invalid source line {name}:{line}")
        slug = name[:-5].replace("/", "___")
        expected[f"API-Reference/{slug}/index.html"] = [name] + [
            f"{name}#L{line}" for line in lines
        ]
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
        self.markers = []
        self.footer_text = []
        self.links = []
        self.label = None
        self.source_links = 0

    def handle_starttag(self, tag, attrs):
        """Track hidden ancestors and the exact containers of release and API links."""
        values = dict(attrs)
        classes = (values.get("class") or "").split()
        roles = set(classes) & {"ltx-footer", "ltx-revision", "ltx-src", "ltx-file"}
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
        if self.label is not None:
            self.label[1] += data

    def handle_endtag(self, tag):
        """A source link and its container must both be closed explicitly."""
        if tag in self.void:
            return
        if not self.stack or self.stack[-1][0] != tag:
            raise ValueError(f"unbalanced HTML at {tag}")
        _, roles, _ = self.stack.pop()
        if tag == "a":
            self.label = None
        if "ltx-src" in roles and self.source_links != 1:
            raise ValueError("expected one API source link")

    def close(self):
        """Refuse truncated HTML, including an open footer or API source container."""
        super().close()
        if self.stack:
            raise ValueError(f"unclosed element {self.stack[-1][0]}")


def check(site, rev, paths, wanted):
    """Check every indexed page, both utility pages and all source paths in the release."""
    refs = json.loads((site / "xref.json").read_text(encoding="utf-8"))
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
        page.feed((site / name).read_text(encoding="utf-8"))
        page.close()
        hashes = re.findall(r"\b[0-9a-fA-F]{7,40}\b", "".join(page.footer_text))
        if hashes != [rev] or page.markers != [[f"{REPO}/commit/{rev}", rev]]:
            raise ValueError(f"{name}: expected one revision link to {rev}")
        found = []
        for href, label, api in page.links:
            kind, revision, path = href[len(REPO) + 1:].split("/", 2)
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


def git(*args):
    """Read the local repository, with failures propagated to the caller."""
    return subprocess.check_output(["git", *args], text=True)


def verify(site, rev):
    """Reject any revision except the complete hash of the clean checkout."""
    if git("rev-parse", "HEAD").strip() != rev or git("status", "--porcelain"):
        raise ValueError("expected a clean checkout at the requested revision")
    paths = set()
    for line in git("ls-tree", "-rtz", rev).split("\0"):
        if line:
            meta, path = line.split("\t", 1)
            paths.add((meta.split()[1], path))
    return check(site, rev, paths, inventory(rev, paths))


if __name__ == "__main__":
    pages, links = verify(Path(sys.argv[1]), sys.argv[2])
    print(f"Manual revision matches on {pages} pages with {links} source links")
