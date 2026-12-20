import SaldoUI
import SwiftUI

struct Demo<Content: View>: View {
    let name: String
    @ViewBuilder let content: Content

    init(_ name: String, @ViewBuilder content: () -> Content) {
        self.name = name
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.m) {
            Text(name).formHint()
            content.frame(maxWidth: .infinity)
        }
        .padding(DS.Space.m)
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                .strokeBorder(DS.Palette.border))
    }
}

/// Three columns; each demo goes under the shortest.
struct Masonry: Layout {
    private let columns = 3
    private let gap: CGFloat = 16

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 1192
        return CGSize(width: width, height: frames(subviews, width: width).map(\.maxY).max() ?? 0)
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
    ) {
        for (view, frame) in zip(subviews, frames(subviews, width: bounds.width)) {
            view.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size))
        }
    }

    private func frames(_ subviews: Subviews, width: CGFloat) -> [CGRect] {
        let column = (width - gap * CGFloat(columns - 1)) / CGFloat(columns)
        var heights = Array(repeating: CGFloat(0), count: columns)
        return subviews.map { view in
            let shortest = heights.indices.min { heights[$0] < heights[$1] } ?? 0
            let height = view.sizeThatFits(ProposedViewSize(width: column, height: nil)).height
            defer { heights[shortest] += height + gap }
            return CGRect(
                x: CGFloat(shortest) * (column + gap), y: heights[shortest], width: column,
                height: height)
        }
    }
}

struct Named: Identifiable, Hashable {
    let id: String
    init(_ id: String) { self.id = id }
}

func euros(_ value: Double) -> String { value.formatted(.currency(code: "EUR")) }
