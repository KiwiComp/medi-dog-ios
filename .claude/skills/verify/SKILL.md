---
name: verify
description: Build the iOS app and its tests, run the unit tests, check layer imports and translations and, when needed, run the UI tests, then report the results. Use after every code change, before a pull request, or when the developer asks to verify the project.
model: claude-haiku-5-5
---

# Verify

Run the checks below from the project root, in this order. Stop at the first failure and report it.
Never weaken, disable or skip a test to make a check pass.

If the project docs (such as AGENTS.md, CLAUDE.md or docs/) name other commands or extra checks,
follow them.

## Language

- All communication with the developer is in Swedish, including progress updates and the report. Quote
  output from the tools as it is.
- Everything in the project is in English, as described under "Language" in
  `docs/agents/working-conventions.md`.

## Before starting

- Run `xcodebuild -version`. If it fails, `xcodebuild` checks cannot be run here. Run the other
  checks, and say clearly which ones were not run. Never claim that the app builds or that tests pass
  when they were not run.
- `<scheme>` is the app's scheme. Find it with `xcodebuild -list` if the project docs do not name it. If the project root has an `.xcworkspace` file, add `-workspace <file>` to every
  command.
- `<destination>` is a simulator: run `xcrun simctl list devices available` and choose an iPhone, if
  possible one that is already booted. Write it as `platform=iOS Simulator,id=<UDID>`. Use the same
  one for all checks. If no simulator is available, build with `generic/platform=iOS Simulator` and
  report that the tests were not run.
- `<ui-tests>` is the UI test target that `xcodebuild -list` shows, usually `<app>UITests`.

## Checks

1. Build the app and all test targets:
   `xcodebuild build-for-testing -scheme <scheme> -destination '<destination>' -quiet`
2. Run the unit tests in the app and in the `AppCore` package:
   `xcodebuild test-without-building -scheme <scheme> -destination '<destination>' -skip-testing:<ui-tests>`

   Check in the output that `AppDomainTests` and `AppDataTests` ran, if they contain tests. If they did
   not, they are missing from the scheme's test action. Report that as a failure and ask the developer
   to add them in Xcode.
3. Only if the app supports Mac, build for Mac:
   `xcodebuild build -scheme <scheme> -destination 'platform=macOS' -quiet CODE_SIGNING_ALLOWED=NO`
4. Static analysis, only if the project configures it: `swiftlint lint --quiet` if there is a
   `.swiftlint.yml`, or `xcrun swift-format lint --recursive <source folder>` if there is a
   `.swift-format`. Never run a command that rewrites files, such as `swiftlint --fix` or
   `swift-format format`, unless the developer asks.
5. Layer imports: run the commands below with the app's source folder. Each line they print is a
   failure: the first finds `AppData` outside `App/`, the second finds SwiftData outside `AppData`, and
   the third finds anything but Foundation in `AppDomain`.

   ```bash
   grep -rnE --include='*.swift' '^[[:space:]]*(@[a-z_]+ )?import +AppData' <app> | grep -v '^<app>/App/'
   grep -rnE --include='*.swift' '^[[:space:]]*(@[a-z_]+ )?import +(SwiftData|CoreData)' <app> AppCore/Sources/AppDomain
   grep -rnE --include='*.swift' '^[[:space:]]*(@[a-z_]+ )?import ' AppCore/Sources/AppDomain | grep -vE 'import +Foundation[[:space:]]*$'
   ```

   Then compare the changed Swift files (find them as in step 7) with the table in
   `docs/agents/architecture-principles.md`. A forbidden import, or a forbidden use of a type from
   another folder in the app target, is a failure.
6. Translations, only if the app has a String Catalog (`.xcstrings`) and supports several languages:
   run the command below for each language except the catalog's source language, with the language
   code (such as `sv`) and the path to the catalog. Include the source language if the keys are names
   such as `profile.title` instead of the text itself. Each key it prints lacks a finished
   translation and is a failure.

   ```bash
   jq -r --arg lang sv '
     .strings | to_entries[]
     | select(.key != "" and .value.shouldTranslate != false)
     | .value.localizations[$lang] as $l
     | select($l == null or ([$l | .. | .stringUnit? // empty | .state] | length == 0 or any(. != "translated")))
     | .key' path/to/Localizable.xcstrings
   ```

   Also check that every text used in the changed Swift files is in the catalog, since a build from
   the command line does not add it.
7. Run the UI tests, only when a file in the UI test target changed, or when a changed file belongs to
   a flow that a UI test covers:
   `xcodebuild test-without-building -scheme <scheme> -destination '<destination>' -only-testing:<ui-tests>`

   Find the changed files with `git diff --name-only <default-branch>...HEAD` and
   `git diff --name-only HEAD`, plus untracked files from `git status --porcelain`. Find the default
   branch with `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`; if that fails, it
   is usually `main`. If the repository has no commits yet, treat all files as changed.

## When a check fails

- Show the part of the output that explains the failure: the compiler error, the failing test with
  its expectation, the forbidden import, or the missing translations. Not the whole log.
- If the simulator fails to start or the test runner loses its connection, run the check once more. If
  it fails again, report it as a problem with the environment, not with the app.
- During a task where you changed the code, including /new-feature, fix failures caused by your own
  change and run the checks again. For a failure that was there before the task, follow "Definition
  of done" in `docs/agents/working-conventions.md`.
- Otherwise, including during /pull-request or when the developer only asked you to verify, do not
  start fixing anything unless the developer asked for it.

## Report

Answer the developer with:

- each check that was run and its result (passed, failed, number of tests if it is printed),
- the simulator and iOS version that were used,
- each check that was not run, and why,
- compiler and static analysis warnings, only those in files changed on the branch.

