//
//  AppIcon.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// One of the app's icons, shown with `Image(icon.resource)` and colored with `foregroundStyle`.
///
/// Every file already has the right size and line width, so an icon is never scaled. An icon that
/// is used in two sizes therefore has two files.
struct AppIcon: Equatable {
    let resource: ImageResource

    // Buttons and rows
    static let plus = AppIcon(resource: .AppIcon.plus)
    static let plusSmall = AppIcon(resource: .AppIcon.plusSmall)
    static let minus = AppIcon(resource: .AppIcon.minus)
    static let previous = AppIcon(resource: .AppIcon.previous)
    static let next = AppIcon(resource: .AppIcon.next)
    static let chevronUpDown = AppIcon(resource: .AppIcon.chevronUpDown)
    static let chevronLeft = AppIcon(resource: .AppIcon.chevronLeft)
    static let chevronRight = AppIcon(resource: .AppIcon.chevronRight)
    static let check = AppIcon(resource: .AppIcon.check)
    static let checkSmall = AppIcon(resource: .AppIcon.checkSmall)
    static let close = AppIcon(resource: .AppIcon.close)
    static let pencil = AppIcon(resource: .AppIcon.pencil)
    static let stop = AppIcon(resource: .AppIcon.stop)
    static let archive = AppIcon(resource: .AppIcon.archive)
    static let expand = AppIcon(resource: .AppIcon.expand)
    static let camera = AppIcon(resource: .AppIcon.camera)
    static let photo = AppIcon(resource: .AppIcon.photo)
    static let cameraLarge = AppIcon(resource: .AppIcon.cameraLarge)
    static let photoLarge = AppIcon(resource: .AppIcon.photoLarge)
    static let receiptLarge = AppIcon(resource: .AppIcon.receiptLarge)

    // A receipt in two colors. The lines are drawn on top of the paper.
    static let receiptPaper = AppIcon(resource: .AppIcon.receiptPaper)
    static let receiptPaperLines = AppIcon(resource: .AppIcon.receiptPaperLines)

    // Tab bar. The filled icons are for the selected tab, and `dogs` is for both states.
    static let medicine = AppIcon(resource: .AppIcon.medicine)
    static let medicineFill = AppIcon(resource: .AppIcon.medicineFill)
    static let receipt = AppIcon(resource: .AppIcon.receipt)
    static let receiptFill = AppIcon(resource: .AppIcon.receiptFill)
    static let calendar = AppIcon(resource: .AppIcon.calendar)
    static let calendarFill = AppIcon(resource: .AppIcon.calendarFill)
    static let dogs = AppIcon(resource: .AppIcon.dogs)

    // Expense categories and event types. The medicine category uses `medicine`.
    static let vet = AppIcon(resource: .AppIcon.vet)
    static let food = AppIcon(resource: .AppIcon.food)
    static let insurance = AppIcon(resource: .AppIcon.insurance)
    static let accessory = AppIcon(resource: .AppIcon.accessory)
    static let vaccination = AppIcon(resource: .AppIcon.vaccination)
    static let parasite = AppIcon(resource: .AppIcon.parasite)
    static let grooming = AppIcon(resource: .AppIcon.grooming)
    static let other = AppIcon(resource: .AppIcon.other)

    // Expense categories in the bars
    static let vetSmall = AppIcon(resource: .AppIcon.vetSmall)
    static let foodSmall = AppIcon(resource: .AppIcon.foodSmall)
    static let insuranceSmall = AppIcon(resource: .AppIcon.insuranceSmall)
    static let medicineSmall = AppIcon(resource: .AppIcon.medicineSmall)
    static let accessorySmall = AppIcon(resource: .AppIcon.accessorySmall)
    static let otherSmall = AppIcon(resource: .AppIcon.otherSmall)

    // Medications in lists, one for each dose unit
    static let tablet = AppIcon(resource: .AppIcon.tablet)
    static let capsule = AppIcon(resource: .AppIcon.capsule)
    static let drop = AppIcon(resource: .AppIcon.drop)
    static let syringe = AppIcon(resource: .AppIcon.syringe)
    static let jar = AppIcon(resource: .AppIcon.jar)
}
