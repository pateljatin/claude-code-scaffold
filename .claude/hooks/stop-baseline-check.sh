#!/usr/bin/env bash
# Stop hook: warns about unresolved markers in changed files. The PowerShell version is stop-baseline-check.ps1.
# Plain output from a Stop hook is not shown, so the warning goes in systemMessage.

warnings=""
while IFS= read -r file; do
    if [[ -f "$file" ]] && grep -qE 'TODO|FIXME|HACK' "$file"; then
        warnings+="${warnings:+, }$file"
    fi
done < <(git diff --name-only --relative HEAD 2>/dev/null)

if [[ -n "$warnings" ]]; then
    escaped=$(printf '%s' "$warnings" | sed 's/\\/\\\\/g; s/"/\\"/g')
    printf '{"systemMessage":"Unresolved TODO, FIXME, or HACK in: %s"}\n' "$escaped"
fi

exit 0
