---
name: next
description: Recommend the most useful next step in this project. Use when the user asks what to do next, what they are missing, or seems unsure how to proceed.
---

Look before you answer. Check the git status, open pull requests and their checks, the latest spec or plan, failing tests, and CLAUDE.md. If you can list scheduled tasks, check which ones cover this repo.

Then reply in under 120 words:

1. **Next:** the one step that matters most, and why. If it is safe and can be undone, offer to start it now.
2. **Automate:** one chore here that a routine should own, with its schedule. Skip this if nothing repeats.
3. **Missing:** one gap in how this project is set up, such as no commands in CLAUDE.md or a stale doc. Skip this if there is none.

Never give a list of tips. When the user says yes, do it. For a routine, write the whole prompt yourself: the goal, what done looks like, a draft pull request and no merging, and quiet when nothing changed.
