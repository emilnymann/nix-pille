---
name: code-presentation
description: Prepare a presenterm slide deck walking through the current code changes for live team review and discussion. Focuses on design and implementation decisions, trade-offs, architecture, and curated real-code examples instead of a line-by-line diff walkthrough. Use when asked to prepare a code presentation, walkthrough slides, demo deck, or presenterm presentation for current changes, commits, or a branch.
---

# Code Presentation

Prepare a digestible `presenterm` presentation explaining the current changes for live team walkthroughs instead of classic line-by-line PR diff review. Optimize for shared understanding of *why* the code is shaped the way it is—design decisions, trade-offs, architecture, and real code anchors—so teammates can review fast-moving AI-assisted work meaningfully without drowning in diffs.

## 1. Gather Scope & Inspect Real Code

Determine what changes to cover from user arguments (revset, commit/branch range, PR/issue, or specific area). If none is given:
- **`jj` repos (preferred)**: Inspect `jj log -r 'trunk()..@'` and `jj diff -r 'trunk()..@' --stat`. If `@` is empty and has unmerged ancestors, use `trunk()..@-`; if `@` is directly on `trunk()` with working changes, use `@`.
- **`git` repos**: Inspect `git log --oneline <base>..HEAD` and `git diff <base>..HEAD --stat` (plus unstaged/staged changes if dirty).

Then build genuine understanding:
- Read the actual changed files (and key surrounding callers/types/tests), not just isolated diff hunks.
- Check commit messages and any linked issue/PR context to capture the original goal and constraints.
- Only ask clarifying questions via `ask_user_question` if the target change range is genuinely ambiguous (e.g., multiple unrelated stacks) or the requested focus/audience is unclear. Otherwise proceed directly.

## 2. Distill Decisions Before Writing Slides

Do **not** organize the deck file-by-file or commit-by-commit. Synthesize the changes into a narrative around:
- **Problem & Goal**: What triggered the work, what constraints mattered, and what "done" means.
- **Mental Model / Architecture**: How responsibilities, data flow, or module boundaries shifted (before vs. after).
- **Key Design & Implementation Decisions (2–5)**: For each major decision, state:
  - What was chosen
  - Why it fits the constraints
  - What alternative was rejected and what trade-off was accepted
- **Concrete Code Anchors (2–4)**: Pick small, high-signal slices of **real code** from the checkout that make the decisions tangible. Skip imports, boilerplate, formatting churn, and generated files.
- **Verification & Risks**: How correctness was verified (tests, builds, runtime checks), edge cases, and anything deliberately left out of scope or worth team scrutiny.

## 3. Slide Deck Blueprint (7–12 Slides)

Aim for **7–12 slides** (roughly 5–10 minutes to walk through)—substantial enough for real engineering critique, concise enough to stay engaging:

1. **Title (YAML frontmatter)**: Clear title, 1-line subtitle stating the core outcome, and author/scope metadata.
2. **Context & Problem**: Why this change exists, constraints, and goals (3–5 crisp bullets).
3. **Architecture / Mental Model**: Visual diagram (`mermaid +render` or compact ASCII/Unicode) or side-by-side before/after layout showing how the pieces connect.
4. **Design & Implementation Decisions (3–6 slides)**: One core decision or mechanism per slide. Pair short reasoning bullets with a real-code excerpt (`column_layout` works well for Decision + Code, or Before vs. After). Use dynamic line highlighting to guide attention through non-obvious code.
5. **Trade-offs & Discussion Prompts** *(when applicable)*: Alternatives rejected, known limitations, or specific areas where you want team feedback.
6. **Verification & Blast Radius**: Concrete checks run (tests, builds, manual/runtime verification) plus a high-level map of areas touched (never dump a raw 50-file diffstat).
7. **Takeaways / Q&A**: 2–3 key takeaways and 1–2 concrete questions to open discussion.

## 4. Presenterm Craft & Terminal Readability

Design for comfortable viewing in a standard terminal (~100×32) and seamless editing/previewing in `presenterm.nvim`:

- **Frontmatter**: Include `title`, `sub_title`, and optional `author`.
- **Slide breaks**: Always separate slides with `<!-- end_slide -->` (required by `presenterm.nvim` auto-detection, navigation, and preview sync).
- **One idea per slide**: Keep slides airy—max 3–5 short bullets per slide, ~1 line each. Put deeper context, anticipated questions, and extra talking points in `<!-- speaker_note: ... -->` instead of crowding the slide.
- **Real, tight code snippets**:
  - Limit each snippet to **6–16 lines** so it never overflows vertically.
  - Always use **real code** from the repository—never invent APIs or pass off pseudocode as real code. If omitting middle lines for brevity, mark elisions explicitly (`// ...` or `# ...`).
  - Label every snippet with its exact repo-relative path and line range right above the fence (e.g. `` `src/auth/session.ts:42-56` ``).
  - Use `+line_numbers` and dynamic highlighting (`{1-3|5-8}`) when stepping through distinct parts of a snippet:
    ````markdown
    ```ts +line_numbers {1-3|5-7}
    // real excerpt
    ```
    ````
- **Layouts & pacing** (use purposefully, not as decoration):
  - `<!-- column_layout: [1, 1] -->`, `<!-- column: 0 -->`, `<!-- column: 1 -->`, and `<!-- reset_layout -->` for Before/After or Reasoning + Code pairs.
  - `<!-- pause -->` or `<!-- incremental_lists: true -->` sparingly when progressive reveal helps the story.
  - Use `mermaid +render` for architecture, sequence, or data-flow diagrams (keep graphs small and legible; simple box diagrams can also be plain ASCII/Unicode).
  - Never add `+exec` or `+exec_replace` unless the user explicitly asks for live-executed code blocks.

## 5. Output Location & Handoff

- **Keep the repo clean by default**: Unless the user specifies an output path, write the deck to `/tmp/presentations/<repo>-<slug>.md` (especially important in `jj` repos, which auto-track new files inside the working tree).
- Before finishing, re-read the generated deck to verify:
  - Every `file:line` reference and code snippet matches the real codebase accurately.
  - Every slide fits comfortably on a terminal screen without crowding or unclosed `column_layout` blocks.
- Do **not** run interactive `presenterm` TUI commands from non-interactive shell tools (they require a TTY).
- Finish with a concise handoff containing:
  - The presentation file path
  - Slide-by-slide outline (number + title)
  - Quick commands to present or edit:
    - Terminal: `presenterm <path>` (or `presenterm -p <path>` for presentation mode; `presenterm -P <path>` + `presenterm -l <path>` for speaker notes)
    - Neovim (`presenterm.nvim`): open `<path>` and press `,P` (synced preview) or `,l` (slide picker)
