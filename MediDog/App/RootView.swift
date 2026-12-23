//
//  RootView.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI

struct RootView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("dog_list.empty", systemImage: "dog")
                .navigationTitle("dog_list.title")
        }
    }
}

#Preview("Light") {
    RootView()
}

#Preview("Dark") {
    RootView()
        .preferredColorScheme(.dark)
}

#Preview("Large text") {
    RootView()
        .dynamicTypeSize(.accessibility5)
}
