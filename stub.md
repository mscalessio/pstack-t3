# pstack in T3 Code

Gate check first: verify whether this session is running inside T3 Code (either your instructions include T3 Code orchestration rules, or your toolset includes a T3 `delegate_task` / `orchestrator_capabilities` tool or a `t3-code-*` MCP namespace).
- If NO (outside T3 Code): ignore this T3 section completely, do NOT read the two files below, and follow any requested `pstack` skill normally using your native tools without mentioning or calling T3 tools.
- If YES (inside T3 Code) AND any `pstack` skill, playbook (`poteto-mode`, `arena`, `swarm`, `interrogate`, `setup-pstack`, `recall`, `reflect`, `show-me-your-work`, `poteto-help`, `no-comments`, `how`, `ketchup`, `make-bot-ui`, `babysit`, `shipping`, `opening-a-pr`, `worktree-cleanup`, `autonomous-run`, `autopilot-*`, `visual-parity`, `session-pickup`), or `pstack-models.md` lookup is active:
  1. Read `~/.agents/pstack-t3/adapter.md` before acting on `pstack` instructions; it overrides conflicting `pstack` rules.
  2. Read `~/.agents/pstack-t3/pstack-models.md` (or `~/.agents/pstack-t3/pstack-models.local.md` if present) as the single `pstack` model configuration.
