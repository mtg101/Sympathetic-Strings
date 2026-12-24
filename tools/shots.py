#!/usr/bin/env python3
"""Fetches the latest pictures of each screen from GitHub (the Tests workflow's "screenshots" job:
tools/take_shots.sh, on a virtual screen, no window anywhere) into reports/shots/.

    python tools/shots.py            # the latest run on main
    python tools/shots.py <run id>   # a given run

Needs the GitHub CLI (gh), logged in.
"""
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "reports" / "shots"
GH = shutil.which("gh") or r"C:\Program Files\GitHub CLI\gh.exe"


def gh(*args):
    return subprocess.run([GH, *args], cwd=ROOT, capture_output=True, text=True)


def main():
    run = sys.argv[1] if len(sys.argv) > 1 else gh("run", "list", "--workflow", "Tests", "--branch", "main", "--limit", "1",
                                                     "--json", "databaseId", "--jq", ".[0].databaseId").stdout.strip()
    if not run:
        sys.exit("No Tests run found on main.")
    if OUT.exists():
        shutil.rmtree(OUT)
    done = gh("run", "download", run, "--name", "screenshots", "--dir", str(OUT))
    if done.returncode != 0:
        sys.exit("Couldn't fetch run %s's pictures: %s" % (run, (done.stderr or done.stdout).strip()))
    pictures = sorted(OUT.glob("*.png"))
    print("Run %s: %d pictures in %s" % (run, len(pictures), OUT.relative_to(ROOT)))
    for p in pictures:
        print("  " + p.name)


if __name__ == "__main__":
    main()
