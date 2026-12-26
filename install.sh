#!/usr/bin/env bash
# Install or update portmanteau skills (invequest, scenispec, slicetract, revjudge, docdiag, vericheck, execbook).
# Compatible with Linux and macOS.
# Usage: ./install.sh [target_dir]
set -euo pipefail
shopt -s nullglob

src="$(cd "$(dirname "$0")" && pwd)/skills"

echo "Select target AI assistant CLI:"
echo "  1) Claude Code (default)"
echo "  2) Gemini CLI"
read -r -p "Enter choice [1/2] (default 1): " choice
choice="${choice:-1}"

if [ "$choice" = "2" ]; then
  dest="${1:-$HOME/.gemini/skills}"
  cli_name="Gemini CLI"
else
  dest="${1:-$HOME/.claude/skills}"
  cli_name="Claude Code"
fi

echo "Installing skills for $cli_name to $dest..."
mkdir -p "$dest"

skills=(invequest scenispec slicetract revjudge docdiag vericheck execbook)

for name in "${skills[@]}"; do
  if [ -d "$src/$name" ]; then
    rm -rf "${dest:?}/$name"
    cp -R "$src/$name" "$dest/$name"
    echo "  [installed] $name"
  fi
done

echo "Installation complete!"
