# AGENTS.md

## Read first

These documents hold the rules, and this file does not repeat them. Read the ones that apply before you start. Claude Code loads the first two by itself, through `CLAUDE.md`.

| Document | Read |
|---|---|
| `docs/agents/working-conventions.md` | For every task |
| `docs/agents/architecture-principles.md` | Before planning, writing or reviewing code |
| `docs/agents/architecture-example.md` | When you need to see how the parts fit together in code |
| `docs/plan.md` | Before planning a feature |

## Project facts

The documents in `docs/agents/` and the skills refer to these facts. Update them when they change.

- **Scheme:** `MediDog`. It runs all test targets.
- **Minimum version:** iOS 17.
- **Devices:** iPhone, in portrait only. iPad and Mac wait until there is an MVP for iPhone. `AppCore` also lists macOS 14, only so that its tests can run on a Mac without a simulator. Code in the package must therefore compile for macOS too: put iOS-only APIs inside `#if os(iOS)`.
- **Languages:** English (the String Catalog's source language) and Swedish.
- **iCloud sync:** planned, in step 7 of `docs/plan.md`. It is not on yet.
- **Released schema versions:** none.
- **CI:** GitHub Actions, in `.github/workflows/ci.yml`, on every pull request that changes more than Markdown files. It checks format, lint and the project rules in `scripts/check-project.sh`, tests `AppCore` and builds the app and all tests, with warnings as errors. It never starts a simulator, so `MediDogTests` and the UI tests run only locally, with `/verify`. GitHub does not stop a merge when CI fails, since that requires GitHub Pro or a public repository.

## Skills

The instructions are in `.claude/skills/<name>/SKILL.md`. If your tool does not support skills, read that file and follow it when the skill is requested.

| Skill | Use | Started by |
|---|---|---|
| `/new-feature` | Clarify, plan and implement a new feature | Developer only |
| `/verify` | Check the project after every code change | Agent or developer |
| `/review-changes` | Review the branch's changes for important problems | Developer only |
| `/pull-request` | Commit, push, open a pull request and take screenshots of changed UI | Developer only |

## Approved deviations

Lasting deviations from `docs/agents/`, including the code structure in `docs/agents/architecture-principles.md`, that the developer has approved for this project, each with its reason.

- **One path for all tabs:** `Router` holds one path, not one per tab. The views in it cover the tab bar, so the user cannot change tab while one is open.
