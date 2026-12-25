//
//  HiddenNavigationBar.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-25.
//

import SwiftUI
import UIKit

extension View {
    /// Hides iOS's own navigation bar, since the app draws its own titles and back buttons. Add it
    /// to the root of a `NavigationStack` and to every view that is opened in it.
    ///
    /// iOS turns off the swipe back from the edge of the screen together with the bar. This turns
    /// it on again.
    func hiddenNavigationBar() -> some View {
        toolbar(.hidden, for: .navigationBar)
            .background {
                SwipeBack()
                    .accessibilityHidden(true)
            }
    }
}

private struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> SwipeBackController { SwipeBackController() }

    func updateUIViewController(_ controller: SwipeBackController, context: Context) {}
}

/// Decides when a swipe goes back, instead of iOS, which never allows it without a bar.
private final class SwipeBackController: UIViewController, UIGestureRecognizerDelegate {
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let swipe = navigationController?.interactivePopGestureRecognizer
        // The one in the root comes first, and is there as long as the stack.
        if !(swipe?.delegate is SwipeBackController) { swipe?.delegate = self }
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let navigationController else { return false }
        // A swipe in the root, or while another view is on its way, would make the stack stop.
        return navigationController.viewControllers.count > 1
            && navigationController.transitionCoordinator == nil
    }
}
