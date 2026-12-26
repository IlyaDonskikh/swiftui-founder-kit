import Foundation
import Testing
@testable import FounderKit

@MainActor
struct NotesModelTests {
    private let start = Date(timeIntervalSince1970: 1_750_000_000)
    private let store = LocalNotesRepository(fileURL: nil, seed: [])

    @Test func blankTitleDoesNotReachStorage() async throws {
        let model = NotesModel(repository: store)
        await model.load()
        var draft = NoteDraft()
        draft.title = " \n \t"
        #expect(!draft.canSave)
        #expect(await model.save(draft) == false)
        #expect(try await store.fetch().isEmpty)
    }

    @Test func editKeepsIdentityAndSearchesTitleAndBody() async throws {
        let model = NotesModel(repository: store)
        await model.load()
        var first = NoteDraft()
        first.title = "  Interview   "
        #expect(await model.save(first, at: start))
        var second = NoteDraft()
        second.title = "Sketch"
        #expect(await model.save(second, at: start.addingTimeInterval(20)))
        #expect(model.notes.map(\.title) == ["Sketch", "Interview"])

        let saved = try #require(model.notes.last)
        var edit = NoteDraft(saved)
        edit.body = "Ask about the train ride."
        #expect(await model.save(edit, at: start.addingTimeInterval(30)))
        #expect(model.notes.map(\.id) == [first.id, second.id])
        for text in [" Train ", "INTERVIEW"] {
            model.query = text
            #expect(model.visibleNotes.map(\.id) == [first.id])
        }
        model.query = "missing"
        #expect(model.visibleNotes.isEmpty)
        model.query = " "
        #expect(model.visibleNotes.count == 2)
    }

    @Test func pinAndDeleteSurviveReload() async throws {
        let model = NotesModel(repository: store)
        await model.load()
        var draft = NoteDraft()
        draft.title = "Read later"
        draft.body = "    Keep my indentation\n\n"
        await model.save(draft)
        let note = try #require(model.notes.first)
        await model.togglePin(note)
        await model.load()
        #expect(model.notes.first?.isPinned == true)
        #expect(model.notes.first?.body == draft.body)
        await model.delete(note)
        await model.load()
        #expect(model.phase == .ready)
        #expect(model.notes.isEmpty)
    }

    @Test func cancelledReadCanBeRetriedAndWriteErrorsKeepTheOriginal() async throws {
        let model = NotesModel(repository: UnreliableStore())
        await model.load()
        #expect(model.phase == .idle)
        await model.load()
        #expect(model.phase == .failed)
        await model.load()
        #expect(model.phase == .ready)
        let before = model.notes
        let original = try #require(before.first)
        var edit = NoteDraft(original)
        edit.title = "New title"
        #expect(await model.save(edit) == false)
        #expect(model.writeFailed)
        #expect(model.notes == before)
        #expect(!model.isWriting)
        await model.delete(original)
        #expect(model.notes == before)
    }

    @Test func remoteConfigurationRequiresAnHTTPSHost() {
        #expect(AppDependencies.apiURL("https://example.com/v1")?.path == "/v1")
        for address in ["", "local", "http://example.com", "https://", "https://example.com/#fragment"] {
            #expect(AppDependencies.apiURL(address) == nil)
        }
    }
}

private actor UnreliableStore: NotesRepository {
    private var attempts = 0

    func fetch() throws -> [Note] {
        attempts += 1
        switch attempts {
        case 1: throw CancellationError()
        case 2: throw URLError(.timedOut)
        default: return SampleNotes.make()
        }
    }

    func save(_ note: Note) throws -> Note { throw URLError(.timedOut) }
    func delete(id: UUID) throws { throw URLError(.timedOut) }
}
