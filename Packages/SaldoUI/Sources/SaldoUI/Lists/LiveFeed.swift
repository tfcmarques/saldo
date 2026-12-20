import SwiftUI

/// Newest at the bottom. It stays there while the reader is, and otherwise counts what arrived.
public struct LiveFeed<Item: Identifiable, Row: View>: View where Item.ID: Sendable {
    let items: [Item]
    @ViewBuilder let row: (Item) -> Row
    @State private var isAtEnd = true
    @State private var unseen = 0
    private let end = "end of the feed"

    public init(items: [Item], @ViewBuilder row: @escaping (Item) -> Row) {
        self.items = items
        self.row = row
    }

    public var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: DS.Space.xs) {
                    ForEach(items) { item in
                        row(item).id(item.id)
                    }
                    // Visible only at the very end, which is how the feed knows it is there.
                    Color.clear.frame(height: 1).id(end)
                        .onAppear { (isAtEnd, unseen) = (true, 0) }
                        .onDisappear { isAtEnd = false }
                }
            }
            .defaultScrollAnchor(.bottom)
            .overlay(alignment: .bottom) {
                if unseen > 0 {
                    Button("\(unseen) new", systemImage: "arrow.down") { jump(proxy) }
                        .buttonStyle(.pill(.primary, compact: true))
                        .padding(DS.Space.s)
                        .transition(.offset(y: 12).combined(with: .opacity))
                }
            }
            .animation(DS.Motion.flow, value: unseen > 0)
            .onChange(of: items.count) { old, new in
                if isAtEnd { jump(proxy) } else { unseen += max(new - old, 0) }
            }
        }
    }

    private func jump(_ proxy: ScrollViewProxy) {
        withAnimation(DS.Motion.flow) { proxy.scrollTo(end, anchor: .bottom) }
    }
}
