import SwiftUI

struct NoteEditor: View {
    @Bindable var model: NotesModel
    let initial: NoteDraft
    @State private var draft: NoteDraft
    @State private var confirmingDiscard = false
    @Environment(\.dismiss) private var dismiss
    @FocusState private var titleFocused: Bool

    init(model: NotesModel, initial: NoteDraft) {
        self.model = model
        self.initial = initial
        _draft = State(initialValue: initial)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Toggle(isOn: $draft.isPinned) {
                        Label("Pin to top", systemImage: "pin")
                    }
                    .accessibilityIdentifier("editor.pin")
                    Divider()
                    TextField("Title", text: $draft.title, axis: .vertical)
                        .font(NotebookStyle.title)
                        .accessibilityIdentifier("editor.title")
                        .focused($titleFocused)
                    TextField("Write a note…", text: $draft.body, axis: .vertical)
                        .font(.body)
                        .lineSpacing(4)
                        .accessibilityIdentifier("editor.body")
                }
                .disabled(model.isWriting)
                .padding(NotebookStyle.margin)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(.paper)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if draft == initial { dismiss() }
                        else { confirmingDiscard = true }
                    }
                    .disabled(model.isWriting)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task {
                            if await model.save(draft) {
                                model.query = ""
                                dismiss()
                            }
                        }
                    } label: {
                        if model.isWriting { ProgressView() }
                        else { Text("Save") }
                    }
                    .accessibilityIdentifier("editor.save")
                    .disabled(!draft.canSave || model.isWriting)
                }
            }
        }
        .tint(.ink)
        .foregroundStyle(.ink)
        .interactiveDismissDisabled(model.isWriting || draft != initial)
        .confirmationDialog("Discard your changes?", isPresented: $confirmingDiscard, titleVisibility: .visible) {
            Button("Discard", role: .destructive) { dismiss() }
            Button("Keep editing", role: .cancel) {}
        }
        .writeError(isPresented: $model.writeFailed)
        .onAppear { titleFocused = initial.title.isEmpty }
    }
}

extension View {
    func writeError(isPresented: Binding<Bool>) -> some View {
        alert("Couldn’t save changes", isPresented: isPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes are still here. Please try again.")
        }
    }
}
