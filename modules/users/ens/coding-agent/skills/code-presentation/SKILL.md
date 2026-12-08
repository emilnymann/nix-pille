---
name: code-presentation
description: Prepare a presenterm slide deck walking through the current code changes for live team review. Focuses on design and implementation decisions, trade-offs, architecture, and curated real-code examples instead of a line-by-line diff. Use when asked to prepare a code presentation, walkthrough slides, or presenterm deck for current changes, commits, or a branch.
---

# Code Presentation

Prepare a digestible `presenterm` deck for live team walkthroughs instead of line-by-line PR diff review.

## 1. Inspect Scope & Real Code

Use any user-specified revset, branch, commit range, or area; otherwise default to the current unmerged changes (`jj log -r 'trunk()..@'` / `jj diff -r 'trunk()..@' --stat`, falling back to `trunk()..@-` or `@`; in Git repos, `<base>..HEAD` plus dirty changes). Read the actual changed files and key callers/tests—not just diff hunks—plus commit or issue context. Ask via `ask_user_question` only if scope or focus is genuinely ambiguous.

## 2. Structure Around Decisions (7–12 Slides)

Organize by **design and implementation decisions**, not file-by-file or commit-by-commit:
- **Title (frontmatter)**: `title`, concise `sub_title` stating the outcome, optional `author`.
- **What is this? (Intro)**: Start with a brief introductory slide orienting the audience—what this change is, why it exists, and the essential context/constraints before diving into details.
- **Architecture / Flow**: How responsibilities or data flow changed.
- **Key Decisions (3–6 slides)**: One decision per slide—what was chosen, why, alternatives rejected / trade-offs—paired with a real-code anchor.
- **Risks & Open Questions**: Blast radius summary, known limitations, or discussion prompts for Q&A. Do not include slides about test coverage unless explicitly requested or the change itself is about testing.

## 3. Writing & Presenterm Guidelines

- **Tone**: Strike a natural balance between technical precision and conversational clarity—direct, easy to follow, and grounded in engineering specifics, without stiff formality, unnecessary slang, or overly casual phrasing.
- **Slide hygiene**: Separate slides with `<!-- end_slide -->`. Keep one idea per slide (~3–5 short bullets max); put deeper context or Q&A prep in `<!-- speaker_note: ... -->`.
- **Diagrams**: Always use `mermaid +render` blocks for architecture, sequence, or flow diagrams (keep them small and legible). Never use ASCII diagrams.
- **Real code excerpts**: Keep snippets to 6–16 lines of real repository code (mark elisions with `// ...` or `# ...`), labeled with `path/to/file:start-end`. Use `+line_numbers` and dynamic highlighting (`{1-3|5-8}`) to guide focus; use `column_layout` / `reset_layout` for Before/After or Reasoning + Code. Never use `+exec` unless requested.

## 4. Output & Handoff

Write to `/tmp/presentations/<repo>-<slug>.md` by default (unless a path is specified) so the repo stays clean. Re-read to verify every `file:line` citation and snippet matches the codebase and slides are not overcrowded. Do not launch the interactive `presenterm` TUI.

Report the output path, a brief slide outline, and preview commands (`presenterm <path>`, or open in Neovim and press `,P`).
