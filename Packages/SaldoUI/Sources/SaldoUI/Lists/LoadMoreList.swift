import SwiftUI

/// Loads the next page as the end comes near. One load at a time, with a way to retry.
public struct LoadMoreList<Item: Identifiable, Row: View>: View {
    @Binding var items: [Item]
    /// Returns the next page, or nothing when there is no more.
    let loadNext: () async throws -> [Item]
    @ViewBuilder let row: (Item) -> Row
    @State private var phase = Phase.idle

    private enum Phase { case idle, loading, failed, finished }

    public init(
        items: Binding<[Item]>, loadNext: @escaping () async throws -> [Item],
        @ViewBuilder row: @escaping (Item) -> Row
    ) {
        _items = items
        self.loadNext = loadNext
        self.row = row
    }

    public var body: some View {
        LazyVStack(spacing: DS.Space.xs) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                row(item).onAppear { if index >= items.count - 3 { load() } }
            }
            switch phase {
            case .loading: WorkingIndicator().frame(height: 36)
            case .failed:
                Button("Could not load. Try again", systemImage: "arrow.clockwise") {
                    phase = .idle
                    load()
                }
                .buttonStyle(.pill(.secondary, compact: true))
            case .idle, .finished: EmptyView()
            }
        }
        .onAppear { if items.isEmpty { load() } }
    }

    private func load() {
        guard phase == .idle else { return }
        phase = .loading
        Task {
            do {
                let page = try await loadNext()
                let known = Set(items.map(\.id))
                items += page.filter { !known.contains($0.id) }
                phase = page.isEmpty ? .finished : .idle
            } catch {
                phase = .failed
            }
        }
    }
}
