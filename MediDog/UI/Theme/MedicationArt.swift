//
//  MedicationArt.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A color picture of a medication, for the large dark tile. It has its own light and dark version
/// and is never scaled.
struct MedicationArt: Equatable {
    let resource: ImageResource
    /// What VoiceOver reads.
    let name: LocalizedStringResource

    static let tablet = MedicationArt(
        resource: .MedicationArt.tablet, name: "medication_art.tablet")
    static let capsule = MedicationArt(
        resource: .MedicationArt.capsule, name: "medication_art.capsule")
    static let drops = MedicationArt(
        resource: .MedicationArt.drops, name: "medication_art.drops")
    static let syringe = MedicationArt(
        resource: .MedicationArt.syringe, name: "medication_art.syringe")
    static let jar = MedicationArt(
        resource: .MedicationArt.jar, name: "medication_art.jar")
}
