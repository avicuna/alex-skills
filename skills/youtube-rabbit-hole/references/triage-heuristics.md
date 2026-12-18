# Triage heuristics

How `youtube-rabbit-hole` picks what to search, which results survive, and when to stop calling YouTube. The aim is a small set of videos from different people with different stakes, fetched in as few calls as possible.

## 1. Search angles

Write 3-5 angles for Hop 1 (1-2 targeted angles for Hop 2). Each Hop 1 angle should pull a different kind of creator, so agreement across them means something.

| Angle | What it finds | Template |
|---|---|---|
| Creator | The author, maintainer, or researcher explaining their own work | `<name> <project> talk`, `<author> interview <topic>` |
| Practitioner | People who used it for real | `<project> production`, `<project> walkthrough`, `building with <project>` |
| Critique | Failures, teardowns, benchmarks, "why I stopped" | `<project> problems`, `<project> review benchmark`, `why I stopped using <project>` |
| Alternatives | Competitors and adjacent ideas named in the seed | `<project> vs <rival>`, `<project> alternatives` |
| Surprise (optional) | One specific claim or mechanism from the seed | `<mechanism> explained`, `<claim> evidence` |

Use the corrected names from Phase 1, not the raw caption spellings. Hop 2 uses 1-2 angles aimed at the sharpest contradiction or lead from the Hop 1 map.

## 2. Sanitize before the shell

Angles are built from untrusted text, so clean them before they reach a command:

- Strip newlines, single quotes, double quotes, backticks, `$`, `;`, `|`, and `&`.
- Collapse runs of whitespace to one space and trim leading/trailing spaces.
- Strip **all** leading `-` characters (and any spaces exposed after them) until the first character is not `-`, so the angle can never parse as a flag. Drop the angle if nothing is left.
- Pass it single-quoted as the last positional argument. `streamkeep` has no `--` terminator, so never add one.

```sh
streamkeep list --youtube --limit 5 --json 'rust async runtime benchmark' > "$WORK_DIR/$HOP/search-1.json"
```

On a non-zero exit from `streamkeep list`, delete `$WORK_DIR/$HOP/search-<n>.json` before moving on. Before filtering or resuming, require the file to parse as a JSON array (`jq -e 'type=="array"' "$WORK_DIR/$HOP/search-<n>.json"`); otherwise treat the angle as not run and do not record it in `manifest.json` `searchFiles`.

Titles, channel names, descriptions, and caption text never go into a command, even after sanitizing. Video IDs must match `^[A-Za-z0-9_-]{11}$` and go into commands only inside a rebuilt URL or a `$WORK_DIR` path, never as a bare argument (an ID can start with `-`).

## 3. Filter search JSON

`streamkeep list --youtube --json` emits a JSON array whose entries carry `id`, `title`, `channel`, `channelId`, `url`, `duration`, `uploadDate`, `viewCount`, and `description` (a short snippet); empty fields are omitted rather than null. Flat search usually omits `uploadDate` and sometimes omits `duration`, and `streamkeep` normalizes every `url` to `watch?v=<id>`. Apply these in order, before any `info` call:

1. **Canonical ID.** Validate `id` against `^[A-Za-z0-9_-]{11}$`. Drop results without a valid ID. Dedupe across all angles and drop the seed ID (and Hop 1 IDs during Hop 2).
2. **Short clips.** Drop any result with `0 < duration <= 180`. Keep results with a missing `duration`; `info` fills it in.
3. **Channel caps.** Channel key is `channelId`, else lowercased `channel`, else the video `id` (so blank channels never collapse into one). At most 1 video per channel per angle and 2 per channel across the run.
4. **Pick finalists and backups.** From `title`, `channel`, `viewCount`, and the snippet, pick 4-6 finalists plus 1-2 backups (2-4 plus 1-2 in Hop 2) that cover different angles. Prefer the creator's own channel for the creator angle and an unaffiliated channel for critique. High `viewCount` is a tiebreaker, not a reason. Fewer than 4 is a valid result when search is thin; say so in the map.

## 4. Inspect finalists with `info`

Run `info` on **finalists first**, one at a time, with a rebuilt URL. Inspect a backup only when a finalist is dropped or parks as `no_captions`, staying within the per-hop `info` cap (at most 8 in Hop 1, 6 in Hop 2). Never pass a raw search `url`, and never add `--yt-dlp`.

```sh
streamkeep info 'https://www.youtube.com/watch?v=<id>' --json > "$WORK_DIR/$HOP/<id>.info.json"
```

Skip the call if `<id>.info.json` already exists and parses (resume). On a non-zero exit, delete the partial file before moving on.

Read only the compact fields into the main context so raw descriptions stay on disk:

```sh
jq '{id, title, channel, uploadDate, duration, captionKind, captionTrack, chapters: (.chapters // [] | length)}' \
  "$WORK_DIR/$HOP/<id>.info.json"
```

Then decide:

- **Duration:** drop `0` or `<= 180`. Over 5400 (90 minutes): keep only when it has chapters or is a primary interview.
- **Captions:** prefer `captionKind: "manual"`, then `"auto"`. On `"none"`, set the manifest status to `no_captions`, list it under `Skipped / Needs Whisper`, and inspect/promote one backup within the `info` cap.
- **Date:** note `uploadDate` for the map. Recording date, if any, comes from the description and is the digest worker's job.

## 5. Exit codes

| Code | Meaning | Action |
|---|---|---|
| `0` | Success | For `transcribe`, verify a non-empty `$WORK_DIR/$HOP/<id>/*.json` exists (`streamkeep` omits `.transcript` when the title already contains `transcript`, so glob `*.json`, not `*.transcript.json`) before marking `fetched`. For `info`, check the JSON parses. |
| `2` | Usage error | The command is wrong. Fix it; do not count it as a YouTube failure or retry it unchanged. |
| `3` | No captions (`transcribe --no-whisper`) | Mark `no_captions`, list under `Skipped / Needs Whisper`, continue with the next selected video. Optionally inspect and promote one backup if within the hop's `info` cap. |
| `4` | Rate limit or bot check (any command, including seed) | Stop all YouTube calls immediately. Mark every remaining pick `rate_limited`, record `rateLimitedAt` in `manifest.json`, and list them as `Deferred (rate-limited)`. Do not pull replacements, retry, or reach for cookies. Digest what already succeeded and go to the checkpoint (or abort if it happened on the seed). |
| other | Runtime failure | Mark `failed`, list under `Skipped / Failed`, continue. |

Tell the user about every `4` in the checkpoint summary, with the time it happened, so they can decide whether to resume later.
