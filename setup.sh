#!/usr/bin/env bash
# Apply the claude-code-scaffold templates to a project directory. Existing files are kept.
# Usage: ./setup.sh [target-directory]
set -euo pipefail

SCAFFOLD_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$(pwd)}"

prompt_required() {
    local question="$1"
    local answer=""
    while [[ -z "$answer" ]]; do
        read -rp "$question: " answer
    done
    echo "$answer"
}

echo ""
echo "claude-code-scaffold setup"
echo ""

PROJECT_NAME=$(prompt_required "Project name (e.g. my-app)")
DESCRIPTION=$(prompt_required "One-line project description")
STACK=$(prompt_required "Primary stack (e.g. Next.js, Python, Swift and SwiftUI)")

echo ""
echo "Target directory: $TARGET"
read -rp "Apply scaffold here? [y/N] " confirm
if [[ ! "$confirm" =~ ^[yY]$ ]]; then
    echo "Aborted."
    exit 0
fi

mkdir -p "$TARGET"

# Answers such as Python/FastAPI contain characters that are special to sed
escape_sed() {
    printf '%s' "$1" | sed 's/[&/\]/\\&/g'
}

FILES=(
    "CLAUDE.md"
    ".claude/settings.json"
    ".claude/hooks/banned-word-check.sh"
    ".claude/skills/verify/SKILL.md"
    ".claude/skills/next/SKILL.md"
    ".github/workflows/claude-pr-assistant.yml"
)

WRITTEN=()
for file in "${FILES[@]}"; do
    if [[ -e "$TARGET/$file" ]]; then
        echo "  kept your $file"
        continue
    fi
    mkdir -p "$(dirname "$TARGET/$file")"
    sed \
        -e "s/YOUR_PROJECT/$(escape_sed "$PROJECT_NAME")/g" \
        -e "s/YOUR_DESCRIPTION/$(escape_sed "$DESCRIPTION")/g" \
        -e "s/YOUR_STACK/$(escape_sed "$STACK")/g" \
        "$SCAFFOLD_ROOT/$file" > "$TARGET/$file"
    WRITTEN+=("$file")
    echo "  wrote $file"
done

add_lines() {
    local file="$TARGET/$1" line added=0
    shift
    touch "$file"
    # Added lines go first, so your own lines, including "!" exceptions, still win.
    for line in "$@"; do
        if ! tr -d '\r' < "$file" | grep -qxF -- "$line"; then
            echo "$line" >> "$file.new"
            added=1
        fi
    done
    if [[ $added == 1 ]]; then
        cat "$file" >> "$file.new"
        mv "$file.new" "$file"
        echo "  updated ${file#$TARGET/}"
    fi
    return 0
}

add_lines .gitignore '.env' '.env.*' '!.env.example' '*.pem' '*.key' '*.p8' '*.p12' '*.mobileprovision' \
    '.claude/settings.local.json' '.claude/worktrees/' 'CLAUDE.local.md' 'xcuserdata/' 'DerivedData/' '.DS_Store'
add_lines .gitattributes '*.sh text eol=lf'

if ! grep -qs 'banned-word-check.sh' "$TARGET/.claude/settings.json"; then
    echo ""
    echo "Your settings.json was kept, so the hook and permission rules are not active."
    echo "Copy what you want from $SCAFFOLD_ROOT/.claude/settings.json"
fi

echo ""
echo "Scaffold applied."

if ! git -C "$TARGET" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    read -rp "Create a private GitHub repo '$PROJECT_NAME' now? [y/N] " create_repo
    if [[ "$create_repo" =~ ^[yY]$ ]]; then
        git -C "$TARGET" init -q
        git -C "$TARGET" add -- .gitignore .gitattributes ${WRITTEN[@]+"${WRITTEN[@]}"}
        git -C "$TARGET" commit -qm "Add Claude Code setup"
        gh repo create "$PROJECT_NAME" --private --source "$TARGET" --remote origin --push
    fi
fi

echo ""
echo "Next: open Claude Code in $TARGET. For the PR assistant, run 'claude setup-token',"
echo "then 'gh secret set CLAUDE_CODE_OAUTH_TOKEN' in the project."
