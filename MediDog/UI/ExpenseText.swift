//
//  ExpenseText.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation

extension ExpenseCategory {
    var name: String {
        switch self {
        case .vet: String(localized: "expense_category.vet")
        case .food: String(localized: "expense_category.food")
        case .insurance: String(localized: "expense_category.insurance")
        case .medicine: String(localized: "expense_category.medicine")
        case .accessories: String(localized: "expense_category.accessories")
        case .other: String(localized: "expense_category.other")
        }
    }

    var icon: AppIcon {
        switch self {
        case .vet: .vet
        case .food: .food
        case .insurance: .insurance
        case .medicine: .medicine
        case .accessories: .accessory
        case .other: .other
        }
    }

    /// The same drawing as `icon`, for small texts.
    var smallIcon: AppIcon {
        switch self {
        case .vet: .vetSmall
        case .food: .foodSmall
        case .insurance: .insuranceSmall
        case .medicine: .medicineSmall
        case .accessories: .accessorySmall
        case .other: .otherSmall
        }
    }
}

extension ExpenseDetails {
    /// The note, or the category when there is no note.
    var title: String { note.isEmpty ? category.name : note }

    var amountText: String { amount.amountText }
}

extension Decimal {
    /// An amount with two decimals and without a currency, such as "1,450.00".
    var amountText: String { formatted(.number.precision(.fractionLength(2))) }

    /// An amount in Swedish kronor, whatever the region is, such as "1 450,00 kr" or "SEK 1,450.00".
    var currencyText: String { formatted(.currency(code: "SEK")) }
}

extension Sequence<Dog> {
    /// Which dogs an expense is for, such as "Bella and Sigge". More than two are only counted.
    ///
    /// - Parameter isShort: Counts two dogs as well, where their names do not fit.
    func title(ids: Set<UUID>, isShort: Bool = false) -> String {
        if areAllDogs(ids) { return String(localized: "common.dog.all") }
        let names = filter { ids.contains($0.id) }.inDisplayOrder().map(\.details.name)
        return switch names.count {
        case 0: ""
        case 1: names[0]
        case 2 where !isShort: String(localized: "common.dog.two \(names[0]) \(names[1])")
        default: String(localized: "common.dog.count \(names.count)")
        }
    }
}
