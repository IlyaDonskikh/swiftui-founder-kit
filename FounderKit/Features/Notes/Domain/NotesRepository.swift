import Foundation

protocol NotesRepository: Sendable {
    func fetch() async throws -> [Note]

    /// Create or replace a note using its existing ID. Return the stored version.
    func save(_ note: Note) async throws -> Note

    func delete(id: UUID) async throws
}
