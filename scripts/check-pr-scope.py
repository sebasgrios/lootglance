"""Require a prior OpenSpec proposal in the base of runtime pull requests."""

import json
import re
import subprocess
import sys
from pathlib import Path


def main(event_path):
    pr = json.loads(event_path.read_text(encoding="utf-8"))["pull_request"]
    base = pr["base"]["sha"]
    changed = subprocess.check_output(
        ["git", "diff", "--name-only", "-z", "--no-renames", base, "HEAD", "--", "addon/"]
    )
    if not changed:
        return

    lines = (pr.get("body") or "").splitlines()
    changes = [line.removeprefix("OpenSpec-Change: ").strip() for line in lines
               if line.startswith("OpenSpec-Change: ")]
    if len(changes) != 1 or not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)+", changes[0]):
        sys.exit("Runtime changes need one OpenSpec-Change: <id> line in the PR body.")

    proposal = f"openspec/changes/{changes[0]}/proposal.md"
    if subprocess.run(["git", "cat-file", "-e", f"{base}:{proposal}"]).returncode != 0:
        sys.exit(f"Runtime changes need a pre-existing proposal in the base: {proposal}")
    print(f"Found the proposal in the PR base: {proposal}")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
