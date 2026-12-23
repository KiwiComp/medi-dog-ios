# MediDog

MediDog is a local-first SwiftUI app that helps dog owners keep track of expenses, medications and vet care.

The app is in early development. So far it only has a start screen. The roadmap is in [docs/plan.md](docs/plan.md).

## Requirements

- Xcode 26 or later
- An iPhone or iPad, or a simulator, with iOS 17 or later

The app has no third-party dependencies.

## Getting started

Open `MediDog.xcodeproj` in Xcode, choose the `MediDog` scheme and a simulator, and run.

To build and run all tests from the command line, use the name of a simulator that you have installed:

```bash
xcodebuild test -scheme MediDog -destination 'platform=iOS Simulator,name=iPhone 17'
```

`xcrun simctl list devices available` lists the installed simulators.

## Project structure

```text
MediDog/                   app target: startup, screens and translations
AppCore/                   local Swift package
├── Sources/AppDomain/     app models, protocols and calculations
├── Sources/AppData/       storage with SwiftData
└── Tests/                 unit tests for the package
MediDogTests/              unit tests for the app
MediDogUITests/            UI tests
docs/                      plan, architecture and working conventions
```

## Documentation

| Document | Content |
|---|---|
| [docs/plan.md](docs/plan.md) | Roadmap, technical decisions and data model |
| [docs/agents/architecture-principles.md](docs/agents/architecture-principles.md) | Layers, dependencies, testing and a code example |
| [docs/agents/working-conventions.md](docs/agents/working-conventions.md) | Language, Git and how work is done |
| [AGENTS.md](AGENTS.md) | Instructions and project facts for AI agents |
