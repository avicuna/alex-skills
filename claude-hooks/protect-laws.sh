#!/bin/sh
# PreToolUse / preToolUse hook for Claude Code, Codex, and Cursor.
# Blocks agent writes to:
#   1. Property laws: anything under tests/laws/ and any LAWS.bend
#   2. Hook & harness configs: ~/.claude/hooks/, ~/.claude/settings*.json,
#      ~/.codex/hooks.json, ~/.codex/config.toml, ~/.cursor/hooks*, and
#      the live ~/Dev/alex-skills/(claude-hooks|hooks)/ symlink targets.
# Exit 2 blocks the call across Claude Code, Codex, and Cursor.
# A human session started with ALLOW_LAW_EDITS=1 may edit them.
# Tests: sh ~/.claude/hooks/protect-laws.test.sh
input=$(cat)
[ -n "${PROTECT_LAWS_LOG:-}" ] && printf '%s\n' "$input" >>"$PROTECT_LAWS_LOG"

cursor_ver=$(printf '%s' "$input" | jq -r '.cursor_version // empty' 2>/dev/null)
allow() {
  [ -n "$cursor_ver" ] && printf '{"permission":"allow"}\n'
  exit 0
}

[ "${ALLOW_LAW_EDITS:-}" = 1 ] && allow

tool=$(printf '%s' "$input" | jq -r '.tool_name // empty' 2>/dev/null)
block() {
  echo "protect-laws: blocked, $1. Laws (tests/laws/, LAWS.bend) and hook configs are mine to change: stop and ask me, naming the file and why." >&2
  exit 2
}

check_path() {
  p=$1
  [ -n "$p" ] || return 0
  case "$p" in
    tests/laws/*|*/tests/laws/*|tests/laws|*/tests/laws|LAWS.bend|*/LAWS.bend)
      block "$p is a law"
      ;;
    .claude/hooks/*|*/.claude/hooks/*|.claude/hooks|*/.claude/hooks|\
    .claude/settings.json|*/.claude/settings.json|.claude/settings.local.json|*/.claude/settings.local.json|\
    .codex/hooks.json|*/.codex/hooks.json|.codex/config.toml|*/.codex/config.toml|\
    .cursor/hooks.json|*/.cursor/hooks.json|.cursor/hooks/*|*/.cursor/hooks/*|.cursor/hooks|*/.cursor/hooks|\
    */[Dd]ev/alex-skills/claude-hooks/*|*/[Dd]ev/alex-skills/hooks/*)
      block "$p is a protected hook or harness config"
      ;;
  esac
}

case "$tool" in
  Edit|Write|NotebookEdit|StrReplace|MultiEdit|Delete)
    path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.path // .tool_input.notebook_path // .tool_input.target_file // .file_path // empty' 2>/dev/null)
    check_path "$path"
    ;;
  apply_patch)
    patch=$(printf '%s' "$input" | jq -r '.tool_input.command // .tool_input.patch // empty' 2>/dev/null)
    if printf '%s\n' "$patch" | grep -Eq '^\*\*\* (Add File|Update File|Delete File|Move to): (.*/)?(tests/laws/|LAWS\.bend$|\.claude/(hooks/|settings(\.local)?\.json$)|\.codex/(hooks\.json|config\.toml)$|\.cursor/hooks(\.json$|/)|[Dd]ev/alex-skills/(claude-hooks|hooks)/)'; then
      block "the patch changes a law or protected hook config"
    fi
    ;;
  Bash|Shell)
    cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // .command // empty' 2>/dev/null)
    printf '%s' "$cmd" | grep -Eq 'tests/laws|LAWS\.bend|\.claude/(hooks|settings)|\.codex/(hooks|config)|\.cursor/hooks|alex-skills/(claude-hooks|hooks)' || allow
    # Only the paths a command writes to count, so a law path that is merely
    # mentioned (in a sed script, an echo, a heredoc body to a regular file) doesn't block.
    # A write target we can't resolve ($var, `...`, inline script, unparseable) blocks.
    why=$(printf '%s' "$cmd" | python3 -I "$(dirname "$0")/protect-laws-bash.py") || why="the command could not be checked"
    [ -n "$why" ] && block "$why"
    ;;
esac
allow
