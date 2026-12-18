#!/bin/sh
set -eu
checker="$(cd "$(dirname "$0")" && pwd)/check-field-note"
if [ ! -x "$checker" ]; then
    printf 'FAIL: missing executable %s\n' "$checker" >&2
    exit 1
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cd "$tmp"
export HOME="$tmp/home"
unset FIELD_NOTES_DENYLIST
config="$HOME/.config/field-notes"
mkdir -p "$config" repo/area
git init -q repo
note=repo/area/sample-note-2026-12-08.md
scratch=scratch.md
cases=0

expect() {
    name=$1
    expected=$2
    diagnostic=$3
    shift 3
    status=0
    output=$("$checker" "$@" 2>&1) || status=$?
    if [ "$status" -ne "$expected" ]; then
        printf 'FAIL %s: expected status %s, got %s\n%s\n' "$name" "$expected" "$status" "$output" >&2
        exit 1
    fi
    case "$diagnostic" in
        '') [ -z "$output" ] || { printf 'FAIL %s: unexpected output\n%s\n' "$name" "$output" >&2; exit 1; } ;;
        *) case "$output" in
               *"$diagnostic"*) ;;
               *) printf 'FAIL %s: missing %s\n%s\n' "$name" "$diagnostic" "$output" >&2; exit 1 ;;
           esac ;;
    esac
    cases=$((cases + 1))
}

reject_output() {
    case "$output" in
        *"$1"*) printf 'FAIL %s: forbidden text in diagnostic\n' "$name" >&2; exit 1 ;;
    esac
}

write_note() {
    dest=$1
    shift
    {
        printf '# Sample note\n\nObserved 2026-12-08.\n\n'
        printf '%s\n' "$@"
        printf '\n## Sources\n\n- [Original paper](https://example.org/paper)\n'
    } > "$dest"
}

write_note "$note" 'A plain observation.'
cp "$note" "$scratch"
printf '[Sample](area/sample-note-2026-12-08.md)\n' > repo/README.md
expect missing-publish 2 '~/.config/field-notes/denylist.txt' "$note"
expect missing-draft 0 'WARNING' --draft "$note"
expect missing-allowed 0 'WARNING' --allow-missing-denylist "$note"
expect missing-strict 1 'WARNING' --draft --strict "$note"
printf 'T%s\n' 'BD' >> "$scratch"
expect missing-still-scans 1 'PLACEHOLDER' --draft "$scratch"
cp "$note" "$scratch"
expect explicit-missing 2 'denylist' --draft --denylist missing.txt "$note"
FIELD_NOTES_DENYLIST=missing.txt
export FIELD_NOTES_DENYLIST
expect env-missing 2 'denylist' --allow-missing-denylist "$note"
unset FIELD_NOTES_DENYLIST

printf '# sample config\n\nPrivate Widget\nre:hidden[0-9]+\n' > "$config/denylist.txt"
expect clean 0 '' --strict "$note"
write_note "$scratch" 'private widget and HIDDEN42.'
expect text-denylist 1 'DENYLIST' "$scratch"
reject_output 'Private Widget'
reject_output 'private widget'
reject_output 'HIDDEN42'
reject_output 'hidden[0-9]+'
write_note "$scratch" 'Private widgetry and sample config.'
expect word-boundary 0 '' "$scratch"

printf '["Array Entry"]\n' > "$config/denylist.json"
write_note "$scratch" 'array entry.'
expect json-array 1 'DENYLIST' "$scratch"
reject_output 'array entry'
write_note "$scratch" 'private widget.'
expect default-json-precedes-text 0 '' "$scratch"
FIELD_NOTES_DENYLIST="$config/denylist.txt"
export FIELD_NOTES_DENYLIST
expect env-precedes-default 1 'DENYLIST' "$scratch"
expect explicit-precedes-env 0 '' --denylist "$config/denylist.json" "$scratch"
unset FIELD_NOTES_DENYLIST

printf '{"terms":["Object Term"],"phrases":["Test Phrase"],"unambiguous":["Test Name"],"regex":["numbered[0-9]+"]}\n' > local.json
for term in 'object term' 'test phrase' 'test name' 'NUMBERED42'; do
    write_note "$scratch" "$term."
    expect json-object 1 'DENYLIST' --denylist local.json "$scratch"
    reject_output "$term"
done
printf 're:confidential[\n' > bad.txt
expect invalid-regex 2 'denylist' --draft --denylist bad.txt "$note"
reject_output 'confidential'
printf '{"regex":"confidential"}\n' > bad.json
expect invalid-json-shape 2 'denylist' --denylist bad.json "$note"
reject_output 'confidential'
printf 'Private Widget\n' > local
write_note "$scratch" 'PRIVATE WIDGET.'
expect plain-extensionless 1 'DENYLIST' --denylist local "$scratch"

printf '%s\n' 're:\bDEMO-[0-9]+\b' > tickets.txt
write_note "$scratch" 'DEMO-42'
expect bare-ticket 1 'DENYLIST' --denylist tickets.txt "$scratch"
write_note "$scratch" 'GPT-5 and UTF-8.'
expect public-identifiers 0 '' --strict "$scratch"
ticket=DEMO'-42'
attribution='Co-Authored''-By: Sample'
generated='Generated with ''Codex'
key='-----BEGIN ''RSA PRIVATE KEY-----'
synthetic=SampleOnlySyntheticValue
aws_suffix=SYNTHETICVALUEAB
while IFS='|' read -r rule line; do
    write_note "$scratch" "$line"
    expect "$rule" 1 "$rule" "$scratch"
done <<EOF
HOME_PATH|Saved under /Users/sample/notes.
HOME_PATH|Saved under /home/sample/notes.
HOME_PATH|Saved under C:\Users\Sample\Notes.
TMP_PREDICTABLE|Used \`/tmp/sample-note-research/data\` for the scratch clone.
SECRET_PATTERN|ghp_$synthetic
SECRET_PATTERN|github_pat_$synthetic
SECRET_PATTERN|glpat-$synthetic
SECRET_PATTERN|sk-$synthetic
SECRET_PATTERN|xoxb-$synthetic
SECRET_PATTERN|AKIA$aws_suffix
SECRET_PATTERN|$key
TICKET_ID|See ticket $ticket.
PLACEHOLDER|[NEEDS NUMBER]
PLACEHOLDER|[NEEDS SOURCE]
PLACEHOLDER|[LINK]
PLACEHOLDER|TODO: Add supporting detail.
PLACEHOLDER|The date is TBD.
RAW_LATEX|A formula \( x \).
RAW_LATEX|A formula \[ x \].
AI_ATTRIBUTION|$attribution
AI_ATTRIBUTION|$generated
EOF

write_note "$scratch" "[Tracker link](https://example.org/issues/$ticket)" "See <https://example.org/issues/$ticket>."
expect ticket-in-url 0 '' "$scratch"
write_note "$scratch" '[News](https://example.org/home/2026/story)' '[Files](https://example.org/Users/sample/repo)'
expect web-paths-are-not-local 0 '' "$scratch"
write_note "$scratch" '[Local note](file:///home/sample/note.md)'
expect file-url-is-local 1 'HOME_PATH' "$scratch"
write_note "$scratch" "[Tracker $ticket](https://example.org/issues/$ticket)"
expect ticket-in-link-label 1 'TICKET_ID' "$scratch"

write_note "$scratch" 'Text `\(x\)` and ``a ` \[y\] ``.' ' ````md' '\(z\)' '```' '\[x\]' '````' '~~~' '\[a\]' '~~~' '> “crucial”' 'A "robust" quote.' 'Inline `seamless —`.'
expect code-and-quote-exclusions 0 '' --strict "$scratch"
write_note "$scratch" '~~~' 'Fenced text.' '~~~' '\)'
expect after-fence 1 'RAW_LATEX' "$scratch"
printf '# Note\n\n## References\n\n[Source](https://example.org)\n' > "$scratch"
expect missing-date 1 'MISSING_PROVENANCE_DATE' "$scratch"
printf '# Note\n2026-12-08\n\n## Sources\n\nhttps://example.org\n\n## Other\n\n[Source](https://example.org)\n' > "$scratch"
expect missing-source-link 1 'MISSING_SOURCES' "$scratch"
printf '# Note\n2026-12-08\n\n## References\n\n### Papers\n\n[Source](<https://example.org/paper> "Title")\n' > "$scratch"
expect references 0 '' "$scratch"

cp "$note" repo/area/Bad.md
expect bad-filename 1 'BAD_FILENAME' --draft repo/area/Bad.md
expect standalone-filename 0 '' --draft "$scratch"
printf 'The path area/sample-note-2026-12-08.md is listed as text.\n' > repo/README.md
expect missing-index 1 'MISSING_README_INDEX' --repo-root repo "$note"
expect draft-skips-index 0 '' --draft "$note"
rm -f repo/README.md
expect missing-readme-file 1 'MISSING_README_INDEX' --repo-root repo "$note"
printf '[Sample](sample-note-2026-12-08.md)\n' > repo/README.md
expect bare-filename-link-rejected 1 'MISSING_README_INDEX' --repo-root repo "$note"
printf '[Sample](./area/sample-note-2026-12-08.md): notes from /Users/example/work\n' > repo/README.md
expect dirty-readme-index 1 'README.md:1: ERROR [HOME_PATH]' --repo-root repo "$note"
printf '[Sample](./area/sample-note-2026-12-08.md#summary)\n' > repo/README.md
expect indexed 0 '' "$note"

printf '{"term": ["SecretWord"]}\n' > "$tmp/bad-key.json"
expect unknown-json-key 2 'Cannot read denylist' --denylist "$tmp/bad-key.json" "$note"
printf '# comments only\n\n' > "$tmp/empty.txt"
expect empty-denylist 2 'Cannot read denylist' --denylist "$tmp/empty.txt" "$note"

write_note "$scratch" 'Route app/home/page/ and api/Users/list/ are relative.'
expect relative-home-and-users-paths 0 '' --strict "$scratch"

printf 'Private Widget\nre:^AnchoredLine$\n' > "$tmp/phrase.txt"
write_note "$scratch" 'Wrapped Private' 'Widget phrase.'
expect multiline-denylist-phrase 1 'DENYLIST' --denylist "$tmp/phrase.txt" "$scratch"
write_note "$scratch" 'Intro line.' 'AnchoredLine' 'Outro line.'
expect multiline-regex-anchors 1 'DENYLIST' --denylist "$tmp/phrase.txt" "$scratch"

printf '\357\273\277BomSecret\n' > "$tmp/bom.txt"
printf '\357\273\277# Sample note\n\nObserved 2026-12-08.\n\nContains BomSecret.\n\n## Sources\n\n- [Paper](https://example.org/p)\n' > "$scratch"
expect bom-denylist-and-note 1 'DENYLIST' --denylist "$tmp/bom.txt" "$scratch"
printf '\357\273\277# Sample note\n\nObserved 2026-12-08.\n\nClean note.\n\n## Sources\n\n- [Paper](https://example.org/p)\n' > "$scratch"
expect bom-clean-note 0 '' --denylist "$tmp/bom.txt" --strict "$scratch"

while IFS='|' read -r warning line; do
    write_note "$scratch" "$line"
    expect "$warning" 0 "$warning" "$scratch"
    expect "$warning-strict" 1 "$warning" --strict "$scratch"
done <<'EOF'
SECONDARY_RELAY|A peer-reviewed result [paper via blog](https://example.org/post).
SECONDARY_RELAY|An RCT [paper](https://www.researchgate.net/post).
LIST_A_EM_DASH|A — B — C.
LIST_A_HYPE|A crucial detail.
BOILERPLATE_REPEAT|A generic enterprise environment with unspecified constraints.
EOF

write_note "$scratch" 'A — B — C.'
expect em-dash-count 0 '2 em dashes' "$scratch"
write_note "$scratch" 'An RCT [original](https://example.org/medium.com).' '[Commentary](https://medium.com/review).' '[A writeup via blog](https://example.org).'
expect relay-boundaries 0 '' --strict "$scratch"
write_note "$scratch" '## Summary' 'A **2x faster** claim.'
expect summary-bold-stat 0 'UNSOURCED_HEADLINE_STAT' "$scratch"
write_note "$scratch" '## Practical verdict: results' 'The gain was 12%.' '## Other' 'The gain was 50%.'
expect verdict-stat 0 'UNSOURCED_HEADLINE_STAT' "$scratch"
write_note "$scratch" '## Summary' 'The gain was 12% [in the paper](https://example.org/paper).' 'My estimate is 2x.' 'An **inference**.' 'Product teams on **React**.' '- **Open gaps (as of 2026-12-07):** none.' '- **A label:**' '## Other' 'The gain was 50%.'
expect headline-exemptions 0 '' --strict "$scratch"
write_note "$scratch" 'See [Link](https://example.org/study) and literal `[NEEDS NUMBER]` in code.' 'Multi-harness test harness setup.'
expect real-link-and-harness-noun 0 '' --strict "$scratch"
write_note "$scratch" 'We aim to harness new tools.'
expect hype-harness-verb 0 'LIST_A_HYPE' "$scratch"

paragraph='This paragraph describes a repeatable lab observation and is deliberately long enough to count as shared boilerplate. Each copy keeps the same wording and punctuation so we can distinguish a real duplicate from adjacent text in the note.'
write_note "$note" "$paragraph"
for i in 1 2; do
    write_note "repo/area/other-$i-2026-12-08.md" "$paragraph"
done
expect two-other-notes 0 '' --strict "$note"
write_note repo/area/other-3-2026-12-08.md "$paragraph"
expect three-other-notes 0 'BOILERPLATE_REPEAT' "$note"
expect multiple-notes 1 'BAD_FILENAME' --draft "$scratch" repo/area/Bad.md
expect usage 2 'usage:' --strict

printf 'check-field-note: %s/%s scenarios passed\n' "$cases" "$cases"
