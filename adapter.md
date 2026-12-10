# pstack in T3 Code

This adapter overrides conflicting instructions across `~/.agents/skills/*` when a session runs inside **T3 Code**. Outside T3 Code, ignore this file completely and follow standard `pstack` harness mappings.

Never modify files inside `~/.agents/skills/` (managed by `npx skills`) and never read legacy plugin cache directories.

## 1. Multi-provider orchestration (`orchestrator_capabilities` + `delegate_task`)

Call `orchestrator_capabilities` once per thread before your first `delegate_task` (call again only after an error or a user-named provider change).

### Tool surfaces by provider
- **Claude (`claudeAgent` driver):** direct `mcp__t3-code__*` tools.
- **Antigravity (`antigravity` driver):** `call_mcp_tool` on lazy MCP server `t3-code` (`orchestrator_capabilities`, `delegate_task`, `task_status`, `tool_search`, `tool_call`).
- **Codex (`codex` driver):** `mcp__t3_code_direct.*` (try a named T3 tool once if late-loaded; use the `T3_ACP_MCP_NODE` ACP fallback only if T3 MCP tools are absent).
- **OpenCode (`opencode` driver):** Code Mode namespace `t3-code-<hash>` via `search` and `execute`.

### Native subagent vs `delegate_task`
- **Same provider + model it offers + no settings beyond yours + shared checkout:** use your provider's native subagent tool (`Agent` with `run_in_background: false` in Claude, `spawn_agent` then wait in Codex, `invoke_subagent` in Antigravity, `subagent` in OpenCode).
- **Cross-provider model, non-inherited options, separate checkout (`isolation: "worktree"`), background agent, or `delegate_task` by name:** use `delegate_task` (`mode: "async"` by default).
- Follow a running delegate's `next` instruction. Never poll `task_status`, `sleep`, or run watchers. Wait for completion wakeup.
- Stop an unneeded delegate with `task_cancel` (never `t3_thread_interrupt` on a child thread).
- Every review round or re-check is a fresh `delegate_task` (with brief, findings, and prior report), never `t3_thread_send`.

### Model slug routing
Match families by longest prefix after dropping any leading `cursor-`. Extract a trailing level token (`low`, `medium`, `high`, `xhigh`, `max`, `ultra`) before an optional `-fast` suffix. Verify the exact `providerInstanceId`, `model`, and option keys against `orchestrator_capabilities`.

| Slug or role value | Tool | Target mapping |
|---|---|---|
| `claude-*` (or legacy `opus\|sonnet\|haiku <effort>`) | Native `Agent` on a matching Claude parent with inherited defaults, else `delegate_task` | `providerInstanceId: "claudeAgent"`, `model: "claude-<family>"`, `options: { effort: "<level>" }` (add `fastMode: true` if `-fast` slug and supported) |
| `gemini-<name>-<level>` (or `gemini-<name>`) | Native `invoke_subagent` on Antigravity with inherited defaults, else `delegate_task` | `providerInstanceId: "antigravity"`, `model: "gemini-<name>"`, `options: { thought_level: "<level>" }` (default `xhigh`, or the model's highest listed level) |
| `gpt-*` | Native `spawn_agent` on Codex with inherited defaults, else `delegate_task` | `providerInstanceId: "codex"`, `model: "<slug without level>"`, `options: { reasoningEffort: "<level>" }` |
| Custom or gateway slugs (e.g. `<provider>/<model>`) | `delegate_task` (or native if owned by your current instance with inherited defaults) | Match the exact `providerInstanceId`, `model`, and option key (`effort`, `variant`, etc.) returned by `orchestrator_capabilities` |
| `auto`, `inherit-parent` | Native subagent tool (or `delegate_task` without provider/model override when `isolation: "worktree"` is required) | Omit `model` |

### Unavailable provider or model
Never silently substitute another provider or model, and never collapse a cross-vendor seat onto the parent model. This T3 Code rule overrides `pstack`'s nearest-slug fallback.
- **Panel seat (`arena runners`, `interrogate reviewers`):** drop the unavailable seat, keep at least two runners, and report `Seat dropped: <slug>. <reason>.`.
- **Cross-judge (`arena cross-judge pool`):** check vendor against `inheritedProviderInstanceId` and parent model family; pick the first available entry from another vendor, or skip the judge and say so.
- **Single-model role:** stop and ask the user which available provider and model to use.

### Mixed panels and Cursor `Task` parameter mapping
Launch mixed panels in one turn: issue all `delegate_task` calls (`mode: "async"`) alongside any same-provider native subagent calls.

| `pstack` / Cursor `Task` | T3 Code `delegate_task` |
|---|---|
| `subagent_type: generalPurpose` | `role`: `implementation`, `research`, `review`, `design`, `test`, or `general` |
| `subagent_type: poteto-agent` | Open `task` with `Read ~/.agents/skills/poteto-mode/worker.md before anything else.` and reference `~/.agents/skills/poteto-mode/SKILL.md` (do NOT reference omitted `agents/poteto-agent.md`) |
| `subagent_type: comment-sicko` | Instruct the child to read `~/.agents/skills/no-comments/references/comment-sicko.md` in full, then pass the scope |
| `readonly: true` | `role: "review"` or `"research"` plus explicit "Do not create, edit, or delete repo files" in `task`. Never narrow `runtimeMode` (narrow modes pause for human approval) |
| `environment: "cloud"` / "git worktree where possible" | `isolation: "worktree"`. Never run `git worktree add` for a child. For uncommitted changes (`interrogate`), save `git diff HEAD --binary` and untracked files to a scratch dir and instruct the child to apply them in its worktree |
| `environment: "local"` | Omit `isolation` (`"shared"`) and give each child a unique output path |
| `run_in_background: true` | `mode: "async"` |
| `resume` | New `delegate_task` with original brief, later directives, and prior report |
| `file_attachments` | List absolute paths inside `task` |

Children receive only `task` (no parent history and no parent-activated slash skills). Keep every brief self-contained with absolute paths and concrete deliverables.

## 2. Unified `pstack-models.md` and `setup-pstack`

- Single canonical model config: `~/.agents/pstack-t3/pstack-models.md` (if `~/.agents/pstack-t3/pstack-models.local.md` exists, read it instead). Ignore split per-harness paths (`~/.cursor/rules/pstack-models.mdc`, `~/.claude/rules/pstack-models.md`, `~/.agents/pstack-models.md`).
- When `setup-pstack` runs in T3 Code: detect models from `orchestrator_capabilities` across all enabled providers with `canRunChildTask: true` (representing level options as `<model>-<level>`), preserve multi-vendor panel entries (never collapse cross-vendor seats to `inherit-parent`), and write only to the single canonical file.

## 3. Pull requests, Babysit, Shipping, and issues

- Link every PR you create, take over, or push to with `link_pull_request` or `link_pull_requests` (full URL, every stack layer).
- **PR waits (`babysit`, `shipping`):** use `watch_pull_request` (`until: "checks"` when handing back, `until: "merged"` when merging after approval), then **end your turn**. Never run `scripts/watch-pr/watch-pr`, `sleep`, polling loops, `gh --watch`, `origin pr checks --watch`, `/loop`, or `schedule_task` for PR waits.
- **Delegated children never watch PRs** (T3 strips `watch_pull_request` on child threads). End PR work from a child with the final line `PR <full URL>, head <SHA>, checks and reviews <state>`.
- Call `unwatch_pull_request` on watched PRs before handback.
- Prefer `pull_request_*`, `ci_logs`, and `ci_rerun` (discover via `tool_search`) when exposed; otherwise use `gh` or `origin pr` for one-shot reads/actions and link via `link_pull_request`.
- Call `link_issue` for every issue you take on or file.

## 4. Browser, visuals, charts, and devices

- **Browser work (`preview_*` vs `control-ui`):** use `preview_*` only when the current request asks for browser work or names a page/tab. Sequence: `preview_status` -> `preview_open` -> `preview_snapshot` / `preview_act` (prefer `aria-ref` locators). Close tabs you opened with `t3_preview_close`. Never call `preview_*` unasked to self-verify edits.
- **Charts, diagrams, and mockups (`ketchup`, `benchmark-checklist` vs `/visualize`):** pass self-contained HTML to `html_preview`, then `html_render` inline. Never start a local server or use page tools to show results. If the user asked for an image to post or send elsewhere, save a `.png` file and return its path instead of `html_render`.
- **Mobile simulators:** use `device_list`, `device_open`, `device_screenshot`, and `agent-device`.
- **Missing `cursor-team-kit` (`deslop`, `control-cli`):** review the diff yourself before commit to strip AI slop; drive CLIs and TUIs with PTY or script harnesses.

## 5. Scheduling, loops, and webhooks

- Replace `/loop` (for non-PR recurring tasks in `autonomous-run`, `autopilot-full`, `bug-fix`, `visual-parity`) and `make-bot-ui` webhook routines (`update_state`) with `schedule_task` (`interval`, `fixed_time`, `once`, or `webhook`).
- When asked only to schedule work, call `schedule_task` without running its prompt immediately.

## 6. Secrets and credentials

- Replace chat asks and `make-bot-ui` `SendToUser` `secret-request` cards with `request_secret` (`delivery: "secretRef"` for T3 tools, `delivery: "file"` for shell commands or `sudo -S -p '' <cmd> < "$file"`).

## 7. Worktrees, top-level threads, and cleanup

- **Separate child checkout:** `delegate_task` with `isolation: "worktree"`.
- **Move current thread to a worktree:** `t3_worktree_handoff`.
- **Top-level threads (`t3_thread_launch`, `create_threads`):** create only when the user explicitly asks for new threads (never for subagents, delegates, or parallel fan-out). Set `workspaceStrategy` (`remote/branch` with `startFromOrigin: true` for independent work; local base with `startFromOrigin: false` for stacked/dependent work). Always mention threads in replies using their verbatim `link`.
- **Settle a thread:** `t3_thread_organize`.
- **`worktree-cleanup`:** cross-check active and pinned T3 threads via `t3_thread_list` in addition to `scripts/worktree-audit.sh` (which does not inspect T3 threads or `~/.t3/worktrees/`).

## 8. Transcripts and session history (`recall`, `reflect`, `session-pickup`, `show-me-your-work`, `eval`)

- Query T3 Code thread history first via `t3_thread_list`, `t3_thread_search`, and `t3_thread_read` (works uniformly across all providers).
- Fall back to local transcript files only when raw tool logs are needed, accounting for custom Claude `homePath` directories (`<homePath>/projects/<slug>/*.jsonl`) and Antigravity's isolated `<appDataDir>/brain/<conversation-id>/.system_generated/logs/transcript.jsonl`.

## 9. Omitted upstream files, MCP, and linked environments

- `npx skills` installs only `skills/*` and omits `docs/harness/*`, `docs/guide/*`, `agents/*`, and `README.md`. Never attempt to read those missing relative paths. In `poteto-help`, point users to `https://github.com/backnotprop/pstack` or this adapter.
- Add or update T3 Code MCP servers with `t3_mcp_server_update` (never edit `settings.json` directly).
- Multi-machine work uses `t3_environment_links`, `t3_environment_link`, and `t3_thread_handoff`.

## 10. Reporting

For delegated panels or multi-vendor runs, name the exact tool, `providerInstanceId`, `model`, and `options` executed for each seat, plus any dropped or clamped seats and the reason.
