# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), GPT-6.3 Astra (OpenAI)
"""Verify the tracked checkout bytes shared by the generator and release checks."""

import hashlib
import os
from pathlib import Path
import re
import subprocess
import sys


def regular(path):
    """Only use regular files under the expected directory, without any link traversal."""
    if path.resolve() != path.absolute() or not path.is_file():
        raise ValueError(f"missing or linked file {path}")
    return path


def git(*args):
    """Read actual objects even when Git replacement references are configured."""
    return subprocess.check_output(["git", "--no-replace-objects", *args], text=True)


def checkout(rev):
    """Check every tracked byte, including files Git could silently skip."""
    if (not re.fullmatch("[0-9a-f]{40}", rev) or
            any(k in os.environ for k in ("GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE")) or
            git("rev-parse", "--show-prefix") != "\n" or
            git("rev-parse", "--verify", "HEAD^{commit}") != rev + "\n" or
            git("status", "--porcelain=v1", "--untracked-files=all", "--ignore-submodules=none") or
            any(not row.startswith("H ") for row in git("ls-files", "-vz").split("\0") if row)):
        raise ValueError("expected a clean checkout with no hidden index entries")
    paths = set()
    for line in git("ls-tree", "-rtz", rev).split("\0"):
        if not line:
            continue
        meta, path = line.split("\t", 1)
        mode, kind, digest = meta.split()
        if kind != "tree":
            if kind != "blob" or mode not in {"100644", "100755"}:
                raise ValueError(f"unsupported tracked file {path}")
            file = regular(Path(path))
            raw = file.read_bytes()
            blob = hashlib.sha1(f"blob {len(raw)}\0".encode() + raw).hexdigest()
            if blob != digest or bool(file.stat().st_mode & 0o100) != (mode == "100755"):
                raise ValueError(f"tracked file differs from {rev}: {path}")
        paths.add((kind, path))
    return paths


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: check-manual-inputs.py REVISION")
    checkout(sys.argv[1])
