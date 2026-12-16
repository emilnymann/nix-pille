---
name: code-teacher
description: "Teach a technical subject (repository, pull request, library, module, or concept) in two phases: prepare a presenterm slide deck and open it in a new Rex tab, wait for that tab to close, then automatically start Socratic tutoring via the socratic-tutor skill."
disable-model-invocation: true
---

# Code Teacher

Teach a technical subject end-to-end: prepare a `presenterm` overview deck, open it in a new Rex tab, wait for the tab to close, and automatically begin Socratic tutoring via `socratic-tutor`.

## 1. Inspect the Subject

Determine the target subject—an entire repository or subsystem, a pull request/commit range/branch, a library/API, or a technical concept—and read the primary source directly:
- **Repository / module**: inspect entry points, architecture, core types, key control/data flows, and representative callers or tests.
- **PR / branch / changes**: inspect the revset/diff (`jj` / `git`, `gh`, or Linear MCP when referenced) **plus** the surrounding files and callers, not just diff hunks.
- **Library / external tool**: inspect installed source/headers, Context7 docs (`mcp__context7`), or fetched official docs.

Ask via `ask_user_question` only if the subject or learning focus is genuinely ambiguous. Identify the core mental models, design decisions, trade-offs, and subtle edge cases that will anchor both the presentation and the tutoring session.

## 2. Prepare the `presenterm` Presentation

Write a digestible `presenterm` deck to `/tmp/presentations/teach-<slug>.md` (unless a path is specified) so the repo stays clean. Aim for ~7–12 slides scaled to the subject, structured to build a solid mental model before quizzing:
- **Title (frontmatter)**: `title` and concise `sub_title`.
- **Big Picture**: What this is, what problem it solves, and the core mental model / vocabulary.
- **Architecture / Flow**: How components, responsibilities, or data/control flow fit together.
- **Core Mechanics & Key Decisions (3–6 slides)**: One concept, mechanism, or decision per slide—what it does, why it's designed this way, trade-offs—anchored in real code.
- **Gotchas & Edge Cases**: Failure modes, invariants, or subtleties worth mastering.

Presenterm formatting rules:
- Separate slides with `<!-- end_slide -->`; keep one idea per slide (~3–5 short bullets max); put deeper context in `<!-- speaker_note: ... -->`.
- Use `mermaid +render` blocks for architecture, sequence, or flow diagrams (keep them small and legible). Never use ASCII diagrams.
- Use short real code excerpts (6–16 lines; mark elisions with `// ...` or `# ...`) labeled with `path/to/file:start-end` (or doc/package source), with `+line_numbers`, dynamic highlighting (`{1-3|5-8}`), and `column_layout` / `reset_layout` where helpful. Never use `+exec` unless requested.
- Re-read the deck to verify every citation and snippet matches the source and no slide is overcrowded.

## 3. Open in a New Rex Tab & Wait for Close

1. Open the presentation in a new focused Rex tab in the current session (without `--keep-open`, so exiting `presenterm` or closing the tab closes the window) and capture its `window_id`:
   ```sh
   rex window new "Teach: <short-title>" --json -- presenterm "<path>"
   ```
   Extract `.window_id` from the JSON output (e.g. with `jq -er '.window_id'`).
   If Rex is unavailable or no target session can be determined, report the deck path and `presenterm "<path>"` command and ask the user to reply once they finish reading.
2. Wait for that tab to close using `bg_run` (with default `notifyOnCompletion: true` and `triggerOnCompletion: true`):
   - `name`: `"Wait for presentation tab"`
   - `isAgent`: `false`
   - `command`: `rex wait <window_id>` (pass the literal window ID; keep the command shell-dialect-neutral since `bg_run` may run in fish)
   - Briefly tell the user the presentation is open in a new Rex tab (include `<path>`) and that Socratic tutoring will start automatically once they close the tab, then end your turn. Do **not** poll `bg_status` or `bg_logs`, and do **not** start quizzing yet.
   - If `bg_run` is unavailable, run `rex wait <window_id>` directly via `bash` (no short timeout) and proceed straight to step 4 when it exits.

## 4. Automatically Begin Socratic Teaching

When the wait finishes (`<background-task-notification>` arrives with exit `0`, or exit `3` if the tab was already closed before `wait` attached):
1. Load and follow the `socratic-tutor` skill (`read` its `SKILL.md` from `<available_skills>`).
2. Skip `socratic-tutor`'s intent-confirmation guard—the user already requested this teaching flow.
3. Go straight into `socratic-tutor`'s **Session start**:
   - Break the subject into 4–10 concrete subskills grounded in the actual code, architecture, trade-offs, and edge cases from the subject and deck.
   - Tell the user you'll start with a short diagnostic (one question at a time) and ask the **first diagnostic question** immediately, ending your message right after that single question.
4. Run the full `socratic-tutor` loop (diagnostic -> skill map -> strict one-question-at-a-time teaching with practical code-grounded exercises and spaced review -> final mastery assessment).

If `rex wait` fails unexpectedly for another reason (e.g. Rex server disconnect), briefly inform the user and ask if they are ready to start the Socratic session.
