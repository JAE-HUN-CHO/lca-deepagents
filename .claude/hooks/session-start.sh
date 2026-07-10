#!/bin/bash
set -euo pipefail

# SessionStart hook for Claude Code on the web.
# Installs the Python course dependencies so tests and linters work in
# remote sessions. Local sessions are untouched.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "$CLAUDE_PROJECT_DIR/python"

# Ensure uv is available (pre-installed in most remote containers).
if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
  if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$CLAUDE_ENV_FILE"
  fi
fi

# Install dependencies (including the dev group: ruff) into python/.venv.
# Idempotent: re-runs are fast thanks to uv's cache and the lockfile.
uv sync

echo "session-start hook: python dependencies ready ($(uv run python --version 2>&1))"
