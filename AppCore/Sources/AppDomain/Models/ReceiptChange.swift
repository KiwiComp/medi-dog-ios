//
//  ReceiptChange.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-25.
//

import Foundation

/// What happens to the photo of the receipt when an expense is saved again.
public enum ReceiptChange: Equatable, Sendable {
    /// The expense still has its receipt, or still has none.
    case keep
    case remove
    /// The expense gets this photo, whether it had one before or not.
    case replace(Data)
}
