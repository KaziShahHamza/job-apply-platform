#!/usr/bin/env python3
"""Antigravity PreToolUse hook that blocks direct commits or pushes to main/master."""

import json
import os
import re
import subprocess
import sys


def main() -> None:
    try:
        payload = json.load(sys.stdin)
    except Exception:
        print(json.dumps({"decision": "allow"}))
        return

    tool_call = payload.get("toolCall", {})
    args = tool_call.get("args", {})
    cmd = args.get("CommandLine", "") or ""
    cwd = payload.get("cwd") or os.getcwd()

    if not re.search(r"\bgit\s+(commit|push)\b", cmd):
        print(json.dumps({"decision": "allow"}))
        return

    if re.search(r"\bgit\s+push\b.*\b(main|master)\b", cmd):
        print(
            json.dumps(
                {
                    "decision": "deny",
                    "reason": (
                        "Blocked by git-commit-kit: Direct push to main/master is forbidden. "
                        "Push a feature/dev/release branch and open a PR instead."
                    ),
                }
            )
        )
        return

    branch = ""
    try:
        branch = subprocess.check_output(
            ["git", "-C", cwd, "symbolic-ref", "--short", "HEAD"],
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
    except Exception:
        branch = ""

    if branch in ("main", "master") and re.search(r"\bgit\s+commit\b", cmd):
        print(
            json.dumps(
                {
                    "decision": "deny",
                    "reason": (
                        f"Blocked by git-commit-kit: Direct commit on '{branch}' is forbidden. "
                        "Switch to a feature/docs/fix branch off 'dev' first."
                    ),
                }
            )
        )
        return

    print(json.dumps({"decision": "allow"}))


if __name__ == "__main__":
    main()
