import SwiftUI

/// Rows that are put in order by dragging their grip.
public struct ReorderStack<Item: Identifiable, Row: View>: View {
    @Binding var items: [Item]
    var rowHeight: CGFloat = 40
    @ViewBuilder let row: (Item) -> Row
    @State private var dragged: Item.ID?
    @State private var offset: CGFloat = 0
    @State private var origin = 0

    public init(
        items: Binding<[Item]>, rowHeight: CGFloat = 40, @ViewBuilder row: @escaping (Item) -> Row
    ) {
        _items = items
        self.rowHeight = rowHeight
        self.row = row
    }

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                let isDragged = item.id == dragged
                HStack(spacing: DS.Space.s) {
                    Image(systemName: "line.3.horizontal")
                        .foregroundStyle(isDragged ? DS.Palette.accent : DS.Palette.textMuted)
                        .frame(width: 24, height: rowHeight)
                        .contentShape(Rectangle())
                        .gesture(drag(item, at: index))
                        .help("Drag to reorder")
                    row(item)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, DS.Space.xs)
                .frame(height: rowHeight)
                .background(
                    isDragged ? DS.Palette.surfaceRaised : .clear,
                    in: RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous)
                )
                .shadow(color: .black.opacity(isDragged ? 0.18 : 0), radius: 10, y: 4)
                .offset(y: isDragged ? offset : 0)
                .zIndex(isDragged ? 1 : 0)
                .accessibilityElement(children: .combine)
                .accessibilityAction(named: "Move up") { move(index, to: index - 1) }
                .accessibilityAction(named: "Move down") { move(index, to: index + 1) }
            }
        }
    }

    private func drag(_ item: Item, at index: Int) -> some Gesture {
        DragGesture(coordinateSpace: .global)
            .onChanged { drag in
                if dragged == nil { (dragged, origin) = (item.id, index) }
                guard let now = items.firstIndex(where: { $0.id == item.id }) else { return }
                let target = min(
                    max(origin + Int((drag.translation.height / rowHeight).rounded()), 0),
                    items.count - 1)
                if target != now { move(now, to: target) }
                offset = drag.translation.height - CGFloat(target - origin) * rowHeight
            }
            .onEnded { _ in withAnimation(DS.Motion.flow) { (dragged, offset) = (nil, 0) } }
    }

    private func move(_ from: Int, to: Int) {
        guard items.indices.contains(to) else { return }
        withAnimation(DS.Motion.flow) { items.insert(items.remove(at: from), at: to) }
    }
}
