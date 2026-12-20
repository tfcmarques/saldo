import SaldoUI
import SwiftUI

struct NavigationDemos: View {
    @State private var tab = "Ledger"
    @State private var letter = "M"
    @State private var page = 1
    @State private var step = 1
    @State private var index = 0

    var body: some View {
        Demo("Dock") {
            Dock(
                items: [
                    .init(title: "Dashboard", systemImage: "rectangle.3.group"),
                    .init(title: "Ledger", systemImage: "list.bullet.rectangle"),
                    .init(title: "Accounts", systemImage: "building.columns"),
                    .init(title: "Bills", systemImage: "checklist"),
                ], selection: $tab
            )
            .padding(.top, 28)
        }
        Demo("LetterRail") {
            LetterRail(letters: "ABCDEFGHIJKLMNOP".map(String.init), current: $letter)
        }
        Demo("PageMarks") { PageMarks(count: 5, current: $page) }
        Demo("ReadingIsland") {
            ReadingIsland(title: "Spare change", progress: 0.45) {}
        }
        Demo("StepBar") {
            StepBar(steps: ["Account", "Amount", "Review"], current: $step, reached: 1)
        }
        Demo("PagedTabs") {
            PagedTabs(tabs: ["Income", "Expenses", "Transfers"], current: $index) { index in
                Text(["€2 850,00 in", "€446,89 out", "€300,00 moved"][index])
                    .font(DS.Typeface.title3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        Demo("CollapsingHeader, scroll it") {
            CollapsingHeader(title: "Ledger", detail: "Everything you recorded") {
                VStack(alignment: .leading, spacing: DS.Space.s) {
                    ForEach(1..<16) { Text("Entry \($0)") }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 260)
        }
    }
}
