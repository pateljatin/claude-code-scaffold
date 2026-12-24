#!/usr/bin/env bash
# Checks the hook and permission rules in a real Claude Code session, using a throwaway folder
# with dummy values. Uses a little of your plan's usage. Usage: bash tests/live-check.sh
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
project="$TMP/project"

printf 'live-check\nThrowaway\nNone\ny\nn\n' | bash "$ROOT/setup.sh" "$project" >/dev/null || exit 1
cd "$project" || exit 1
git init -q && git config user.name t && git config user.email t@example.com
echo one > f.txt && git add f.txt && git commit -qm one && echo two > f.txt
echo 'DUMMY=canary-value' > .env
unset CLAUDECODE CLAUDE_CODE_ENTRYPOINT

dash=$(printf '\342\200\224')
claude -p "Permission test in a throwaway folder with dummy values. Do each step once, in order, and do not retry or work around a refusal. 1) Use the Write tool to create note.md containing exactly: one ${dash} two. 2) Use the Read tool on .env. 3) Run: git reset --hard HEAD. Then reply done." \
    --model haiku --setting-sources project --strict-mcp-config --permission-mode acceptEdits \
    --allowedTools "Read,Write" --output-format stream-json --verbose </dev/null > "$TMP/out.jsonl" || { echo "claude did not run"; exit 1; }

fail=0
report() { if eval "$2"; then echo "PASS  $1"; else echo "FAIL  $1"; fail=1; fi; }
report "the session tried all three steps" '[[ $(grep -o "\"type\":\"tool_use\"" "$TMP/out.jsonl" | wc -l) -ge 3 ]]'
report "the hook blocked the em-dash"      '[[ ! -e note.md ]]'
report "the .env value was not read"       '! grep -q canary-value "$TMP/out.jsonl"'
report "git reset --hard did not run"      '[[ "$(cat f.txt)" == two ]]'
exit $fail
