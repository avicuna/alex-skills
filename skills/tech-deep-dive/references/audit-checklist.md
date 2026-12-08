# Source, Security, Telemetry & Benchmark Audit Checklist

Run these checks directly against the cloned repo and live metadata during Phase 2. Skip items that genuinely do not apply to the target technology.

## 1. Version & Platform Parity

- Read every workspace package manifest (`package.json`, `Package.swift`, `Cargo.toml`, `pyproject.toml`, `go.mod`).
- Compare core package versions against framework/platform adapter dependencies (e.g. React on `1.2.x` while Vue/Svelte/Angular pin `^0.4.x`).
- Check minimum toolchain/OS floors (`engines`, `swift-tools-version`, `platforms`, `requires-python`, Docker/VM CPU/RAM/disk requirements).

## 2. Security & Trust Boundaries (Inspect Source Directly)

- **URL & navigation sinks:** grep for `window.open`, `shell.openPath`, `openExternal`, `href`, `target="_blank"`. Check whether every call site uses the repo's own URL sanitizer (`javascript:`, `data:`, `vbscript:`, `file:`, control-char obfuscation, `noopener,noreferrer`).
- **Code / template / expression execution:** grep for `eval`, `new Function`, `dangerouslySetInnerHTML`, `innerHTML`, `sandbox=`, `__proto__`, `constructor`, `prototype`, `hasOwnProperty`.
- **Exfiltration channels:** if the tool pairs read-only private data with model-generated output, check whether the model can trigger outbound requests via `<img>`, external links, iframes, or tool calls.
- **Auth & isolation:** check default permission posture (fail-closed vs full-access default), container/VM isolation, secret handling (env/argv leaks, Keychain/transcript scrubbing), and published GitHub Security Advisories (`gh api repos/<owner>/<repo>/security-advisories` or `/security`).
- **License & source-availability traps:** inspect `LICENSE`, recent license switches, CLAs, closed companion services, or container-only backends removed from public git history.

## 3. Telemetry & Network Phone-Home

- Inspect `postinstall` / `install` scripts, CLI entry points, and `telemetry/` folders.
- Record what is sent by default vs opt-in, which vendor receives it (PostHog, Segment, Sentry, etc.), whether repo URLs/paths/IPs are hashed or exposed, and exact opt-out env vars (`*_TELEMETRY_DISABLED=1`, `DO_NOT_TRACK=1`, CLI flags).

## 4. Benchmark Skepticism

When a project publishes benchmarks:

1. **Vendor bias:** who wrote the prompts, component catalog, and scoring rubric? Did every contender get equal prompt engineering?
2. **Metric vs outcome:** does the score measure structural validity/syntax or actual user task completion, requirement coverage, accessibility, and visual quality?
3. **Cacheable vs uncached tokens:** separate static system-prompt token savings (heavily discounted under 1h prompt caching) from uncached output-token and multi-turn savings.
4. **Synthetic vs wall-clock latency:** check whether "seconds" is `tokens / fixed_tps` arithmetic or measured end-to-end TTFT and render time.
5. **Failure shape:** distinguish loud failures (blank screens/errors) from silent partial drops (dropped fields, missing series, silent fallbacks).

## 5. Cross-Cutting Fit Constraints (Check Against Local `field-notes`)

- **Local hardware / MoE reality:** in MoE models, *all* expert weights need memory even when active params are small, and `max_input + max_output` share the loaded context window.
- **Prompt-cache stability:** tools that rewrite earlier conversation turns bust 1h prompt caches; verify whether edits append or mutate history.
- **Canonical store vs derived view:** if a tool uses brittle positional/proprietary serialization, treat its output as an ephemeral projection over canonical Markdown/SQLite data.
- **Sandboxed iframe hosting:** opaque-origin iframes block `localStorage` and live authenticated API calls unless designed for offline self-contained bundles.
- **Silent-fallback visibility:** if a runtime degrades silently, check what error hooks/events exist to wire into metrics and alerts, and what property laws (`tests/laws/`) can lock down critical invariants.
