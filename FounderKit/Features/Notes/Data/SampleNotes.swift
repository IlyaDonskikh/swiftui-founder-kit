import Foundation

enum SampleNotes {
    static func make(now: Date = .now) -> [Note] {
        let samples: [(String, String)] = [
            (String(localized: "The first ten users"),
             String(localized: "Watch someone try the app. Write down the first place they pause.")),
            (String(localized: "Coffee with Maya"),
             String(localized: "She uses voice memos on her walk home. What happens to those ideas later?")),
            (String(localized: "A smaller first release"),
             String(localized: "One notebook. Instant search. No account needed.")),
            (String(localized: "Sunday walk"),
             String(localized: "Take the long path past the greenhouse. Bring the little film camera.")),
            (String(localized: "Things worth keeping"),
             String(localized: "The sketch on the napkin. The first kind email. A screenshot of version one."))
        ]
        return samples.enumerated().map { index, sample in
            Note(id: UUID(), title: sample.0, body: sample.1, isPinned: index == 0,
                 updatedAt: now.addingTimeInterval(-Double(index) * 86_400))
        }
    }
}
