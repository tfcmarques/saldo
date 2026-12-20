import SwiftUI

/// Tiles selected by dragging across them. Starting on a selected tile removes instead.
public struct PaintSelectGrid<Item: Identifiable, Tile: View>: View {
    let items: [Item]
    @Binding var selection: Set<Item.ID>
    var columns = 5
    var tile: CGFloat = 60
    @ViewBuilder let content: (Item) -> Tile
    @State private var before: Set<Item.ID>?
    private let gap: CGFloat = 6

    public init(
        items: [Item], selection: Binding<Set<Item.ID>>, columns: Int = 5, tile: CGFloat = 60,
        @ViewBuilder content: @escaping (Item) -> Tile
    ) {
        self.items = items
        _selection = selection
        self.columns = columns
        self.tile = tile
        self.content = content
    }

    public var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.fixed(tile), spacing: gap), count: columns),
            alignment: .leading, spacing: gap
        ) {
            ForEach(items) { item in
                let isOn = selection.contains(item.id)
                content(item)
                    .frame(width: tile, height: tile)
                    .clipShape(RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous))
                    .overlay(alignment: .bottomTrailing) {
                        if isOn { CheckMark(isOn: true, size: 16).padding(5) }
                    }
                    .scaleEffect(isOn ? 0.92 : 1)
                    .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
                    .accessibilityAction { toggle(item.id) }
            }
        }
        .animation(DS.Motion.quick, value: selection)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    guard let from = index(at: drag.startLocation), let to = index(at: drag.location)
                    else { return }
                    let base = before ?? selection
                    before = base
                    let painted = Set(items[min(from, to)...max(from, to)].map(\.id))
                    selection =
                        base.contains(items[from].id)
                        ? base.subtracting(painted) : base.union(painted)
                }
                .onEnded { _ in before = nil })
    }

    private func toggle(_ id: Item.ID) {
        if selection.remove(id) == nil { selection.insert(id) }
    }

    private func index(at point: CGPoint) -> Int? {
        let column = min(max(Int(point.x / (tile + gap)), 0), columns - 1)
        let index = max(Int(point.y / (tile + gap)), 0) * columns + column
        return items.isEmpty ? nil : min(index, items.count - 1)
    }
}
