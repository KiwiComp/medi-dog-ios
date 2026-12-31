//
//  RootView.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import AppDomain
import SwiftUI

/// Connects the screens to each other and gives them what they need.
struct RootView: View {
    let dogRepository: any DogRepository
    let expenseRepository: any ExpenseRepository
    let unsavedExpenseRepository: any UnsavedExpenseRepository
    let photoCompressor: any PhotoCompressor
    let cameraPermission: any CameraPermission

    @State private var router = Router()

    var body: some View {
        NavigationStack(path: $router.path) {
            VStack(spacing: 0) {
                if let tab = router.tab {
                    tabs(selected: tab)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(.container, edges: .bottom)
            // The keyboard is only used in a menu and in the sheets, which make room for it
            // themselves.
            .ignoresSafeArea(.keyboard)
            // Also behind the keyboard, which has round corners.
            .background { AppColor.background.ignoresSafeArea() }
            .dropdownMenuHost()
            .hiddenNavigationBar()
            .navigationDestination(for: Destination.self) { destination in
                route(for: destination)
                    .background(AppColor.background, ignoresSafeAreaEdges: .all)
                    .hiddenNavigationBar()
            }
        }
        .sheet(item: $router.sheet) { route(for: $0) }
        .task { await start() }
    }

    @ViewBuilder
    private func tabs(selected: AppTab) -> some View {
        // All tabs stay in place, so that each one keeps its state while another one is shown.
        ZStack {
            ForEach(AppTab.allCases, id: \.self) { tab in
                let isSelected = tab == selected
                screen(for: tab)
                    .opacity(isSelected ? 1 : 0)
                    .allowsHitTesting(isSelected)
                    .accessibilityHidden(!isSelected)
            }
        }
        TabBar(items: AppTab.allCases.map(\.item), selection: selected) { router.open($0) }
            .padding(.horizontal, AppSpacing.sm)
            .padding(.bottom, AppSpacing.xxl)
    }

    /// Also opens the sheet for an expense again, if the app was closed before the user had saved it.
    private func start() async {
        let hasActiveDog = await hasActiveDog()
        // The app starts as usual if this fails. The user can do nothing about it.
        let unsaved = try? await unsavedExpenseRepository.unsavedExpense()
        router.start(hasActiveDog: hasActiveDog)
        if let unsaved { router.reopenExpenseForm(expenseID: unsaved.expenseID) }
    }

    /// `false` also when the dogs cannot be read, since the Dogs tab says so.
    private func hasActiveDog() async -> Bool {
        do {
            for try await dogs in await dogRepository.observeDogs() {
                return dogs.contains { !$0.isArchived }
            }
            return false
        } catch {
            return false
        }
    }

    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {
        switch tab {
        case .medication:
            ComingSoonScreen(feature: .medication)
        case .expenses:
            ExpensesRoute(
                dogRepository: dogRepository,
                expenseRepository: expenseRepository,
                now: { Date() },
                requestedDogID: router.requestedExpensesDogID,
                onShowedDog: { router.finishExpensesRequest() },
                onNewDog: { router.present(.newDog) },
                onNewExpense: { router.present(.newExpense(dogID: $0)) },
                onOpenExpense: { router.open(.expense($0)) }
            )
        case .calendar:
            ComingSoonScreen(feature: .calendar)
        case .dogs:
            DogsRoute(
                repository: dogRepository,
                expenseRepository: expenseRepository,
                now: { Date() },
                onNewDog: { router.present(.newDog) },
                onEditDog: { router.present(.editDog($0)) },
                onOpenExpenses: { router.openExpenses(dogID: $0) }
            )
        }
    }

    @ViewBuilder
    private func route(for destination: Destination) -> some View {
        switch destination {
        case .newDog:
            dogForm(.new)
        case .editDog(let id):
            dogForm(.edit(id))
        case .newExpense(let dogID):
            expenseForm(.new(dogID: dogID))
        case .expense(let id):
            ExpenseDetailRoute(
                id: id,
                dogRepository: dogRepository,
                expenseRepository: expenseRepository,
                onBack: { router.close(.expense(id)) },
                onEdit: { router.present(.editExpense(id)) },
                onDeleted: { closeDeletedExpense(id: id) }
            )
        case .editExpense(let id):
            expenseForm(.edit(id)) { closeDeletedExpense(id: id) }
        }
    }

    /// Goes back to the list. An expense is deleted in the sheet, which covers its detail view, so
    /// only the sheet moves.
    private func closeDeletedExpense(id: UUID) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { router.close(.expense(id)) }
        router.dismissSheet()
    }

    private func dogForm(_ mode: DogFormMode) -> some View {
        DogFormRoute(
            repository: dogRepository,
            mode: mode,
            now: { Date() },
            onSaved: { router.dismissSheet() }
        )
    }

    private func expenseForm(
        _ mode: ExpenseFormMode, onDeleted: @escaping () -> Void = {}
    ) -> some View {
        ExpenseFormRoute(
            dogRepository: dogRepository,
            expenseRepository: expenseRepository,
            unsavedExpenseRepository: unsavedExpenseRepository,
            photoCompressor: photoCompressor,
            cameraPermission: cameraPermission,
            mode: mode,
            now: { Date() },
            onSaved: { router.dismissSheet() },
            onDeleted: onDeleted
        )
    }
}

extension AppTab {
    fileprivate var item: TabBar<AppTab>.Item {
        switch self {
        case .medication:
            TabBar.Item(
                id: self,
                title: String(localized: "common.tab.medication"),
                icon: .medicine,
                selectedIcon: .medicineFill
            )
        case .expenses:
            TabBar.Item(
                id: self,
                title: String(localized: "common.tab.expenses"),
                icon: .receipt,
                selectedIcon: .receiptFill
            )
        case .calendar:
            TabBar.Item(
                id: self,
                title: String(localized: "common.tab.calendar"),
                icon: .calendar,
                selectedIcon: .calendarFill
            )
        case .dogs:
            TabBar.Item(
                id: self,
                title: String(localized: "common.tab.dogs"),
                icon: .dogs,
                selectedIcon: .dogs
            )
        }
    }
}
