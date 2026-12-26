import Foundation
import Testing
@testable import FounderKit

struct NotesRepositoryTests {
    private let example = Note(
        id: UUID(), title: "Trip", body: "Bring a camera", isPinned: false,
        updatedAt: Date(timeIntervalSince1970: 1_735_689_600)
    )

    @Test func editsAndAnEmptyListSurviveRelaunch() async throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "notes.json")
        let store = LocalNotesRepository(fileURL: url, seed: [])
        _ = try await store.save(example)
        var edited = example
        edited.isPinned = true
        _ = try await store.save(edited)

        let reopened = LocalNotesRepository(fileURL: url, seed: [example])
        #expect(try await reopened.fetch() == [edited])
        try await reopened.delete(id: edited.id)
        let empty = LocalNotesRepository(fileURL: url, seed: [example])
        #expect(try await empty.fetch().isEmpty)
    }

    @Test func corruptedFileIsNeverReplacedBySeedData() async throws {
        let url = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        let damaged = Data("broken".utf8)
        try damaged.write(to: url)
        let store = LocalNotesRepository(fileURL: url, seed: [example])

        await #expect(throws: DecodingError.self) { try await store.delete(id: example.id) }
        #expect(try Data(contentsOf: url) == damaged)
    }

    @Test func remoteOperationsUseTheConfiguredPathAndTheReturnedNote() async throws {
        let baseURL = try #require(URL(string: "https://example.invalid/v1"))
        let id = example.id.uuidString
        let json = """
        {"id":"\(id)","title":"From server","body":"Bring a camera","isPinned":false,"updatedAt":"2025-01-01T00:00:00Z"}
        """
        let client = HTTPClient { request in
            let url = try #require(request.url)
            switch request.httpMethod {
            case "GET":
                #expect(url.path == "/v1/notes")
                return try Self.response(url, 200, "[\(json)]")
            case "PUT":
                #expect(url.path == "/v1/notes/\(id)")
                #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
                let data = try #require(request.httpBody)
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                #expect(try decoder.decode(Note.self, from: data) == example)
                return try Self.response(url, 200, json)
            case "DELETE":
                #expect(url.path == "/v1/notes/\(id)")
                #expect(request.httpBody == nil)
                return try Self.response(url, 204, "")
            default:
                throw HTTPClient.Failure.invalidResponse
            }
        }

        let store = APINotesRepository(baseURL: baseURL, client: client)
        let saved = try await store.save(example)
        #expect(saved.title == "From server")
        #expect(try await store.fetch() == [saved])
        try await store.delete(id: saved.id)
    }

    @Test func serverFailuresReachTheCallerBeforeDecoding() async throws {
        let baseURL = try #require(URL(string: "https://example.invalid"))
        let client = HTTPClient { _ in try Self.response(baseURL, 503, "Try again later") }
        let store = APINotesRepository(baseURL: baseURL, client: client)
        await #expect(throws: HTTPClient.Failure.status(503)) { try await store.fetch() }
    }

    private static func response(_ url: URL, _ status: Int, _ body: String) throws -> (Data, URLResponse) {
        let response = try #require(HTTPURLResponse(
            url: url, statusCode: status, httpVersion: nil, headerFields: nil
        ))
        return (Data(body.utf8), response)
    }
}
