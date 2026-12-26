import SwiftUI

struct NotesScreen: View {
    @Bindable var model: NotesModel
    @State private var editor: NoteDraft?
    @State private var pendingDeletion: Note?
    @FocusState private var searching: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            header
            switch model.phase {
            case .idle, .loading:
                ProgressView("Loading notes…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .failed:
                ContentUnavailableView {
                    Label("Couldn’t load notes", systemImage: "exclamationmark.triangle")
                } actions: {
                    Button("Try again") { Task { await model.load() } }
                }
            case .ready:
                notebook
            }
        }
        .foregroundStyle(.ink)
        .background(.paper)
        .tint(.ink)
        .task { if model.phase == .idle { await model.load() } }
        .sheet(item: $editor) { draft in
            NoteEditor(model: model, initial: draft)
        }
        .alert("Delete note?", isPresented: deletionPresented, presenting: pendingDeletion) { note in
            Button("Delete", role: .destructive) { Task { await model.delete(note) } }
            Button("Cancel", role: .cancel) {}
        } message: { note in
            Text(verbatim: note.title)
        }
        .writeError(isPresented: Binding(
            get: { editor == nil && model.writeFailed },
            set: { model.writeFailed = $0 }
        ))
    }

    private var deletionPresented: Binding<Bool> {
        Binding(get: { pendingDeletion != nil }, set: { if !$0 { pendingDeletion = nil } })
    }

    private var header: some View {
        HStack(spacing: 12) {
            if !typeSize.isAccessibilitySize { BloomMark() }
            Text(verbatim: "Fieldnotes")
                .font(NotebookStyle.title)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Button {
                searching = false
                editor = NoteDraft()
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .semibold))
                    .frame(width: 46, height: 46)
                    .foregroundStyle(.paper)
                    .background(.ink, in: Circle())
            }
            .accessibilityLabel("New note")
            .accessibilityIdentifier("notes.new")
            .disabled(model.phase != .ready || model.isWriting)
        }
        .padding(.horizontal, NotebookStyle.margin)
        .padding(.vertical, 18)
    }

    @ViewBuilder private var notebook: some View {
        if model.notes.isEmpty {
            ContentUnavailableView {
                Label("Your first note", systemImage: "square.and.pencil")
            } description: {
                Text("Keep a thought, a question, or a plan for tomorrow.")
            } actions: {
                Button("Create a note") { editor = NoteDraft() }
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(.paper)
            }
        } else {
            searchField
            let results = model.visibleNotes
            if results.isEmpty {
                ContentUnavailableView.search(text: model.query)
            } else {
                List {
                    group("Pinned", notes: results.filter(\.isPinned))
                    group("Recent", notes: results.filter { !$0.isPinned })
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollDismissesKeyboard(.interactively)
                .accessibilityIdentifier("notes.list")
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
            TextField("Search notes", text: $model.query)
                .focused($searching)
                .accessibilityIdentifier("notes.search")
                .submitLabel(.search)
                .autocorrectionDisabled()
                .foregroundStyle(.ink)
            if !model.query.isEmpty {
                Button { model.query = "" } label: {
                    Image(systemName: "xmark.circle.fill").frame(width: 44, height: 44)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .foregroundStyle(.mutedInk)
        .padding(.leading, 16)
        .frame(minHeight: 46)
        .background(.well, in: RoundedRectangle(cornerRadius: 15))
        .padding(.horizontal, NotebookStyle.margin)
        .padding(.bottom, 4)
    }

    @ViewBuilder private func group(_ label: LocalizedStringKey, notes: [Note]) -> some View {
        if !notes.isEmpty {
            Text(label)
                .font(.caption.weight(.bold))
                .tracking(1.5)
                .textCase(.uppercase)
                .foregroundStyle(.mutedInk)
                .accessibilityAddTraits(.isHeader)
                .listRowInsets(.init(top: 22, leading: NotebookStyle.margin, bottom: 8, trailing: 0))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            ForEach(notes) { note in
                Button {
                    searching = false
                    editor = NoteDraft(note)
                } label: {
                    NoteRow(note: note)
                }
                .buttonStyle(.plain)
                .disabled(model.isWriting)
                .swipeActions(edge: .leading) {
                    Button { Task { await model.togglePin(note) } } label: {
                        pinLabel(for: note)
                    }
                    .tint(.orange)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) { pendingDeletion = note } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .contextMenu {
                    Button { Task { await model.togglePin(note) } } label: { pinLabel(for: note) }
                    Button(role: .destructive) { pendingDeletion = note } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .listRowInsets(.init(top: 0, leading: NotebookStyle.margin, bottom: 0, trailing: NotebookStyle.margin))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
        }
    }

    private func pinLabel(for note: Note) -> some View {
        let title: LocalizedStringKey = note.isPinned ? "Unpin" : "Pin"
        return Label(title, systemImage: note.isPinned ? "pin.slash" : "pin")
    }
}

#Preview {
    NotesScreen(model: NotesModel(repository: LocalNotesRepository(fileURL: nil, seed: SampleNotes.make())))
}
