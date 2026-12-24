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
    ComingSoonScreen(feature: .calendar)
        .background(AppColor.background)
        .preferredColorScheme(.dark)
}

#Preview("Large text") {
    ComingSoonScreen(feature: .calendar)
        .background(AppColor.background)
        .dynamicTypeSize(.accessibility3)
}
