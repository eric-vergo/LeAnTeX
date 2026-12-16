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


def git_environment():
    """Reject redirected repositories before any command and isolate Git from user settings."""
    redirects = {"GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE", "GIT_COMMON_DIR",
                 "GIT_OBJECT_DIRECTORY", "GIT_ALTERNATE_OBJECT_DIRECTORIES", "GIT_NAMESPACE",
                 "GIT_QUARANTINE_PATH", "GIT_SHALLOW_FILE"}
    if redirects.intersection(os.environ):
        raise ValueError("ambiguous Git checkout: remove Git redirections")
    return {"PATH": os.defpath, "LC_ALL": "C", "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_CONFIG_GLOBAL": os.devnull, "GIT_ATTR_NOSYSTEM": "1",
            "GIT_NO_LAZY_FETCH": "1", "GIT_ALLOW_PROTOCOL": "", "GIT_OPTIONAL_LOCKS": "0",
            "GIT_TERMINAL_PROMPT": "0", "GIT_CONFIG_COUNT": "3",
            "GIT_CONFIG_KEY_0": "core.hooksPath", "GIT_CONFIG_VALUE_0": os.devnull,
            "GIT_CONFIG_KEY_1": "core.fsmonitor", "GIT_CONFIG_VALUE_1": "false",
            "GIT_CONFIG_KEY_2": "commit.gpgSign", "GIT_CONFIG_VALUE_2": "false"}


def git(*args):
    """Read actual objects even when Git replacement references are configured."""
    return subprocess.check_output(["git", "--no-replace-objects", *args],
                                   env=git_environment()).decode("utf-8")


def checkout(rev):
    """Check every tracked byte, including files Git could silently skip."""
    if (not re.fullmatch("[0-9a-f]{40}", rev) or
            git("rev-parse", "--show-prefix") != "\n" or
            git("rev-parse", "--verify", "HEAD^{commit}") != rev + "\n" or
            git("ls-files", "--others", "--exclude-standard", "-z")):
        raise ValueError("a release manual requires a clean checkout with no hidden index entries")
    paths = set()
    expected = []
    for line in git("ls-tree", "-rtz", rev).split("\0"):
        if not line:
            continue
        meta, path = line.split("\t", 1)
        mode, kind, digest = meta.split()
        if kind != "tree":
            if kind != "blob" or mode not in {"100644", "100755"}:
                raise ValueError(f"unsupported tracked file {path}")
            expected.append(f"H {mode} {digest} 0\t{path}\0")
            file = regular(Path(path))
            raw = file.read_bytes()
            blob = hashlib.sha1(f"blob {len(raw)}\0".encode() + raw).hexdigest()
            if blob != digest or bool(file.stat().st_mode & 0o100) != (mode == "100755"):
                raise ValueError(f"manual requires a clean checkout: {path} differs from {rev}")
        paths.add((kind, path))
    if git("ls-files", "-svz") != "".join(expected):
        raise ValueError("manual requires a clean checkout with a matching ordinary index")
    return paths


if __name__ == "__main__":
    if len(sys.argv) == 1:
        revision = git("rev-parse", "--verify", "HEAD^{commit}").strip()
        checkout(revision)
        print(revision)
    elif len(sys.argv) == 2:
        checkout(sys.argv[1])
    else:
        raise SystemExit("usage: check-manual-inputs.py [REVISION]")
