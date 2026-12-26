import Foundation

struct APINotesRepository: NotesRepository {
    private let collection: URL
    private let client: HTTPClient

    init(baseURL: URL, client: HTTPClient = HTTPClient()) {
        self.collection = baseURL.appending(path: "notes")
        self.client = client
    }

    func fetch() async throws -> [Note] {
        let request = URLRequest(url: collection, cachePolicy: .reloadIgnoringLocalCacheData)
        let data = try await client.send(request)
        let notes = try decoder.decode([Note].self, from: data)
        guard Set(notes.map(\.id)).count == notes.count else { throw HTTPClient.Failure.invalidResponse }
        return notes
    }

    func save(_ note: Note) async throws -> Note {
        var request = URLRequest(url: collection.appending(path: note.id.uuidString))
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        request.httpBody = try encoder.encode(note)

        let data = try await client.send(request)
        let saved = try decoder.decode(Note.self, from: data)
        guard saved.id == note.id else { throw HTTPClient.Failure.invalidResponse }
        return saved
    }

    func delete(id: UUID) async throws {
        var request = URLRequest(url: collection.appending(path: id.uuidString))
        request.httpMethod = "DELETE"
        _ = try await client.send(request)
    }

    private var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
