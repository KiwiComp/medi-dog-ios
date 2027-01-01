//
//  DogFormScreen.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

enum DogFormState: Equatable {
    case loading
    case editing
    case failed
}

struct DogFormScreen: View {
    let state: DogFormState
    let isNew: Bool
    @Binding var draft: DogDraft
    let today: CalendarDay
    let canSave: Bool
    let onDecreaseWeight: () -> Void
    let onIncreaseWeight: () -> Void
    let onSave: () -> Void
    let onRetry: () -> Void

    var body: some View {
        BottomSheet(title: title) {
            if state == .failed {
                InsetPanel {
                    EmptyMessage(
                        title: String(localized: "common.dogs_failed.title"),
                        text: String(localized: "common.dogs_failed.text")
                    )
                }
            } else {
                form
                    // Takes its space while the dog is loading, so that the sheet does not grow.
                    .opacity(state == .loading ? 0 : 1)
                    .disabled(state == .loading)
            }
        } buttons: {
            if state == .failed {
                AppButton(title: String(localized: "common.retry"), action: onRetry)
            } else {
                AppButton(title: saveTitle, action: onSave)
                    .disabled(!canSave)
            }
        }
    }

    private var title: String {
        isNew ? String(localized: "dog_form.title.new") : String(localized: "dog_form.title.edit")
    }

    private var saveTitle: String {
        isNew ? String(localized: "dog_form.save.new") : String(localized: "dog_form.save.edit")
    }

    private var form: some View {
        VStack(spacing: AppSpacing.lg) {
            HStack(spacing: AppSpacing.lg) {
                facePicker
                TextInput(
                    label: String(localized: "dog_form.name"),
                    text: $draft.name,
                    placeholder: String(localized: "dog_form.name.placeholder")
                )
                .submitLabel(.done)
                // TextInput does not give VoiceOver its label.
                .accessibilityLabel(String(localized: "dog_form.name"))
            }
            .padding(.vertical, AppSpacing.xs)
            // The empty row for the error of the weight is part of the space between these two.
            VStack(spacing: AppSpacing.sm) {
                weight
                birthDate
            }
            Toggle(isOn: $draft.isBirthDateUnknown.animation()) {
                Text("dog_form.born.unknown")
                    .appFont(.body, weight: .medium)
                    .foregroundStyle(AppColor.text)
            }
            .tint(AppColor.primary)
            .padding(.horizontal, AppSpacing.sm)
            .frame(minHeight: AppControlSize.sm)
        }
    }

    private var facePicker: some View {
        VStack(spacing: AppSpacing.md) {
            DogImage(face: draft.face, appearance: .selected)
            PairButton(
                kind: .previousNext,
                size: .large,
                leading: PairButton.Side(label: String(localized: "dog_form.face.previous")) {
                    showFace(movedBy: -1)
                },
                trailing: PairButton.Side(label: String(localized: "dog_form.face.next")) {
                    showFace(movedBy: 1)
                }
            )
        }
    }

    private func showFace(movedBy steps: Int) {
        draft.face = draft.face.moved(by: steps)
        AccessibilityNotification.Announcement(String(localized: draft.face.name)).post()
    }

    private var weight: some View {
        let input = draft.weightInput
        return AmountField(
            label: String(localized: "dog_form.weight"),
            text: $draft.weight,
            placeholder: 0.formatted(.number.precision(.fractionLength(1))),
            error: input.isError
                ? String(localized: "dog_form.weight.error \(12.5.formatted())") : nil,
            filter: DogWeightInput.filtered,
            decreaseLabel: String(localized: "dog_form.weight.decrease"),
            increaseLabel: String(localized: "dog_form.weight.increase"),
            onDecrease: input.decreased == nil ? nil : onDecreaseWeight,
            onIncrease: input.increased == nil ? nil : onIncreaseWeight
        )
    }

    /// Always has the year of the birth date, which can be later than today if the clock has been
    /// changed.
    private var years: ClosedRange<Int> {
        let birthYear = draft.birthDate?.year ?? today.year
        return min(today.year - 40, birthYear)...max(today.year, birthYear)
    }

    private var birthDate: some View {
        let status = draft.birthDateStatus(today: today)
        return VStack(spacing: AppSpacing.sm) {
            FieldHeader(
                label: String(localized: "dog_form.born"),
                note: status.text,
                isError: status == .inTheFuture
            )
            if !draft.isBirthDateUnknown {
                WheelPicker(
                    date: $draft.birthDate,
                    startDate: today,
                    years: years,
                    hasError: status == .inTheFuture
                )
            }
        }
    }
}

extension DogDraft.BirthDateStatus {
    fileprivate var text: String {
        switch self {
        case .missing: String(localized: "dog_form.born.missing")
        case .unknown: String(localized: "dog_form.born.no_age")
        case .inTheFuture: String(localized: "dog_form.born.in_the_future")
        case .known(let age): age.text
        }
    }
}

#if DEBUG
    private struct DogFormScreenPreview: View {
        var state = DogFormState.editing
        var isNew = true
        @State var draft = DogDraft()

        var body: some View {
            AppColor.background
                .ignoresSafeArea()
                .sheet(isPresented: .constant(true)) {
                    DogFormScreen(
                        state: state,
                        isNew: isNew,
                        draft: $draft,
                        today: Self.today,
                        canSave: draft.details(today: Self.today) != nil,
                        onDecreaseWeight: {},
                        onIncreaseWeight: {},
                        onSave: {},
                        onRetry: {}
                    )
                }
        }

        private static let today = CalendarDay(year: 2026, month: 12, day: 24)
    }

    extension DogDraft {
        fileprivate static func example(birthYear: Int? = 2025) -> DogDraft {
            DogDraft(
                DogDetails(
                    name: "Doris",
                    birthDate: birthYear.map { CalendarDay(year: $0, month: 12, day: 25) },
                    weight: 12.5,
                    face: .pointed
                ),
                locale: .current
            )
        }
    }

    #Preview("New, light") {
        DogFormScreenPreview()
            .preferredColorScheme(.light)
    }

    #Preview("New, dark") {
        DogFormScreenPreview()
            .preferredColorScheme(.dark)
    }

    #Preview("Edit") {
        DogFormScreenPreview(isNew: false, draft: .example())
    }

    #Preview("Unknown birth date") {
        DogFormScreenPreview(isNew: false, draft: .example(birthYear: nil))
    }

    #Preview("Birth date in the future") {
        DogFormScreenPreview(isNew: false, draft: .example(birthYear: 2026))
    }

    #Preview("Failed") {
        DogFormScreenPreview(state: .failed, isNew: false)
    }

    #Preview("Large text") {
        DogFormScreenPreview(isNew: false, draft: .example())
            .dynamicTypeSize(.accessibility3)
    }
#endif
