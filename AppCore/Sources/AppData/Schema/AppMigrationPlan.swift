//
//  AppMigrationPlan.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftData

enum AppMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self] }

    static var stages: [MigrationStage] { [] }
}
