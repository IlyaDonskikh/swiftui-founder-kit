import Foundation

/// Editing a draft never changes the saved note until the user chooses Save.
struct NoteDraft: Identifiable, Equatable {
    let id: UUID
    var title: String
    var body: String
    var isPinned: Bool

    init(_ note: Note? = nil) {
        id = note?.id ?? UUID()
        title = note?.title ?? ""
        body = note?.body ?? ""
        isPinned = note?.isPinned ?? false
    }

    private var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
    var canSave: Bool { !trimmedTitle.isEmpty }

    func note(at date: Date) -> Note? {
        guard canSave else { return nil }
        return Note(id: id, title: trimmedTitle, body: body,
                    isPinned: isPinned, updatedAt: date)
    }
}
