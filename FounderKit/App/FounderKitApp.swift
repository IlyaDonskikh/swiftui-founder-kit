import SwiftUI

@main
struct FounderKitApp: App {
    @State private var notes: NotesModel?

    init() {
        let repository = AppDependencies.notesRepository()
        _notes = State(initialValue: repository.map { NotesModel(repository: $0) })
    }

    var body: some Scene {
        WindowGroup {
            if let notes {
                NotesScreen(model: notes)
            } else {
                ContentUnavailableView(
                    "Missing API address",
                    systemImage: "network.slash",
                    description: Text("Use the FounderKit scheme to work offline, or configure an HTTPS URL in Local.xcconfig.")
                )
            }
        }
    }
}
