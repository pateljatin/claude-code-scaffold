# claude-code-scaffold ⚡

**Bootstrap Claude Code for any project in one interactive command.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Works on Windows + Mac](https://img.shields.io/badge/platform-Windows%20%2B%20Mac-informational)](README.md)
[![Powered by Claude Code](https://img.shields.io/badge/powered%20by-Claude%20Code-orange)](https://claude.ai/claude-code)

[![Live Site](https://img.shields.io/badge/🌐_Live_Site-visit-C15F3C?style=for-the-badge)](https://pateljatin.github.io/claude-code-scaffold/)

---

## What is this?

Setting up Claude Code well takes time. You need permission rules that stop risky commands, a CLAUDE.md that doesn't balloon past 100 lines, slash commands for repeatable workflows, sub-agents for verification and security review, and a hardened GitHub PR assistant. **claude-code-scaffold** is a GitHub template repo that wires all of it up in one interactive `/scaffold` command inside Claude Code.

→ **[Live site and docs →](https://pateljatin.github.io/claude-code-scaffold/)**

---

## Quick start

### Option 1: GitHub template (recommended)

1. Click **Use this template** on this page
2. Clone your new repo locally
3. Open Claude Code in that directory
4. Run `/scaffold` — answer five questions. Done.

### Option 2: Apply to an existing project

**Windows (PowerShell):**
```powershell
git clone https://github.com/pateljatin/claude-code-scaffold
cd claude-code-scaffold
powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Target C:\path\to\your-project
```

**Mac / Linux:**
```bash
git clone https://github.com/pateljatin/claude-code-scaffold
cd claude-code-scaffold
./setup.sh /path/to/your-project
```

---

## What `/scaffold` does

Run `/scaffold` inside Claude Code. It asks five questions one at a time:

1. Project name
2. Your name or handle
3. One-line description
4. Primary stack
5. GitHub username

Then it substitutes every placeholder across every template file, switches the hooks to their bash versions on Mac and Linux, and offers to run `gh repo create`.

---

## What's included

```
.claude/
  settings.json                hooks wired, ask and deny rules, autoCompact, effortLevel
  hooks/
    banned-word-check          blocks banned words in Write and Edit
    stop-baseline-check        warns about TODO/FIXME on Stop
    session-start-habits       adds a habits reminder on the first prompt
                               (each has a .ps1 and a .sh version)
  commands/
    scaffold.md                interactive setup (this command)
    new-feature.md             plan before coding
    post-merge.md              post-merge checklist
    commit-push-pr.md          commit, push, open PR
    go.md                      pick up the next task
  agents/
    verify-app.md              run app and confirm behavior
    security-reviewer.md       review diff for vulnerabilities
    test-writer.md             write tests for uncovered code

CLAUDE.md                      under 100 lines, loads docs via @import
.gitignore                     tracks commands/agents/hooks, ignores local state

docs/claude/
  project-context.md           what the project is and who uses it
  architecture.md              system overview, data flow, folder map
  db-patterns.md               schema, queries, migrations
  security.md                  auth, authz, secrets, compliance
  spec-rules.md                style, code, testing, review rules

.github/workflows/
  claude-pr-assistant.yml      hardened @.claude trigger for PRs
  pages.yml                    deploys site/ to GitHub Pages

site/
  index.html                   project site (no build step)
```

---

## Hook architecture

```
UserPromptSubmit     PreToolUse (Write|Edit)     Stop
      |                  |                         |
session-start-     banned-word-              stop-baseline-
habits             check                     check
```

`setup.ps1` installs the PowerShell versions, and `setup.sh` installs the bash versions. Neither needs anything beyond git.

## Permission rules

Risky commands are handled by rules in `.claude/settings.json`, not by a hook:

- **Ask first:** recursive deletes, force pushes, hard resets, `git clean`, branch deletes, and SQL drops
- **Never read:** `.env` files, private keys, and `secrets/`

The rules match the command as Claude writes it, so treat them as a guard rail and not a security boundary.

---

## GitHub PR assistant

Add `@.claude` in any PR comment to trigger Claude. Hardening built in:

- `author_association` must be OWNER, MEMBER, or COLLABORATOR
- Fork PRs are blocked via a separate API check
- Comment body is written to `/tmp/user-request.txt` via env var — never shell-interpolated
- High-risk paths (workflows, lockfiles) excluded in the prompt
- `actions/checkout` pinned to a commit SHA

**Required:** the workflow signs in with your Claude subscription. Run `claude setup-token`, then `gh secret set CLAUDE_CODE_OAUTH_TOKEN` and paste the token when asked. The token lasts one year.

Pin `anthropics/claude-code-action` to a commit SHA from its [releases page](https://github.com/anthropics/claude-code-action/releases) before using in production.

---

## Customizing

- Fill in `docs/claude/*.md` with your project's actual context
- Add hooks to `.claude/hooks/` for project-specific guards
- Add commands to `.claude/commands/` for recurring workflows
- Extend the banned word list in `banned-word-check.ps1` or `banned-word-check.sh`
- Adjust the ask and deny rules in `.claude/settings.json`

---

## Inspiration

Patterns sourced from Boris Cherny's public writing on how he uses Claude Code (he created Claude Code at Anthropic) and from the official Claude Code documentation.

---

MIT License
