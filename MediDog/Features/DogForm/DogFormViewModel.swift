//
//  DogFormViewModel.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Observation

enum DogFormMode: Equatable {
    case new
    case edit(UUID)
}

@MainActor
@Observable
final class DogFormViewModel {
    private(set) var state: DogFormState
    var draft = DogDraft()
    private(set) var isSaved = false
    var message: UserMessage?

    let mode: DogFormMode
    private var isSaving = false
    private let repository: any DogRepository
    private let now: () -> Date
    private let locale: Locale

    init(
        repository: any DogRepository,
        mode: DogFormMode,
        now: @escaping () -> Date,
        locale: Locale
    ) {
        self.repository = repository
        self.mode = mode
        self.now = now
        self.locale = locale
        state = mode == .new ? .editing : .loading
    }

    var today: CalendarDay { CalendarDay(now(), timeZone: .autoupdatingCurrent) }

    var canSave: Bool { !isSaving && !isSaved && draft.details(today: today) != nil }

    /// Loads the dog once, so that it never replaces what the user has typed.
    func load() async {
        guard case .edit(let id) = mode, state != .editing else { return }
        state = .loading
        do {
            guard let dog = try await repository.dog(id: id) else {
                state = .failed
                return
            }
            draft = DogDraft(dog.details, locale: locale)
            state = .editing
        } catch {
            state = .failed
        }
    }

    func decreaseWeight() {
        setWeight(draft.weightInput.decreased)
    }

    func increaseWeight() {
        setWeight(draft.weightInput.increased)
    }

    func save() async {
        guard canSave, let details = draft.details(today: today) else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            switch mode {
            case .new: try await repository.addDog(details)
            case .edit(let id): try await repository.updateDog(id: id, details: details)
            }
            isSaved = true
        } catch {
            message = error.isStorageFull ? .storageFull : .saveFailed
        }
    }

    private func setWeight(_ weight: Decimal?) {
        guard let weight else { return }
        draft.weight = DogWeightInput.text(for: weight, locale: locale)
    }
}
