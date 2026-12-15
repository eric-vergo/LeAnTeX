# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
"""Insert one source marker and check it against an unmarked shipout."""

import json
from pathlib import Path
import sys


def main(action, source, run, fixtures, page):
    """Require an unchanged page fingerprint and the marker on its first line."""
    table = Path(__file__).resolve().parents[2] / "parity/doc-breaks.txt"
    key = f"{source.stem} {page} "
    [record] = [line[len(key):] for line in table.read_text().splitlines() if line.startswith(key)]
    number, prefix, *copies = record.split("|")
    offset = int(number)
    if action == "insert":
        text = source.read_text()
        if not 0 <= offset < len(text) or "◬" in text:
            raise ValueError("bad source offset or marker collision")
        (run / "doc.tex").write_text(text[:offset] + r"\rule{0pt}{1sp}" + text[offset:])
        return
    recorded = json.loads((fixtures / (source.stem + ".json")).read_text())["pages"]
    marked = json.loads((run / "out.json").read_text())["pages"]
    line = marked[int(page) - 1]["lines"][0]["text"]
    locations = [f"{p}:{i}" for p, sheet in enumerate(marked, 1)
                 for i, item in enumerate(sheet["lines"], 1)
                 for _ in range(item["text"].count("◬"))]
    if locations != copies + [f"{page}:1"] or "◬" in json.dumps(recorded, ensure_ascii=False):
        raise ValueError(f"{source.stem} page {page} lacks a distinct marker at {offset}")
    if " ".join(line.split("◬")[0].split()) != prefix:
        raise ValueError(f"{source.stem} marker moved on the first line")
    if recorded != json.loads(json.dumps(marked, ensure_ascii=False).replace("◬", "")):
        raise ValueError(f"{source.stem} page fingerprint changed at {offset}")
    print(source.stem, page, offset, line)


if __name__ == "__main__":
    main(sys.argv[1], *map(Path, sys.argv[2:5]), sys.argv[5])
