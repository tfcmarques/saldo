import Foundation
import SaldoUI
import SwiftUI

struct DashboardView: View {
    enum TimeRange: String, CaseIterable, Identifiable {
        case all = "All time"
        case lastYear = "Last year"
        case last30Days = "Last 30 days"
        case last7Days = "Last 7 days"
        case lastDay = "Today"

        var id: String { rawValue }
    }

    enum HistoryGrouping: String, CaseIterable, Identifiable {
        case netWorth = "Net worth"
        case accounts = "Accounts"
        case types = "Account types"

        var id: String { rawValue }

        var symbol: String {
            switch self {
            case .netWorth: "chart.line.uptrend.xyaxis"
            case .accounts: "building.columns"
            case .types: "square.stack"
            }
        }
    }

    let store: LedgerStore
    @Environment(AppRouter.self) private var router
    @State private var timeRange = Self.storedTimeRange()
    /// Not saved: the Dashboard always opens on net worth.
    @State private var historyGrouping = HistoryGrouping.netWorth
    @State private var hiddenSeriesIDs = Self.storedHiddenSeries()
    @State private var contentWidth: CGFloat = 1000

    private var rangeStart: Date? {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        switch timeRange {
        case .all: return nil
        case .lastYear: return calendar.date(byAdding: .year, value: -1, to: today)
        case .last30Days: return calendar.date(byAdding: .day, value: -29, to: today)
        case .last7Days: return calendar.date(byAdding: .day, value: -6, to: today)
        case .lastDay: return today
        }
    }

    /// Closed accounts stay in the totals but never get a line of their own.
    private var chartedAccounts: [Account] { store.accounts.filter { !$0.isClosed } }

    private static let netWorthSeriesID = "net-worth"

    private var debtTotals: (owed: Double, receivable: Double) {
        let owed = store.debts
            .filter { $0.direction == .iOwe }
            .reduce(0) { $0 + store.baseRemaining(for: $1) }
        let receivable = store.debts
            .filter { $0.direction == .owedToMe }
            .reduce(0) { $0 + store.baseRemaining(for: $1) }
        return (owed, receivable + store.waitingReimbursementTotal)
    }

    private var excludedCaption: String? {
        let names = store.accounts.filter { !$0.countsInNetWorth }.map(\.name)
        guard !names.isEmpty else { return nil }
        return "Excludes \(names.joined(separator: ", "))"
    }

    var body: some View {
        Group {
            if store.accounts.isEmpty {
                EmptyState(
                    title: "Add your first account", systemImage: "building.columns",
                    message: "Your balances and account history will appear here"
                ) {
                    Button("Add account", systemImage: "plus") { router.sheet = .newAccount }
                        .buttonStyle(.pill(.primary))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                PageScroll {
                    VStack(alignment: .leading, spacing: DS.Space.l) {
                        if !store.currenciesMissingRate.isEmpty { missingRateNotice }
                        topRow
                        if !store.openAccounts.isEmpty { accountCards }
                        if isWideLayout {
                            pair(height: 348) {
                                CashFlowCard(store: store)
                                CategorySpendingCard(
                                    store: store, isWide: (contentWidth - DS.Space.l * 2) / 3 >= 440)
                                RecentActivityCard(store: store)
                            }
                        } else {
                            pair(height: 320) {
                                CashFlowCard(store: store)
                                CategorySpendingCard(store: store, isWide: contentWidth >= 1000)
                            }
                            pair(height: 348) {
                                DailySpendingCard(store: store)
                                RecentActivityCard(store: store)
                            }
                        }
                    }
                    .padding([.horizontal, .bottom], DS.Space.xl)
                    .padding(.top, DS.Space.xs)
                    .onGeometryChange(for: CGFloat.self) { $0.size.width - DS.Space.xl * 2 } action: {
                        contentWidth = $0
                    }
                    .onAppear(perform: fitTimeRangeToHistory)
                }
            }
        }
        .pageBackground()
        .navigationTitle("Dashboard")
        .safeAreaInset(edge: .top, spacing: 0) {
            PageHeader(title: greeting) {
                Button("Update value", systemImage: "plusminus") {
                    router.sheet = .reconcileAccount(store.openAccounts.first)
                }
                .buttonStyle(.pill(.secondary))
                .disabled(store.openAccounts.isEmpty)
                .help("Set an account to the balance it has right now")
                Button("Transfer", systemImage: "arrow.left.arrow.right") {
                    router.sheet = .newTransfer
                }
                .buttonStyle(.pill(.secondary))
                .disabled(store.openAccounts.count < 2)
                .help("Move money between two accounts (⇧⌘N)")
                Button("New entry", systemImage: "plus") { router.sheet = .newEntry(.expense) }
                    .buttonStyle(.pill(.primary))
                    .disabled(store.openAccounts.isEmpty)
                    .help("Record income or an expense (⌘N)")
            }
            .pageBackground()
        }
        .onChange(of: timeRange) { _, range in
            TestDataMode.defaults.set(range.rawValue, forKey: Self.timeRangeKey)
        }
        .onChange(of: hiddenSeriesIDs) { _, hidden in
            TestDataMode.defaults.set(Array(hidden), forKey: Self.hiddenSeriesKey)
        }
    }

    private var greeting: String {
        let name = store.settings.ownerFirstName
        return name.isEmpty ? "Welcome back" : "Welcome back, \(name)"
    }

    private var missingRateNotice: some View {
        Notice(
            text:
                "Set an exchange rate for \(store.currenciesMissingRate.joined(separator: ", ")) in Settings so totals are accurate",
            systemImage: "exclamationmark.triangle"
        ) { router.selection = .settings }
        .help("Open Settings to set the rate")
    }

    /// Room for net worth across half the width with spending by day and the key figures in a
    /// quarter each, and for three cards in the row under the accounts.
    private var isWideLayout: Bool { contentWidth >= 1100 }

    /// Net worth with its history, and the figures for today beside it. They go under it when the
    /// window is narrow.
    @ViewBuilder
    private var topRow: some View {
        if isWideLayout {
            let quarter = (contentWidth - DS.Space.l * 2) / 4
            HStack(alignment: .top, spacing: DS.Space.l) {
                netWorthCard.frame(width: quarter * 2)
                DailySpendingCard(store: store, isCompact: true).frame(width: quarter)
                keyFigures(inColumn: true).frame(width: quarter)
            }
            .frame(height: 440)
        } else {
            let isWide = contentWidth >= 820
            let layout =
                isWide
                ? AnyLayout(HStackLayout(alignment: .top, spacing: DS.Space.l))
                : AnyLayout(VStackLayout(spacing: DS.Space.l))
            layout {
                netWorthCard.frame(height: 440)
                keyFigures(inColumn: isWide)
                    .frame(width: isWide ? 296 : nil, height: isWide ? 440 : nil)
            }
        }
    }

    private var netWorthCard: NetWorthCard {
        NetWorthCard(
            store: store, series: historySeries, points: historyPoints,
            change: store.netWorth - store.netWorth(before: rangeStart ?? .distantPast),
            excluded: excludedCaption, grouping: $historyGrouping, timeRange: $timeRange,
            hiddenSeriesIDs: $hiddenSeriesIDs
        )
    }

    /// Cards side by side with equal widths, or one above the other when the window is narrow.
    private func pair(height: CGFloat, @ViewBuilder cards: () -> some View) -> some View {
        let layout =
            contentWidth >= 760
            ? AnyLayout(HStackLayout(alignment: .top, spacing: DS.Space.l))
            : AnyLayout(VStackLayout(spacing: DS.Space.l))
        return layout {
            Group(content: cards)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                // Clip to the card's own shape so overflowing rows never square off its corners.
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous))
        }
    }

    private func keyFigures(inColumn: Bool) -> some View {
        let code = store.settings.currencyCode
        let debts = debtTotals
        let layout =
            inColumn
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .top, spacing: DS.Space.m))
        let gap = inColumn ? AnyView(Divider().frame(maxHeight: .infinity)) : AnyView(Divider())
        return layout {
            KeyFigure("Available cash", amount: store.availableCash, currencyCode: code) {
                Text("Cash and checking")
                if store.scheduledTotal > 0 {
                    Text("\(store.scheduledTotal.formatted(.currency(code: code))) set aside")
                }
                if store.scheduledRefundTotal > 0 {
                    Text("\(store.scheduledRefundTotal.formatted(.currency(code: code))) coming back")
                        .foregroundStyle(DS.Palette.success)
                }
            }
            if !store.bills.isEmpty {
                gap
                Button {
                    router.selection = .bills
                } label: {
                    leftThisMonth(code: code).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Open bills")
            }
            if debts.owed > 0.004 {
                gap
                KeyFigure("Still to pay", amount: debts.owed, currencyCode: code) {
                    Text("Debts you owe")
                }
            }
            if debts.receivable > 0.004 {
                gap
                KeyFigure("Owed to you", amount: debts.receivable, currencyCode: code) {
                    Text("Money to collect")
                }
            }
            if inColumn { Spacer(minLength: 0) }
        }
        .fixedSize(horizontal: false, vertical: !inColumn)
        .surface(fillHeight: inColumn)
    }

    private func leftThisMonth(code: String) -> some View {
        let left = store.leftThisMonth
        let due = store.billsStillDueTotal
        let total = store.bills.reduce(0) { $0 + $1.amount }
        return KeyFigure(
            "Left this month", amount: left, currencyCode: code,
            tint: left < 0 ? DS.Palette.danger : DS.Palette.textPrimary
        ) {
            Text(
                due > 0.004
                    ? "After \(due.formatted(.currency(code: code))) of bills still due"
                    : "Every bill is handled")
            ProgressBar(value: total - due, total: total, tint: DS.Palette.accent)
                .padding(.top, DS.Space.xxs)
        }
    }

    private var accountCards: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: DS.Space.s) {
                ForEach(store.openAccounts) { account in
                    DashboardAccountCard(
                        account: account,
                        balance: store.balance(for: account),
                        currencyCode: store.currencyCode(for: account)
                    )
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        // Cards are 128 pt tall; keep the row from stretching when the page lays out flat.
        .frame(height: 128)
        .accessibilityLabel("Accounts")
    }

    private var historySeries: [HistoryChart.Series] {
        switch historyGrouping {
        case .netWorth:
            [.init(id: Self.netWorthSeriesID, title: "Net worth", color: DS.Palette.textPrimary)]
        case .accounts:
            chartedAccounts.map {
                .init(id: $0.id.uuidString, title: $0.name, color: $0.color.color)
            }
        case .types:
            AccountType.allCases
                .filter { type in chartedAccounts.contains { $0.type == type } }
                .map { .init(id: $0.rawValue, title: $0.rawValue, color: $0.chartColor) }
        }
    }

    private var historyPoints: [HistoryChart.Point] {
        historySeries.filter { !hiddenSeriesIDs.contains($0.id) }.flatMap { series in
            let history =
                switch historyGrouping {
                case .netWorth: store.netWorthHistory(since: rangeStart)
                case .accounts:
                    store.balanceHistory(
                        of: chartedAccounts.filter { $0.id.uuidString == series.id },
                        since: rangeStart)
                case .types:
                    store.balanceHistory(
                        of: chartedAccounts.filter { $0.type.rawValue == series.id },
                        since: rangeStart)
                }
            return history.map {
                HistoryChart.Point(seriesID: series.id, date: $0.date, value: $0.balance)
            }
        }
    }

    private static let hiddenSeriesKey = "dashboard.hiddenHistorySeries"
    private static let timeRangeKey = "dashboard.historyTimeRange"

    private static func storedHiddenSeries() -> Set<String> {
        Set(TestDataMode.defaults.stringArray(forKey: hiddenSeriesKey) ?? [])
    }

    private static func storedTimeRange() -> TimeRange {
        let stored = TestDataMode.defaults.string(forKey: timeRangeKey) ?? ""
        // "Last day" is the old name of Today.
        return TimeRange(rawValue: stored == "Last day" ? TimeRange.lastDay.rawValue : stored)
            ?? .lastYear
    }

    /// Until the user picks a range, the shortest one that shows all the history there is.
    private func fitTimeRangeToHistory() {
        guard TestDataMode.defaults.string(forKey: Self.timeRangeKey) == nil,
            let oldest = store.entries.map(\.date).min(),
            let days = Calendar.current.dateComponents([.day], from: oldest, to: .now).day
        else { return }
        if days < 365 { timeRange = days < 7 ? .last7Days : days < 30 ? .last30Days : .all }
    }
}

private struct DashboardAccountCard: View {
    let account: Account
    let balance: Double
    let currencyCode: String
    @Environment(AppRouter.self) private var router

    var body: some View {
        Button {
            router.openLedger(LedgerFilter(accountID: account.id))
        } label: {
            card
        }
        .buttonStyle(.plain)
        .help("Show \(account.name) in the Ledger")
        .contextMenu {
            Button("Update value", systemImage: "plusminus") {
                router.sheet = .reconcileAccount(account)
            }
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            IconTile(systemName: account.icon.rawValue, tint: account.color.color, size: 32)
            Spacer(minLength: 0)
            Text(account.name)
                .font(DS.Typeface.caption)
                .foregroundStyle(DS.Palette.textSecondary)
                .lineLimit(1)
            Text(balance, format: .currency(code: currencyCode))
                .font(DS.Typeface.title3)
                .monospacedDigit()
                .foregroundStyle(balance < 0 ? DS.Palette.danger : DS.Palette.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(DS.Space.m)
        .frame(width: 176, height: 128, alignment: .leading)
        .background(CardBackground())
    }
}
