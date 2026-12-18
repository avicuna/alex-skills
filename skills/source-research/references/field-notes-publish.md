# Publishing to field-notes

The shared local-context, fit, sanitization, and publishing contract for `tech-deep-dive` and `topic-deep-dive` (their Phase 3 and 4). Use Phase 3 for any fit assessment, chat-only or published. Run Phase 4 only when saving or publishing a note to `field-notes`.

Use the local `field-notes` checkout (default `$HOME/Dev/field-notes`) if available. Treat every commit as public. When the checkout is absent, skip that context and report the gap.

## Phase 3: Local context and fit

### Bounded context read

Read only what bears on the topic. Never read every note in the repo.

1. Read `$HOME/Dev/field-notes/README.md` (the index).
2. Pick 5-10 domain keywords and search: `rg -l -i -e '<kw1>' -e '<kw2>' "$HOME/Dev/field-notes"`.
3. Open only the notes that are directly relevant, typically 2-6. Skim the rest of the hits by title.
4. If available, read the current workspace’s memory index, then open only the project memories that relate to the topic.
5. In the working output (not the note), list the paths read so the selection can be checked.

If an existing note already covers the topic, update it instead of adding a new file.

### Honest fit

- Say what fits, where, and why, from what was actually read.
- `No personal/enterprise fit; skip` is an acceptable answer. Write it and move on.
- No fixed set of fit buckets to fill. Write only the fits that exist.
- No stock paragraph about the enterprise setup. If a constraint matters, state the specific constraint in one line.

### Private vs public split

- Specifics that tie to the user's employer, team, internal systems, colleagues, or private projects stay in private memory (`~/.claude/projects/.../memory/`), not in the note.
- The shared note keeps the general lesson: what the thing is, what the evidence says, when it fits a setup like this, when it does not.
- If the private part is the only useful part, skip the note and keep the finding local. Only save a memory when asked.

## Phase 4: Gates, branch, PR

### Gate 1: mechanical check (mandatory)

```sh
check-field-note --draft <note.md>   # while drafting: skips README check, warns if denylist is missing
check-field-note <note.md>           # before commit: add the README.md index line first; checks both and fails closed
check-field-note --strict <note.md>  # optional: warnings become errors
```

- Exit `0` pass, `1` validation failure, `2` usage error or missing denylist.
- Publish mode exits `2` if the denylist is missing, unreadable, or empty. The default locations are `~/.config/field-notes/denylist.json`, `denylist.txt`, or `denylist`; `FIELD_NOTES_DENYLIST` and `--denylist` override them. Do not bypass it with `--allow-missing-denylist`; ask the user to fix or set up the denylist.
- Keep project prefixes in the private denylist, e.g. `re:\bDEMO-[0-9]+\b` for bare ticket IDs. The built-in check only recognizes IDs labeled as a ticket, issue or tracker.
- Fix every error. Fix warnings unless there is a stated reason to keep one.
- Add the note's `README.md` index line before running publish mode, since publish mode checks both the note and the matching `README.md` index line for denylist terms, secrets, ticket IDs, and local paths.

### Gate 2: identifying-combination check (mandatory, manual)

The mechanical check catches single terms. It cannot catch combinations. Re-read the whole note **and** the new or updated `README.md` index line and ask:

> Could a reader combine harmless public details here (project names, hardware, tools, team size, internal-sounding workflow constraints, locations, dates) to identify the employer or a specific person?

If yes, generalize or remove details until the answer is no. Record in the working output that this check was done and what, if anything, was changed.

### Branch, commit, PR

Only when the user asked to publish.

1. Branch from the up-to-date default branch: `docs/<topic-slug>`.
2. Add or update the note at `<area>/<slug>-YYYY-MM-DD.md`.
3. Add one line for the note to `README.md` in the same commit.
4. Follow the target repo’s commit and PR conventions. Omit private ticket IDs.
5. Open the PR with the host's PR tool (T3 `pull_request_create`, `gh pr create`, or the GitHub MCP). Give the full PR URL in the reply.
6. Mention `/preview <path>` once for the note.

### Confirm publication after merge

Keep the existing approval boundary for merging. An open branch or pending review is not a live publication. If the optional local reader is configured, once the merge is confirmed run this check for the full merged commit ID and each new or updated note path relative to the repository.

~~~sh
bun "$HOME/Dev/field-notes-reader/host/confirm.ts" "$merge_sha" "$note_path"
~~~

Pass additional paths as separate arguments. A zero exit confirms the live reader report for that revision. Include the direct reading link for each note, the revision, the actual edition or original-only result, and the source-link count. Describe this as server-side verification and include any warning about local access. Only claim a device test if one ran.

If the check fails, distinguish a successful GitHub merge from an unconfirmed library update. Investigate the reported issue and retry within scope. If the branch moved ahead, verify the intended changes survived in the new revision before checking that revision. If the helper or SSH access is unavailable, say which part remains unverified. Never infer success from a merge alone.
