import SaldoUI
import SwiftUI

struct CoreDemos: View {
    @State private var range = "Month"
    @State private var filter: String?
    @State private var active: String? = "Groceries"
    @State private var isOn = true
    @State private var isOff = false
    @State private var isOpen = true
    @State private var search = ""
    @State private var amount = 42.5
    @State private var isValid = true
    @State private var color: String? = "Red"
    private let colors: [(String, Color)] = [
        ("Blue", .blue), ("Red", .red), ("Green", .green), ("Orange", .orange), ("Purple", .purple),
        ("Teal", .teal),
    ]
    @FocusState private var isSearching: Bool

    var body: some View {
        Demo(".buttonStyle(.pill)") {
            HStack(spacing: DS.Space.xs) {
                Button("Add", systemImage: "plus") {}.buttonStyle(.pill(.primary))
                Button("Transfer") {}.buttonStyle(.pill(.secondary))
                Button("See all") {}.buttonStyle(.pill(.tertiary))
                Button("Edit", systemImage: "pencil") {}.buttonStyle(.icon)
            }
        }
        Demo("SegmentedPicker") {
            SegmentedPicker(
                "Range", selection: $range,
                options: ["Week", "Month", "Year"].map { PillOption(value: $0, label: $0) })
        }
        Demo("PillPicker, at rest and filtering") {
            HStack(spacing: DS.Space.xs) {
                picker($filter)
                picker($active)
            }
        }
        Demo(".toggleStyle(.ink)") {
            VStack(spacing: DS.Space.s) {
                Toggle("Count in net worth", isOn: $isOn).toggleStyle(.ink)
                Toggle("Closed", isOn: $isOff).toggleStyle(.ink)
            }
        }
        Demo("FormRow") {
            FormRow("Type") {
                SegmentedPicker(
                    "Type", selection: $range,
                    options: ["Week", "Month"].map { PillOption(value: $0, label: $0) })
            }
        }
        Demo(".toggleStyle(.check)") {
            HStack(spacing: DS.Space.l) {
                Toggle("Set aside", isOn: $isOn).toggleStyle(.check)
                Toggle("Not yet", isOn: $isOff).toggleStyle(.check)
            }
        }
        Demo("AmountField") {
            AmountField(
                "Amount (EUR)", value: $amount, currencyCode: "EUR", isValid: $isValid,
                isProminent: true)
        }
        Demo("SearchField") {
            SearchField(prompt: "Search", text: $search, focus: $isSearching)
        }
        Demo("FigureText, MoneyText") {
            VStack(alignment: .leading, spacing: DS.Space.xs) {
                FigureText(amount: 25_428.92, currencyCode: "EUR", font: DS.Typeface.display)
                HStack(spacing: DS.Space.l) {
                    MoneyText(amount: -64.30, currencyCode: "EUR", signed: true)
                    MoneyText(amount: 2_850, currencyCode: "EUR", signed: true)
                }
            }
        }
        Demo("KeyFigure") {
            HStack(alignment: .top) {
                KeyFigure("Money in", amount: 2_850, currencyCode: "EUR") { Text("3 entries") }
                Divider()
                KeyFigure("Money out", amount: -446.89, currencyCode: "EUR") { Text("17 entries") }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        Demo("TransactionRow, StatusBadge") {
            VStack(spacing: DS.Space.xs) {
                TransactionRow(
                    symbol: "cart", tint: .blue, title: "Groceries",
                    details: ["Weekly shop", "Everyday"], amount: -25, currencyCode: "EUR",
                    badge: StatusBadge(
                        text: "€25,00 to come back", systemImage: "clock", tone: .warning))
                TransactionRow(
                    symbol: "briefcase", tint: .green,
                    title: "Salary", details: ["Monthly pay"], amount: 2_850,
                    currencyCode: "EUR")
            }
        }
        Demo("HighlightedText, searching for \"corner\"") {
            TransactionRow(
                symbol: "cup.and.saucer", tint: .teal,
                title: "Coffee", details: ["Corner café", "Everyday"], amount: -5.2,
                currencyCode: "EUR"
            )
            .environment(\.searchTerm, "corner")
        }
        Demo("FoldHeader") { FoldHeader(title: "Closed (2)", isOpen: $isOpen, help: "") }
        Demo("IconTile, CheckMark, Avatar") {
            HStack(spacing: DS.Space.s) {
                IconTile(systemName: "building.columns", tint: .blue)
                IconTile(systemName: "creditcard")
                CheckMark(isOn: true)
                CheckMark(isOn: false)
                Avatar(name: "Alex Morgan", size: 30, isOwner: true)
            }
        }
        Demo("ProgressBar, Sparkline") {
            VStack(spacing: DS.Space.m) {
                ProgressBar(value: 64, total: 100)
                Sparkline(
                    points: [2, 2.4, 2.3, 3.1, 2.9, 2.8, 4.2, 4, 4.6].enumerated().map {
                        CGPoint(x: Double($0.offset), y: $0.element)
                    }
                )
                .frame(height: 30)
            }
        }
        Demo("ColorSwatches") {
            ColorSwatches(
                swatches: colors.map { .init(id: $0.0, title: $0.0, color: $0.1) },
                selection: color
            ) { color = $0 }
        }
        Demo("ChartTooltip") {
            ChartTooltip(title: "Net worth", value: "€9 862,82", detail: "05-10-2026")
        }
    }

    private func picker(_ selection: Binding<String?>) -> some View {
        PillPicker(
            title: "Category", selection: selection,
            allOption: PillOption(value: nil, label: "All categories"),
            options: [PillOption(value: "Groceries", label: "Groceries", systemImage: "cart")])
    }
}
