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
    let host = UIHostingController(rootView: view.dynamicTypeSize(textSize))
    host.safeAreaRegions = []
    return host.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude)).height
}
