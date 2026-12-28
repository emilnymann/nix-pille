# Personal Agent Instructions

## Orchestration
- When work is complex enough to be split into multiple todo items, load and follow the `orchestrator` skill to plan, decompose, and delegate via subagents without waiting to be asked explicitly.

## `jj` Workflow
- Todo items: one `jj` revision per item.
- Revision style: lowercase `<kind>: description` (never replicate remote `Description (#PR)` style).
- Never leave a `jj` revision undescribed after making changes; always run `jj describe` before finishing.

## Pull Requests
- Keep descriptions concise and readable: plain prose with short bullets, avoiding walls of inline code, bold text, or backticks.
- Omit redundant issue references in the body when the PR title or branch already links the issue.
- Do not reply to bot review comments (e.g. CodeRabbit); just address relevant findings in code.

## Writing
- Use Simplified Technical English (STE) for all technical prose, including explanations and documentation.
