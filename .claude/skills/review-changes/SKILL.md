---
name: review-changes
description: Review the changes on the current branch for important bugs and breaks of the project's rules, and report only what would stop a merge. Use when the developer asks for a review.
model: claude-opus-5-6
disable-model-invocation: true
---

# Review changes

Review the changes on the current branch and report the important problems. Do not edit, commit or
push anything, and do not run `xcodebuild`: the build and the tests belong to the verify skill.

## Language

- All communication with the developer is in Swedish, including the report and the suggested fixes.
- Everything in the project is in English, as described under "Language" in
  `docs/agents/working-conventions.md`. Code in a suggested fix follows that too.

## 1. Read

- Find the changed files with `git diff --name-only <default-branch>...HEAD` and
  `git diff --name-only HEAD`, plus untracked files from `git status --porcelain`. Find the default
  branch with `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`; if that fails, it
  is usually `main`.
- If nothing has changed, say so and stop.
- Read `docs/agents/working-conventions.md` and the project docs it describes.
- Read the changes, and as much of the surrounding code as you need to understand them.

## 2. Decide what to report

Report a problem only if the answer to both questions is yes:

1. **Can you point to it?** It breaks a specific rule in the documents above, or there is a concrete
   scenario in which the app does the wrong thing. Otherwise it is a matter of taste.
2. **Is it important?** A developer would stop the merge because of it.

Report, for example:

- Bugs: crashes, wrong behavior, lost data or user input, leaked secrets.
- Breaks of an architecture rule in the project docs.
- Data and error handling: an empty `catch`, `try?` that hides a failed write, code that deletes the
  store when it cannot be opened, a change to a released SwiftData schema without a migration, or
  unfinished form input that is saved.
- User-facing text that is hard-coded or lacks a translation, if the app supports several languages.
- Swift risks: force unwraps and `try!` that can fail at runtime, use of a model after it is deleted,
  and `@unchecked Sendable` or `nonisolated(unsafe)` that only silences the compiler.
- Tests that the project docs require but that are missing, new logic without any test, and tests that
  cannot fail.

Do not report:

- Style, formatting or wording.
- An alternative solution that is only equally good.
- Refactorings, small performance improvements or comments.
- Small deviations without practical consequences, for example in a name or a file's placement.
- Problems in code that the changes do not touch.
- Deviations that the project docs list as approved.

If you are unsure whether a problem is real, read more of the code. If you are still unsure, leave
it out, unless it could cause a crash or data loss. Then report it and mark it as unverified.

## 3. Report

Make one pass, and report the most serious problem first. For each problem, give:

- the file and line,
- the problem,
- the rule it breaks, or the scenario in which it fails,
- a short suggested fix.

If there are no important problems to report, say so in one sentence. Do not add praise, and do not
add smaller findings to fill the report.

Do not fix anything until the developer chooses what to fix.

