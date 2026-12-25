//
//  TopCard.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// The card at the top of a screen. In a tab, it has the title of the tab, a dog picker and whatever
/// the screen adds below. In a detail view, it has a back button and a name instead.
struct TopCard<Picker: View, Content: View>: View {
    private enum Heading {
        case title(String)
        case name(String, backLabel: String, onBack: () -> Void)
    }

    private let heading: Heading
    private let picker: Picker
    private let content: Content

    @Environment(\.dynamicTypeSize) private var textSize

    /// - Parameter picker: A `DropdownField`.
    init(
        title: String,
        @ViewBuilder picker: () -> Picker,
        @ViewBuilder content: () -> Content
    ) {
        heading = .title(title)
        self.picker = picker()
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            switch heading {
            case .title(let title):
                titleRow(title)
            case .name(let name, let backLabel, let onBack):
                nameRow(name, backLabel: backLabel, onBack: onBack)
            }
            content
        }
        .padding(AppSpacing.md)
        .appSurface(
            RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous),
            fill: AppColor.card,
            shadow: .card
        )
    }

    private func titleRow(_ title: String) -> some View {
        titleLayout {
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
    }

    /// The largest texts do not fit next to each other.
    private var titleLayout: AnyLayout {
        textSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: AppSpacing.sm))
            : AnyLayout(HStackLayout(spacing: AppSpacing.sm))
    }

    /// The name is never cut off. The button stays next to its first line.
    private func nameRow(
        _ name: String, backLabel: String, onBack: @escaping () -> Void
    ) -> some View {
        HStack(alignment: .firstLineCenter, spacing: AppSpacing.md) {
            IconButton(icon: .chevronLeft, label: backLabel, action: onBack)
            Text(name)
                .appFont(.title)
                .foregroundStyle(AppColor.text)
                .fixedSize(horizontal: false, vertical: true)
                .alignmentGuide(.firstLineCenter) { text in
                    let belowBaseline = text.height - text[.lastTextBaseline]
                    return (text[.firstTextBaseline] + belowBaseline) / 2
                }
                // Only makes a difference below a name with several lines.
                .padding(.bottom, AppSpacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
        }
    }
}

extension TopCard where Picker == EmptyView, Content == EmptyView {
    /// Only the title.
    init(title: String) {
        self.init(title: title, picker: { EmptyView() }, content: { EmptyView() })
    }
}

extension TopCard where Picker == EmptyView {
    /// For a detail view, which has what it shows in the heading and a way back.
    ///
    /// - Parameter backLabel: Where the button goes, such as "Back to Expenses". Read by VoiceOver.
    init(
        name: String,
        backLabel: String,
        onBack: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        heading = .name(name, backLabel: backLabel, onBack: onBack)
        picker = EmptyView()
        self.content = content()
    }
}

extension VerticalAlignment {
    private enum FirstLineCenter: AlignmentID {
        static func defaultValue(in dimensions: ViewDimensions) -> CGFloat {
            dimensions[VerticalAlignment.center]
        }
    }

    /// The middle of the first line of a text, and of everything else as a whole.
    fileprivate static var firstLineCenter: VerticalAlignment {
        VerticalAlignment(FirstLineCenter.self)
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
                detail(name: "Dry food 12 kg")
                detail(name: "Checkup, vaccine and new tablets for the allergy")
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }

        private func detail(name: String) -> some View {
            TopCard(
                name: name,
                backLabel: "Back to Expenses",
                onBack: {},
                content: {
                    HeadlineValue(value: "689.50", detail: "kronor")
                    InfoBar(values: [
                        InfoBarValue(label: "Category", value: "Food"),
                        InfoBarValue(label: "Date", value: "Dec 21, 2026"),
                    ])
                }
            )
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
