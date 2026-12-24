# SwiftUI App Architecture

## Architecture principles

The app is one app target and one local Swift package, `AppCore`. Each layer knows as little as possible, dependencies point one way, and only plain app models move between layers. Every screen is a stateful Route around a stateless Screen.

The module names are the same in every project. A module must not be called `Data`, since that is also a type in Foundation.

### Layers and dependencies

```mermaid
flowchart TD
    app["App<br/>Startup, RootView, creates the dependencies"]
    navigation["Navigation<br/>Router, Destination"]
    feature["Features<br/>Route, Screen, ViewModel"]
    ui["UI<br/>Theme and shared views"]
    common["Common<br/>UserMessage"]
    domain["AppDomain (package)<br/>App models, protocols, calculations"]
    data["AppData (package)<br/>SwiftData, network, system services"]

    app --> navigation
    app --> feature
    app --> data
    feature --> ui
    feature --> common
    feature --> domain
    ui --> common
    ui --> domain
    data --> domain
```

```text
<App>/                     app target
├── App/                   @main, RootView
├── Navigation/            Router, Destination
├── Features/<Name>/       XRoute, XScreen, XViewModel
├── UI/                    theme, shared views, UserMessage as text
├── Common/                UserMessage
└── Localizable.xcstrings
AppCore/                   local Swift package
├── Sources/AppDomain/     Models, Repositories, Services, Logic
├── Sources/AppData/       Database, Schema, repository implementations, DataLayer
└── Tests/                 AppDomainTests, AppDataTests
```

The table is the complete rule: anything not listed is forbidden.

| Where | May use | May import |
|---|---|---|
| `AppDomain` | Nothing | `Foundation` |
| `AppData` | `AppDomain` | `Foundation`, `AppDomain`, `SwiftData`, `OSLog` and the system frameworks it wraps |
| `Common` | Nothing | `Foundation` |
| `UI` | `Common`, `AppDomain` | `AppDomain`, `SwiftUI` and Apple's UI frameworks |
| `Features`: ViewModel | `Common`, `AppDomain` | `Foundation`, `Observation`, `AppDomain` |
| `Features`: Route, Screen and other views | `Common`, `UI`, `AppDomain`, and their own feature | `AppDomain`, `SwiftUI` and Apple's UI frameworks, such as `Charts` and `PhotosUI` |
| `Navigation` | Nothing | `Foundation`, `Observation` |
| `App` | Everything | Anything |

- Only `App` imports `AppData`. Features do not know that it exists.
- A feature never uses another feature.
- The compiler stops `AppDomain` from using the app, and everything outside `AppData` from using its internal types. It does not stop a feature from importing `AppData` or from using another folder in the app target, so check that in every review.

### AppDomain

- **App models** are plain structs or enums that are `Identifiable`, `Equatable` and `Sendable`, such as `Item`. They are the only models that move between layers.
- **Repository protocols** (`ItemRepository`) use app language. Reads that change over time return `AsyncThrowingStream` of app models. One-shot reads and writes are `async throws`.
- **Service protocols** describe what the app needs from the system, such as `NotificationScheduler`.
- **Logic** (totals, schedules, validation) is plain functions and structs that never fetch, save or schedule anything. They take everything they depend on as parameters, including the current time, `Calendar` and `Locale`. Use `Calendar` for date arithmetic, since a day is not always 24 hours.
- `DataError` is the only error type that leaves the data layer.
- Amounts of money are `Decimal`, never `Double`.
- Large data, such as photos, is not part of the app model. The repository has a separate function that loads it.
- Do not add a use case class that only forwards to a repository.

### AppData

- Everything is `internal` except `DataLayer`, which builds the repositories and services and exposes them as `AppDomain` protocols.
- Each kind of data has an app model, plus one model for each source it comes from: `ItemEntity` (`@Model`) if it is stored, and `NetworkItem` (`Decodable`) if it comes from the network. Conversions are private extensions in the file of the repository implementation.
- Implementations are named after their source: `SwiftDataItemRepository`, `OfflineFirstItemRepository`.
- All access to SwiftData goes through one `Database` actor. It holds the only `ModelContext`. Its closures return `Sendable` values, so the compiler stops an entity from leaving it.
- Every write saves explicitly. If anything fails, all changes in the write are rolled back.
- Before deleting an entity that has a `.cascade` relationship, load its children in the same write. Otherwise SwiftData can crash in `rollback()` if the write fails before it is saved.
- After each write, `Database` runs every active observation again. A repository never sends updates itself.
- With SwiftData, stored data is read only from SwiftData. An offline-first repository has an `async throws` refresh function that fetches from the network and writes to `Database`. If it fails, the stored data stays on screen.
- Errors from frameworks are logged with `Logger`, without personal data, and converted to `DataError`.
- Wrappers around system services only forward calls and convert types. Decisions, such as which notifications to schedule, belong in `AppDomain`.

#### Schema and migrations

- Entities are declared inside a `VersionedSchema` from the start (`extension SchemaV1 { @Model final class ItemEntity { … } }`), with a type alias to the current version.
- A schema version is released when a build with it has reached TestFlight or the App Store. A released version is never changed. `AGENTS.md` lists the released versions.
- A change after release adds a new version and a stage in the `SchemaMigrationPlan`.
- If the store cannot be opened, `DataLayer` throws and the app shows a blocking error. Never delete the store or replace it with an empty one.
- Photos and other large data use `@Attribute(.externalStorage)`.

#### iCloud sync

If `AGENTS.md` says that iCloud sync is planned or on, every entity follows CloudKit's rules from the start:

- Every attribute has a default value or is optional, and every relationship is optional and has an inverse.
- `@Attribute(.unique)` is not used. Every entity has its own `id: UUID`.
- Two devices can create the same thing while offline. Where that matters, define what makes two records the same and merge duplicates in a tested function.
- After the schema is deployed to CloudKit's production environment, only add to it.
- When sync is on, `Database` must also run its observations again when changes arrive from another device.

### ViewModels

- A screen has a ViewModel when it reads from a repository, has a form or does something that can fail. Static screens and shared views have none.
- A ViewModel is a `@MainActor @Observable final class` that belongs to one screen. It gets `AppDomain` protocols through its initializer, and `now: () -> Date` if it needs the current time.
- Screens share data through repositories, never through a shared ViewModel or store. State that belongs to the whole app, such as which dog is selected, may be a small `@Observable` class of its own.
- What the screen shows is `private(set) var state`. A value that a control edits, such as a form's draft, is `var`.
- Events are plain functions (`save()`, `delete(id:)`), `async` when they wait. Calculations belong in `AppDomain`.
- A ViewModel's initializer only stores values. Loading starts from `.task` in the Route.
- An edit form loads its values once, so that it never overwrites what the user has typed.
- ViewModels never navigate. When navigation follows data work, a flag says so (`isSaved`, `isDeleted`) and the Route calls its closure. A deleted item is its own state, so that "not found" does not flash while the screen closes.

### Route and Screen

Each screen has two views in two files.

- **Route** (`XRoute.swift`): gets ids, protocols and event closures through its initializer. It owns the ViewModel and UI-only state, such as whether a dialog is open, with `@State`. It starts loading, reacts to flags with `.onChange` and shows messages.
- **Screen** (`XScreen.swift`): data comes in as parameters and events go out as closures. It never receives a ViewModel, a repository, the `Router` or a `Destination`. It may have `@State` only for UI element state, such as focus or scroll position. Anything that decides what is shown is a parameter, or a `Binding` for a control or dialog.
- Closures describe what the user did, not where to go: `onOpenItem`, `onSaved`, `onClose`.
- Preview the Screen in every state, in light and dark mode and with a large text size.
- Views stay in the feature that uses them. Only those shared by several features go in `UI`.
- Use the app's own components and theme first. They are described under Design in `docs/plan.md`. If the design has a suitable component that is not built yet, build it instead of using a system component. Use a system component only when the design has no suitable one, and give it the theme's colors and text styles.
- Dynamic Type, dark mode and VoiceOver must work in every component, including the app's own. Give icon-only buttons an accessibility label.

### Dependencies

- `App` creates `DataLayer` once, and `RootView` passes each Route what it needs. Use initializers, so that every dependency is visible. There is no dependency injection library and there are no singletons.
- Do not put repositories in SwiftUI's environment.

### Navigation

- `Destination` is one enum for the whole app, `Hashable` and `Identifiable`. Its cases carry only ids and other simple values.
- `Router` is a `@MainActor @Observable final class` that holds the path (`[Destination]`) and the presented sheet (`Destination?`), and with tabs one path per tab. They change through functions such as `open`, `present` and `back`. Only `RootView` uses the setters, for SwiftUI's bindings.
- `RootView` holds the `NavigationStack`, the sheet and the one `switch` that turns a `Destination` into a Route. Only this `switch` connects one feature's closures to another feature's destinations.
- Screens do not pass results back to each other. A screen saves through a repository, and the previous screen gets the change through its observation.

### State and errors

- A screen that loads content has an enum with cases such as `loading`, `content`, `notFound`, `failed` and `deleted`. Empty is `content` with an empty list. State never holds an `Error` or user-facing text.
- **Blocking errors:** content could not be loaded. Show `ContentUnavailableView` with retry or another way forward.
- **Transient errors:** an action failed while content is shown. Keep the content and the user's input. The ViewModel sets `message: UserMessage?`, and the Route shows it with the shared alert modifier in `UI`, which turns `UserMessage` into text.
- Validation errors are shown next to the field.
- Never leave a `catch` empty, and never use `try?` where a failure matters to the user. A cancelled task is not an error and shows nothing.
- Do not use `try!`, force unwraps or `fatalError` for something that can happen at runtime.

### Strings

- User-facing strings live in the app target's String Catalog. The package has none.
- Keys start with the feature (`profile.title`), or with `common.` for strings shared by several features. Share a string only when the meaning is the same.
- Add each new key to the catalog with a value in every supported language. A build from the command line does not add missing keys.
- Use plural variations for counts, and `FormatStyle` for dates, numbers and currency.

### Swift and platform

- Use the Swift 6 language mode, with default actor isolation `nonisolated`, so that `@MainActor` is always written out. Do not use `@unchecked Sendable` or `nonisolated(unsafe)` to silence the compiler.
- Do not use an API newer than the app's minimum version without `if #available` and a fallback.

## Testing

A test must be able to fail when the behavior it tests breaks. Verify that the starting state differs from the expected result, perform the action, then verify the result.

| Code | Target | How |
|---|---|---|
| Logic in `AppDomain` | `AppDomainTests` | Fixed dates, calendars, time zones and locales |
| `Database` and repositories | `AppDataTests` | In-memory store. Test that a write reaches an active observation, and that a failed write changes nothing |
| Schema migration | `AppDataTests` | Create a store on disk with the old version, open it with the migration plan and check the data |
| ViewModels | App's unit tests | Fakes for repositories and services, which can also be told to throw |
| `Router`, and `UserMessage` as text | App's unit tests | Call it and check the result |
| The most important flows | App's UI tests | One test per flow that would make the app useless if it broke |

- Use Swift Testing, with parameterized tests when the same check runs for several inputs. UI tests use XCTest instead.
- Fakes are named after the protocol (`FakeItemRepository`). Do not use mocking libraries.
- Screens, Routes, the `switch` in `RootView` and wrappers around system services have no automated tests, so keep logic out of them. Preview the Screens, and list what should be tested by hand.
- Do not add anything to the app that only tests need.
- Tests never wait with `Task.sleep`, never share state, and never use the network or real notifications.
- A bug fix gets a regression test if the bug can be reproduced in a test.

## Example

The example follows one kind of data from the store to the screen.

```swift
// AppDomain/Models/Item.swift
import Foundation

public struct Item: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var name: String

    public init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}

// AppDomain/Repositories/ItemRepository.swift
import Foundation

public protocol ItemRepository: Sendable {
    func observeItems() async -> AsyncThrowingStream<[Item], any Error>
    func deleteItem(id: UUID) async throws
}

// AppDomain/Models/DataError.swift
public enum DataError: Error {
    case loadFailed
    case saveFailed
}
```

```swift
// AppData/Database.swift
import AppDomain
import Foundation
import OSLog
import SwiftData

@ModelActor
actor Database {
    private var observers: [UUID: @Sendable (ModelContext) -> Void] = [:]
    private let logger = Logger(subsystem: "AppData", category: "Database")

    func read<Value: Sendable>(
        _ body: @Sendable (ModelContext) throws -> Value
    ) throws -> Value {
        do {
            return try body(modelContext)
        } catch {
            logger.error("Read failed: \(error)")
            throw DataError.loadFailed
        }
    }

    func write<Value: Sendable>(
        _ body: @Sendable (ModelContext) throws -> Value
    ) throws -> Value {
        let result: Value
        do {
            result = try body(modelContext)
            try modelContext.save()
        } catch {
            modelContext.rollback()
            logger.error("Write failed: \(error)")
            throw DataError.saveFailed
        }
        for notify in observers.values {
            notify(modelContext)
        }
        return result
    }

    func observe<Value: Sendable>(
        _ fetch: @escaping @Sendable (ModelContext) throws -> Value
    ) -> AsyncThrowingStream<Value, any Error> {
        let (stream, continuation) = AsyncThrowingStream<Value, any Error>
            .makeStream(bufferingPolicy: .bufferingNewest(1))
        let id = UUID()
        let logger = self.logger

        let notify: @Sendable (ModelContext) -> Void = { context in
            do {
                continuation.yield(try fetch(context))
            } catch {
                logger.error("Observation failed: \(error)")
                continuation.finish(throwing: DataError.loadFailed)
            }
        }
        continuation.onTermination = { _ in
            Task { await self.removeObserver(id) }
        }
        observers[id] = notify
        notify(modelContext)
        return stream
    }

    private func removeObserver(_ id: UUID) {
        observers[id] = nil
    }
}
```

```swift
// AppData/SwiftDataItemRepository.swift
import AppDomain
import Foundation
import SwiftData

struct SwiftDataItemRepository: ItemRepository {
    let database: Database

    func observeItems() async -> AsyncThrowingStream<[Item], any Error> {
        await database.observe { context in
            let descriptor = FetchDescriptor<ItemEntity>(sortBy: [SortDescriptor(\.name)])
            return try context.fetch(descriptor).map { $0.toItem() }
        }
    }

    func deleteItem(id: UUID) async throws {
        try await database.write { context in
            let descriptor = FetchDescriptor<ItemEntity>(predicate: #Predicate { $0.id == id })
            for entity in try context.fetch(descriptor) {
                context.delete(entity)
            }
        }
    }
}

private extension ItemEntity {
    func toItem() -> Item {
        Item(id: id, name: name)
    }
}
```

```swift
// AppData/DataLayer.swift
import AppDomain
import SwiftData

public struct DataLayer: Sendable {
    public let itemRepository: any ItemRepository

    public init() throws {
        let container = try ModelContainer(
            for: Schema(versionedSchema: SchemaV1.self),
            migrationPlan: AppMigrationPlan.self
        )
        let database = Database(modelContainer: container)
        itemRepository = SwiftDataItemRepository(database: database)
    }
}
```

```swift
// Features/ItemList/ItemListViewModel.swift
import AppDomain
import Foundation
import Observation

@MainActor
@Observable
final class ItemListViewModel {
    private(set) var state = ItemListState.loading
    var message: UserMessage?

    private let repository: any ItemRepository

    init(repository: any ItemRepository) {
        self.repository = repository
    }

    func observe() async {
        if state == .failed { state = .loading }
        do {
            for try await items in await repository.observeItems() {
                state = .content(items)
            }
        } catch {
            state = .failed
        }
    }

    func delete(id: UUID) async {
        do {
            try await repository.deleteItem(id: id)
        } catch {
            message = .deleteFailed
        }
    }
}
```

```swift
// Features/ItemList/ItemListRoute.swift
import AppDomain
import SwiftUI

struct ItemListRoute: View {
    @State private var viewModel: ItemListViewModel
    @State private var attempt = 0
    private let onOpenItem: (UUID) -> Void

    init(repository: any ItemRepository, onOpenItem: @escaping (UUID) -> Void) {
        self.viewModel = ItemListViewModel(repository: repository)
        self.onOpenItem = onOpenItem
    }

    var body: some View {
        ItemListScreen(
            state: viewModel.state,
            onOpenItem: onOpenItem,
            onDeleteItem: { id in Task { await viewModel.delete(id: id) } },
            onRetry: { attempt += 1 }
        )
        .task(id: attempt) { await viewModel.observe() }
        .userMessageAlert($viewModel.message)
    }
}
```

```swift
// Features/ItemList/ItemListScreen.swift
import AppDomain
import SwiftUI

enum ItemListState: Equatable {
    case loading
    case content([Item])
    case failed
}

struct ItemListScreen: View {
    let state: ItemListState
    let onOpenItem: (UUID) -> Void
    let onDeleteItem: (UUID) -> Void
    let onRetry: () -> Void

    var body: some View {
        switch state {
        case .loading:
            ProgressView()
        case .content(let items) where items.isEmpty:
            ContentUnavailableView {
                Text("item_list.empty")
            }
        case .content(let items):
            List(items) { item in
                Button(item.name) { onOpenItem(item.id) }
                    .swipeActions {
                        Button("common.delete", role: .destructive) { onDeleteItem(item.id) }
                    }
            }
        case .failed:
            ContentUnavailableView {
                Text("item_list.load_failed")
            } actions: {
                Button("common.retry", action: onRetry)
            }
        }
    }
}

#Preview("Content") {
    ItemListScreen(
        state: .content([Item(name: "First"), Item(name: "Second")]),
        onOpenItem: { _ in },
        onDeleteItem: { _ in },
        onRetry: {}
    )
}
```
