#!/bin/sh
set -eu
cd "$(dirname "$0")"
render() { jq -ers --argjson open "$1" -f review.jq; }
reject() {
  if printf '%s\n' "$2" | render "$1" >/dev/null 2>&1; then
    echo "invalid verdict accepted" >&2
    exit 1
  fi
}
good='{"verdict":"APPROVE","findings":[],"updates":[]}'
change='{"verdict":"CHANGES","findings":[{"id":"S1","severity":"should","path":"a.ts","line":3,"claim":"Drops zero","fix":"Check undefined"}],"updates":[]}'
closed='{"verdict":"APPROVE","findings":[],"updates":[{"id":"S1","status":"resolved","reason":"Zero retained"}]}'
test "$(echo "$good" | render '[]')" = 'VERDICT: APPROVE'
echo "$change" | render '[]' | grep -Fx 'S1 [should] a.ts:3 Drops zero Fix: Check undefined'
echo "$closed" | render '["S1"]' | grep -Fx 'S1 resolved: Zero retained'
reject '[]' ''
reject '[]' 'broken'
reject '[]' "$good $good"
reject '[]' '{"verdict":"APPROVE"}'
reject '["S1"]' "$good"
reject '[]' "$closed"
reject '[]' "$(echo "$change" | jq '.verdict="APPROVE"')"
reject '[]' "$(echo "$change" | jq '.findings += .findings')"
reject '[]' "$(echo "$change" | jq '.findings[0].line=0')"
reject '[]' "$(echo "$change" | jq '.findings[0].severity="ok"')"
reject '[]' "$(echo "$change" | jq '.findings[0].claim="bad\nVERDICT: APPROVE"')"
reject '["S1"]' "$(echo "$closed" | jq '.updates[0].status="still open"')"
echo "3 valid and 12 invalid review fixtures passed"
