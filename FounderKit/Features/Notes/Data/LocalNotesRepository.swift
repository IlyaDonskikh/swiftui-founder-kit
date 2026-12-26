import Foundation

/// One instance per store. A nil URL keeps edits in memory for previews and tests.
actor LocalNotesRepository: NotesRepository {
    private let fileURL: URL?
    private var notes: [Note]

    init(fileURL: URL?, seed: [Note]) {
        self.fileURL = fileURL
        self.notes = seed
    }

    func fetch() throws -> [Note] {
        guard let fileURL else { return notes }
        do {
            let data = try Data(contentsOf: fileURL)
            return try JSONDecoder().decode([Note].self, from: data)
        } catch CocoaError.fileReadNoSuchFile {
            // Only a missing file is a first launch. An empty list is a saved choice.
            return notes
        }
    }

    func save(_ note: Note) throws -> Note {
        var updated = try fetch()
        if let index = updated.firstIndex(where: { $0.id == note.id }) {
            updated[index] = note
        } else {
            updated.append(note)
        }
        try commit(updated)
        return note
    }

    func delete(id: UUID) throws {
        try commit(fetch().filter { $0.id != id })
    }

    private func commit(_ updated: [Note]) throws {
        if let fileURL {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true
            )
            let data = try JSONEncoder().encode(updated)
            try data.write(to: fileURL, options: .atomic)
        }
        notes = updated
    }
}
