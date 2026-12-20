import SwiftUI

/// One card at a time, sent left or right. The arrow keys work too.
public struct SortDeck<Item: Identifiable, Card: View>: View {
    @Binding var items: [Item]
    let leftTitle: String
    let rightTitle: String
    let decide: (Item, Bool) -> Void
    @ViewBuilder let card: (Item) -> Card
    @State private var offset = CGSize.zero
    private let threshold: CGFloat = 90

    public init(
        items: Binding<[Item]>, leftTitle: String, rightTitle: String,
        decide: @escaping (Item, Bool) -> Void, @ViewBuilder card: @escaping (Item) -> Card
    ) {
        _items = items
        self.leftTitle = leftTitle
        self.rightTitle = rightTitle
        self.decide = decide
        self.card = card
    }

    public var body: some View {
        ZStack {
            ForEach(Array(items.prefix(3).enumerated().reversed()), id: \.element.id) {
                index, item in
                let isTop = index == 0
                card(item)
                    .background(
                        DS.Palette.background,
                        in: RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous))
                    .overlay(alignment: offset.width > 0 ? .topLeading : .topTrailing) {
                        if isTop, abs(offset.width) > 12 {
                            ValueFlag(text: offset.width > 0 ? rightTitle : leftTitle)
                                .opacity(min(abs(offset.width) / threshold, 1))
                                .padding(DS.Space.m)
                        }
                    }
                    .scaleEffect(1 - CGFloat(index) * 0.05)
                    .offset(y: CGFloat(index) * 12)
                    .offset(isTop ? offset : .zero)
                    .rotationEffect(.degrees(isTop ? offset.width / 22 : 0))
                    .gesture(isTop ? drag(item) : nil)
                    .accessibilityHidden(!isTop)
                    .accessibilityAction(named: leftTitle) { send(item, right: false) }
                    .accessibilityAction(named: rightTitle) { send(item, right: true) }
            }
        }
        .focusable(interactions: .activate)
        .onMoveCommand { direction in
            guard let top = items.first else { return }
            if direction == .left { send(top, right: false) }
            if direction == .right { send(top, right: true) }
        }
    }

    private func drag(_ item: Item) -> some Gesture {
        DragGesture()
            .onChanged { offset = $0.translation }
            .onEnded { drag in
                if abs(drag.predictedEndTranslation.width) > threshold * 1.6 {
                    send(item, right: drag.translation.width > 0)
                } else {
                    withAnimation(DS.Motion.flow) { offset = .zero }
                }
            }
    }

    private func send(_ item: Item, right: Bool) {
        withAnimation(DS.Motion.leadingEdge) {
            offset = CGSize(width: right ? 600 : -600, height: offset.height)
        } completion: {
            offset = .zero
            withAnimation(DS.Motion.flow) { items.removeAll { $0.id == item.id } }
            decide(item, right)
        }
    }
}
