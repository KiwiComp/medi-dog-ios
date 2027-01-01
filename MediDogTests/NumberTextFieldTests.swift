//
//  NumberTextFieldTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2027-01-01.
//

import AppDomain
import SwiftUI
import Testing
import UIKit

@testable import MediDog

@MainActor
struct NumberTextFieldTests {
    /// The field is checked right after each character, since a later correction would lose what is
    /// typed in between.
    @Test func aRemovedCharacterNeverEntersTheField() throws {
        let model = Model()
        let window = show(model)
        let field = try #require(textField(in: window))

        var shown: [String] = []
        for character in "9a7 b-3,4c" {
            type(String(character), in: field)
            shown.append(field.text ?? "")
        }

        #expect(
            shown == ["9", "9", "97", "97", "97", "97", "973", "973,", "973,4", "973,4"])
        #expect(model.text == "973,4")
    }

    @Test func theNumberInPastedTextReplacesTheSelection() throws {
        let model = Model(text: "125")
        let window = show(model)
        let field = try #require(textField(in: window))
        #expect(field.text == "125")
        field.selectedTextRange = field.textRange(
            from: field.beginningOfDocument, to: field.endOfDocument)

        type("1 349,50 kr", in: field)

        #expect(field.text == "1349,50")
        #expect(model.text == "1349,50")
    }

    /// Does what UIKit does when something is typed or pasted over the selection.
    private func type(_ string: String, in field: UITextField) {
        guard let selection = field.selectedTextRange else { return }
        let range = NSRange(
            location: field.offset(from: field.beginningOfDocument, to: selection.start),
            length: field.offset(from: selection.start, to: selection.end))
        let isAllowed = field.delegate?.textField?(
            field, shouldChangeCharactersIn: range, replacementString: string)
        if isAllowed ?? true { field.insertText(string) }
    }

    private func show(_ model: Model) -> UIWindow {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
        window.rootViewController = UIHostingController(rootView: Host(model: model))
        window.isHidden = false
        window.layoutIfNeeded()
        return window
    }

    private func textField(in view: UIView) -> UITextField? {
        view as? UITextField ?? view.subviews.lazy.compactMap { textField(in: $0) }.first
    }

    @Observable final class Model {
        var text: String

        init(text: String = "") {
            self.text = text
        }
    }

    private struct Host: View {
        @Bindable var model: Model

        var body: some View {
            MoneyField(
                label: "Amount", text: $model.text, placeholder: "0.00", error: nil,
                filter: MoneyInput.filtered)
        }
    }
}
