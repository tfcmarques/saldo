import Charts
import SaldoUI
import SwiftUI

extension AccountType {
    /// Told apart from each other on a chart; unrelated to the colours of the accounts.
    var chartColor: Color {
        switch self {
        case .cash: DS.Palette.success
        case .checking: DS.Palette.textPrimary
        case .savings: Color(light: 0x0E7C9C, dark: 0x4CC3E0)
        case .investment: DS.Palette.warning
        }
    }
}

private struct FlowPoint: Identifiable {
    let month: Date
    let label: String
    let amount: Double

    var id: String { "\(month.timeIntervalSince1970)-\(label)" }
}

struct CashFlowCard: View {
    let store: LedgerStore
    @Environment(AppRouter.self) private var router
    @State private var hover: CashFlowHover?

    var body: some View {
        let flows = store.monthlyFlows()
        let points = flows.flatMap {
            [
                FlowPoint(month: $0.month, label: "Income", amount: $0.income),
                FlowPoint(month: $0.month, label: "Expenses", amount: $0.expenses),
            ]
        }
        let currentRate = flows.last.flatMap { store.savingsRate(for: [$0]) }
        let sixMonthRate = store.savingsRate(for: flows)

        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                CardTitle("Cash flow", detail: "Income and expenses, last 6 months")
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(rateText(currentRate))
                        .font(DS.Typeface.title3)
                        .foregroundStyle((currentRate ?? 0) >= 0 ? DS.Palette.success : DS.Palette.danger)
                    Text("Savings rate this month")
                        .formHint()
                }
            }

            Chart(points) { point in
                BarMark(
                    x: .value("Month", point.month, unit: .month),
                    y: .value("Amount", point.amount)
                )
                .foregroundStyle(by: .value("Type", point.label))
                .position(by: .value("Type", point.label))
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
            // Spending in the accent, as on spending by day; income in ink.
            .chartForegroundStyleScale(["Income": DS.Palette.textPrimary, "Expenses": DS.Palette.accent])
            .chartXAxis {
                AxisMarks(values: .stride(by: .month)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated))
                        .foregroundStyle(DS.Palette.textMuted)
                }
            }
            .chartYAxis { quietYAxis() }
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    Rectangle()
                        .fill(.clear)
                        .contentShape(Rectangle())
                        .onContinuousHover { phase in
                            switch phase {
                            case .active(let location):
                                let next = cashFlowHover(
                                    at: location, proxy: proxy, geometry: geometry, flows: flows)
                                if hover != next { hover = next }
                            case .ended:
                                hover = nil
                            }
                        }
                        .onTapGesture { place in
                            guard
                                let bar = cashFlowHover(
                                    at: place, proxy: proxy, geometry: geometry, flows: flows)
                            else { return }
                            router.openLedger(
                                LedgerFilter(
                                    kind: bar.label == "Income" ? .income : .expense,
                                    period: .month(of: bar.month)))
                        }
                    if let hover {
                        ChartTooltip(
                            title: hover.label,
                            value: hover.amount.formatted(
                                .currency(code: store.settings.currencyCode)),
                            detail: hover.month.formatted(.dateTime.month(.wide).year())
                        )
                        .position(chartTooltipPosition(hover.location, in: geometry.size))
                    }
                }
            }
            .frame(maxHeight: .infinity)

            Text("Six-month savings rate: \(rateText(sixMonthRate))")
                .formHint()
        }
        .surface(fillHeight: true)
    }

    private func rateText(_ rate: Double?) -> String {
        guard let rate else { return "n/a" }
        return rate.formatted(.percent.precision(.fractionLength(0)))
    }

    /// The bar whose half of the month the pointer is in, at any height.
    private func cashFlowHover(
        at location: CGPoint, proxy: ChartProxy, geometry: GeometryProxy, flows: [MonthlyFlow]
    ) -> CashFlowHover? {
        guard let plotFrame = proxy.plotFrame else { return nil }
        let frame = geometry[plotFrame]
        guard frame.contains(location), let date: Date = proxy.value(atX: location.x - frame.minX),
            let flow = flows.last(where: { $0.month <= date }),
            let month = Calendar.current.dateInterval(of: .month, for: flow.month),
            // Income is drawn left of the middle of its month, expenses right of it.
            let middle = proxy.position(forX: month.start.addingTimeInterval(month.duration / 2))
        else { return nil }
        let isIncome = location.x - frame.minX < middle
        let amount = isIncome ? flow.income : flow.expenses
        guard amount > 0, let top = proxy.position(forY: amount) else { return nil }
        return CashFlowHover(
            label: isIncome ? "Income" : "Expenses", month: flow.month, amount: amount,
            location: CGPoint(x: frame.minX + middle, y: frame.minY + top))
    }
}

private struct CashFlowHover: Equatable {
    let label: String
    let month: Date
    let amount: Double
    let location: CGPoint
}

struct CategorySpendingCard: View {
    let store: LedgerStore
    /// Room for the list beside the ring.
    let isWide: Bool
    @Environment(AppRouter.self) private var router

    var body: some View {
        let spending = store.categorySpending(limit: isWide ? 7 : 5)
        let code = store.settings.currencyCode

        VStack(alignment: .leading, spacing: DS.Space.m) {
            CardTitle("Spending by category", detail: Date.now.formatted(.dateTime.month(.wide).year()))
            if spending.isEmpty {
                EmptyState(
                    title: "No spending this month", systemImage: "chart.pie",
                    message: "Expenses you add will show up here"
                )
                .frame(maxHeight: .infinity)
            } else {
                BreakdownRing(
                    parts: spending.enumerated().map { rank, category in
                        .init(
                            title: category.name, amount: category.amount,
                            color: category.categoryColor == nil
                                ? DS.Palette.textMuted : Self.accentShade(rank))
                    }, totalTitle: "spent", axis: isWide ? .horizontal : .vertical
                ) {
                    $0.formatted(.currency(code: code))
                } pick: { part in
                    // "Other" is several categories, so it opens the whole month.
                    let isOther = spending.first { $0.name == part.title }?.categoryColor == nil
                    router.openLedger(
                        LedgerFilter(
                            kind: .expense, category: isOther ? nil : part.title,
                            period: .month(of: .now)))
                }
                .frame(maxHeight: .infinity)
            }
        }
        .surface(fillHeight: true)
    }

    /// The accent, fainter for each smaller category, like the shades of spending by day.
    static func accentShade(_ rank: Int) -> Color {
        DS.Palette.accent.opacity([1, 0.78, 0.6, 0.46, 0.35, 0.27][min(rank, 5)])
    }
}

/// When money goes out, day by day. Clicking a day opens its entries.
struct DailySpendingCard: View {
    let store: LedgerStore
    /// A narrow column: the two figures go one above the other.
    var isCompact = false
    @Environment(AppRouter.self) private var router

    var body: some View {
        let days = store.dailySpending().filter { $0.value > 0 }
        let code = store.settings.currencyCode
        let month = LedgerFilter.Period.month(of: .now).days
        let thisMonth = days.filter { month.contains($0.key) }
        let elapsed = Calendar.current.component(.day, from: .now)
        let busiest = thisMonth.max { $0.value < $1.value }

        VStack(alignment: .leading, spacing: DS.Space.m) {
            CardTitle("Spending by day", detail: "The stronger the square, the more you spent")
            DayHeatmap(values: days) {
                $0.formatted(.currency(code: code))
            } pick: { day in
                router.openLedger(LedgerFilter(kind: .expense, period: .day(day)))
            }
            Spacer(minLength: 0)
            let layout =
                isCompact
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: DS.Space.s))
                : AnyLayout(HStackLayout(alignment: .top, spacing: DS.Space.m))
            layout {
                KeyFigure(
                    "A day this month", amount: thisMonth.values.reduce(0, +) / Double(elapsed),
                    currencyCode: code
                ) { Text("On average") }
                if let busiest {
                    Divider()
                    KeyFigure("Biggest day", amount: busiest.value, currencyCode: code) {
                        Text(dayTitle(busiest.key))
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .surface(fillHeight: true)
    }
}

/// The title of a card, with what it covers.
struct CardTitle: View {
    let title: String
    let detail: String

    init(_ title: String, detail: String) {
        self.title = title
        self.detail = detail
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(DS.Typeface.title3)
            Text(detail).formHint()
        }
    }
}

struct ScheduledPaymentsCard: View {
    let store: LedgerStore
    @Environment(AppRouter.self) private var router

    var body: some View {
        let payments = store.scheduledPayments
        let refunds = store.scheduledRefunds
        let waiting = store.waitingReimbursements()
        if !payments.isEmpty || !refunds.isEmpty || !waiting.isEmpty {
            VStack(alignment: .leading, spacing: 16) {
                if !waiting.isEmpty {
                    scheduledGroup(
                        title: "Waiting for reimbursement",
                        detail: "Not in your balance yet. Mark each one as received when the money arrives.",
                        total: store.waitingReimbursementTotal, isIncoming: true,
                        entries: waiting)
                }
                if !payments.isEmpty {
                    scheduledGroup(
                        title: "Scheduled payments",
                        detail: "Check a payment to count it in available cash. It still posts on its date.",
                        total: store.scheduledTotal,
                        addHelp: "Schedule payment",
                        entries: payments
                    ) {
                        router.sheet = .newScheduledPayment
                    }
                }
                if !refunds.isEmpty {
                    scheduledGroup(
                        title: "Scheduled refunds",
                        detail: "Counted now. Each refund posts on its date.",
                        total: store.scheduledRefundTotal, isIncoming: true,
                        addHelp: "Schedule refund",
                        entries: refunds
                    ) {
                        router.sheet = .newScheduledRefund
                    }
                }
            }
            .surface()
        }
    }

    private func scheduledGroup(
        title: String, detail: String, total: Double, isIncoming: Bool = false,
        addHelp: String = "", entries: [LedgerEntry], add: (() -> Void)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(DS.Typeface.title3)
                    Text(detail)
                        .formHint()
                }
                Spacer()
                Text(total, format: .currency(code: store.settings.currencyCode))
                    .font(DS.Typeface.title3)
                    .foregroundStyle(isIncoming ? DS.Palette.success : DS.Palette.textPrimary)
                if let add {
                    Button(addHelp, systemImage: "plus", action: add)
                        .labelStyle(.iconOnly)
                        .buttonStyle(.icon)
                        .help(addHelp)
                }
            }
            ForEach(entries) { entry in
                ScheduledPaymentRow(store: store, entry: entry)
                if entry.id != entries.last?.id { Divider() }
            }
        }
    }
}

private struct ScheduledPaymentRow: View {
    let store: LedgerStore
    let entry: LedgerEntry
    @Environment(AppRouter.self) private var router
    @Environment(\.undoManager) private var undoManager

    private var account: Account? { store.accounts.first { $0.id == entry.accountID } }
    private var category: LedgerCategory? {
        store.categories.first {
            $0.name.caseInsensitiveCompare(entry.category) == .orderedSame
        }
    }

    private var isRefund: Bool { entry.kind == .income }
    /// A split expense that already posted; the row stands for the money still to come back.
    private var isWaiting: Bool { store.isWaitingForReimbursement(entry) }
    private var isIncoming: Bool { isRefund || isWaiting }

    private var receivedTitle: String { isIncoming ? "Mark as received" : "Mark as paid" }

    private var editHelp: String {
        if isWaiting { return "Edit split expense" }
        return isRefund ? "Edit scheduled refund" : "Edit scheduled payment"
    }

    private func markDone() {
        if isWaiting { store.markReimbursed(entry) } else { store.markScheduledPaid(entry) }
    }

    var body: some View {
        HStack(spacing: 10) {
            IconTile(
                systemName: category?.icon.rawValue ?? "calendar.badge.clock",
                tint: category?.color.color ?? DS.Palette.warning)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.note.isEmpty ? entry.category : entry.note)
                    .font(DS.Typeface.small.weight(.medium))
                    .lineLimit(1)
                DetailLine([account?.name ?? "Deleted account", store.formattedDate(entry.date)])
            }
            Spacer()
            if !isIncoming {
                Toggle(
                    "Set aside",
                    isOn: Binding(
                        get: { entry.countsInAvailable },
                        set: { store.setCountsInAvailable(entry, $0) }
                    )
                )
                .toggleStyle(.check)
                .help("Take this payment out of available cash now, before it posts")
            }
            Text(
                isWaiting ? entry.splitAmount : isRefund ? entry.amount : -entry.amount,
                format: .currency(code: store.currencyCode(forAccountID: entry.accountID))
            )
            .font(DS.Typeface.small.weight(.semibold))
            .foregroundStyle(isIncoming ? DS.Palette.success : DS.Palette.textPrimary)
            Button(receivedTitle, systemImage: "checkmark.circle", action: markDone)
            .labelStyle(.iconOnly)
            .buttonStyle(.icon)
            .help(receivedTitle)
            Button("Edit", systemImage: "pencil") {
                router.sheet = .editEntry(entry)
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.icon)
            .help(editHelp)
        }
        .contextMenu {
            Button("Edit", systemImage: "pencil") { router.sheet = .editEntry(entry) }
            Button(receivedTitle, systemImage: "checkmark.circle", action: markDone)
            Button(isWaiting ? "Delete expense" : "Delete", systemImage: "trash", role: .destructive) {
                store.deleteEntry(entry, undoManager: undoManager)
            }
        }
    }
}

struct RecentActivityCard: View {
    let store: LedgerStore
    @Environment(AppRouter.self) private var router

    var body: some View {
        let recent = store.recentEntries(limit: 5)
        let paired = store.pairedTransferIDs
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent activity").font(DS.Typeface.title3)
                Spacer()
                Button("See all") { router.selection = .ledger }
                    .buttonStyle(.pill(.tertiary, compact: true))
                    .help("Open the Ledger (⌘2)")
            }
            .frame(height: 18)
            if recent.isEmpty {
                Text("No entries yet")
                    .font(DS.Typeface.small)
                    .foregroundStyle(DS.Palette.textSecondary)
            } else {
                ForEach(recent) { entry in
                    RecentRow(
                        store: store, entry: entry,
                        showsBothSides: entry.transferID.map(paired.contains) ?? false)
                }
            }
            Spacer(minLength: 0)
        }
        .surface(fillHeight: true)
    }
}

/// Same title and one-row transfers as the Ledger, so an entry reads the same in both places.
private struct RecentRow: View {
    let store: LedgerStore
    let entry: LedgerEntry
    let showsBothSides: Bool
    @Environment(AppRouter.self) private var router

    private var account: Account? { store.accounts.first { $0.id == entry.accountID } }
    private var category: LedgerCategory? {
        store.categories.first {
            $0.name.caseInsensitiveCompare(entry.category) == .orderedSame
        }
    }

    var body: some View {
        TransactionRow(
            symbol: entry.isTransfer ? "arrow.left.arrow.right" : (category?.icon.rawValue ?? "tag"),
            tint: entry.isTransfer ? DS.Palette.textSecondary : (category?.color.color ?? DS.Palette.textPrimary),
            title: store.title(for: entry, bothSides: showsBothSides),
            details: [
                entry.displayNote, showsBothSides ? "" : account?.name ?? "Deleted account",
                dayTitle(entry.date),
            ],
            amount: entry.reimbursesID == nil ? store.signedAmount(entry) : entry.amount,
            currencyCode: store.currencyCode(forAccountID: entry.accountID),
            neutralAmount: showsBothSides || entry.reimbursesID != nil
        )
        .contentShape(Rectangle())
        .onTapGesture {
            router.sheet = entry.isTransfer ? .editTransfer(entry) : .editEntry(entry)
        }
        .help("Click to edit")
    }
}
