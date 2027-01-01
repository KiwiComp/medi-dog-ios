---
name: verify
description: Check format, lint, the project rules and translations, build the iOS app and its tests, run the unit tests and, when needed, the UI tests, then report the results. Use after every code change, before a pull request, or when the developer asks to verify the project.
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

CI (`.github/workflows/ci.yml`) runs checks 1 to 4 on every pull request, except the parts of check 2
that need reading. When you change a command here, change it there too. The other checks need a
simulator or a Mac app, and are only run here.

1. Format and lint, with the rules in `.swift-format`:
   `xcrun swift-format lint --strict --recursive .`

   Each finding is a failure. Never run a command that rewrites files, such as `swift-format format`,
   unless the developer asks.
2. Project rules and translations: `scripts/check-project.sh`

   It checks what each layer imports and uses, that `NavigationLink` and APIs older than Observation
   are not used, that the tests do not use `sleep`, that only the UI tests use XCTest and that only
   `TestStore` opens a store in the package's tests. Each line it prints under `FAILED` is a failure:
   code that breaks the rule, or the key of a text that lacks a finished translation.

   The script does not find everything, so also check the changed Swift files (find them as in
   check 7):
   - Compare them with the table in `docs/agents/architecture-principles.md`. A forbidden import, or a
     forbidden use of a type from another folder in the app target, is a failure. The script only
     finds a type where its name is written.
   - Check that every text they use is in the String Catalog, since a build from the command line does
     not add it.
3. Test the `AppCore` package directly on the Mac, without a simulator:
   `swift test --package-path AppCore -Xswiftc -warnings-as-errors`

   This finds code in the package that only compiles for iOS.
4. Build the app and all test targets, with compiler warnings as errors:
   `xcodebuild build-for-testing -scheme <scheme> -destination '<destination>' -quiet SWIFT_TREAT_WARNINGS_AS_ERRORS=YES`
5. Run the unit tests in the app and in the `AppCore` package:
   `xcodebuild test-without-building -scheme <scheme> -destination '<destination>' -skip-testing:<ui-tests>`

   Check in the output that `AppDomainTests` and `AppDataTests` ran, if they contain tests. If they did
   not, they are missing from the scheme's test action. Report that as a failure and ask the developer
   to add them in Xcode.

   The scheme runs the tests in English. Then run the app's unit tests in Swedish too, where
   `<unit-tests>` is the app's unit test target, usually `<app>Tests`:
   `xcodebuild test-without-building -scheme <scheme> -destination '<destination>' -only-testing:<unit-tests> -testLanguage sv -testRegion SE`
6. Only if the app supports Mac, build for Mac:
   `xcodebuild build -scheme <scheme> -destination 'platform=macOS' -quiet CODE_SIGNING_ALLOWED=NO SWIFT_TREAT_WARNINGS_AS_ERRORS=YES`
7. Run the UI tests, only when a file in the UI test target changed, or when a changed file belongs to
   a flow that a UI test covers:
   `xcodebuild test-without-building -scheme <scheme> -destination '<destination>' -only-testing:<ui-tests>`

   Find the changed files with `git diff --name-only <default-branch>...HEAD` and
   `git diff --name-only HEAD`, plus untracked files from `git status --porcelain`. Find the default
   branch with `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`; if that fails, it
   is usually `main`. If the repository has no commits yet, treat all files as changed.

## When a check fails

- Show the part of the output that explains the failure: the lint finding, the compiler error or
  warning, the failing test with its expectation, the broken project rule, or the missing translations.
  Not the whole log.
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
- other warnings from the build, only those in files changed on the branch.

