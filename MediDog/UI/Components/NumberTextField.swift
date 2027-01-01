//
//  NumberTextField.swift
//  MediDog
//
//  Created by KiwiComp on 2027-01-01.
//

import SwiftUI
import UIKit

/// The text field in `MoneyField` and `AmountField`. What `filter` removes never enters the field.
///
/// SwiftUI's `TextField` can only be corrected after a change. Digits that are typed quickly after a
/// removed letter are then lost.
struct NumberTextField: UIViewRepresentable {
    let label: String
    @Binding var text: String
    let placeholder: String
    let filter: (String) -> String
    let style: AppFont

    @ScaledMetric private var fontSize: CGFloat

    init(
        label: String,
        text: Binding<String>,
        placeholder: String,
        filter: @escaping (String) -> String,
        style: AppFont
    ) {
        self.label = label
        _text = text
        self.placeholder = placeholder
        self.filter = filter
        self.style = style
        _fontSize = ScaledMetric(wrappedValue: style.size, relativeTo: style.textStyle)
    }

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.delegate = context.coordinator
        field.addTarget(
            context.coordinator, action: #selector(Coordinator.textChanged), for: .editingChanged)
        field.keyboardType = .decimalPad
        field.textColor = UIColor(AppColor.text)
        field.tintColor = UIColor(AppColor.text)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.parent = self
        if field.text != text { field.text = text }
        field.font = style.ctFont(size: fontSize, weight: style.weight)
        field.attributedPlaceholder = NSAttributedString(
            string: placeholder, attributes: [.foregroundColor: UIColor(AppColor.textMuted)])
        field.accessibilityLabel = label
    }

    /// As wide as there is room for, and as tall as the text.
    func sizeThatFits(
        _ proposal: ProposedViewSize, uiView field: UITextField, context: Context
    ) -> CGSize? {
        let size = field.intrinsicContentSize
        return CGSize(width: proposal.width ?? size.width, height: size.height)
    }

    @MainActor
    final class Coordinator: NSObject, UITextFieldDelegate {
        fileprivate var parent: NumberTextField

        fileprivate init(parent: NumberTextField) {
            self.parent = parent
        }

        @objc fileprivate func textChanged(_ field: UITextField) {
            parent.text = field.text ?? ""
        }

        func textField(
            _ field: UITextField,
            shouldChangeCharactersIn range: NSRange,
            replacementString string: String
        ) -> Bool {
            let filtered = parent.filter(string)
            if filtered == string { return true }
            // Keeps the numbers in text that is pasted.
            if !filtered.isEmpty { field.insertText(filtered) }
            return false
        }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            field.resignFirstResponder()
            return true
        }
    }
}
