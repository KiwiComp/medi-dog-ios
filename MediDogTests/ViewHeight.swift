//
//  ViewHeight.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI

/// The height a view takes in the given width, at the given text size.
@MainActor
func height(
    of view: some View,
    width: CGFloat = 360,
    textSize: DynamicTypeSize = .large
) -> CGFloat {
    size(of: view, width: width, textSize: textSize).height
}

/// The size a view takes in the given width, at the given text size.
@MainActor
func size(
    of view: some View,
    width: CGFloat = 360,
    textSize: DynamicTypeSize = .large
) -> CGSize {
    let host = UIHostingController(rootView: view.dynamicTypeSize(textSize))
    host.safeAreaRegions = []
    return host.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude))
}
