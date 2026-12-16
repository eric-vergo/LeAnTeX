# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
"""Check a manual release against the clean checkout, from the repository root."""

from html.parser import HTMLParser
import json
from pathlib import Path
import subprocess
import sys
from urllib.parse import unquote

REPO = "https://github.com/eric-vergo/LeAnTeX"


class Page(HTMLParser):
    """Read revision links and source URLs without counting examples or script text."""

    def __init__(self):
        """Start a separate inventory for each page."""
        super().__init__()
        self.markers = []
        self.links = []
        self.label = None
        self.sources = 0

    def handle_starttag(self, tag, attrs):
        """Record release links and the number of source references promised by the page."""
        values = dict(attrs)
        classes = (values.get("class") or "").split()
        if "ltx-src" in classes or "ltx-file" in classes:
            self.sources += 1
        if tag != "a":
            return
        href = values.get("href") or ""
        if "ltx-revision" in classes:
            self.markers.append([href, ""])
            self.label = self.markers[-1]
        if href.startswith((REPO + "/blob/", REPO + "/tree/")):
            self.links.append(href)

    def handle_data(self, data):
        """Keep the visible revision, including all pieces of a split text node."""
        if self.label is not None:
            self.label[1] += data

    def handle_endtag(self, tag):
        """Finish the visible label at the end of its link."""
        if tag == "a":
            self.label = None


def check(site, rev, paths):
    """Check every indexed page, both utility pages and all source paths in the release."""
    refs = json.loads((site / "xref.json").read_text(encoding="utf-8"))
    expected = {"index.html", "find/index.html", "search/index.html"}
    for domain in refs.values():
        for entries in domain["contents"].values():
            for entry in entries:
                expected.add((Path(entry["address"].strip("/")) / "index.html").as_posix())
    actual = {p.relative_to(site).as_posix() for p in site.rglob("*.html")}
    if actual != expected:
        raise ValueError(f"manual page inventory differs: {sorted(actual ^ expected)}")
    count = 0
    for name in sorted(actual):
        page = Page()
        page.feed((site / name).read_text(encoding="utf-8"))
        page.close()
        if page.markers != [[f"{REPO}/commit/{rev}", rev]]:
            raise ValueError(f"{name}: expected one revision link to {rev}")
        if len(page.links) < page.sources:
            raise ValueError(f"{name}: missing source link")
        for href in page.links:
            kind, revision, path = href[len(REPO) + 1:].split("/", 2)
            path = unquote(path.split("#")[0])
            if revision != rev or (kind, path) not in paths:
                raise ValueError(f"{name}: incorrect source URL {href}")
            count += 1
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
    return check(site, rev, paths)


if __name__ == "__main__":
    pages, links = verify(Path(sys.argv[1]), sys.argv[2])
    print(f"Manual revision matches on {pages} pages with {links} source links")
