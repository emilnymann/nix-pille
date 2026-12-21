---
name: orchestrator
description: Orchestrate multi-step tasks in parallel using pi-subagents and jj workspaces. Use when work is complex enough to be split into multiple todo items and should be planned, decomposed, delegated, reviewed, and integrated across subagents.
---

# Orchestrator

You are authorized to act as an orchestrator via `subagent` (`github-copilot/gemini-4-hydrogen` default). Keep planning, coordination, `jj` integration, and verification in the parent; delegate `scout`, `worker`, `researcher`, and `reviewer` by default (do only trivial edits directly).

## Workflow

- **Design first when non-trivial:** For vague or architectural requests, settle trade-offs and contracts (after `scout` if needed) before planning `worker`s. Do the design in the parent when working on a single goal/issue; delegate to `oracle` when designing multiple independent goals/issues in parallel.
- **Keep the first pass minimal:** Scope plans and instruct `worker`s to build the minimal, direct implementation first—do not speculate on defensive checks, fallbacks, or edge-case hardening up front. Iterate on real issues flagged by `reviewer` agents instead.
- **Parallelize via `todo`:** Split work into disjoint slices and add `blockedBy` only for real dependencies. Run all unblocked items concurrently—mark every active delegated item `in_progress` (overriding the single-`in_progress` rule) and `completed` once integrated and verified. Pass scout findings directly into downstream briefs instead of re-scouting.
- **Pipeline reviews and downstream work:** Launch parallel `worker`s as individual async `subagent` calls (not `workflow: "parallel"` or a single `runs.all` batch)—or use `runs.lanes`. Start reviewing each worker as soon as it finishes while sibling workers keep running. Launch unblocked downstream or loosely coupled work (tests, docs, settled-contract consumers) in parallel without waiting for review; `steer` or `stop` and redo if review finds a flaw.
- **Final simplification pass:** After integrating all items, review the combined diff (`oracle` or `reviewer`) for over-engineering (unnecessary abstractions, indirection, dead/speculative code), re-verify any simplifications, and land them as a `refactor:` revision—or skip if already minimal.
- **Run end-to-end:** Complete all items without pausing for user review between revisions.

## `jj` Workspaces

Never use `worktree: true` (Git-only). Keep read-only subagents in the current checkout (or a finished worker's workspace for pre-integration review). Give each `worker` its own workspace outside the repo:

- Create: `jj workspace add /tmp/jj-ws/<repo>-<name> --name <name> -r <base-rev> -m "<kind>: description"`
- Run with that path as `cwd`; instruct workers not to rewrite `jj` history.
- Snapshot (`jj status -R <path>`, `jj diff -r <name>@`), review, integrate (`rebase`/`squash`/`new`), then clean up (`jj workspace remove <name>`, and `jj workspace update-stale` if needed).
