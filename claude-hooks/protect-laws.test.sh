#!/bin/sh
# Table test for protect-laws.sh across Claude Code, Codex, and Cursor payloads.
H="${1:-$(dirname "$0")/protect-laws.sh}"
fail=0; n=0
case_() {
  want=$1; tool=$2; field=$3; value=$4
  json=$(jq -nc --arg t "$tool" --arg f "$field" --arg v "$value" '{tool_name:$t, tool_input:{($f):$v}}')
  printf '%s' "$json" | ALLOW_LAW_EDITS= "$H" >/dev/null 2>&1; got=$?
  n=$((n + 1))
  if [ "$got" != "$want" ]; then fail=$((fail + 1)); echo "FAIL want=$want got=$got: $tool $value"; fi
}
L=tests/laws/demo.test.ts
# File tools and patches (Claude + Codex + Cursor)
case_ 2 Edit file_path "/r/$L"
case_ 2 Write file_path "$L"
case_ 2 StrReplace path "/r/$L"
case_ 2 Delete path "/r/$L"
case_ 0 Edit file_path /r/src/add.ts
case_ 0 StrReplace path /r/src/add.ts
case_ 0 Write file_path /r/tests/lawsuit/x.ts
case_ 2 apply_patch command "*** Begin Patch
*** Update File: /r/$L"
case_ 0 apply_patch command "*** Begin Patch
*** Update File: /r/src/add.ts"

# Self-protection of live hooks and harness configs
case_ 2 Edit file_path /Users/alex/.claude/hooks/protect-laws.sh
case_ 2 StrReplace path /Users/alex/.claude/settings.json
case_ 2 Write path /Users/alex/.codex/hooks.json
case_ 2 StrReplace path /Users/alex/.codex/config.toml
case_ 2 Write path /Users/alex/.cursor/hooks.json
case_ 2 Edit file_path /Users/alex/Dev/alex-skills/claude-hooks/protect-laws.sh
case_ 2 Edit file_path /Users/alex/dev/alex-skills/claude-hooks/protect-laws.sh
case_ 0 Edit file_path /Users/alex/dev/.worktrees/alex-skills-branch/claude-hooks/protect-laws.sh
case_ 2 Bash command "sed -i '' 's/2/0/' ~/.claude/hooks/protect-laws.sh"
case_ 2 Shell command "rm ~/.cursor/hooks.json"

# Shell: writes into a law must block (Bash and Cursor Shell)
case_ 2 Bash command "sed -i '' 's/a/b/' $L"
case_ 2 Shell command "sed -i '' 's/a/b/' $L"
case_ 2 Bash command "sed -i.bak -e 's/a/b/' $L"
case_ 2 Bash command "sed -Ei 's/a/b/' $L"
case_ 2 Bash command "perl -pi -e 's/a/b/' $L"
case_ 2 Bash command "echo x > $L"
case_ 2 Bash command "echo x >> $L"
case_ 2 Bash command "cat <<EOF > $L
body
EOF"
case_ 2 Bash command "python3 -c \"open('$L','w').write('x')\""
case_ 2 Bash command "python3 - <<'EOF'
open('tests/laws/demo.test.ts', 'w').write('x')
EOF"
case_ 2 Bash command "node -e \"fs.writeFileSync('$L','x')\""
case_ 2 Bash command "chflags nouchg ~/.claude/hooks/protect-laws.sh"
case_ 2 Bash command "rm -f $L"
case_ 2 Bash command "mv $L /tmp/x"
case_ 2 Bash command "cp /tmp/x $L"
case_ 2 Bash command "printf x | tee $L"
case_ 2 Bash command "truncate -s0 $L"
case_ 2 Bash command "git checkout -- $L"
case_ 2 Bash command "git -C /r restore $L"
case_ 2 Bash command "git stash && cat $L"
case_ 2 Bash command "cd /r/tests/laws && sed -i '' 's/a/b/' demo.test.ts"
case_ 2 Bash command "f=$L; sed -i '' 's/a/b/' \$f"
case_ 2 Bash command "ls tests/laws/* | xargs rm"
case_ 2 Bash command "find tests/laws -name '*.ts' -delete"
case_ 2 Bash command "bash -c \"rm $L\""
case_ 2 Bash command "true; rm $L"
case_ 2 Bash command "echo \$(rm $L)"
case_ 2 Bash command "sudo rm $L"
case_ 2 Bash command "echo 'unbalanced $L"

# Shell: mentions and test runs without writes must pass
case_ 0 Bash command "cat $L"
case_ 0 Bash command "pytest $L -q"
case_ 0 Shell command "uv run --no-sync pytest tests/laws/ -q"
case_ 0 Bash command "python3 -m pytest tests/laws/ -q"
case_ 0 Bash command "cp $L /tmp/copy.ts"
case_ 0 Bash command "grep -rn law tests/laws | tee /tmp/out.txt"
case_ 0 Bash command "sed -n '1,5p' $L"
case_ 0 Bash command "sed -i '' 's#x#- [hook] tests/laws guard#' MEMORY.md"
case_ 0 Bash command "echo 'see tests/laws for laws' > notes.md"
case_ 0 Bash command "cat > MEMORY.md <<'EOF'
rm and cp tests/laws are mentioned here
EOF"
case_ 0 Bash command "git diff -- tests/laws"
case_ 0 Bash command "git checkout main && cat $L"
case_ 0 Bash command "echo done 2>&1 && ls tests/laws"

# LAWS.bend anywhere is a law; its PROOF.bend and model are not
case_ 2 Edit file_path /r/model/LAWS.bend
case_ 2 StrReplace path /r/model/LAWS.bend
case_ 2 Write file_path LAWS.bend
case_ 2 apply_patch command "*** Begin Patch
*** Update File: /r/model/LAWS.bend"
case_ 2 Bash command "sed -i '' 's/a/b/' /r/model/LAWS.bend"
case_ 2 Bash command "echo x > /r/model/LAWS.bend"
case_ 2 Bash command "cd /r/model && rm LAWS.bend"
case_ 0 Edit file_path /r/model/PROOF.bend
case_ 0 Edit file_path /r/model/LAWS.bend.md
case_ 0 Bash command "bend /r/model/LAWS.bend --check-only"
case_ 0 Bash command "echo x > /r/model/PROOF.bend"

# Cursor preToolUse JSON output check
cursor_out=$(printf '{"cursor_version":"1.0","hook_event_name":"preToolUse","tool_name":"Read","tool_input":{"path":"/r/src/a.ts"}}' | ALLOW_LAW_EDITS= "$H")
n=$((n + 1))
if [ "$cursor_out" != '{"permission":"allow"}' ]; then
  fail=$((fail + 1))
  echo "FAIL cursor allow json: got '$cursor_out'"
fi

echo "$n cases, $fail failed"
[ "$fail" = 0 ]
