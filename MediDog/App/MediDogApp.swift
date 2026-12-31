//
//  MediDogApp.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import AppData
import SwiftUI

@main
struct MediDogApp: App {
    private enum Startup {
        case ready(DataLayer)
        case failed

        static func open() -> Startup {
            do {
                return .ready(try DataLayer())
            } catch {
                // DataLayer has logged why.
                return .failed
            }
        }
    }

    @State private var startup = Startup.open()

    var body: some Scene {
        WindowGroup {
            switch startup {
            case .ready(let dataLayer):
                RootView(
                    dogRepository: dataLayer.dogRepository,
                    expenseRepository: dataLayer.expenseRepository,
                    unsavedExpenseRepository: dataLayer.unsavedExpenseRepository,
                    photoCompressor: dataLayer.photoCompressor,
                    cameraPermission: dataLayer.cameraPermission
                )
            case .failed:
                StartupFailedView { startup = .open() }
            }
        }
    }
}
