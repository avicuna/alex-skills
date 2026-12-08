#!/bin/sh
# PreToolUse / preToolUse hook for Claude Code, Codex, and Cursor.
# Blocks reading or editing secret files and plain force pushes, whichever
# tool the agent reaches for. Exit 2 blocks the call across all three harnesses.
input=$(cat)
cursor_ver=$(printf '%s' "$input" | jq -r '.cursor_version // empty' 2>/dev/null)

allow() {
  [ -n "$cursor_ver" ] && printf '{"permission":"allow"}\n'
  exit 0
}

block() {
  echo "protect-secrets: blocked, $1. Use with-secret NAME -- cmd if a key is needed, or ask the user to run it." >&2
  exit 2
}

# .env and .env.<anything>, except the checked-in example files.
is_env_name() {
  case "$1" in
    .env.example|.env.sample|.env.template|.env.dist) return 1 ;;
    .env|.env.*) return 0 ;;
  esac
  return 1
}

check_secret_path() {
  p=$1
  [ -n "$p" ] || return 0
  case "$p" in
    .secrets|.secrets/*|*/.secrets|*/.secrets/*|secrets/*|*/secrets/*)
      block "$p is in a secrets folder"
      ;;
  esac
  is_env_name "$(basename "$p")" && block "$p is an env file"
}

tool=$(printf '%s' "$input" | jq -r '.tool_name // empty' 2>/dev/null)

case "$tool" in
  Read|Edit|Write|NotebookEdit|Grep|StrReplace|MultiEdit|Delete|Glob)
    path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.path // .tool_input.notebook_path // .tool_input.target_directory // .tool_input.target_file // .file_path // empty' 2>/dev/null)
    check_secret_path "$path"
    ;;
  apply_patch)
    patch=$(printf '%s' "$input" | jq -r '.tool_input.command // .tool_input.patch // empty' 2>/dev/null)
    for target in $(printf '%s\n' "$patch" | sed -En 's/^\*\*\* (Add File|Update File|Delete File|Move to): //p'); do
      check_secret_path "$target"
    done
    ;;
  Bash|Shell)
    cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // .command // empty' 2>/dev/null)
    if printf '%s' "$cmd" | grep -Eq '(^|[^[:alnum:]_])\.secrets(/|[^[:alnum:]_.-]|$)'; then
      block "the command touches a .secrets folder"
    fi
    for name in $(printf '%s' "$cmd" | grep -Eo '(^|[[:space:]/"'"'"'=<(])\.env(\.[[:alnum:]_.-]+)?($|[[:space:]"'"'"';|&)>])' | grep -Eo '\.env(\.[[:alnum:]_.-]+)?'); do
      is_env_name "$name" && block "the command touches $name"
    done
    if printf '%s' "$cmd" | grep -Eq 'git[[:space:]]+push([[:space:]][^;&|]*)?[[:space:]](--force|-[[:alpha:]]*f[[:alpha:]]*)([[:space:]]|$)'; then
      block "plain force push. Use --force-with-lease on your own branch"
    fi
    ;;
esac
allow
