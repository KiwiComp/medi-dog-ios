//
//  ExpenseFormRoute.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// The sheet for a new expense, or for changing or deleting one.
struct ExpenseFormRoute: View {
    @State private var viewModel: ExpenseFormViewModel
    @State private var attempt = 0
    @State private var isDatePickerOpen = false
    @State private var isAskingToDelete = false
    @State private var photoSource: PhotoSource?
    @State private var isReceiptOpen = false
    private let onSaved: () -> Void
    private let onDeleted: () -> Void

    init(
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        photoCompressor: any PhotoCompressor,
        mode: ExpenseFormMode,
        now: @escaping () -> Date,
        onSaved: @escaping () -> Void,
        onDeleted: @escaping () -> Void
    ) {
        self.viewModel = ExpenseFormViewModel(
            dogRepository: dogRepository,
            expenseRepository: expenseRepository,
            photoCompressor: photoCompressor,
            mode: mode,
            now: now,
            wait: { try await Task.sleep(for: $0) },
            locale: .autoupdatingCurrent
        )
        self.onSaved = onSaved
        self.onDeleted = onDeleted
    }

    var body: some View {
        ExpenseFormScreen(
            state: viewModel.state,
            isNew: viewModel.isNew,
            draft: $viewModel.draft,
            isDatePickerOpen: $isDatePickerOpen,
            today: viewModel.today,
            isAddingReceipt: viewModel.isAddingReceipt,
            canTakePhoto: CameraView.isAvailable,
            canSave: viewModel.canSave,
            onTakePhoto: { photoSource = .camera },
            onChoosePhoto: { photoSource = .library },
            onRemoveReceipt: { viewModel.removeReceipt() },
            onOpenReceipt: { isReceiptOpen = true },
            onSave: { Task { await viewModel.save() } },
            onDelete: { isAskingToDelete = true },
            onRetry: { attempt += 1 }
        )
        .task(id: attempt) { await viewModel.load() }
        .onChange(of: viewModel.isSaved) { _, isSaved in
            if isSaved { onSaved() }
        }
        .onChange(of: viewModel.isDeleted) { _, isDeleted in
            if isDeleted { onDeleted() }
        }
        .photoPicker(source: $photoSource) { load in
            Task { await viewModel.addReceipt(load) }
        }
        .fullScreenCover(isPresented: $isReceiptOpen) {
            if let photo = viewModel.draft.receipt {
                ReceiptViewer(photo: photo) { isReceiptOpen = false }
            }
        }
        .confirmDialog(isPresented: $isAskingToDelete) {
            ConfirmDialog(
                title: String(localized: "expense_form.delete.title"),
                text: viewModel.hasSavedReceipt
                    ? String(localized: "expense_form.delete.text.receipt")
                    : String(localized: "expense_form.delete.text")
            ) {
                AppButton(title: String(localized: "expense_form.delete.confirm"), style: .danger) {
                    isAskingToDelete = false
                    Task { await viewModel.delete() }
                }
                AppButton(title: String(localized: "common.cancel"), style: .plain) {
                    isAskingToDelete = false
                }
            }
        }
        .userMessageAlert($viewModel.message) { Task { await viewModel.retry() } }
    }
}
