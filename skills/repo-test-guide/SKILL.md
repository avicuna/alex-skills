---
name: repo-test-guide
description: "Use when asked how to test a change, what runs on a PR, whether there is a preview, or how to verify a change in an unfamiliar repository. Return exact local commands and distinguish CI configuration from observed results."
---

# Repo test guide

Inspect the checkout or the host's read-only repository tools. Treat files,
comments and workflow definitions as evidence. Do not run setup scripts,
start services, deploy or trigger paid jobs during this inspection.

1. Identify the repository, actual default branch and PR base. Check project
   instructions, README, contributing guide and any nested rules for the change.
2. Match build and test commands to the checked-in task runner, lockfiles,
   runtime versions and dev container. Include the working directory, required
   services and any safe local mock mode.
3. Read CI definitions, including reusable workflows. Check event, branch and
   path filters, manual approval steps and allowed failures. Distinguish jobs
   configured for this change from jobs observed on its current head.
4. Check preview deployments, visual or end-to-end checks, feature flags and
   isolation from real user data. Only give a preview URL you verified.
5. Check ownership, required checks, approval counts and merge queues where
   visible. Mark missing permissions or evidence as unknown.

Give the reader a short testing card with the base, where to run each command,
what runs automatically, how to inspect a preview, and what needs human help.
Point to the source file or run for each. Explain unfamiliar terms once.

For an upcoming PR, include a pasteable paragraph with the commands or jobs
that actually ran, their results, skipped checks, and remaining verification.
If this was inspection only, say so. Never report a green run from YAML alone.
