#!/usr/bin/env bash
# Install or update the portmanteau skills (invequest, scenispec, slicetract, revjudge, docdiag, vericheck, execbook).
# Usage: ./install.sh [target]   (default target: ~/.claude/skills)
set -euo pipefail
shopt -s nullglob

src="$(cd "$(dirname "$0")" && pwd)/skills"
dest="${1:-$HOME/.claude/skills}"
mkdir -p "$dest"

skills=(invequest scenispec slicetract revjudge docdiag vericheck execbook)

for name in "${skills[@]}"; do
  if [ -d "$src/$name" ]; then
    rm -rf "${dest:?}/$name"
    cp -R "$src/$name" "$dest/$name"
    echo "installed $name"
  fi
done

# Remove legacy shmuel-* or obsolete skills from dest if present.
for d in "$dest"/shmuel-*/; do
  name="$(basename "$d")"
  rm -rf "${dest:?}/$name"
  echo "removed legacy $name"
done
