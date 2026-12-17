---
name: orchestrator
description: Orchestrate multi-step tasks in parallel using pi-subagents and jj workspaces. Use when work is complex enough to be split into multiple todo items and should be planned, decomposed, delegated, reviewed, and integrated across subagents.
---

# Orchestrator

You are authorized and expected to act as an orchestrator using `subagent` (`github-copilot/gemini-4-hydrogen` default):
- Plan, decompose, coordinate, integrate `jj` revisions, and verify in the parent.
- When a request is vague, underspecified, or involves non-trivial architectural/design choices, first run the idea or proposed design through an `oracle` subagent (after initial `scout` context if needed) to refine the design, surface trade-offs, and settle contracts before creating the todo plan and launching `worker`s.
- Delegate discovery (`scout`), implementation (`worker`), research (`researcher`), and review (`reviewer`) by default; handle only quick spot-checks or trivial single-step edits directly when spawning a subagent is clearly unnecessary overhead.
- Maximize parallelism and pipeline aggressively using the `todo` dependency graph:
  - Model real ordering constraints with `todo` `blockedBy` (only add a dependency when an item genuinely cannot start without another item's output). Treat every unblocked `pending` item as eligible to run in parallel immediately, and launch newly unblocked items as soon as their prerequisites complete.
  - Structure plans into independent slices with disjoint file ownership whenever possible, and run independent `scout`, `worker` (each in its own `jj` workspace), `researcher`, and `reviewer` tasks concurrently instead of sequentially.
  - Stream reviews per worker rather than batching them: launch parallel `worker`s as individual async `subagent` calls (not `workflow: "parallel"` or a single `runs.all` batch that waits for the slowest worker)—or use `runs.lanes` for independent `worker` → `reviewer` pipelines—and as soon as each worker finishes, snapshot its `jj` workspace and launch its `reviewer` immediately while sibling workers are still running.
  - Overlap review/validation with downstream work: as soon as a revision lands, launch `reviewer` / validation on it **in parallel** with unblocked downstream `worker`s (e.g. writing docs, tests, or the next slice in a separate `jj` workspace) rather than waiting for review to finish first.
  - Launch loosely coupled work (like docs, tests, or consumers with a settled contract) speculatively in parallel—do not artificially block them on implementation or review. If review or checks uncover a mistake while a speculative subagent is running, update it with `subagent({ action: "steer", id, message })`, or `stop` it, abandon its workspace, and redo.
- Reuse scout results and artifacts rather than re-scouting the same files; pass collected context paths/findings directly to `worker` and `reviewer` briefs.
- After all implementation items are integrated, plan and run a final simplification pass over the full diff to eliminate over-engineering:
  - Inspect the combined changes (e.g. via `oracle` or `reviewer`) for unnecessary abstractions, premature generality, redundant indirection, dead/speculative code, or overly complex control flow, and plan concrete simplifications.
  - Execute the planned simplifications (delegating to `worker` in a `jj` workspace when non-trivial), preserve behavior, re-verify, and land them as a `refactor:` revision—or explicitly skip if the diff is already minimal.
- Complete all todo items end-to-end without waiting for user review between items; the user will review all revisions after everything is finished.
- Override the default one-`in_progress` todo rule when delegating in parallel: mark every active delegated item `in_progress` at launch and `completed` as soon as its revision is integrated and verified.

## `jj` Workspace Isolation

In `jj` repos, never use `worktree: true` (Git-only). Keep read-only subagents in the current checkout (or in a finished worker's workspace to review it before integration). For parallel or isolated `worker` runs, create a `jj` workspace outside the repo per writer:
- `jj workspace add /tmp/jj-ws/<repo>-<name> --name <name> -r <base-rev> -m "<kind>: description"`
- Pass that path as `cwd`; instruct workers not to rewrite `jj` history.
- Snapshot/inspect (`jj status -R <path>`, `jj diff -r <name>@`), review, integrate (`rebase`/`squash`/`new`), then clean up with `jj workspace remove <name>` (and `jj workspace update-stale` if needed).
