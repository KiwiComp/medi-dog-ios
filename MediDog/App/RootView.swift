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

    @State private var router = Router()

    var body: some View {
        VStack(spacing: 0) {
            // All tabs stay in place, so that each one keeps its state while another one is shown.
            ZStack {
                ForEach(AppTab.allCases, id: \.self) { tab in
                    let isSelected = tab == router.tab
                    screen(for: tab)
                        .opacity(isSelected ? 1 : 0)
                        .allowsHitTesting(isSelected)
                        .accessibilityHidden(!isSelected)
                }
            }
            TabBar(items: AppTab.allCases.map(\.item), selection: router.tab) { router.open($0) }
                .padding(.horizontal, AppSpacing.xl)
                .padding(.bottom, AppSpacing.xxl)
        }
        .ignoresSafeArea(.container, edges: .bottom)
        // The keyboard is only used in a menu and in the sheets, which make room for it themselves.
        .ignoresSafeArea(.keyboard)
        .background(AppColor.background, ignoresSafeAreaEdges: .all)
        .dropdownMenuHost()
        .sheet(item: $router.sheet) { sheet(for: $0) }
    }

    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {
        switch tab {
        case .medication:
            ComingSoonScreen(feature: .medication)
        case .expenses:
            ComingSoonScreen(feature: .expenses)
        case .calendar:
            ComingSoonScreen(feature: .calendar)
        case .dogs:
            DogsRoute(
                repository: dogRepository,
                now: { Date() },
                onNewDog: { router.present(.newDog) },
                onEditDog: { router.present(.editDog($0)) }
            )
        }
    }

    @ViewBuilder
    private func sheet(for destination: Destination) -> some View {
        switch destination {
        case .newDog:
            dogForm(.new)
        case .editDog(let id):
            dogForm(.edit(id))
        }
    }

    private func dogForm(_ mode: DogFormMode) -> some View {
        DogFormRoute(
            repository: dogRepository,
            mode: mode,
            now: { Date() },
            onSaved: { router.dismissSheet() }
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
