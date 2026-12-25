# Architecture example

The example follows one kind of data from the store to the screen. The rules it follows are in `docs/agents/architecture-principles.md`.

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
