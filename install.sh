#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS=(
  "playable-3d-web-demo-pipeline"
  "browser-3d-lookdev-and-rendering"
  "browser-3d-verify-and-optimize"
)

install_to() {
  local target_dir="$1"
  mkdir -p "$target_dir"
  for skill in "${SKILLS[@]}"; do
    mkdir -p "$target_dir/$skill"
    cp "$SCRIPT_DIR/skills/$skill/SKILL.md" "$target_dir/$skill/SKILL.md"
  done
  echo "Installed ${#SKILLS[@]} skills to $target_dir"
}

if [ "$#" -gt 0 ]; then
  for dir in "$@"; do
    install_to "$dir"
  done
  exit 0
fi

# Default: install to Claude Code, Codex, and Cursor global skills directories
install_to "$HOME/.claude/skills"
install_to "$HOME/.codex/skills"
install_to "$HOME/.cursor/skills"
