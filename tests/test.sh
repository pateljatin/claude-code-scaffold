#!/usr/bin/env bash
# Installs the template into temporary folders and checks the result. Usage: bash tests/test.sh
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# The stub and the empty login keep any test from creating a real repo.
mkdir -p "$TMP/bin" "$TMP/gh-config"
export GH_CONFIG_DIR="$TMP/gh-config" GH_TOKEN=invalid GH_LOG="$TMP/gh.log"
printf '#!/bin/sh\necho "$@" >> "$GH_LOG"\n' > "$TMP/bin/gh"
printf '@echo %%* >> "%%GH_LOG%%"\r\n' > "$TMP/bin/gh.cmd"
chmod +x "$TMP/bin/gh"
export PATH="$TMP/bin:$PATH"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com

pass=0; fail=0
ok() {
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then pass=$((pass+1)); echo "PASS  $name"
    else fail=$((fail+1)); echo "FAIL  $name"; fi
}
not() { ! "$@"; }

answers() { printf 'demo-app\nCosts $0 & runs/fast\nSwift, SwiftUI\ny\n%s\n' "$1"; }
install_sh() { answers "$2" | bash "$ROOT/setup.sh" "$1" >"$TMP/setup.log" 2>&1; }
install_ps1() {
    answers "$2" | powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ROOT/setup.ps1")" \
        -Target "$(cygpath -w "$1")" >"$TMP/setup.log" 2>&1
}

hook() { # project, file_path, extra tool_input JSON
    local command
    command=$(sed -nE 's/.*"command": "(.*)"[[:space:]]*$/\1/p' "$1/.claude/settings.json" | sed 's/\\"/"/g')
    printf '{"tool_name":"Write","tool_input":{"file_path":"%s",%s}}' "$2" "$3" \
        | CLAUDE_PROJECT_DIR="$1" bash -c "$command"
}
denies() { [[ "$(hook "$@")" == *'"permissionDecision":"deny"'* ]]; }
allows() { local out; out=$(hook "$@") && [[ -z "$out" ]]; }
has_bom() { [[ "$(head -c3 "$1")" == "$(printf '\357\273\277')" ]]; }
ps1_hooks() { ls "$1"/.claude/hooks/*.ps1; }

check_new_project() { # installer
    local p="$TMP/$1" dash
    dash=$(printf '\342\200\224')
    : > "$GH_LOG"
    "$1" "$p" y
    for f in CLAUDE.md .claude/settings.json .claude/hooks/banned-word-check.sh .claude/skills/verify/SKILL.md \
             .claude/skills/next/SKILL.md .github/workflows/claude-pr-assistant.yml .gitignore .gitattributes; do
        ok "$1 writes $f" test -f "$p/$f"
    done
    ok "$1 ships no PowerShell hooks" not ps1_hooks "$p"
    ok "$1 fills name"            grep -qF '# demo-app' "$p/CLAUDE.md"
    ok "$1 fills description"     grep -qF 'Costs $0 & runs/fast' "$p/CLAUDE.md"
    ok "$1 fills stack"           grep -qF 'Swift, SwiftUI' "$p/CLAUDE.md"
    ok "$1 leaves no placeholder" not grep -q 'YOUR_' "$p/CLAUDE.md"
    ok "$1 writes no BOM"         not has_bom "$p/CLAUDE.md"
    ok "$1 keeps hook lines LF"   not grep -q $'\r' "$p/.claude/hooks/banned-word-check.sh"
    ok "$1 ignores .env"          git -C "$p" check-ignore -q .env
    ok "$1 ignores p8 keys"       git -C "$p" check-ignore -q AuthKey.p8
    ok "$1 makes a private repo"  grep -q -- '--private' "$GH_LOG"
    ok "$1 never asks for public" not grep -q -- '--public' "$GH_LOG"
    ok "$1 commits before pushing" git -C "$p" rev-parse HEAD

    ok "$1 hook denies em-dash"        denies "$p" notes.md "\"content\":\"a ${dash} b\""
    ok "$1 hook denies capitals"       denies "$p" notes.md '"content":"Seamless setup"'
    ok "$1 hook denies in an edit"     denies "$p" page.html '"old_string":"x","new_string":"robust"'
    ok "$1 hook allows removing words" allows "$p" notes.md '"old_string":"leverage","new_string":"use"'
    ok "$1 hook allows clean prose"    allows "$p" notes.md '"content":"plain"'
    ok "$1 hook skips code files"      allows "$p" App.swift '"content":"let robust = true"'
    ok "$1 hook skips CLAUDE.md"       allows "$p" /x/CLAUDE.md '"content":"Never write: seamless"'
    ok "$1 hook checks worktree files"  denies "$p" /x/.claude/worktrees/w/README.md '"content":"seamless"'
    ok "$1 hook skips worktree skills"  allows "$p" /x/.claude/worktrees/w/.claude/skills/a.md '"content":"seamless"'
    ok "$1 hook skips .claude files"   allows "$p" 'C:\\x\\.claude\\skills\\a.md' '"content":"seamless"'
}

check_existing_project() { # installer
    local p="$TMP/existing-$1"
    mkdir -p "$p/.claude"
    git -C "$p" init -q
    printf '# Mine\n' > "$p/CLAUDE.md"
    printf '{"mine":true}\n' > "$p/.claude/settings.json"
    printf 'node_modules/' > "$p/.gitignore"
    : > "$GH_LOG"
    "$1" "$p" y
    "$1" "$p" y
    ok "$1 keeps existing CLAUDE.md"     grep -qx '# Mine' "$p/CLAUDE.md"
    ok "$1 keeps existing settings.json" grep -qF '{"mine":true}' "$p/.claude/settings.json"
    ok "$1 keeps existing ignore lines"  grep -q '^node_modules/' "$p/.gitignore"
    ok "$1 adds .env to .gitignore once" test "$(tr -d '\r' < "$p/.gitignore" | grep -cx '.env')" = 1
    ok "$1 offers no repo for a git folder" not test -s "$GH_LOG"
}

ok "setup.sh is executable in git" bash -c '[[ "$(git -C "$1" ls-files -s setup.sh)" == 100755* ]]' _ "$ROOT"
settings="$ROOT/.claude/settings.json"
while IFS= read -r rule; do
    ok "PowerShell asks for: $rule" grep -qF "\"PowerShell($rule)\"" "$settings"
done < <(sed -nE 's/.*"Bash\(((git |\*DROP)[^)]*)\)".*/\1/p' "$settings")
for f in .env .env.local .env.staging .env.test .env.preview .env.production .env.prod .env.dev .env.stage .env.backup .envrc '*.p8' '*.p12'; do
    ok "denies reading $f" grep -qF "\"Read(./**/$f)\"" "$settings"
done

for rule in '*drop table*' '*drop database*' 'git push * +*' 'rm -Rf *' 'rm -f -r *' 'rm --recursive *' 'git -C * push --force*' 'git -C * push -f*' 'git -C * push * --force*' 'git -C * push * -f*' 'git -C * push * +*' 'git -C * reset --hard*'; do
    ok "asks for: $rule" grep -qF "\"Bash($rule)\"" "$settings"
done
ok "denies nested secrets folders" grep -qF '"Read(./**/secrets/**)"' "$settings"
workflow="$ROOT/.github/workflows/claude-pr-assistant.yml"
ok "assistant cannot post comments itself" not grep -q 'allowedTools.*gh pr comment' "$workflow"
ok "assistant checkout keeps no token"     grep -q 'persist-credentials: false' "$workflow"

check_env_example() { # installer
    local p="$TMP/example-$1"
    mkdir -p "$p"
    git -C "$p" init -q
    printf '!.env.example\n' > "$p/.gitignore"
    "$1" "$p" n
    ok "$1 keeps .env.example tracked" not git -C "$p" check-ignore -q .env.example
    ok "$1 still ignores .env"         git -C "$p" check-ignore -q .env
}

check_env_example install_sh
check_new_project install_sh
check_existing_project install_sh
if command -v powershell >/dev/null 2>&1 && command -v cygpath >/dev/null 2>&1; then
    check_env_example install_ps1
    check_new_project install_ps1
    check_existing_project install_ps1
fi

echo "== $pass passed, $fail failed"
[[ $fail == 0 ]]
