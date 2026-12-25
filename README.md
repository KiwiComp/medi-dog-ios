# MediDog

MediDog is a local-first SwiftUI app that helps dog owners keep track of expenses, medications and vet care.

The app is in early development. So far you can add your dogs, edit their profiles, switch between them, and archive and restore them. You can also log expenses for one or more dogs, add a photo of the receipt, and see what each month and category costs. The roadmap is in [docs/plan.md](docs/plan.md).

## Requirements

- Xcode 26 or later
- An iPhone, or an iPhone simulator, with iOS 17 or later

The app has no third-party dependencies.

## Getting started

Open `MediDog.xcodeproj` in Xcode, choose the `MediDog` scheme and a simulator, and run.

To build and run all tests from the command line, use the name of a simulator that you have installed:

```bash
xcodebuild test -scheme MediDog -destination 'platform=iOS Simulator,name=iPhone 17'
```

`xcrun simctl list devices available` lists the installed simulators.

The tests in the `AppCore` package also run directly on a Mac with macOS 14 or later, without a simulator:

```bash
swift test --package-path AppCore
```

## Checks

GitHub Actions checks every pull request that changes more than Markdown files. It builds the app and all tests with warnings as errors, and runs the `AppCore` tests. The app's unit tests and the UI tests need a simulator and are only run locally.

It also runs two quick checks that you can run yourself:

```bash
xcrun swift-format lint --strict --recursive .
```

checks format and lint with the rules in `.swift-format`, and

```bash
scripts/check-project.sh
```

checks project rules that the compiler does not, such as what each layer may use, and that every text is translated.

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
scripts/                   checks used locally and by CI
```

## Documentation

| Document | Content |
|---|---|
| [docs/plan.md](docs/plan.md) | Roadmap, technical decisions and data model |
| [docs/agents/architecture-principles.md](docs/agents/architecture-principles.md) | Layers, dependencies and testing |
| [docs/agents/architecture-example.md](docs/agents/architecture-example.md) | A code example that follows one kind of data from the store to the screen |
| [docs/agents/working-conventions.md](docs/agents/working-conventions.md) | Language, Git and how work is done |
| [AGENTS.md](AGENTS.md) | Instructions and project facts for AI agents |
