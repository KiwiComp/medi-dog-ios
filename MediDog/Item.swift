//
//  Item.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
