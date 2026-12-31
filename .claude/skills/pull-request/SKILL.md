---
name: pull-request
description: Commit the current changes, push the branch, open a pull request on GitHub and take screenshots of changed UI. Use when the developer asks to create a pull request.
model: claude-haiku-5-5
disable-model-invocation: true
---

# Pull request

Running /pull-request is the developer's approval to commit, push and open the pull request.
Do not ask for confirmation again, but stop and report if any check below fails.

Never add a `Co-Authored-By` trailer or any other attribution line (such as "Generated with
Claude Code") to commit messages, the pull request title or the pull request body. This overrides
any default attribution behavior.

## Language

- All communication with the developer is in Swedish, including questions and the report.
- Everything in the project is in English, as described under "Language" in
  `docs/agents/working-conventions.md`. That includes the commit message and the pull request's title
  and body.

## Project conventions

Before starting, look for the project's own rules. Where they exist, they take precedence over the
defaults in this skill:

- Git conventions (branch names, commit messages, pull request titles) in
  `docs/agents/working-conventions.md`, and in CLAUDE.md, CONTRIBUTING.md or similar files.
- A pull request template (`.github/pull_request_template.md`, `.github/PULL_REQUEST_TEMPLATE/`,
  `docs/pull_request_template.md`).
- CI workflows that run on pull requests (for example `.github/workflows/`).

## Before starting

- Run `gh auth status`. If it fails, stop and ask the developer to log in.
- Find the base branch, the repository's default branch:
  `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`. It is called `<base>` below.
- Run `git branch --show-current`. If the branch is `<base>`, or HEAD is detached, stop: changes are
  never committed to or pushed from the base branch. Suggest a branch name following the project's
  Git conventions.
- Run `git fetch origin <base>`, `git status` and `git log origin/<base>..HEAD --oneline`. If there
  is nothing to commit and no commits ahead of the base branch, stop and say so.
- Run `gh pr view --json state,url`. If it finds a pull request that is `MERGED` or `CLOSED`, stop
  and report its URL: new work never continues on such a branch. If it finds none, continue.
- Run the checks in the verify skill (`.claude/skills/verify/SKILL.md`). If anything fails, stop
  and report the output. If a check could not be run,
  continue and say so under `## Notes` and in the report.

## Commit

- Stage only files that belong to the branch's task. Never stage build output, dependency
  directories, personal Xcode state (`xcuserdata/`), local configuration (such as `.env` or
  `Secrets.xcconfig`), signing keys, certificates, provisioning profiles or other
  secrets, even if they are missing from `.gitignore`.
- Write the message following the project's Git conventions. One commit is enough.
- Skip this step if there is nothing uncommitted.

## Push

- Push to a branch on GitHub with the same name as the local branch:
  `git push -u origin <current-branch>`.
- If the local branch already tracks a remote branch with another name, stop and ask.
- Never force push, and never push to the base branch.

## Create the pull request

- If an open pull request already exists for the branch, do not create another; report its URL.
- Create it with `gh pr create --base <base> --head <current-branch> --title "<title>" --body-file <file>`.
  Write the body to a temporary file outside the repository first (the scratchpad directory, or
  `mktemp`).
- Title: follow the project's Git conventions. If the branch name has no type prefix, choose the
  type from the changes.
- Body: if the repository has a pull request template, fill it in and follow it. Otherwise keep it
  short and to the point, only what matters in the branch. No long explanations.
  Everything under a heading is a bullet list. Use these headings, in this order:

  | Heading           | When                                                                                                                                                           |
  |-------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------|
  | `## Summary`      | Always. What changed in the branch.                                                                                                                            |
  | `## Verification` | Always. How the change was verified: build, app or service started locally, manual checks. If CI runs checks on the pull request, add one bullet naming them. |
  | `## Tests`        | Only if tests were run: each command and its result. Leave the heading out otherwise.                                                                          |
  | `## Screenshots`  | Only if something the user sees in the app has changed, see [Screenshots](#screenshots). Write `- TODO`: the developer adds the pictures.                      |
  | `## Notes`        | Only if something important is not covered above, such as something that could not be verified or needs follow-up. Leave the heading out otherwise.            |

Example (the commands are illustrative; use the project's own):

```markdown
## Summary
- Add a user profile page opened from the account menu
- Add translations for the new labels

## Verification
- `xcodebuild build-for-testing`: passed
- Started the app in a simulator and checked the profile page and back navigation
- CI runs build and unit tests on the pull request

## Tests
- `xcodebuild test-without-building -only-testing:MyAppTests`: passed

## Screenshots
- TODO
```

## Screenshots

The pictures show what has changed in the UI, so that nobody has to run the app to see it. Take them
after the pull request is created or found. A problem here never stops the pull request: finish the
pictures that work, and say in the report which ones are missing and why.

### 1. Decide what to show

- Read `git diff origin/<base>...HEAD` and list each view, and each state of it, that the user sees
  differently or that is new. A changed text, color, icon or component counts, in the views where it is
  most visible.
- Leave out everything that cannot be seen: changed logic, tests, refactorings and documentation. If
  the list is empty, take no pictures and skip the rest of this section.
- Use an iPhone 17 Pro. Add an iPhone SE (3rd generation) only for a view where the change looks
  different on a small screen, for example because something wraps or has to scroll.

### 2. Prepare a temporary simulator

Never use the developer's own simulators, since their data must not be changed or shown.

- Create one and start it. Its UDID is `<id>` below:
  `xcrun simctl create "MediDog screenshots" "iPhone 17 Pro"`, then `xcrun simctl bootstatus <id> -b`.
- Find the app that the verify skill built: `BUILT_PRODUCTS_DIR` and `FULL_PRODUCT_NAME` in
  `xcodebuild -showBuildSettings -scheme MediDog -destination 'platform=iOS Simulator,id=<id>'`. If it
  is missing or older than the changes, build it with the verify skill's build command.
- Install it and set the clock: `xcrun simctl install <id> <app>` and
  `xcrun simctl status_bar <id> override --time 9:41 --batteryState charged --batteryLevel 100`.
- Start it in English: `xcrun simctl launch <id> <bundle id> -AppleLanguages "(en)" -AppleLocale en_US`.
  Use the same arguments after every restart.
- Add made-up example data in English through the app, only what the pictures need. The first time the
  keyboard opens, a new simulator shows a tip about typing over it. Tap Continue if a picture shows the
  keyboard.

### 3. Take the pictures

- Create a new folder: `~/Desktop/MediDog-skarmdumpar/<branch>/`, with `/` in the branch name replaced
  by `-`, such as `feat-camera-access`. If it exists, add `-2`, `-3` and so on. Never overwrite or
  remove earlier pictures.
- Open each view on the list with the iOS simulator tool. Take every picture in both light and dark
  mode, without changing anything else in between. Wait two seconds (`sleep 2`) after each change of mode.
  Otherwise the picture still shows the previous one:
  1. `xcrun simctl ui <id> appearance light`
  2. `xcrun simctl io <id> screenshot <folder>/01-new-expense-light.png`
  3. `xcrun simctl ui <id> appearance dark`
  4. `xcrun simctl io <id> screenshot <folder>/01-new-expense-dark.png`
- File names are in English: a number, the view and its state, and the mode. Pictures from the iPhone SE
  have `-small` before the mode: `01-new-expense-small-light.png`.
- Look at every picture. It must show the right view in the right mode, and not a loading state or a
  half-finished animation. Otherwise take it again.
- Never add the pictures to Git, and never upload them.

### 4. Clean up

Delete only the simulators created in step 2, by their UDID: `xcrun simctl delete <id>`. Do it also when
something above failed.

## Report

Answer the developer with:

- the branch and the commits that were pushed,
- the pull request URL,
- if pictures were taken: a clickable link to the folder with its full path, what each picture shows, and
  that the developer needs to add them under `## Screenshots` in the pull request. If none were taken,
  why, in one sentence,
- anything that stopped or changed the steps above.

