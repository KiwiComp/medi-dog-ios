//
//  ExpenseCategory.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

/// What an expense was for, in the order the categories are shown.
///
/// The raw value is stored, so it must never change.
public enum ExpenseCategory: String, CaseIterable, Sendable {
    case vet
    case food
    case insurance
    case medicine
    case accessories
    case other
}
