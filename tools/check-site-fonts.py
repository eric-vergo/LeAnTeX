# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
"""Check the generated manual's font selection and license files. Pass html-multi."""

from hashlib import sha256
from html.parser import HTMLParser
from pathlib import Path
import re
import sys
from urllib.parse import urljoin


class Samples(HTMLParser):
    """Resolve the sample style sheets against the page base, including srcdoc frames."""

    def __init__(self, base, urls):
        """Frames inherit the page base and share the set of referenced fonts."""
        super().__init__()
        self.base = base
        self.urls = urls
        self.style = False

    def handle_starttag(self, tag, attrs):
        """Read the generated base and nested samples in document order."""
        values = dict(attrs)
        if tag == "base" and "href" in values:
            self.base = urljoin(self.base, values["href"])
        if tag == "iframe" and "srcdoc" in values:
            frame = Samples(self.base, self.urls)
            frame.feed(values["srcdoc"])
            frame.close()
        if tag == "style":
            self.style = True

    def handle_endtag(self, tag):
        """Exclude examples that quote CSS as ordinary text."""
        if tag == "style":
            self.style = False

    def handle_data(self, data):
        """Collect the generated OpenType URLs."""
        if self.style:
            for url in re.findall(r"""url\(\s*['"]?([^'")\s]+\.otf)['"]?\s*\)""", data):
                self.urls.add(urljoin(self.base, url))


def check_notice(folder):
    """Pin the entire manual selection statement, including version, archive and digest."""
    notice = folder / "README.txt"
    # New Computer Modern 8.1.1, CTAN package URL and the archived package with SHA-256.
    expected = "35946d849b662c9e2503c954d12accbf6d84e2a775bd275480fe6eb8c05a476e"
    if not notice.is_file() or sha256(notice.read_bytes()).hexdigest() != expected:
        raise SystemExit("missing or incorrect manual font provenance in fonts/README.txt")


def check(site):
    """Require exact URL coverage and byte identity with the repository files."""
    root = Path(__file__).resolve().parents[1] / "fonts"
    prefix = "https://example.org/LeAnTeX/"
    urls = set()
    for page in site.rglob("*.html"):
        parser = Samples(prefix + page.relative_to(site).as_posix(), urls)
        parser.feed(page.read_text(encoding="utf-8"))
        parser.close()
    copies = {prefix + p.relative_to(site).as_posix() for p in site.rglob("*.otf")}
    if not urls or urls != copies:
        raise SystemExit(f"manual font URLs {sorted(urls)}, copies {sorted(copies)}")
    check_notice(site / "fonts")
    for name in [u.rsplit("/", 1)[1] for u in urls] + [
        "GUST-FONT-LICENSE.txt", "LPPL-1.3c.txt", "License.txt"
    ]:
        source = root if name in ("GUST-FONT-LICENSE.txt", "LPPL-1.3c.txt") else root / "newcomputermodern"
        if (site / "fonts" / name).read_bytes() != (source / name).read_bytes():
            raise SystemExit(f"manual font or license differs: {name}")


if __name__ == "__main__":
    check(Path(sys.argv[1]))
