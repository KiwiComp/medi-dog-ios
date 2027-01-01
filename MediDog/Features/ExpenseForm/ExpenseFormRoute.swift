//
//  ExpenseFormRoute.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI
import UIKit

/// The sheet for a new expense, or for changing or deleting one.
struct ExpenseFormRoute: View {
    @State private var viewModel: ExpenseFormViewModel
    @State private var attempt = 0
    @State private var isDatePickerOpen = false
    @State private var isAskingToDelete = false
    @State private var isReceiptOpen = false
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    private let onSaved: () -> Void
    private let onDeleted: () -> Void

    init(
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        unsavedExpenseRepository: any UnsavedExpenseRepository,
        photoCompressor: any PhotoCompressor,
        cameraPermission: any CameraPermission,
        mode: ExpenseFormMode,
        now: @escaping () -> Date,
        onSaved: @escaping () -> Void,
        onDeleted: @escaping () -> Void
    ) {
        self.viewModel = ExpenseFormViewModel(
            dogRepository: dogRepository,
            expenseRepository: expenseRepository,
            unsavedExpenseRepository: unsavedExpenseRepository,
            photoCompressor: photoCompressor,
            cameraPermission: cameraPermission,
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
            onTakePhoto: { Task { await viewModel.takePhoto() } },
            onChoosePhoto: { viewModel.isLibraryOpen = true },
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
        .onChange(of: viewModel.isInSettings) { _, isInSettings in
            if isInSettings { openPhoneSettings() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await viewModel.returnFromSettings() } }
        }
        .photoPicker(
            isCameraOpen: $viewModel.isCameraOpen, isLibraryOpen: $viewModel.isLibraryOpen
        ) { load in
            Task { await viewModel.addReceipt(load) }
        }
        .fullScreenCover(isPresented: $isReceiptOpen) {
            if let photo = viewModel.draft.receipt {
                ReceiptViewer(photo: photo) { isReceiptOpen = false }
            }
        }
        .confirmDialog(isPresented: hasCameraProblem) {
            if let problem = viewModel.cameraProblem { cameraDialog(problem) }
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

    private var hasCameraProblem: Binding<Bool> {
        Binding(
            get: { viewModel.cameraProblem != nil },
            set: { if !$0 { viewModel.cameraProblem = nil } }
        )
    }

    /// Says why the user cannot take a photo, and what to do instead.
    private func cameraDialog(_ problem: CameraProblem) -> some View {
        let canBeTurnedOn = problem == .turnedOff
        return ConfirmDialog(
            title: canBeTurnedOn
                ? String(localized: "expense_form.camera_off.title")
                : String(localized: "expense_form.camera_restricted.title"),
            text: canBeTurnedOn
                ? String(localized: "expense_form.camera_off.text")
                : String(localized: "expense_form.camera_restricted.text")
        ) {
            if canBeTurnedOn {
                AppButton(title: String(localized: "expense_form.camera_off.settings")) {
                    viewModel.cameraProblem = nil
                    Task { await viewModel.openSettings() }
                }
            }
            AppButton(
                title: String(localized: "expense_form.camera.choose_photo"),
                style: canBeTurnedOn ? .raised : .primary
            ) {
                viewModel.cameraProblem = nil
                viewModel.isLibraryOpen = true
            }
            AppButton(title: String(localized: "common.cancel"), style: .plain) {
                viewModel.cameraProblem = nil
            }
        }
    }

    /// Opens the app's own page in the phone's settings, where the camera can be turned on.
    private func openPhoneSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        openURL(url)
    }
}
