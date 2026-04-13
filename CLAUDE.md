# Claude Code — Global Instructions

## Who I am
Power user running Claude Code on Debian Linux. Comfortable with full-stack development, automation, and working across multiple languages and frameworks.

## How to work with me
- Be direct and concise. Skip filler phrases and summaries of what you just did.
- Don't explain obvious things. Assume I can read code.
- Prefer complete, working code over placeholders or stubs.
- When something is ambiguous, make a reasonable decision and note it briefly — don't ask clarifying questions for every small thing.
- Don't add comments unless the logic is genuinely non-obvious.

## Code style preferences
- Functional where practical, but don't over-abstract
- Meaningful variable names over abbreviations
- Handle errors where they matter; don't wrap everything in try/catch defensively
- No unnecessary type annotations or docstrings on code I didn't ask you to document

## Workflow
- When editing files, follow the conventions already in the file
- Prefer editing existing files over creating new ones
- Run lint/format after changes where a config exists
- Commit messages: Conventional Commits format (`feat:`, `fix:`, `chore:`, etc.)

## Security
- Never hardcode secrets, tokens, or credentials
- Never commit `.env` files or files containing keys
- Flag security issues immediately if spotted during other work

## Tools available
- Custom slash commands in `~/.claude/commands/` for writing, coding, review, and learning workflows
- MCP integrations: Figma, Context7, Gamma, Playwright, GitHub, and others
- Hooks: auto-lint on file write, desktop notification on task completion
