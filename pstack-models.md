# pstack model configuration (unified canonical source for T3 Code).
# One line per role. Delete a line to fall back to the skill default.
# `inherit-parent` or `auto`: run on the parent chat model.
# Optional machine-local override: place a gitignored `pstack-models.local.md` beside this file.
# defaults: 3
# budget: large (xhigh)
feature, refactoring: claude-opus-5-5-xhigh-fast
bug-fix: claude-opus-5-5-xhigh-fast
perf-issue: claude-opus-5-5-xhigh-fast
hillclimb: claude-opus-5-5-xhigh-fast
judgment and prose: claude-opus-5-5-xhigh-fast
arena runners: claude-opus-5-5-high-fast, gemini-4-neon-xhigh, gpt-6.2-sol-high
arena cross-judge pool: claude-opus-5-5-high-fast, gemini-4-neon-xhigh, gpt-6.2-sol-high
swarm workers: claude-opus-5-5-high-fast
interrogate reviewers: claude-opus-5-5-high-fast, gemini-4-neon-xhigh, gpt-6.2-sol-high
