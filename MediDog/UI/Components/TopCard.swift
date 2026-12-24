//
//  TopCard.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// The card at the top of a tab, with its title, a dog picker and whatever the screen adds below.
struct TopCard<Picker: View, Content: View>: View {
    let title: String
    /// A `DropdownField`.
    @ViewBuilder let picker: Picker
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            header {
                Text(title)
                    .appFont(.heading)
                    .foregroundStyle(AppColor.text)
                    .lineLimit(1)
                    .padding(.leading, AppSpacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                picker
            }
            // As tall without a picker, so that the card has the same height in every tab.
            .frame(minHeight: AppControlSize.sm)
            content
        }
        .padding(AppSpacing.md)
        .appSurface(
            RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous),
            fill: AppColor.card,
            shadow: .card
        )
    }

    /// The largest texts do not fit next to each other.
    private var header: AnyLayout {
        textSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: AppSpacing.sm))
            : AnyLayout(HStackLayout(spacing: AppSpacing.sm))
    }
}

extension TopCard where Picker == EmptyView, Content == EmptyView {
    /// Only the title.
    init(title: String) {
        self.init(title: title, picker: { EmptyView() }, content: { EmptyView() })
    }
}

#if DEBUG
    /// Every state of `TopCard`, for previews.
    struct TopCardStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxxl) {
                TopCard(title: "Dogs") {
                    DropdownField(
                        title: "Switch dog",
                        options: [DropdownOption(id: 0, title: "Bella")],
                        selection: 0
                    ) { _ in }
                } content: {
                    HeadlineValue(value: "Bella", detail: "6 years, 24.5 kg")
                    InfoBar(label: "Born", value: "14 May 2020") {
                        IconButton(icon: .pencil, label: "Edit") {}
                    }
                }
                TopCard(title: "Calendar")
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        TopCardStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        TopCardStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        TopCardStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
