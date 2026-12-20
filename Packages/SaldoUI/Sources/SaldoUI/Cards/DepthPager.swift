import SwiftUI

/// Cards side by side that fall back as they leave the centre.
public struct DepthPager<Item: Identifiable, Card: View>: View where Item.ID: Sendable {
    let items: [Item]
    @Binding var current: Item.ID?
    var cardWidth: CGFloat = 220
    @ViewBuilder let card: (Item) -> Card

    public init(
        items: [Item], current: Binding<Item.ID?>, cardWidth: CGFloat = 220,
        @ViewBuilder card: @escaping (Item) -> Card
    ) {
        self.items = items
        _current = current
        self.cardWidth = cardWidth
        self.card = card
    }

    public var body: some View {
        VStack(spacing: DS.Space.m) {
            ScrollView(.horizontal) {
                LazyHStack(spacing: DS.Space.s) {
                    ForEach(items) { item in
                        card(item)
                            .frame(width: cardWidth)
                            .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                                content
                                    .scaleEffect(1 - abs(phase.value) * 0.14)
                                    .opacity(1 - abs(phase.value) * 0.5)
                            }
                            .onTapGesture { withAnimation(DS.Motion.flow) { current = item.id } }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $current, anchor: .center)
            .scrollIndicators(.hidden)
            PageMarks(
                count: items.count,
                current: Binding(
                    get: { items.firstIndex { $0.id == current } ?? 0 },
                    set: { index in
                        withAnimation(DS.Motion.flow) { current = items[index].id }
                    }))
        }
    }
}
