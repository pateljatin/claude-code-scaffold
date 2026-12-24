---
name: scaffold
description: Set up a new project created with "Use this template". Run it once.
disable-model-invocation: true
---

Run `git remote get-url origin`. If it is `pateljatin/claude-code-scaffold`, stop: this is the template itself.

Ask these one at a time:

1. Project name?
2. One-line description?
3. Primary stack? (for example Next.js, Python, or Swift and SwiftUI)

Then:

1. In CLAUDE.md, replace `YOUR_PROJECT`, `YOUR_DESCRIPTION`, and `YOUR_STACK` with the answers.
2. Add the usual ignore lines for that stack to `.gitignore`.
3. Show this list of files that only the template needs, and delete them after the user agrees: `site/`, `tests/`, `setup.sh`, `setup.ps1`, `LICENSE`, `.github/workflows/pages.yml`, `.github/workflows/template-tests.yml`, and `.claude/skills/scaffold/`.
4. In the same step, replace `README.md` with the project name and description.
5. If there is no `origin` remote, offer `gh repo create <name> --private --source . --remote origin --push` after committing.

End by saying that the PR assistant needs a `CLAUDE_CODE_OAUTH_TOKEN` repository secret: run `claude setup-token`, then `gh secret set CLAUDE_CODE_OAUTH_TOKEN`.
