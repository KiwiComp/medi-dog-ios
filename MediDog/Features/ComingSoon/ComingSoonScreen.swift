//
//  ComingSoonScreen.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A tab that is not built yet.
enum ComingSoonFeature: CaseIterable {
    case medication
    case expenses
    case calendar
}

struct ComingSoonScreen: View {
    let feature: ComingSoonFeature

    var body: some View {
        let texts = feature.texts
        ScreenLayout {
            TopCard(title: String(localized: texts.screen))
            InsetPanel {
                EmptyMessage(
                    title: String(localized: texts.title),
                    text: String(localized: texts.text)
                )
            }
        }
    }
}

extension ComingSoonFeature {
    fileprivate struct Texts {
        let screen: LocalizedStringResource
        let title: LocalizedStringResource
        let text: LocalizedStringResource
    }

    fileprivate var texts: Texts {
        switch self {
        case .medication:
            Texts(
                screen: "common.tab.medication",
                title: "coming_soon.medication.title",
                text: "coming_soon.medication.text"
            )
        case .expenses:
            Texts(
                screen: "common.tab.expenses",
                title: "coming_soon.expenses.title",
                text: "coming_soon.expenses.text"
            )
        case .calendar:
            Texts(
                screen: "common.tab.calendar",
                title: "coming_soon.calendar.title",
                text: "coming_soon.calendar.text"
            )
        }
    }
}

#Preview("Light") {
    ComingSoonScreen(feature: .medication)
        .background(AppColor.background)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ComingSoonScreen(feature: .expenses)
        .background(AppColor.background)
        .preferredColorScheme(.dark)
}

#Preview("Large text") {
    ComingSoonScreen(feature: .calendar)
        .background(AppColor.background)
        .dynamicTypeSize(.accessibility3)
}
