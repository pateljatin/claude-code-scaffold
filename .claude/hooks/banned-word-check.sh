#!/usr/bin/env bash
# PreToolUse hook for Write and Edit. Works on the raw JSON, so it needs no jq.

input=$(cat)

# Only prose is checked. CLAUDE.md and .claude/ list the words, so they are exempt.
path=$(printf '%s' "$input" | sed -nE 's/.*"file_path"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' | head -n 1)
path="${path//\\\\//}"
# A worktree lives under .claude/, so judge its files by their path inside it.
path=$(printf '%s' "$path" | sed -E 's|.*\.claude/worktrees/[^/]+/||')
shopt -s nocasematch
[[ "$path" == *.md || "$path" == *.mdx || "$path" == *.txt || "$path" == *.html ]] || exit 0
[[ "/$path" == */CLAUDE.md || "/$path" == */.claude/* ]] && exit 0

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
