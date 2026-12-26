import Foundation
import Observation

@MainActor @Observable
final class NotesModel {
    enum Phase { case idle, loading, ready, failed }

    private let repository: any NotesRepository
    private(set) var notes: [Note] = []
    private(set) var phase: Phase = .idle
    private(set) var isWriting = false
    var query = ""
    var writeFailed = false

    init(repository: any NotesRepository) {
        self.repository = repository
    }

    var visibleNotes: [Note] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return notes }
        return notes.filter {
            $0.title.localizedStandardContains(text) || $0.body.localizedStandardContains(text)
        }
    }

    func load() async {
        guard phase != .loading, !isWriting else { return }
        let previous = phase
        phase = .loading
        do {
            let result = try await repository.fetch()
            try Task.checkCancellation()
            notes = result.sorted { $0.updatedAt > $1.updatedAt }
            phase = .ready
        } catch {
            phase = Self.cancelled(error) ? previous : .failed
        }
    }

    @discardableResult
    func save(_ draft: NoteDraft, at date: Date = .now) async -> Bool {
        guard let note = draft.note(at: date) else { return false }
        return await write {
            let saved = try await repository.save(note)
            notes.removeAll { $0.id == saved.id }
            notes.append(saved)
            notes.sort { $0.updatedAt > $1.updatedAt }
        }
    }

    func togglePin(_ note: Note) async {
        var draft = NoteDraft(note)
        draft.isPinned.toggle()
        await save(draft)
    }

    func delete(_ note: Note) async {
        _ = await write {
            try await repository.delete(id: note.id)
            notes.removeAll { $0.id == note.id }
        }
    }

    // A failed write keeps both the list and the open draft intact.
    private func write(_ operation: () async throws -> Void) async -> Bool {
        guard phase == .ready, !isWriting, !Task.isCancelled else { return false }
        isWriting = true
        writeFailed = false
        defer { isWriting = false }
        do {
            try await operation()
            return true
        } catch {
            writeFailed = !Self.cancelled(error)
            return false
        }
    }

    private static func cancelled(_ error: Error) -> Bool {
        Task.isCancelled || error is CancellationError || (error as? URLError)?.code == .cancelled
    }
}
