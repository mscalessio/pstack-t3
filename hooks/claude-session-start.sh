#!/usr/bin/env bash
# T3 Code SessionStart hook for Claude Code instances (`claudeAgent` driver).
# Injects stub.md ONLY when running inside a T3 Code orchestrated session.
# Outside T3 Code, emits 0 bytes and exits 0.
set -euo pipefail

if [ "${CLAUDE_CODE_ENTRYPOINT:-}" != "t3-code" ] && [ -z "${T3CODE_THREAD_ID:-}" ]; then
  exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STUB_FILE="$(cd "$SCRIPT_DIR/.." && pwd)/stub.md"

if [ ! -r "$STUB_FILE" ]; then
  exit 0
fi

python3 - "$STUB_FILE" <<'PY'
import json, sys
with open(sys.argv[1], "r", encoding="utf-8") as fh:
    content = fh.read()
payload = {
    "hookSpecificOutput": {
        "hookEventName": "SessionStart",
        "additionalContext": content,
    }
}
sys.stdout.write(json.dumps(payload) + "\n")
PY
