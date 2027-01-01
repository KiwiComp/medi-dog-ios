//
//  StorageSpace.swift
//  AppData
//
//  Created by KiwiComp on 2027-01-01.
//

import Foundation

enum StorageSpace {
    /// Throws when there is no room for this many bytes, by writing a file and removing it again. The
    /// free space that the system reports is not exact enough when the storage is almost full.
    ///
    /// - Parameter url: The room is needed on the same volume as this file.
    static func require(_ byteCount: Int, near url: URL) throws {
        let folder = try FileManager.default.url(
            for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: url, create: true)
        // The system removes temporary files by itself if this fails.
        defer { try? FileManager.default.removeItem(at: folder) }
        try Data(count: byteCount).write(to: folder.appending(path: "Space"))
    }
}
