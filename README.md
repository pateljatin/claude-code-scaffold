# claude-code-scaffold ⚡

**A small starting setup for every new Claude Code project, on Windows and Mac.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Template tests](https://github.com/pateljatin/claude-code-scaffold/actions/workflows/template-tests.yml/badge.svg)](https://github.com/pateljatin/claude-code-scaffold/actions/workflows/template-tests.yml)

[![Live Site](https://img.shields.io/badge/🌐_Live_Site-visit-C15F3C?style=for-the-badge)](https://pateljatin.github.io/claude-code-scaffold/)

---

## What is this?

Claude Code already plans, reviews, ships, and runs apps on its own. This template adds only what it does not do by itself: a short `CLAUDE.md`, rules that stop risky commands and keep secrets unread, a writing check, two small skills, and a locked-down GitHub PR assistant.

## You need

- [Claude Code](https://code.claude.com/docs/en/setup), git, and the [GitHub CLI](https://cli.github.com/)
- On Windows, [Git for Windows](https://git-scm.com/downloads/win). The hook is a bash script and runs in Git Bash.

## Quick start

### A new project

1. Click **Use this template**, then clone your new repo.
2. Open Claude Code in it and run `/scaffold`. It asks for the name, description, and stack, then removes the files only the template needs.

### A project you already have

**Windows (PowerShell):**
```powershell
git clone https://github.com/pateljatin/claude-code-scaffold
cd claude-code-scaffold
powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Target C:\path\to\your-project
```

**Mac or Linux:**
```bash
git clone https://github.com/pateljatin/claude-code-scaffold
cd claude-code-scaffold
./setup.sh /path/to/your-project
```

Files you already have are kept, never overwritten. Missing lines are added to `.gitignore` and `.gitattributes`. If the folder is not a git repo, the script offers to create a private GitHub repo.

## What a new project gets

```
CLAUDE.md                       short: what it is, commands, rules
.claude/
  settings.json                 ask and deny rules, one hook
  hooks/banned-word-check.sh    blocks banned words and em-dashes in prose files
  skills/verify/                run the project and show that a change works
  skills/next/                  recommend the next step
.github/workflows/
  claude-pr-assistant.yml       @.claude on pull requests
```

For planning, review, shipping, and running apps, use what is built in: plan mode, `/code-review`, `/security-review`, `/ship`, `/run`, and `/init`.

## Permission rules

- **Ask first:** recursive deletes, force pushes, hard resets, `git clean`, branch deletes, and SQL drops, in both the Bash and PowerShell tools
- **Never read:** `.env` files, private keys, Apple signing files, and `secrets/`

The rules match commands as Claude writes them, and a script that opens a file itself gets past them. Treat them as a guard rail, not a security boundary.

## A new Mac

```bash
xcode-select --install
curl -fsSL https://claude.ai/install.sh | bash
brew install gh && gh auth login
```

The second `brew` line needs [Homebrew](https://brew.sh). Your personal `~/.claude/CLAUDE.md`, settings, and plugins stay on each computer, so copy over what you want.

To check the hook and the permission rules in a real session, run `bash tests/live-check.sh` in a clone of this repo.

### iOS apps

Install Xcode and an iOS simulator. [Claude Code Desktop](https://code.claude.com/docs/en/desktop-ios-simulator) on macOS 15 or later can show and tap the simulator. The terminal version reaches it through [computer use](https://code.claude.com/docs/en/computer-use). The `verify` skill includes the `xcodebuild` and `simctl` steps.

## GitHub PR assistant

Comment `@.claude` on a pull request. It reads the code and answers in a comment; it cannot push.

- Only an OWNER, MEMBER, or COLLABORATOR can trigger it
- Fork pull requests are blocked
- The comment is passed through a file, never put into a shell command
- Claude writes its reply to a file and a separate step posts it, so it cannot attach other files
- Actions are pinned to commit SHAs

**Required:** the workflow signs in with your Claude subscription. Run `claude setup-token`, then `gh secret set CLAUDE_CODE_OAUTH_TOKEN` and paste the token when asked. The token lasts one year.

## Working on the template

`bash tests/test.sh` installs into temporary folders and checks the result. GitHub runs it on macOS and Windows for every pull request.

## Inspiration

Patterns from Boris Cherny's public writing on how he uses Claude Code (he created it at Anthropic) and from the official documentation.

---

[MIT License](LICENSE)
