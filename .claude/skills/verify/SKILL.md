---
name: verify
description: Check that a change works by running the project and looking at the result. Use after any code change and before saying it is done.
---

Report evidence, not only a verdict.

1. **Find the commands.** Read the Commands section of CLAUDE.md. If it is empty, work them out from the project files, then offer to write them there.
2. **Static checks.** Run the type check, lint, or build.
3. **Tests.** Run the test suite. If there is none, say so.
4. **Run it** and exercise what changed:
   - Web: start the dev server, open the changed pages in a browser, take screenshots, and read console errors.
   - CLI or library: run the changed command or call, and show its output.
   - iOS (needs a Mac with Xcode): list schemes with `xcodebuild -list` and devices with `xcrun simctl list devices available`, run `xcodebuild test` against a listed simulator, then launch the app in it and capture the screen with `xcrun simctl io booted screenshot <file>.png`. Claude Code Desktop can show and tap the simulator itself.
5. **Report** pass or fail for each step, with the output or screenshot that shows it. If you could not check something, say so.

Never submit real data, spend money, or touch production while verifying.
