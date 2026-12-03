#!/usr/bin/env python3
"""Deriva versão SemVer do histórico Conventional Commits após a última tag vX.Y.Z."""
import os
import re
import subprocess
import sys

TAG_RE = re.compile(r"^v?(\d+)\.(\d+)\.(\d+)$")
COMMIT_RE = re.compile(r"^(feat|fix|perf)(?:\([^\n)]*\))?(!)?:\s", re.IGNORECASE)
BREAKING_RE = re.compile(r"^BREAKING CHANGE:\s*|^BREAKING-CHANGE:\s*", re.MULTILINE)


def git(*args: str) -> str:
    return subprocess.check_output(["git", *args], text=True).strip()


def main() -> None:
    tags = []
    for tag in git("tag", "--list").splitlines():
        match = TAG_RE.fullmatch(tag)
        if match:
            tags.append((tuple(map(int, match.groups())), tag))

    if tags:
        _, previous_tag = max(tags)
        previous = previous_tag.lstrip("v")
        revision_range = f"{previous_tag}..HEAD"
    else:
        previous = os.environ.get("INITIAL_VERSION", "1.0.0")
        if not TAG_RE.fullmatch(previous):
            print("INITIAL_VERSION precisa estar no formato X.Y.Z", file=sys.stderr)
            sys.exit(2)
        revision_range = "HEAD"

    commits = git("log", "--format=%B%x00", revision_range).split("\x00")
    bump = 0  # sem release para docs/chore/ci-only changes
    for message in commits:
        message = message.strip()
        if not message:
            continue
        header = message.splitlines()[0]
        match = COMMIT_RE.match(header)
        breaking = bool(match and match.group(2)) or bool(BREAKING_RE.search(message))
        if breaking:
            bump = max(bump, 3)
        elif match and match.group(1).lower() == "feat":
            bump = max(bump, 2)
        elif match and match.group(1).lower() in {"fix", "perf"}:
            bump = max(bump, 1)

    major, minor, patch = map(int, previous.split("."))
    if bump == 3:
        next_version = f"{major + 1}.0.0"
    elif bump == 2:
        next_version = f"{major}.{minor + 1}.0"
    elif bump == 1:
        next_version = f"{major}.{minor}.{patch + 1}"
    else:
        print("should_release=false")
        print("version=")
        print(f"previous={previous}")
        return

    print("should_release=true")
    print(f"version={next_version}")
    print(f"previous={previous}")
    print(f"tag=v{next_version}")


if __name__ == "__main__":
    main()
