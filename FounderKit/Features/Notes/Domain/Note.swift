import Foundation

struct Note: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    var title: String
    var body: String
    var isPinned: Bool
    var updatedAt: Date
}
