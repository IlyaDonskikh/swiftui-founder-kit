# Follow a tap through the app

A founder should be able to ask “Why does Save touch these files?” and get a short answer. Use the existing path below to review proposed changes.

## Saving one note

1. [NoteEditor](../FounderKit/Features/Notes/Presentation/NoteEditor.swift) edits a **draft**. Closing the sheet can discard the draft without changing the saved list.
2. [NoteDraft](../FounderKit/Features/Notes/Domain/NoteDraft.swift) trims the title, rejects a blank title, and keeps the text and note ID intact.
3. [NotesModel](../FounderKit/Features/Notes/Presentation/NotesModel.swift) allows one write at a time. It asks a **repository** to save the note. A repository is the part responsible for reading and writing data.
4. The [contract](../FounderKit/Features/Notes/Domain/NotesRepository.swift) has three operations. The offline implementation writes JSON on disk. The API implementation sends a request and checks the server’s reply.
5. On success the model replaces the old row with the returned note. SwiftUI redraws the list and the editor closes. On failure the draft stays open and the user can retry.

```mermaid
flowchart TD
    UI["NotesScreen and NoteEditor"] -->|"user action"| Model["NotesModel"]
    Model -->|"fetch, save, delete"| Port["NotesRepository"]
    Port -->|"FounderKit"| Disk["LocalNotesRepository · JSON"]
    Port -->|"Dev or Prod"| API["APINotesRepository · HTTPS"]
    Disk -->|"saved note"| Model
    API -->|"saved note"| Model
    Model -->|"observable state"| UI
```

[AppDependencies](../FounderKit/App/AppDependencies.swift) chooses one implementation at launch. Giving the model a repository when it starts is called **dependency injection**. It lets tests supply a broken connection on purpose without bringing down a real server.

## Where a change belongs

| Product request | First place to look | What should stay untouched |
| --- | --- | --- |
| “Make pinned cards easier to read.” | `Presentation/NoteRow.swift` and the shared palette | Networking |
| “Let me search the body too.” | `NotesModel.visibleNotes` and its tests, already implemented | On-disk format |
| “Add Archive.” | `Domain/Note.swift`, decoding tests, then the model and views | Unrelated features |
| “Our service wraps results in an envelope.” | `Data/APINotesRepository.swift` and its transport tests | The editor |
| “Start a separate Reminders feature.” | A new folder in `Features` and wiring in `App` | The Notes repository unless reminders truly need it |

## What to keep small

A single app target is enough here. Each feature owns its screens, types, and data adapters. Move something into `DesignSystem` or `Infrastructure` when two features have a concrete use for it. A new button rarely needs a new protocol.

The example loads the whole notebook and writes the whole JSON file. This keeps a small notebook easy to inspect. For a large collection, concurrent writers or cross-device changes, plan a database, pagination or synchronization based on measured needs. The remote scheme is an alternative data source and does not synchronize the offline file.

Read the [model tests](../FounderKitTests/NotesModelTests.swift) for user-visible behavior, [repository tests](../FounderKitTests/NotesRepositoryTests.swift) for storage and HTTP, and [UI tests](../FounderKitUITests/NotesUITests.swift) for taps and text entry.
