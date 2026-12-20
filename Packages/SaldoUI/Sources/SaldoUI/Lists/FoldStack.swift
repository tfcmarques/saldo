import SwiftUI

/// A section that folds into a small pile of cards showing how many it holds.
public struct FoldStack<Item: Identifiable, Row: View>: View {
    let title: String
    let items: [Item]
    @Binding var isOpen: Bool
    @ViewBuilder let row: (Item) -> Row

    public init(
        title: String, items: [Item], isOpen: Binding<Bool>,
        @ViewBuilder row: @escaping (Item) -> Row
    ) {
        self.title = title
        self.items = items
        _isOpen = isOpen
        self.row = row
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            FoldHeader(title: title, isOpen: $isOpen, help: isOpen ? "Fold" : "Unfold")
            ZStack(alignment: .top) {
                if isOpen {
                    VStack(spacing: DS.Space.xs) {
                        ForEach(items) { row($0).surface(padding: DS.Space.s) }
                    }
                    .transition(.opacity)
                } else {
                    ForEach(Array(items.prefix(3).enumerated().reversed()), id: \.element.id) {
                        index, item in
                        row(item)
                            .opacity(index == 0 ? 1 : 0)
                            .surface(padding: DS.Space.s)
                            .scaleEffect(x: 1 - CGFloat(index) * 0.05, anchor: .top)
                            .offset(y: CGFloat(index) * 7)
                    }
                    .overlay(alignment: .topTrailing) {
                        ValueFlag(text: items.count.formatted()).offset(x: 6, y: -8)
                    }
                    .padding(.bottom, 14)
                    .contentShape(Rectangle())
                    .onTapGesture { withAnimation(DS.Motion.flow) { isOpen = true } }
                    .accessibilityHidden(true)
                }
            }
        }
    }
}
