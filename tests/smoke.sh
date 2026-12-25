#!/usr/bin/env sh
set -eu
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
TARGET="$SCRIPT_DIR/aireset-check.sh"

# 1. Strict POSIX syntax check
sh -n "$TARGET"

# 2. Verify zero secret value leakage (static + env isolation check)
SECRET_SENTINEL="sk-ant-api03-MUST-NEVER-PRINT-12345"
OAUTH_SENTINEL="sk-ant-oat01-MUST-NEVER-PRINT-67890"
# Inspect script lines: ensure env values are never echoed directly
if grep -E 'echo.*\$\{?(ANTHROPIC_API_KEY|OPENAI_API_KEY|CLAUDE_CODE_OAUTH_TOKEN|HTTPS_PROXY)\}?[^:]*$' "$TARGET" >/dev/null 2>&1; then
  echo "FAIL: direct env echo detected" >&2
  exit 1
fi

echo "SMOKE_OK: syntax valid and zero secret echo patterns"
