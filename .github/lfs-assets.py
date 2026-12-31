#!/usr/bin/env python3
"""Fetch only the Git LFS assets that the game and its tests use."""
import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path


def git(*args):
    return subprocess.check_output(["git", *args])


def selected_assets():
    assets = json.loads(git("lfs", "ls-files", "--json")).get("files") or []
    tracked = [p for p in git("ls-files", "-z").decode().split("\0") if p]
    suffixes = {".gd", ".tscn", ".tres", ".godot", ".cfg", ".json", ".gdshader"}
    sources = []
    for name in tracked:
        p = Path(name)
        if p.suffix in suffixes and p.is_file():
            try:
                sources.append(p.read_text(encoding="utf-8"))
            except UnicodeDecodeError:
                pass
    content = "\n".join(sources)
    needed, skipped = [], []
    for asset in assets:
        name = asset["name"]
        use = not name.startswith("docs/") or name in content
        imp = Path(name + ".import")
        if not use and imp.is_file():
            match = re.search(r'^uid="([^"]+)"', imp.read_text(encoding="utf-8"), re.M)
            use = bool(match and match.group(1) in content)
        (needed if use else skipped).append(asset)
    return needed, skipped


def main():
    needed, skipped = selected_assets()
    if len(sys.argv) > 1 and sys.argv[1] == "--cache-key":
        data = "\n".join(sorted({a["oid"] for a in needed}))
        key = hashlib.sha256(data.encode()).hexdigest()
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as out:
            out.write(f"key={key}\n")
        return

    subprocess.check_call(["git", "lfs", "pull", "origin", "--include=", "--exclude=docs/**"])
    docs = sorted("/" + a["name"] for a in needed if a["name"].startswith("docs/"))
    if docs:
        subprocess.check_call(["git", "lfs", "pull", "origin", "--include=" + ",".join(docs), "--exclude="])

    for asset in needed:
        p = Path(asset["name"])
        if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest() != asset["oid"]:
            raise SystemExit(f"Missing or invalid Git LFS asset: {p}")

    # Avoid importing unused pointer files as broken images. This only affects
    # the temporary CI checkout.
    for asset in skipped:
        for name in (asset["name"], asset["name"] + ".import"):
            p = Path(name)
            if p.exists():
                p.unlink()

    wanted = {a["oid"] for a in needed}
    store = Path(git("rev-parse", "--git-path", "lfs/objects").decode().strip())
    if store.exists():
        for p in store.glob("*/*/*"):
            if p.is_file() and p.name not in wanted:
                p.unlink()


if __name__ == "__main__":
    main()
