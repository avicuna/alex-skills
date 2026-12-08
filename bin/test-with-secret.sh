#!/bin/sh
# Self-test for with-secret: verifies env injection, stdout/stderr redaction,
# missing key failure, and exit code preservation.
set -eu
TOOL="$(cd "$(dirname "$0")" && pwd)/with-secret"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

envfile="$tmp/test.env"
cat > "$envfile" <<'EOF'
DEMO_SECRET="super-secret-value-123"
export OTHER_KEY='another-secret-456'
EOF

# 1. Injects secret and redacts stdout + stderr
OUT=$(WITH_SECRET_FILE="$envfile" "$TOOL" DEMO_SECRET OTHER_KEY -- sh -c 'echo "out=$DEMO_SECRET"; echo "err=$OTHER_KEY" >&2')
case "$OUT" in
  *"super-secret-value-123"*|*"another-secret-456"*)
    echo "FAIL: secret leaked in output: $OUT" >&2
    exit 1
    ;;
  *"out=[REDACTED:DEMO_SECRET]"*"err=[REDACTED:OTHER_KEY]"*) ;;
  *)
    echo "FAIL: unexpected output: $OUT" >&2
    exit 1
    ;;
esac

# 2. Preserves non-zero exit code of wrapped command
set +e
WITH_SECRET_FILE="$envfile" "$TOOL" DEMO_SECRET -- sh -c 'exit 7' >/dev/null 2>&1
rc=$?
set -e
[ "$rc" = 7 ] || { echo "FAIL: expected exit 7, got $rc" >&2; exit 1; }

# 3. Missing key exits 65
set +e
WITH_SECRET_FILE="$envfile" "$TOOL" NO_SUCH_KEY -- echo hi >/dev/null 2>&1
rc=$?
set -e
[ "$rc" = 65 ] || { echo "FAIL: expected exit 65 for missing key, got $rc" >&2; exit 1; }

echo "with-secret: 3/3 scenarios passed"
