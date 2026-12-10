# pstack-t3

Multi-provider T3 Code adapter, unified `pstack-models.md`, and idempotent `sync` + `doctor` CLI for [`backnotprop/pstack`](https://github.com/backnotprop/pstack) installed globally via `npx skills`.

## Credits and upstream acknowledgment

All credit for the underlying workflows, playbooks, principles, and skills goes to **[`backnotprop/pstack`](https://github.com/backnotprop/pstack)** (by poteto and contributors). This repository does not fork or modify `pstack` skills. It layers a small T3 Code compatibility adapter alongside `~/.agents/skills/` so `npx skills update` keeps working cleanly.

## Why this exists

`pstack` was designed around Cursor and single-harness CLI assumptions. When running `pstack` skills inside **T3 Code** across multiple configured providers (`claudeAgent`, custom `CLAUDE_CONFIG_DIR` instances, `codex`, `opencode`, `antigravity`), several instructions conflict with T3 Code's native contract:

- **Multi-provider orchestration:** `delegate_task` + `orchestrator_capabilities` + `task_cancel` instead of Cursor `Task` / single-vendor fallbacks.
- **PR linking and watching:** `link_pull_request`, `watch_pull_request`, and `unwatch_pull_request` instead of `scripts/watch-pr/watch-pr`, `gh --watch`, or `/loop`.
- **Visuals, browser, and devices:** `preview_*` (only on browser requests), `html_preview` + `html_render`, and `device_*` instead of `control-ui` and `/visualize`.
- **Scheduling and secrets:** `schedule_task` and `request_secret` instead of `/loop`, `update_state`, and `SendToUser`.
- **Worktrees and threads:** `isolation: "worktree"`, `t3_worktree_handoff`, `t3_thread_list`, and `t3_thread_read` instead of manual child worktrees and Cursor transcript globs.
- **Unified model configuration:** one `pstack-models.md` across all providers instead of split per-harness files.
- **Omitted upstream files:** `npx skills` installs only `skills/*` (omitting `docs/harness/*`, `docs/guide/*`, and repo-root `agents/*`).

## How it stays clean and low-overhead

- **Zero edits to `~/.agents/skills/`:** survives `npx skills update`.
- **Minimal always-on stub + on-demand adapter:** `stub.md` (~900 B) loads `adapter.md` (~6.5 KB) and `pstack-models.md` only when a `pstack` skill or playbook is active inside T3 Code, saving ~1,650 tokens on every ordinary non-pstack session.
- **Clean outside-T3 gating:**
  - **Claude instances (`claudeAgent` driver):** `hooks/claude-session-start.sh` injects `stub.md` via `SessionStart` `additionalContext` only when `CLAUDE_CODE_ENTRYPOINT=t3-code` or `T3CODE_THREAD_ID` is set (0 bytes emitted outside T3 Code). Custom `CLAUDE_CONFIG_DIR` instances also get `~/.agents/skills/*` mirrored into `<homePath>/skills/`.
  - **Antigravity (`antigravity` driver):** symlinks `stub.md` to T3 Code's isolated `~/.t3/userdata/providers/antigravity/*/config/GEMINI.md`, leaving standalone `~/.gemini/config/` untouched (0 bytes outside T3 Code).
  - **Codex (`codex` driver):** symlinks `~/.codex/AGENTS.md` (or manages a delimited block if `AGENTS.md` already has custom content) with a fail-closed tool gate.
  - **OpenCode (`opencode` driver):** symlinks `~/.config/opencode/rules/pstack-t3.md` (loaded automatically via `opencode.json` `instructions` without editing `opencode.json` or `AGENTS.md`).

## Quick start

1. Install `pstack` globally with `npx skills`:

   ```bash
   npx skills add backnotprop/pstack -g
   ```

2. Clone this repository beside `~/.agents/skills/`:

   ```bash
   git clone https://github.com/mscalessio/pstack-t3.git ~/.agents/pstack-t3
   ```

3. Run `sync` and verify with `doctor`:

   ```bash
   ~/.agents/pstack-t3/bin/pstack-t3-sync sync
   pstack-t3-sync doctor
   ```

## Commands

```bash
pstack-t3-sync status                   # Show discovered enabled T3 Code providers
pstack-t3-sync sync [--dry-run]         # Idempotently project hooks, symlinks, and skill mirrors
pstack-t3-sync doctor [--check-privacy] # Verify zero drift, hook gating, and lock integrity
pstack-t3-sync uninstall [--dry-run]    # Remove all managed projections cleanly
```

## Customizing models locally

Edit `pstack-models.md` directly, or create a gitignored `pstack-models.local.md` in `~/.agents/pstack-t3/` for machine-specific or private gateway models without modifying tracked files.

## License

MIT. See [LICENSE](LICENSE). Upstream `pstack` remains under its own license at [`backnotprop/pstack`](https://github.com/backnotprop/pstack).
