//
//  FieldHeaderTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct FieldHeaderTests {
    @Test func shortNoteSharesTheRowWithTheLabel() {
        let labelOnly = height(of: FieldHeader(label: "Date"))

        #expect(height(of: FieldHeader(label: "Date", note: "Today")) == labelOnly)
    }

    @Test func longNoteWraps() {
        let short = height(of: FieldHeader(label: "Date", note: "Today"))
        let note = String(repeating: "Same time twice. ", count: 6)

        #expect(height(of: FieldHeader(label: "Date", note: note)) > short)
    }

    @Test func growsWithTheTextSize() {
        let header = FieldHeader(label: "Date")

        #expect(height(of: header, textSize: .accessibility3) > height(of: header))
    }
}
