import SaldoUI
import SwiftUI

struct ListDemos: View {
    @State private var names = ["Rent", "Phone", "Internet", "Gym"].map(Named.init)
    @State private var finished: Set<String> = ["Gym"]
    @State private var isOpen = false
    @State private var isDone = false
    @State private var feed = (1...12).map { Named("Entry \($0)") }
    @State private var pages: [Named] = []
    @State private var picked: Set<String> = ["2", "3", "4"]
    @State private var search = ""

    private func done(_ id: String) -> Binding<Bool> {
        Binding {
            finished.contains(id)
        } set: { isDone in
            if isDone { finished.insert(id) } else { finished.remove(id) }
        }
    }

    var body: some View {
        Demo("FlowingList, click to finish") {
            FlowingList(groups: [
                .init(title: "To pay", items: names.filter { !finished.contains($0.id) }),
                .init(title: "Done", items: names.filter { finished.contains($0.id) }),
            ]) { item in
                CheckRow(title: item.id, isDone: done(item.id)).frame(height: 30)
            }
        }
        Demo("CheckRow") {
            CheckRow(
                title: "Send the invoice", detail: "Before Friday", label: "Urgent", isDone: $isDone)
        }
        Demo("FoldStack") {
            FoldStack(title: "Yesterday", items: names, isOpen: $isOpen) { item in
                Text(item.id).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        Demo("ReorderStack") { ReorderStack(items: $names) { Text($0.id) } }
        Demo("SwipeRow, drag left") {
            SwipeRow(actions: [
                .init(title: "Edit", systemImage: "pencil") {},
                .init(title: "Delete", systemImage: "trash", isDestructive: true) {},
            ]) { Text("Corner café").frame(maxWidth: .infinity, alignment: .leading) }
        }
        Demo("LiveFeed") {
            VStack {
                LiveFeed(items: feed) { Text($0.id) }.frame(height: 110)
                Button("Add one") { feed.append(Named("Entry \(feed.count + 1)")) }
                    .buttonStyle(.pill(.secondary, compact: true))
            }
        }
        Demo("LoadMoreList") {
            LoadMoreList(items: $pages) {
                try await Task.sleep(for: .seconds(0.6))
                let start = pages.count
                return start >= 6 ? [] : (start..<start + 3).map { Named("Row \($0 + 1)") }
            } row: { Text($0.id).frame(maxWidth: .infinity, alignment: .leading) }
        }
        Demo("PaintSelectGrid") {
            PaintSelectGrid(
                items: (1...8).map { Named("\($0)") }, selection: $picked, columns: 4
            ) { item in
                Text(item.id).frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(DS.Palette.textPrimary.opacity(0.08))
            }
        }
        Demo("RevealingSearch") { RevealingSearch(prompt: "Search", text: $search) }
    }
}
