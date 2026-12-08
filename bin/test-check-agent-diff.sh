#!/bin/sh
# Self-test for check-agent-diff across law edits, skip markers, snapshots,
# and Python silent fallbacks.
set -eu
CAD="$(cd "$(dirname "$0")" && pwd)/check-agent-diff"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cd "$tmp"
git init -q -b main
git config user.email "test@example.com"
git config user.name "Test"
mkdir -p src tests/laws
cat > src/service.py <<'EOF'
def fetch_total(x: int) -> int:
    return x * 2
EOF
cat > tests/test_service.py <<'EOF'
def test_fetch_total():
    assert True
EOF
cat > tests/laws/test_law.py <<'EOF'
def test_law():
    assert 1 + 1 == 2
EOF
git add .
git commit -q -m "init"

# 1. Clean behavioral change passes
cat > src/service.py <<'EOF'
def fetch_total(x: int) -> int:
    if x < 0:
        raise ValueError("negative")
    return x * 2
EOF
ALLOW_LAW_EDITS= "$CAD" >/dev/null

# 2. Silent fallback in broad except fails
cat > src/service.py <<'EOF'
def fetch_total(x: int) -> int:
    try:
        return int(x) * 2
    except Exception:
        return 0
EOF
if ALLOW_LAW_EDITS= "$CAD" >/dev/null 2>&1; then
  echo "FAIL: silent fallback should fail" >&2
  exit 1
fi
git checkout -- src/service.py

# 3. Added @pytest.mark.skip fails
cat >> tests/test_service.py <<'EOF'
import pytest
@pytest.mark.skip("flaky")
def test_skipped():
    pass
EOF
if ALLOW_LAW_EDITS= "$CAD" >/dev/null 2>&1; then
  echo "FAIL: pytest.mark.skip should fail" >&2
  exit 1
fi
git checkout -- tests/test_service.py

# 4. Law edit without ALLOW_LAW_EDITS=1 fails
echo "# touched" >> tests/laws/test_law.py
if ALLOW_LAW_EDITS= "$CAD" >/dev/null 2>&1; then
  echo "FAIL: law edit should fail" >&2
  exit 1
fi
ALLOW_LAW_EDITS=1 "$CAD" >/dev/null
git checkout -- tests/laws/test_law.py

echo "check-agent-diff: 4/4 scenarios passed"
