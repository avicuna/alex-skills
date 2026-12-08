#!/bin/sh
# Self-test for rea-sandbox: verifies hardened docker flags, filename-preserving
# read-only mount, secret-path refusal, and disallowed subcommands without needing Docker.
set -eu
TOOL="$(cd "$(dirname "$0")" && pwd)/rea-sandbox"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/Sample.app"
touch "$tmp/sample.bin" "$tmp/.env" "$tmp/.env.example"

# 1. Dry-run produces hardened container invocation with preserved basename and :ro mount
OUT=$("$TOOL" --dry-run audit-release-exposure "$tmp/Sample.app" --json)
case "$OUT" in
  *"--network=none"*"--read-only"*"--cap-drop=ALL"*"--security-opt=no-new-privileges"*"/Sample.app:/target/Sample.app:ro"*"rea-sandbox:7.0.0"*"audit-release-exposure"*"/target/Sample.app"*"--json"*) ;;
  *) echo "FAIL: unexpected dry-run output: $OUT" >&2; exit 1 ;;
esac

# 2. Refuses .env file
if "$TOOL" --dry-run inspect-artifact "$tmp/.env" >/dev/null 2>&1; then
  echo "FAIL: should refuse .env target" >&2
  exit 1
fi

# 3. Allows .env.example
"$TOOL" --dry-run inspect-artifact "$tmp/.env.example" >/dev/null

# 4. Refuses setup/mcp/update subcommands
for bad in setup mcp update; do
  if "$TOOL" --dry-run "$bad" "$tmp/sample.bin" >/dev/null 2>&1; then
    echo "FAIL: should refuse subcommand $bad" >&2
    exit 1
  fi
done

# 5. Refuses missing target
if "$TOOL" --dry-run inspect-artifact "$tmp/does-not-exist.bin" >/dev/null 2>&1; then
  echo "FAIL: should refuse nonexistent target" >&2
  exit 1
fi

# 6. Respects REA_VERSION override
OUT_VER=$(REA_VERSION=7.1.0 "$TOOL" --build --dry-run)
case "$OUT_VER" in
  *"rea-sandbox:7.1.0"*"rea-agents@7.1.0"*"--omit=optional --ignore-scripts"*) ;;
  *) echo "FAIL: unexpected build dry-run output: $OUT_VER" >&2; exit 1 ;;
esac

echo "rea-sandbox: 6/6 scenarios passed"
