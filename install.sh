#!/usr/bin/env bash
# Install or update the shmuel-* skills.
# Usage: ./install.sh [target]   (default target: ~/.claude/skills)
set -euo pipefail
shopt -s nullglob

src="$(cd "$(dirname "$0")" && pwd)/skills"
dest="${1:-$HOME/.claude/skills}"
mkdir -p "$dest"

for d in "$src"/shmuel-*/; do
  name="$(basename "$d")"
  rm -rf "${dest:?}/$name"
  cp -R "$d" "$dest/$name"
  echo "installed $name"
done

# Remove shmuel-* skills that no longer exist in this repo (renamed or deleted).
for d in "$dest"/shmuel-*/; do
  name="$(basename "$d")"
  if [ ! -d "$src/$name" ]; then
    rm -rf "${dest:?}/$name"
    echo "removed $name"
  fi
done
