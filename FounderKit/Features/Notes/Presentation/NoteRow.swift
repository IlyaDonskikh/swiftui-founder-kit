import SwiftUI

struct NoteRow: View {
    let note: Note
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if note.isPinned {
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 6) {
                    Image(systemName: "pin.fill").rotationEffect(.degrees(32))
                        .accessibilityLabel("Pinned")
                    date
                }
                .font(.caption)
                summary
            }
            .padding(20)
            .padding(.trailing, typeSize.isAccessibilitySize ? 0 : 56)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .bottomTrailing) {
                if !typeSize.isAccessibilitySize {
                    Sprig().fill(.leaf.opacity(0.65))
                        .frame(width: 70)
                        .frame(maxHeight: 118)
                        .padding(.trailing, 2)
                }
            }
            .background(.highlight, in: RoundedRectangle(cornerRadius: NotebookStyle.cardRadius))
            .contentShape(Rectangle())
            .padding(.vertical, 5)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                summary
                date
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .bottom) {
                Rectangle().fill(.ink.opacity(0.14)).frame(height: 0.5)
            }
            .contentShape(Rectangle())
        }
    }

    @ViewBuilder private var summary: some View {
        Text(verbatim: note.title)
            .font(NotebookStyle.headline)
            .lineLimit(2)
        if !note.body.isEmpty {
            Text(verbatim: note.body)
                .font(.body)
                .foregroundStyle(note.isPinned ? Color.ink.opacity(0.82) : .mutedInk)
                .lineLimit(note.isPinned ? 3 : 2)
        }
    }

    private var date: some View {
        Text(note.updatedAt, format: .dateTime.month(.abbreviated).day())
            .foregroundStyle(.mutedInk)
            .font(.caption.weight(.medium))
    }
}
