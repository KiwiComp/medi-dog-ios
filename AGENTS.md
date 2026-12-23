# AGENTS.md

## Read first

These documents hold the rules, and this file does not repeat them. Read the ones that apply before you start.

| Document | Read |
|---|---|
| `docs/agents/working-conventions.md` | For every task |
| `docs/agents/architecture-principles.md` | Before planning, writing or reviewing code |
| `docs/plan.md` | Before planning a feature |

## Project facts

The documents in `docs/agents/` and the skills refer to these facts. Update them when they change.

- **Scheme:** `MediDog`. It runs all test targets.
- **Minimum version:** iOS 17.
- **Devices:** iPhone and iPad.
- **Languages:** English (the String Catalog's source language) and Swedish.
- **iCloud sync:** planned, in step 7 of `docs/plan.md`. It is not on yet.
- **Released schema versions:** none.

## Skills

The instructions are in `.claude/skills/<name>/SKILL.md`. If your tool does not support skills, read that file and follow it when the skill is requested.

| Skill | Use | Started by |
|---|---|---|
| `/new-feature` | Clarify, plan and implement a new feature | Developer only |
| `/verify` | Check the project after every code change | Agent or developer |
| `/review-changes` | Review the branch's changes for important problems | Developer only |
| `/pull-request` | Commit, push and open a pull request | Developer only |

## Approved deviations

Lasting deviations from `docs/agents/`, including the code structure in `docs/agents/architecture-principles.md`, that the developer has approved for this project, each with its reason.

- None
