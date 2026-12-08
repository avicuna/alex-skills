#!/bin/sh
# Table test for protect-secrets.sh across Claude Code, Codex, and Cursor payloads.
H="${1:-$(dirname "$0")/protect-secrets.sh}"
fail=0; n=0
case_() {
  want=$1; tool=$2; field=$3; value=$4
  json=$(jq -nc --arg t "$tool" --arg f "$field" --arg v "$value" '{tool_name:$t, tool_input:{($f):$v}}')
  printf '%s' "$json" | "$H" >/dev/null 2>&1; got=$?
  n=$((n + 1))
  if [ "$got" != "$want" ]; then fail=$((fail + 1)); echo "FAIL want=$want got=$got: $tool $value"; fi
}

# File tools across Claude & Cursor
case_ 2 Read file_path /Users/alex/.secrets/env
case_ 2 Read path /Users/alex/.secrets/tokens.env
case_ 2 StrReplace path /repo/.env
case_ 2 Write path /repo/.env.local
case_ 2 Grep path /repo/secrets/prod.yaml
case_ 0 Read path /repo/.env.example
case_ 0 Read path /repo/src/app/secrets.py

# Codex apply_patch
case_ 2 apply_patch command "*** Begin Patch
*** Update File: .env.production"
case_ 2 apply_patch command "*** Begin Patch
*** Add File: /Users/alex/.secrets/test"
case_ 0 apply_patch command "*** Begin Patch
*** Update File: .env.example"

# Bash / Cursor Shell
case_ 2 Bash command "cat ~/.secrets/env"
case_ 2 Shell command "ls -la ~/.secrets/"
case_ 2 Bash command "source .env && pytest"
case_ 2 Shell command "git push --force origin feat/x"
case_ 2 Bash command "git push -f origin feat/x"
case_ 0 Bash command "git push --force-with-lease origin feat/x"
case_ 0 Shell command "with-secret API_KEY -- sh -c 'echo ok'"
case_ 0 Bash command "cat .env.example"

# Cursor preToolUse JSON output check
cursor_out=$(printf '{"cursor_version":"1.0","hook_event_name":"preToolUse","tool_name":"Read","tool_input":{"path":"/repo/src/a.ts"}}' | "$H")
n=$((n + 1))
if [ "$cursor_out" != '{"permission":"allow"}' ]; then
  fail=$((fail + 1))
  echo "FAIL cursor allow json: got '$cursor_out'"
fi

echo "$n cases, $fail failed"
[ "$fail" = 0 ]
