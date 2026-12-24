#!/usr/bin/env bash
# UserPromptSubmit hook, prints once per session. The PowerShell version is session-start-habits.ps1.

session_id=$(sed -nE 's/.*"session_id"[[:space:]]*:[[:space:]]*"([A-Za-z0-9_-]+)".*/\1/p' | head -n 1)
stamp="${TMPDIR:-/tmp}/claude-session-${session_id}.started"

if [[ ! -e "$stamp" ]]; then
    touch "$stamp"
    cat <<'EOF'
Session habits:
  - Suggest /compact at 70% context
  - One task per conversation
  - /btw for side questions that shouldn't enter history
EOF
fi

exit 0
