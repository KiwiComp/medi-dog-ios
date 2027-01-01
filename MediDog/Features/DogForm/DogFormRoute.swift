//
//  DogFormRoute.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// The sheet for a new dog, or for changing one.
struct DogFormRoute: View {
    @State private var viewModel: DogFormViewModel
    @State private var attempt = 0
    private let onSaved: () -> Void

    init(
        repository: any DogRepository,
        mode: DogFormMode,
        now: @escaping () -> Date,
        onSaved: @escaping () -> Void
    ) {
        self.viewModel = DogFormViewModel(
            repository: repository, mode: mode, now: now, locale: .autoupdatingCurrent)
        self.onSaved = onSaved
    }

    var body: some View {
        DogFormScreen(
            state: viewModel.state,
            isNew: viewModel.mode == .new,
            draft: $viewModel.draft,
            today: viewModel.today,
            canSave: viewModel.canSave,
            onDecreaseWeight: { viewModel.decreaseWeight() },
            onIncreaseWeight: { viewModel.increaseWeight() },
            onSave: save,
            onRetry: { attempt += 1 }
        )
        .task(id: attempt) { await viewModel.load() }
        .onChange(of: viewModel.isSaved) { _, isSaved in
            if isSaved { onSaved() }
        }
        .userMessageAlert($viewModel.message, onAction: save)
    }

    private func save() {
        Task { await viewModel.save() }
    }
}
