#!/usr/bin/env bash
# PreToolUse hook for Write and Edit. The PowerShell version is banned-word-check.ps1.
# Works on the raw JSON, so it needs no jq.

input=$(cat)
text="${input#*\"tool_input\"}"
# Only the new text counts, so an edit can still remove a banned word.
text=$(printf '%s' "$text" | sed -E 's/"(old_string|file_path)"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"//g')

em_dash=$(printf '\342\200\224')
em_dash_escaped='\u2014'
banned=("$em_dash" "$em_dash_escaped" "AI-powered" "leverage" "seamless" "robust" "revolutionary" "transformative" "ecosystem")

for word in "${banned[@]}"; do
    if [[ "$text" == *"$word"* ]]; then
        label="$word"
        if [[ "$word" == "$em_dash" || "$word" == "$em_dash_escaped" ]]; then
            label="em-dash"
        fi
        printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Banned word or pattern: %s. Rephrase before writing."}}\n' "$label"
        exit 0
    fi
done

exit 0
