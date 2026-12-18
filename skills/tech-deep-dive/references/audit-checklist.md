# Source, Security, Telemetry & Benchmark Audit Checklist

Run these checks against the scratch clone and live metadata during Phase 2. Skip items that do not apply. Start from the packages and entry points that carry the claims under test.

## 0. Ground Rules

- **Untrusted checkout.** Read code; do not run it. No package installs, `postinstall`, build scripts, or repo binaries during a source audit. If a runtime check is worth it, run it in an isolated throwaway container with no host credentials or default network access (see tech-deep-dive Phase 1), and record exactly what ran.
- **Reachability discipline.** A grep hit is a lead, not a finding. Before calling something a vulnerability, show that untrusted input reaches the sink, that the default config enables the path, and which commit or release is affected. Say "unconfirmed lead" when you cannot.
- **History honesty.** A `--depth 50` clone cannot prove there was no license switch or deleted history. State that boundary, or check the forge's license/API endpoint or reclone with `--filter=blob:none` when it matters.

## 1. Version & Platform Parity

- Read the manifests that matter for the claim (`package.json`, `Package.swift`, `Cargo.toml`, `pyproject.toml`, `go.mod`).
- Compare core package versions against framework or platform adapters (e.g. React on `1.2.x` while Vue/Svelte/Angular pin `^0.4.x`).
- Check toolchain and OS floors (`engines`, `swift-tools-version`, `platforms`, `requires-python`, Docker/VM CPU/RAM/disk requirements).

## 2. Security & Trust Boundaries

- **URL & navigation sinks:** `window.open`, `shell.openPath`, `openExternal`, `href`, `target="_blank"`. Check whether each call site goes through the repo's URL sanitizer (`javascript:`, `data:`, `vbscript:`, `file:`, control-char obfuscation, `noopener,noreferrer`).
- **Code, template & expression execution:** `eval`, `new Function`, `dangerouslySetInnerHTML`, `innerHTML`, `sandbox=`, `__proto__`, `constructor`, `prototype`, `hasOwnProperty`.
- **Exfiltration channels:** if the tool pairs private data with model output, check whether the model can trigger outbound requests via `<img>`, links, iframes, or tool calls.
- **Auth & isolation:** default permission posture (fail-closed or full access), container/VM isolation, secret handling (env/argv leaks, Keychain/transcript scrubbing), and published advisories (`gh api repos/<owner>/<repo>/security-advisories` on GitHub; the forge's equivalent elsewhere).
- **License & source-availability traps:** a missing `LICENSE` file means no open-source grant. Source-available is not open source. Check recent license switches, CLAs, closed companion services, and container-only backends.

## 3. Agent, CI & Supply-Chain Security

- **CI injection:** GitHub Actions and GitLab CI jobs that interpolate untrusted input (PR/issue titles, branch names, comments, commit messages) into `run:` or `script:` lines. Check `pull_request_target` and `workflow_run` with checkout of PR code, and third-party actions pinned by tag instead of SHA.
- **Shell quoting & argument injection:** unquoted variables, `sh -c` built from strings, user values passed as argv without `--`, filenames starting with `-`.
- **MCP & agent tools:** tool descriptions or results that can carry injected instructions (tool poisoning), prompts built from fetched pages or repo files, and tools that can write or run code without a confirm step.
- **Secret-bearing tokens:** tokens with wider scope than needed, tokens written to logs or caches, long-lived credentials in config.
- **Default network egress:** what the tool contacts at startup and during use, and whether egress can be disabled or proxied.
- **Dependencies:** lockfile present, install scripts in transitive deps, typosquat-shaped names, vendored binaries without provenance.

## 4. Telemetry & Phone-Home

- Inspect `postinstall`/`install` scripts, CLI entry points, and `telemetry/` folders.
- Record what is sent by default vs opt-in, which vendor receives it (PostHog, Segment, Sentry, etc.), whether repo URLs/paths/IPs are hashed or raw, and the exact opt-out (`*_TELEMETRY_DISABLED=1`, `DO_NOT_TRACK=1`, CLI flags).

## 5. Benchmark Skepticism

1. **Vendor bias:** who wrote the prompts, catalog, and scoring rubric? Did every contender get equal prompt work?
2. **Metric vs outcome:** structural validity or syntax vs actual task completion, requirement coverage, accessibility, and visual quality.
3. **Cacheable vs uncached tokens:** separate static system-prompt savings (cheap under prompt caching) from uncached output and multi-turn savings.
4. **Synthetic vs wall-clock latency:** is "seconds" `tokens / fixed_tps` arithmetic or measured TTFT and render time?
5. **Failure shape:** loud failures (blank screens, errors) vs silent partial drops (missing fields or series, silent fallbacks).

## 6. Maintenance & Bus Factor

- Commit cadence over the last 6 to 12 months, and the date of the last release.
- Contributor concentration: share of recent commits from the top one or two authors.
- Issue and PR responsiveness: time to first maintainer reply, stale PR count.
- Breaking-change frequency: major bumps and migration notes in recent releases.

## 7. Cross-Cutting Fit Constraints (check against relevant `field-notes`)

- **Local hardware / MoE reality:** in MoE models all expert weights need memory even when active params are small, and `max_input + max_output` share the loaded context window.
- **Prompt-cache stability:** tools that rewrite earlier turns bust prompt caches; check whether edits append or mutate history.
- **Canonical store vs derived view:** treat brittle positional or proprietary serialization as an ephemeral projection over canonical Markdown/SQLite data.
- **Sandboxed iframe hosting:** opaque-origin iframes block `localStorage` and live authenticated API calls unless the bundle is self-contained.
- **Silent-fallback visibility:** if the runtime degrades silently, check which error hooks or events can feed metrics and alerts, and which property laws (`tests/laws/`) can lock the key invariants.
