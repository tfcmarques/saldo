import SwiftUI

/// Rows in titled groups that travel to their new place when the groups change. Filter, sort,
/// regroup, pin or finish items by passing new groups; the rows do not reload.
public struct FlowingList<Item: Identifiable, Row: View>: View {
    public struct Group: Identifiable {
        public let title: String
        public let items: [Item]

        public init(title: String, items: [Item]) {
            self.title = title
            self.items = items
        }

        public var id: String { title }
    }

    let groups: [Group]
    @ViewBuilder let row: (Item) -> Row
    @Namespace private var rows

    private var order: [Item.ID] { groups.flatMap { $0.items.map(\.id) } }

    public init(groups: [Group], @ViewBuilder row: @escaping (Item) -> Row) {
        self.groups = groups
        self.row = row
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.m) {
            ForEach(groups.filter { !$0.items.isEmpty }) { group in
                VStack(alignment: .leading, spacing: DS.Space.xxs) {
                    if !group.title.isEmpty { SectionLabel(group.title) }
                    ForEach(group.items) { item in
                        row(item)
                            .matchedGeometryEffect(id: item.id, in: rows)
                            .transition(.opacity)
                    }
                }
            }
        }
        .animation(DS.Motion.flow, value: order)
    }
}
