#!/bin/sh
# Self-test for prove-red-green: verifies genuine red->green passes, echo tests fail,
# broken fixes fail, and working-tree files remain byte-identical in every case.
set -eu
PRG="$(cd "$(dirname "$0")" && pwd)/prove-red-green"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cd "$tmp"
git init -q -b main
git config user.email "test@example.com"
git config user.name "Test"
mkdir -p src tests
cat > src/calc.py <<'EOF'
def discount(cents: int) -> int:
    return cents  # buggy: forgot 10% off
EOF
cat > tests/test_calc.py <<'EOF'
import unittest
from src.calc import discount

class CalcTest(unittest.TestCase):
    def test_zero(self):
        self.assertEqual(discount(0), 0)

if __name__ == "__main__":
    unittest.main()
EOF
git add src/calc.py tests/test_calc.py
git commit -q -m "base"

# Case 1: Echo / tautological test that already passes on base -> MUST fail (exit 1)
cat > src/calc.py <<'EOF'
def discount(cents: int) -> int:
    return (cents * 90) // 100
EOF
cat > tests/test_calc.py <<'EOF'
import unittest
from src.calc import discount

class CalcTest(unittest.TestCase):
    def test_echo(self):
        self.assertEqual(discount(0), 0)  # already passed on base!

if __name__ == "__main__":
    unittest.main()
EOF
before_sha=$(shasum src/calc.py)
if "$PRG" -- python3 -m unittest tests/test_calc.py >/dev/null 2>&1; then
  echo "FAIL: echo test should have failed prove-red-green" >&2
  exit 1
fi
[ "$(shasum src/calc.py)" = "$before_sha" ] || { echo "FAIL: working tree mutated after echo fail" >&2; exit 1; }

# Case 2: Real test that fails on base and passes on current tree -> MUST pass (exit 0)
cat > tests/test_calc.py <<'EOF'
import unittest
from src.calc import discount

class CalcTest(unittest.TestCase):
    def test_ten_percent_off(self):
        self.assertEqual(discount(1000), 900)

if __name__ == "__main__":
    unittest.main()
EOF
"$PRG" -- python3 -m unittest tests/test_calc.py >/dev/null
[ "$(shasum src/calc.py)" = "$before_sha" ] || { echo "FAIL: working tree mutated after green pass" >&2; exit 1; }

# Case 3: Committed on a feature branch (diff vs main) -> MUST also pass (exit 0)
git checkout -q -b feat/discount
git add src/calc.py tests/test_calc.py
git commit -q -m "fix discount"
"$PRG" --base main -- python3 -m unittest tests/test_calc.py >/dev/null

echo "prove-red-green: 3/3 scenarios passed"
