#!/usr/bin/env bash
set -euo pipefail

# Agent Architect — Local Auto-Detect Installer
# Detects installed AI CLIs on your machine and installs /architect cleanly.

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "============================================================"
echo "  Agent Architect — Auto-Detect Setup"
echo "============================================================"
echo ""
echo "==> Scanning installed AI CLI tools on this machine..."

HAS_AGY=$(command -v agy >/dev/null 2>&1 && echo "yes" || echo "no")
HAS_CLAUDE=$(command -v claude >/dev/null 2>&1 && echo "yes" || echo "no")
HAS_CODEX=$(command -v codex >/dev/null 2>&1 && echo "yes" || echo "no")
HAS_OPENCODE=$(command -v opencode >/dev/null 2>&1 && echo "yes" || echo "no")
HAS_BRIDGE=$( [[ -f "$HOME/.local/share/gemini-desktop-bridge/bridge.py" ]] && echo "yes" || echo "no" )

echo "  Antigravity (agy):       $HAS_AGY"
echo "  Claude Code (claude):    $HAS_CLAUDE"
echo "  Codex CLI (codex):       $HAS_CODEX"
echo "  OpenCode (opencode):     $HAS_OPENCODE"
echo "  Gemini Desktop Bridge:   $HAS_BRIDGE"
echo ""

echo "Choose installation target directory:"
echo "  1) Antigravity   ($HOME/.agents/skills/architect)"
echo "  2) Claude Code   ($HOME/.claude/skills/architect)"
echo "  3) Codex CLI     ($HOME/.codex/skills/architect)"
echo "  4) Custom path"
read -r -p "Select [1-4] (default 1): " choice

case "${choice:-1}" in
  1) TARGET="$HOME/.agents/skills/architect" ;;
  2) TARGET="$HOME/.claude/skills/architect" ;;
  3) TARGET="$HOME/.codex/skills/architect" ;;
  4) read -r -p "Enter target directory path: " TARGET ;;
  *) TARGET="$HOME/.agents/skills/architect" ;;
esac

if [[ -f "$TARGET/SKILL.md" ]]; then
  read -r -p "Existing SKILL.md found at $TARGET. Backup to SKILL.md.bak and continue? [y/N] " confirm
  if [[ ! "${confirm:-N}" =~ ^[Yy]$ ]]; then
    echo "Aborted without modifying existing skill."
    exit 0
  fi
  cp "$TARGET/SKILL.md" "$TARGET/SKILL.md.bak"
fi

mkdir -p "$TARGET/references"
cp "$SRC_DIR/SKILL.md" "$TARGET/SKILL.md"
cp "$SRC_DIR/references/acceptance-and-cli.md" "$TARGET/references/acceptance-and-cli.md"

if [[ ! -f "$TARGET/roster.md" ]]; then
  cp "$SRC_DIR/roster.example.md" "$TARGET/roster.md"
fi

echo ""
echo "Installed /architect to: $TARGET"
echo "  - SKILL.md"
echo "  - references/acceptance-and-cli.md"
echo "  - roster.md  (edit this file or generate one visually at https://yujunjoe-source.github.io/agent-architect/)"
echo ""
echo "Tip: Type '/architect' in your AI assistant to start orchestrating!"
