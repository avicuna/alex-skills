#!/bin/sh
# Links this checkout into Claude Code, Codex, Cursor, and ~/.local/bin. Safe to re-run.
set -eu
cd "$(dirname "$0")"
repo=$PWD

for h in "$HOME/.claude/skills" "$HOME/.codex/skills"; do
  mkdir -p "$h"
  for s in skills/*/; do
    ln -sfn "$repo/${s%/}" "$h/$(basename "$s")"
  done
done
mkdir -p "$HOME/.claude/commands"
ln -sfn "$repo/commands/as-alex.md" "$HOME/.claude/commands/as-alex.md"

mkdir -p "$HOME/.claude/hooks"
for f in claude-hooks/*.sh claude-hooks/*.py; do
  [ -e "$f" ] || continue
  ln -sfn "$repo/$f" "$HOME/.claude/hooks/$(basename "$f")"
done

mkdir -p "$HOME/.codex"
ln -sfn "$repo/codex-hooks/hooks.json" "$HOME/.codex/hooks.json"

if [ -d "$HOME/.cursor" ] && { [ ! -e "$HOME/.cursor/hooks.json" ] || [ -L "$HOME/.cursor/hooks.json" ]; }; then
  ln -sfn "$repo/cursor-hooks/hooks.json" "$HOME/.cursor/hooks.json"
fi

if [ -d "$HOME/.cursor" ]; then
  plugin="$HOME/.cursor/plugins/local/alex-global"
  if [ ! -e "$plugin" ] && [ ! -L "$plugin" ]; then
    mkdir -p "$(dirname "$plugin")"
    ln -s "$repo/cursor-plugin" "$plugin"
  fi
fi

mkdir -p "$HOME/.local/bin"
for b in bin/prove-red-green bin/check-agent-diff bin/mine-sendbacks bin/weekly-review-history bin/check-field-note bin/rea-sandbox bin/with-secret; do
  [ -e "$b" ] || continue
  ln -sfn "$repo/$b" "$HOME/.local/bin/$(basename "$b")"
done

if [ -f "$HOME/.codex/AGENTS.personal.md" ]; then
  cat guidelines/AGENTS.md "$HOME/.codex/AGENTS.personal.md" > "$HOME/.codex/AGENTS.md"
else
  cp guidelines/AGENTS.md "$HOME/.codex/AGENTS.md"
fi

git config --global core.hooksPath "$repo/hooks"
echo "Linked skills, hooks, and bin helpers, rebuilt ~/.codex/AGENTS.md, set core.hooksPath to $repo/hooks"
