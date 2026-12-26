import SwiftUI

enum NotebookStyle {
    static let margin: CGFloat = 22
    static let cardRadius: CGFloat = 22
    static let title = Font.system(.largeTitle, design: .serif, weight: .bold)
    static let headline = Font.system(.title3, design: .serif, weight: .semibold)
}

struct BloomMark: View {
    var body: some View {
        ZStack {
            ForEach(0..<10) { index in
                Ellipse()
                    .fill(.bloom)
                    .frame(width: 8, height: 16)
                    .offset(y: -10)
                    .rotationEffect(.degrees(Double(index) * 36))
            }
            Circle().fill(.paper).frame(width: 9)
        }
        .frame(width: 36, height: 36)
        .accessibilityHidden(true)
    }
}

/// A small margin illustration that scales with the pinned card.
struct Sprig: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / 84, rect.height / 140)
        var path = Path()
        path.move(to: CGPoint(x: 12, y: 140))
        path.addQuadCurve(to: CGPoint(x: 49, y: 30), control: CGPoint(x: 20, y: 80))
        var result = path.strokedPath(StrokeStyle(lineWidth: 2, lineCap: .round))
        for (x, y, angle, length) in [(44.0, 40.0, 15.0, 38.0), (34, 62, -27, 42),
                                      (32, 67, 48, 45), (22, 92, -25, 43), (20, 100, 53, 54)] {
            var leaf = Path()
            leaf.move(to: .zero)
            leaf.addQuadCurve(to: CGPoint(x: 0, y: -length), control: CGPoint(x: 16, y: -length * 0.48))
            leaf.addQuadCurve(to: .zero, control: CGPoint(x: -14, y: -length * 0.50))
            result.addPath(leaf, transform: .init(translationX: x, y: y).rotated(by: angle * .pi / 180))
        }
        return result.applying(.init(scaleX: scale, y: scale))
    }
}
