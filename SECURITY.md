# Security policy

## Scope and boundaries

This repository contains portable Markdown adapters, a conditional Claude Code `SessionStart` hook, and an idempotent sync/verification CLI.

- **No secrets or personal paths:** never commit API keys, tokens, private gateway hostnames, or machine-specific home directories. Use `pstack-models.local.md` (gitignored) for private or company-specific model overrides.
- **No external runtime dependencies:** `bin/pstack-t3-sync` uses Python 3 standard library only and never downloads or executes remote code.
- **Safe file mutations:** `sync` preserves existing file permissions on `settings.json`, writes atomically via temp-file rename, refuses to overwrite non-symlink user files, and never modifies `~/.agents/skills/`.
- **Automated privacy check:** run `pstack-t3-sync doctor --check-privacy` before publishing changes.

## Reporting a vulnerability

If you find a security issue (such as unsafe symlink handling, shell quoting bugs in the hook, or unintended context leakage outside T3 Code), open a private security advisory on GitHub rather than a public issue.
