//
//  DogRepository.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

public protocol DogRepository: Sendable {
    /// All dogs, also the archived ones, in no particular order.
    func observeDogs() async -> AsyncThrowingStream<[Dog], any Error>
    /// `nil` if there is no such dog.
    func dog(id: UUID) async throws -> Dog?
    func addDog(_ details: DogDetails) async throws
    func updateDog(id: UUID, details: DogDetails) async throws
    func archiveDog(id: UUID) async throws
    func restoreDog(id: UUID) async throws
}
