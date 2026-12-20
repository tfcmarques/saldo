import SaldoUI
import SwiftUI

struct LedgerView: View {
    enum DateScope: String, CaseIterable, Identifiable {
        case all = "All time"
        case lastYear = "Last year"
        case last30Days = "Last 30 days"
        case last7Days = "Last 7 days"
        case lastDay = "Today"

        var id: String { rawValue }

        /// For the segments, where all five have to fit.
        var shortLabel: String {
            switch self {
            case .all: "All time"
            case .lastYear: "Year"
            case .last30Days: "30 days"
            case .last7Days: "7 days"
            case .lastDay: "Today"
            }
        }
    }

    let store: LedgerStore
    @State private var dateScope: DateScope = .last30Days
    /// Replaces the range while it is set.
    @State private var period: LedgerFilter.Period?
    @State private var accountID: UUID?
    @State private var kind: EntryKind?
    @State private var categoryName: String?
    @State private var searchText = ""
    @AppStorage("ledger.showsCategoryTotals", store: TestDataMode.defaults) private var showsCategoryTotals = false
    @Environment(AppRouter.self) private var router
    @Environment(\.undoManager) private var undoManager
    @FocusState private var isSearchFocused: Bool

    private var dateRange: ClosedRange<Date>? {
        if let period { return period.days }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let start: Date?
        switch dateScope {
        case .all:
            start = nil
        case .lastYear:
            start = calendar.date(byAdding: .year, value: -1, to: today)
        case .last30Days:
            start = calendar.date(byAdding: .day, value: -29, to: today)
        case .last7Days:
            start = calendar.date(byAdding: .day, value: -6, to: today)
        case .lastDay:
            start = today
        }
        guard let start else { return nil }
        return start...today
    }

    /// `store.entries` is already newest first, so filtering keeps the order.
    private var filteredEntries: [LedgerEntry] {
        let range = dateRange
        let spareChangeIDs = store.spareChangeTransferIDs
        return store.entries.filter { entry in
            !store.isPending(entry)
                && !hidesSpareChangeLeg(entry, ids: spareChangeIDs)
                && (range.map { $0.contains(entry.date) } ?? true)
                && (accountID == nil || entry.accountID == accountID)
                && matchesKind(entry)
                && (categoryName == nil || entry.category == categoryName)
                && matchesSearch(entry)
        }
    }

    /// Income and expenses as the Dashboard counts them, so a list adds up to the bar that opened
    /// it: no value updates, and no transfers unless one account is in view.
    private func matchesKind(_ entry: LedgerEntry) -> Bool {
        guard let kind else { return true }
        return entry.kind == kind && entry.source != .reconciliation
            && (accountID != nil || !entry.isTransfer)
    }

    /// Spare change shows on its expense. The savings side shows only when that account is filtered.
    private func hidesSpareChangeLeg(_ entry: LedgerEntry, ids: Set<UUID>) -> Bool {
        guard let transferID = entry.transferID, ids.contains(transferID) else { return false }
        return !(entry.kind == .income && entry.accountID == accountID)
    }

    private func categoryTotals(of entries: [LedgerEntry]) -> [CategoryTotal] {
        Dictionary(
            grouping: entries.filter {
                $0.kind == .expense && !$0.isTransfer && $0.source != .reconciliation
            },
            by: \.category
        )
        .map {
            CategoryTotal(
                name: $0.key,
                color: categoryColor(for: $0.key),
                amount: $0.value.reduce(0) {
                    $0 + store.toBase($1.countedAmount, accountID: $1.accountID)
                }
            )
        }
        .filter { $0.amount > 0 }
        .sorted { $0.amount > $1.amount }
    }

    private func netTotal(of entries: [LedgerEntry]) -> Double {
        entries.reduce(0) {
            $0 + store.toBase(store.signedAmount($1), accountID: $1.accountID)
        }
    }

    /// With every account and both kinds in view, a transfer is one row instead of its two sides.
    private var mergesTransfers: Bool { accountID == nil && kind == nil }

    var body: some View {
        let filtered = filteredEntries
        let paired = mergesTransfers ? store.pairedTransferIDs : []
        let shown = filtered.filter { !store.isReceivingLeg($0, paired: paired) }
        Group {
            if store.entries.isEmpty {
                EmptyState(
                    title: "Add your first entry", systemImage: "list.bullet.rectangle",
                    message: "Record an income or expense to start your ledger")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 0) {
                    // AppKit only draws a list into an offscreen image when a plain view sits beside it.
                    if TestDataMode.isSnapshotting { Color.clear.frame(height: 1) }
                    List {
                        Section {
                            totals(of: filtered, count: shown.count)
                                .listRowInsets(EdgeInsets())
                                .listRowSeparator(.hidden)
                            filters.listRowSeparator(.hidden)
                        }

                        // Out of the way while looking for something in particular.
                        if !isFiltering, searchText.isEmpty,
                            !store.scheduledEntries.isEmpty
                                || !store.waitingReimbursements().isEmpty
                        {
                            Section {
                                ScheduledPaymentsCard(store: store)
                                    .listRowInsets(EdgeInsets())
                                    .listRowSeparator(.hidden)
                            }
                        }

                        let totals = categoryTotals(of: filtered)
                        if !totals.isEmpty {
                            Section {
                                FoldHeader(
                                    title: "Spending by category", isOpen: $showsCategoryTotals,
                                    help: showsCategoryTotals
                                        ? "Hide the totals per category"
                                        : "Show what these entries add up to per category")
                                if showsCategoryTotals {
                                    BreakdownRing(
                                        parts: totals.map {
                                            .init(
                                                title: $0.name, amount: $0.amount,
                                                color: $0.color.color)
                                        }, totalTitle: "spent", columnWidth: 220
                                    ) {
                                        $0.formatted(.currency(code: store.settings.currencyCode))
                                    } pick: { part in
                                        categoryName = part.title
                                    }
                                    .padding(.vertical, DS.Space.s)
                                    .listRowSeparator(.hidden)
                                }
                            }
                        }

                        if filtered.isEmpty {
                            EmptyState(
                                title: "No matching entries",
                                systemImage: "line.3.horizontal.decrease",
                                message: "Change the filters or add an income or expense")
                                .listRowSeparator(.hidden)
                        } else {
                            ForEach(dayGroups(of: filtered), id: \.day) { group in
                                let rows = group.entries.filter {
                                    !store.isReceivingLeg($0, paired: paired)
                                }
                                Section {
                                    ForEach(rows) { entry in
                                        EntryRow(
                                            entry: entry,
                                            accountName: accountName(for: entry),
                                            categoryIcon: categoryIcon(for: entry.category),
                                            categoryColor: categoryColor(for: entry.category),
                                            showsBothSides: entry.transferID.map(paired.contains)
                                                ?? false,
                                            store: store
                                        )
                                    }
                                    .onDelete { offsets in
                                        store.deleteEntries(
                                            offsets.map { rows[$0] },
                                            undoManager: undoManager)
                                    }
                                } header: {
                                    HStack {
                                        SectionLabel(dayTitle(group.day))
                                        Spacer()
                                        // A single row already shows the day's net.
                                        if rows.count > 1 {
                                            MoneyText(
                                                amount: netTotal(of: group.entries),
                                                currencyCode: store.settings.currencyCode,
                                                font: DS.Typeface.caption, signed: true)
                                        }
                                    }
                                    .textCase(.none)
                                }
                            }
                        }
                    }
                    .environment(\.searchTerm, searchText)
                    // Lines the rows up with the page title. contentMargins has no effect on a macOS List.
                    .padding(.horizontal, DS.Space.m)
                }
            }
        }
        .pageList()
        .navigationTitle("Ledger")
        .safeAreaInset(edge: .top, spacing: 0) {
            PageHeader(title: "Ledger") {
                SearchField(prompt: "Search", text: $searchText, focus: $isSearchFocused)
                    .help("Search descriptions, categories and accounts (⌘F)")
                Menu {
                    Button("New transfer", systemImage: "arrow.left.arrow.right") {
                        router.sheet = .newTransfer
                    }
                    .disabled(store.openAccounts.count < 2)
                    Button("Schedule payment", systemImage: "calendar.badge.clock") {
                        router.sheet = .newScheduledPayment
                    }
                    .disabled(store.openAccounts.isEmpty)
                    Button("Schedule refund", systemImage: "calendar.badge.plus") {
                        router.sheet = .newScheduledRefund
                    }
                    .disabled(store.openAccounts.isEmpty)
                    Divider()
                    Button("Categories\u{2026}", systemImage: "tag") {
                        router.sheet = .categories
                    }
                } label: {
                    Label("More", systemImage: "ellipsis")
                }
                .menuStyle(.button)
                .menuIndicator(.hidden)
                .buttonStyle(.pill(.secondary))
                .fixedSize()
                .help("Transfers, scheduled items and categories")
                Button("New entry", systemImage: "plus") { router.sheet = .newEntry(.expense) }
                    .buttonStyle(.pill(.primary))
                    .disabled(store.openAccounts.isEmpty)
                    .help("Record income or an expense (⌘N)")
            }
            .pageBackground()
        }
        .onChange(of: router.searchRequest) { isSearchFocused = true }
        .onAppear {
            guard let filter = router.ledgerFilter else { return }
            apply(filter)
            router.ledgerFilter = nil
        }
    }

    private func dayGroups(of entries: [LedgerEntry]) -> [(day: Date, entries: [LedgerEntry])] {
        var groups: [(day: Date, entries: [LedgerEntry])] = []
        for entry in entries {
            let day = Calendar.current.startOfDay(for: entry.date)
            if groups.last?.day == day {
                groups[groups.count - 1].entries.append(entry)
            } else {
                groups.append((day, [entry]))
            }
        }
        return groups
    }

    /// What the rows below add up to.
    private func totals(of entries: [LedgerEntry], count: Int) -> some View {
        let code = store.settings.currencyCode
        // A transfer with both of its sides in view only moves money around.
        let sides = Dictionary(grouping: entries.compactMap(\.transferID)) { $0 }
        let amounts = entries.filter { $0.transferID.map { sides[$0]?.count != 2 } ?? true }
            .map { store.toBase(store.signedAmount($0), accountID: $0.accountID) }
        return HStack(alignment: .top, spacing: DS.Space.m) {
            KeyFigure("Net", amount: netTotal(of: entries), currencyCode: code, signed: true) {
                Text("Across \(count == 1 ? "1 entry" : "\(count) entries")")
            }
            Divider()
            KeyFigure(
                "Money in", amount: amounts.filter { $0 > 0 }.reduce(0, +), currencyCode: code
            ) { Text("Income and gains") }
            Divider()
            KeyFigure(
                "Money out", amount: amounts.filter { $0 < 0 }.reduce(0, -), currencyCode: code
            ) { Text("Expenses and losses") }
        }
        .fixedSize(horizontal: false, vertical: true)
        .surface(padding: DS.Space.l - 4)
    }

    private var isFiltering: Bool {
        period != nil || accountID != nil || kind != nil || categoryName != nil
    }

    private var filters: some View {
        FlowLayout {
            if let period {
                Button(period.title, systemImage: "xmark") { self.period = nil }
                    .buttonStyle(.pill(.primary, compact: true))
                    .help("Stop showing only \(period.title)")
            } else {
                SegmentedPicker(
                    "Range", selection: $dateScope,
                    options: DateScope.allCases.reversed().map {
                        PillOption(value: $0, label: $0.shortLabel)
                    }
                )
                .help("Show entries from this period")
            }
            SegmentedPicker(
                "Type", selection: $kind,
                options: [PillOption(value: nil, label: "Everything")]
                    + EntryKind.allCases.map { PillOption(value: Optional($0), label: $0.rawValue) }
            )
            .help("Show only income or only expenses")
            PillPicker(
                title: "Account", selection: $accountID,
                allOption: PillOption(value: nil, label: "All accounts"),
                options: store.accounts.map {
                    PillOption(
                        value: Optional($0.id),
                        label: $0.isClosed ? "\($0.name) (closed)" : $0.name,
                        systemImage: $0.icon.rawValue)
                },
                help: "Show entries from one account")
            PillPicker(
                title: "Category", selection: $categoryName,
                allOption: PillOption(value: nil, label: "All categories"),
                options: store.categories.map {
                    PillOption(
                        value: Optional($0.name), label: $0.name, systemImage: $0.icon.rawValue)
                },
                help: "Show entries in one category")
            if isFiltering {
                Button("Clear") { apply(LedgerFilter()) }
                    .buttonStyle(.pill(.tertiary, compact: true))
                    .help("Show every entry again")
            }
        }
        .padding(.vertical, DS.Space.xs)
    }

    /// Shows exactly what the filter names, and everything else unfiltered.
    private func apply(_ filter: LedgerFilter) {
        accountID = filter.accountID
        kind = filter.kind
        categoryName = filter.category
        period = filter.period
        if filter.period == nil { dateScope = filter == LedgerFilter() ? .last30Days : .all }
    }

    private func accountName(for entry: LedgerEntry) -> String {
        store.accounts.first { $0.id == entry.accountID }?.name ?? "Deleted account"
    }

    private func matchesSearch(_ entry: LedgerEntry) -> Bool {
        let needle = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return true }
        return searchFields(for: entry).contains { $0.localizedCaseInsensitiveContains(needle) }
    }

    private func searchFields(for entry: LedgerEntry) -> [String] {
        var fields = [entry.note, entry.category]
        if let name = store.accounts.first(where: { $0.id == entry.accountID })?.name {
            fields.append(name)
        }
        if let debtID = entry.debtID,
            let name = store.debts.first(where: { $0.id == debtID })?.name
        {
            fields.append(name)
        }
        if entry.isTransfer, let legs = store.transferLegs(of: entry) {
            let otherID = (entry.kind == .expense ? legs.destination : legs.source).accountID
            if let name = store.accounts.first(where: { $0.id == otherID })?.name {
                fields.append(name)
            }
        }
        return fields
    }

    private func categoryIcon(for name: String) -> CategoryIcon {
        store.categories.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }?.icon
            ?? .tag
    }

    private func categoryColor(for name: String) -> CategoryColor {
        store.categories.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }?.color
            ?? .blue
    }
}

private struct CategoryTotal: Identifiable {
    let name: String
    let color: CategoryColor
    let amount: Double
    var id: String { name }
}

private struct EntryRow: View {
    let entry: LedgerEntry
    let accountName: String
    let categoryIcon: CategoryIcon
    let categoryColor: CategoryColor
    /// A transfer standing for both of its sides: names both accounts, amount without a sign.
    var showsBothSides = false
    let store: LedgerStore
    @Environment(AppRouter.self) private var router
    @Environment(\.undoManager) private var undoManager
    @State private var isHovered = false

    private var details: [String] {
        var parts = showsBothSides ? [entry.displayNote] : [entry.displayNote, accountName]
        if entry.splitAmount > 0 { parts.append("Paid \(formatted(entry.amount))") }
        if entry.source == .interest || entry.source == .recurring { parts.append("Automatic") }
        return parts
    }

    /// Amount this expense rounded up into savings, and the account that received it.
    private var spareChangeSaved: (amount: String, accountName: String)? {
        guard let id = entry.spareChangeTransferID,
            let leg = store.entries.first(where: { $0.transferID == id && $0.kind == .income }),
            let account = store.accounts.first(where: { $0.id == leg.accountID })
        else { return nil }
        return (leg.amount.formatted(.currency(code: store.currencyCode(for: account))), account.name)
    }

    private func formatted(_ amount: Double) -> String {
        amount.formatted(.currency(code: store.currencyCode(forAccountID: entry.accountID)))
    }

    private var statusBadge: StatusBadge? {
        if store.isPending(entry) {
            return StatusBadge(text: "Scheduled", systemImage: "clock", tone: .warning)
        }
        guard store.isWaitingForReimbursement(entry) else { return nil }
        return StatusBadge(
            text: "\(formatted(entry.splitAmount)) to come back", systemImage: "clock",
            tone: .warning)
    }

    private var isReimbursement: Bool { entry.reimbursesID != nil }

    private var canEdit: Bool { !entry.isTransfer || store.transferLegs(of: entry) != nil }

    var body: some View {
        TransactionRow(
            symbol: entry.isTransfer ? "arrow.left.arrow.right" : categoryIcon.rawValue,
            tint: entry.isTransfer ? DS.Palette.textSecondary : categoryColor.color,
            title: store.title(for: entry, bothSides: showsBothSides),
            details: details,
            amount: isReimbursement ? entry.amount : store.signedAmount(entry),
            currencyCode: store.currencyCode(forAccountID: entry.accountID),
            badge: statusBadge,
            accessoryBadge: spareChangeSaved.map {
                StatusBadge(text: "\($0.amount) saved", systemImage: "centsign.circle", tone: .success)
            },
            neutralAmount: showsBothSides || isReimbursement)
        .background(
            DS.Palette.textPrimary.opacity(isHovered && canEdit ? 0.04 : 0),
            in: RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous)
                .inset(by: -DS.Space.xxs))
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .help(
            spareChangeSaved.map {
                "Spare change of \($0.amount) saved in \($0.accountName). Click to edit."
            } ?? (canEdit ? "Click to edit" : ""))
        .onTapGesture { if canEdit { edit() } }
        .accessibilityAction(named: "Edit entry") { if canEdit { edit() } }
        .contextMenu {
            Button("Edit entry", systemImage: "pencil") { edit() }
                .disabled(!canEdit)
            if store.isPending(entry) {
                Button(
                    entry.kind == .income ? "Mark as received" : "Mark as paid",
                    systemImage: "checkmark.circle"
                ) {
                    store.markScheduledPaid(entry)
                }
            }
            if store.isWaitingForReimbursement(entry) {
                Button("Mark as received", systemImage: "checkmark.circle") {
                    store.markReimbursed(entry)
                }
            }
            Button(
                entry.isTransfer ? "Delete transfer" : "Delete entry", systemImage: "trash",
                role: .destructive
            ) {
                store.deleteEntry(entry, undoManager: undoManager)
            }
        }
    }

    private func edit() {
        router.sheet = entry.isTransfer ? .editTransfer(entry) : .editEntry(entry)
    }
}

struct AccountsView: View {
    let store: LedgerStore
    @Environment(AppRouter.self) private var router
    @State private var accountsPendingDeletion: [Account] = []
    @State private var accountPendingClose: Account?
    @State private var debtPendingDeletion: Debt?

    private var closedAccounts: [Account] { store.accounts.filter(\.isClosed) }

    /// Type and currency, plus what a foreign balance is worth in the main currency.
    private func accountDetails(_ account: Account) -> [String] {
        var parts = [account.type.rawValue, account.currencyCode]
        let code = store.currencyCode(for: account)
        if code != store.settings.currencyCode {
            parts.append(
                store.currenciesMissingRate.contains(code)
                    ? "Rate needed"
                    : store.baseBalance(for: account)
                        .formatted(.currency(code: store.settings.currencyCode)))
        }
        return parts
    }

    @State private var showsClosedAccounts = false

    /// Everything in open accounts, and what kinds of account it sits in.
    private var summary: some View {
        let code = store.settings.currencyCode
        let count = store.openAccounts.count
        let parts = AccountType.allCases.compactMap { type -> BreakdownRing.Part? in
            let total = store.openAccounts.filter { $0.type == type }
                .reduce(0) { $0 + store.baseBalance(for: $1) }
            // A ring has no room for less than nothing.
            return total > 0 ? .init(title: type.rawValue, amount: total, color: type.chartColor) : nil
        }
        let figure = KeyFigure(
            "In open accounts",
            amount: store.openAccounts.reduce(0) { $0 + store.baseBalance(for: $1) },
            currencyCode: code
        ) {
            Text(count == 1 ? "1 account" : "\(count) accounts")
            if !closedAccounts.isEmpty { Text("\(closedAccounts.count) closed") }
        }
        .fixedSize()
        let figures = HStack(alignment: .top, spacing: DS.Space.l) {
            figure
            Divider()
            monthChange
            if let largest { Divider(); largest }
        }
        .fixedSize(horizontal: false, vertical: true)
        return ViewThatFits(in: .horizontal) {
            if parts.count > 1 {
                HStack(spacing: DS.Space.xl) {
                    figures
                    BreakdownRing(parts: parts, totalTitle: "total") {
                        $0.formatted(.currency(code: code).precision(.fractionLength(0)))
                    }
                    .frame(width: 360)
                }
            }
            // No room for the ring in a narrow window.
            figures
        }
        .surface()
    }

    private var sparklineStart: Date {
        Calendar.current.date(byAdding: .day, value: -90, to: store.startOfDay(.now)) ?? .now
    }

    /// How much the open accounts moved in 30 days.
    private var monthChange: some View {
        let start = Calendar.current.date(byAdding: .day, value: -30, to: store.startOfDay(.now))
        let history = store.balanceHistory(of: store.openAccounts, since: start)
        let change = (history.last?.balance ?? 0) - (history.first?.balance ?? 0)
        let before = history.first?.balance ?? 0
        return KeyFigure(
            "Last 30 days", amount: change, currencyCode: store.settings.currencyCode,
            signed: true
        ) {
            if before > 0 {
                let share = (change / before).magnitude
                Text("\(change >= 0 ? "Up" : "Down") \(share.formatted(.percent.precision(.fractionLength(1))))")
            }
        }
    }

    /// The account holding the most, and its share. Nil with one account, where it says nothing.
    private var largest: KeyFigure<Text>? {
        let total = store.openAccounts.reduce(0) { $0 + store.baseBalance(for: $1) }
        guard store.openAccounts.count > 1, total > 0,
            let account = store.openAccounts.max(by: {
                store.baseBalance(for: $0) < store.baseBalance(for: $1)
            })
        else { return nil }
        let amount = store.baseBalance(for: account)
        let share = (amount / total).formatted(.percent.precision(.fractionLength(0)))
        return KeyFigure("Largest", amount: amount, currencyCode: store.settings.currencyCode) {
            Text("\(account.name) holds \(share)")
        }
    }

    private var deletionMessage: String {
        let ids = Set(accountsPendingDeletion.map(\.id))
        let count = store.entries.filter { ids.contains($0.accountID) }.count
        return
            "This also deletes \(count) \(count == 1 ? "entry" : "entries"). Transfers to or from other accounts keep their other side. This cannot be undone."
    }

    var body: some View {
        Group {
            if store.accounts.isEmpty {
                EmptyState(
                    title: "No accounts yet", systemImage: "building.columns",
                    message: "Add a bank, cash, savings, or investment account")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    if !store.openAccounts.isEmpty {
                        Section {
                            // Rows, not a section header: a List draws its first header's line
                            // past the rows on both sides.
                            summary
                                .listRowInsets(EdgeInsets())
                                .listRowSeparator(.hidden)
                            SectionLabel(closedAccounts.isEmpty ? "Accounts" : "Open")
                                .padding(.top, DS.Space.m)
                            openAccountRows
                        }
                    }
                    if !store.debts.isEmpty {
                        Section("Debts") { debtRows }
                    }
                    if !closedAccounts.isEmpty {
                        // Section(isExpanded:) only collapses in a sidebar list on macOS.
                        Section {
                            if showsClosedAccounts { closedAccountRows }
                        } header: {
                            FoldHeader(
                                title: "Closed (\(closedAccounts.count))",
                                isOpen: $showsClosedAccounts,
                                help: showsClosedAccounts
                                    ? "Hide closed accounts" : "Show closed accounts")
                                .textCase(.none)
                        }
                    }
                }
                // Lines the rows up with the page title. contentMargins has no effect on a macOS List.
                    .padding(.horizontal, DS.Space.m)
            }
        }
        .pageList()
        .navigationTitle("Accounts")
        .safeAreaInset(edge: .top, spacing: 0) {
            PageHeader(title: "Accounts") {
                Button("Update value", systemImage: "plusminus") {
                    router.sheet = .reconcileAccount(store.openAccounts.first)
                }
                .buttonStyle(.pill(.secondary))
                .disabled(store.openAccounts.isEmpty)
                .help("Set an account to the balance it has right now")
                Button("Add debt", systemImage: "creditcard") { router.sheet = .newDebt }
                    .buttonStyle(.pill(.secondary))
                    .help("Track money you owe, or money someone owes you")
                Button("Add account", systemImage: "plus") { router.sheet = .newAccount }
                    .buttonStyle(.pill(.primary))
                    .help("Add a bank, cash, savings, or investment account")
            }
                .pageBackground()
        }
        .confirmationDialog(
            debtPendingDeletion.map { "Delete \($0.name)?" } ?? "Delete this debt?",
            isPresented: Binding(
                get: { debtPendingDeletion != nil },
                set: { if !$0 { debtPendingDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let debtPendingDeletion { store.deleteDebt(debtPendingDeletion) }
                debtPendingDeletion = nil
            }
            Button("Cancel", role: .cancel) { debtPendingDeletion = nil }
        } message: {
            Text(debtPendingDeletion.map { debtDeletionMessage($0, store: store) } ?? "")
        }
        .confirmationDialog(
            accountsPendingDeletion.count == 1
                ? "Delete \(accountsPendingDeletion[0].name)?" : "Delete these accounts?",
            isPresented: Binding(
                get: { !accountsPendingDeletion.isEmpty },
                set: { if !$0 { accountsPendingDeletion = [] } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                accountsPendingDeletion.forEach { store.deleteAccount($0) }
                accountsPendingDeletion = []
            }
            Button("Cancel", role: .cancel) { accountsPendingDeletion = [] }
        } message: {
            Text(deletionMessage)
        }
        .alert(
            "Close \(accountPendingClose?.name ?? "this account")?",
            isPresented: Binding(
                get: { accountPendingClose != nil },
                set: { if !$0 { accountPendingClose = nil } }
            )
        ) {
            Button("Close") {
                if let accountPendingClose {
                    store.setAccountClosed(accountPendingClose, true)
                }
                accountPendingClose = nil
            }
            Button("Cancel", role: .cancel) { accountPendingClose = nil }
        } message: {
            Text(
                "Entries stay. It leaves pickers for new entries and transfers. Its balance still counts. You can reopen it."
            )
        }
    }

    private var debtRows: some View {
        ForEach(store.debts) { debt in
            Button {
                router.sheet = .debtDetail(debt.id)
            } label: {
                DebtRow(store: store, debt: debt)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Show payments and details for \(debt.name)")
            .contextMenu {
                Button(
                    debt.direction == .iOwe ? "Record payment" : "Record payment received",
                    systemImage: "checkmark.circle"
                ) { router.sheet = .payDebt(debt) }
                Button("Edit", systemImage: "pencil") { router.sheet = .editDebt(debt) }
                Button("Delete", systemImage: "trash", role: .destructive) {
                    debtPendingDeletion = debt
                }
            }
        }
        .onMove(perform: store.moveDebts)
    }

    private var openAccountRows: some View {
        ForEach(store.openAccounts) { account in
            accountRow(account)
        }
        .onMove(perform: store.moveAccounts)
        .onDelete { offsets in
            accountsPendingDeletion = offsets.map { store.openAccounts[$0] }
        }
    }

    private var closedAccountRows: some View {
        ForEach(closedAccounts) { account in
            accountRow(account)
        }
        .onDelete { offsets in
            accountsPendingDeletion = offsets.map { closedAccounts[$0] }
        }
    }

    private func accountRow(_ account: Account) -> some View {
        HStack(spacing: 12) {
            if !account.isClosed {
                Image(systemName: "line.3.horizontal")
                    .foregroundStyle(DS.Palette.textMuted)
                    .help("Drag to reorder")
            }
            IconTile(systemName: account.icon.rawValue, tint: account.color.color)
            VStack(alignment: .leading, spacing: 2) {
                Text(account.name)
                    .font(DS.Typeface.bodyStrong)
                    .foregroundStyle(DS.Palette.textPrimary)
                DetailLine(accountDetails(account))
            }
            Spacer()
            Sparkline(
                points: store.balanceHistory(of: account, since: sparklineStart)
                    .map { CGPoint(x: $0.date.timeIntervalSince1970, y: $0.balance) },
                tint: account.color.color
            )
            .frame(width: 120, height: 22)
            .help("The last 90 days")
            MoneyText(
                amount: store.balance(for: account),
                currencyCode: store.currencyCode(for: account)
            )
            .frame(minWidth: 110, alignment: .trailing)
            Button {
                router.sheet = .reconcileAccount(account)
            } label: {
                Image(systemName: "plusminus")
            }
            .buttonStyle(.icon)
            .help("Update \(account.name) to its current value")
            Button {
                router.sheet = .editAccount(account)
            } label: {
                Image(systemName: "pencil")
            }
            .buttonStyle(.icon)
            .help("Edit \(account.name)")
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture { router.openLedger(LedgerFilter(accountID: account.id)) }
        .accessibilityAction(named: "Show in the Ledger") {
            router.openLedger(LedgerFilter(accountID: account.id))
        }
        .contextMenu {
            Button("Show in the Ledger", systemImage: "list.bullet.rectangle") {
                router.openLedger(LedgerFilter(accountID: account.id))
            }
            Button("Update value", systemImage: "plusminus") {
                router.sheet = .reconcileAccount(account)
            }
            if account.isClosed {
                Button("Reopen account", systemImage: "arrow.uturn.backward") {
                    store.setAccountClosed(account, false)
                }
            } else {
                Button("Close account", systemImage: "archivebox") {
                    accountPendingClose = account
                }
            }
            Button("Delete account", systemImage: "trash", role: .destructive) {
                accountsPendingDeletion = [account]
            }
        }
    }
}

struct AddEntrySheet: View {
    let store: LedgerStore
    let entry: LedgerEntry?
    @Environment(\.dismiss) private var dismiss
    @State private var kind: EntryKind
    @State private var category: String
    @State private var note: String
    @State private var amount: Double
    @State private var isAmountValid = true
    @State private var date: Date
    @State private var accountID: UUID?
    @State private var spareChangeEnabled = false
    @State private var spareChangeAccountID: UUID?
    @State private var isAddingCategory = false
    @State private var categoriesBeforeAdding: Set<String> = []
    @State private var confirmsDiscard = false
    /// Bumped by "Add another" to rebuild the amount field empty and focused.
    @State private var formRound = 0
    @State private var countsInAvailable: Bool
    @State private var isSplit: Bool
    @State private var splitAmount: Double
    @State private var isSplitValid = true
    /// How many share the bill. Changing it shares the amount evenly.
    @State private var people = 2

    /// Picker value that opens the New category sheet instead of selecting a category.
    private static let newCategoryTag = "\u{0}new"

    init(
        store: LedgerStore, entry: LedgerEntry? = nil, initialKind: EntryKind = .expense,
        schedulePayment: Bool = false
    ) {
        self.store = store
        self.entry = entry
        _kind = State(initialValue: entry?.kind ?? initialKind)
        _category = State(initialValue: entry?.category ?? "")
        _note = State(initialValue: entry?.note ?? "")
        _amount = State(initialValue: entry?.amount ?? 0)
        let initialDate =
            entry?.date
            ?? (schedulePayment
                ? Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date() : Date())
        _date = State(initialValue: initialDate)
        _accountID = State(initialValue: entry?.accountID)
        let existingSpareChange = entry.flatMap { store.spareChangeLegs(for: $0) }
        // New expenses round up automatically when Settings names an open savings account.
        let defaultAccountID = store.settings.spareChangeAccountID.flatMap { id in
            store.openAccounts.contains { $0.id == id && $0.type == .savings } ? id : nil
        }
        _spareChangeEnabled = State(
            initialValue: entry == nil ? defaultAccountID != nil : existingSpareChange != nil)
        _spareChangeAccountID = State(
            initialValue: existingSpareChange?.destination.accountID ?? defaultAccountID)
        _countsInAvailable = State(initialValue: entry?.countsInAvailable ?? true)
        _isSplit = State(initialValue: (entry?.splitAmount ?? 0) > 0)
        _splitAmount = State(initialValue: entry?.splitAmount ?? 0)
    }

    /// A split whose money already came back; its reimbursement now sets the split.
    private var isReimbursed: Bool {
        entry.map { store.reimbursement(for: $0) != nil } ?? false
    }

    private func isEven(_ split: Double, of amount: Double) -> Bool {
        abs(split - others(of: amount, people: people)) < 0.005
    }

    private var splitIsReady: Bool {
        kind != .expense || !isSplit || (isSplitValid && splitAmount > 0 && splitAmount <= amount)
    }

    /// What everyone but you pays when the amount is shared evenly.
    private func others(of amount: Double, people: Int) -> Double {
        let share = AmountExpression.rounded(amount / Double(people), fractionDigits: 2)
        return AmountExpression.rounded(amount - share, fractionDigits: 2)
    }

    private var amountCurrency: String {
        accountID.map(store.currencyCode(forAccountID:)) ?? store.settings.currencyCode
    }

    /// The four categories used most for this kind of entry, one click away.
    private var usualCategories: [String] {
        var counts: [String: Int] = [:]
        for entry in store.entries
        where entry.kind == kind && !entry.isTransfer && entry.source == .manual
            && entry.debtID == nil && entry.reimbursesID == nil {
            counts[entry.category, default: 0] += 1
        }
        let known = Set(store.categories.map(\.name))
        return counts.filter { known.contains($0.key) }
            .sorted { $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }
            .prefix(4).map(\.key)
    }

    private var savingsAccounts: [Account] {
        store.includingSelection(
            spareChangeAccountID,
            in: store.openAccounts.filter { $0.type == .savings && $0.id != accountID })
    }

    private var spareChangeMultiplier: Int { store.spareChangeMultiplier(for: entry) }

    private var spareChange: Double {
        store.spareChange(for: amount, multiplier: spareChangeMultiplier)
    }

    private var showsSpareChange: Bool { kind == .expense }

    private var isFutureDate: Bool {
        store.startOfDay(date) > store.startOfDay(.now)
    }

    private var schedulesPayment: Bool { kind == .expense && isFutureDate }

    private var schedulesRefund: Bool { kind == .income && isFutureDate }

    private var spareChangeIsReady: Bool {
        !spareChangeEnabled || spareChange == 0 || spareChangeAccountID != nil
    }

    var body: some View {
        Form {
            FormRow("Type") {
                SegmentedPicker(
                    "Type", selection: $kind,
                    options: EntryKind.allCases.map { PillOption(value: $0, label: $0.rawValue) })
            }
            .disabled(isReimbursed || entry?.reimbursesID != nil)
            AmountField(
                "Amount (\(amountCurrency))", value: $amount, currencyCode: amountCurrency,
                isValid: $isAmountValid, focusesOnAppear: true, isProminent: true
            )
            .id(formRound)
            Picker("Account", selection: $accountID) {
                Text("Choose an account").tag(UUID?.none)
                ForEach(store.includingSelection(accountID, in: store.accountsByUsage)) { account in
                    Label(account.name, systemImage: Symbol.outline(account.icon.rawValue)).tag(Optional(account.id))
                }
            }
            Picker("Category", selection: $category) {
                Text("Choose a category").tag("")
                ForEach(store.categories) { storedCategory in
                    Label(storedCategory.name, systemImage: Symbol.outline(storedCategory.icon.rawValue))
                        .tag(storedCategory.name)
                }
                Divider()
                Label("New category\u{2026}", systemImage: "plus").tag(Self.newCategoryTag)
            }
            if usualCategories.count > 1 {
                ChipGroup(
                    chips: usualCategories.map { .init(value: $0, title: $0) },
                    selection: Binding(
                        get: { [category] },
                        set: { if let name = $0.first { category = name } }),
                    allowsSeveral: false
                )
                .help("The categories you use most")
            }
            TextField("Description", text: $note, prompt: Text("Optional"))
            if showsSpareChange {
                spareChangeSection
                if entry?.debtID == nil { splitSection }
            }
            FormRow("Date") { DayPicker(title: "Date", date: $date) }
            if schedulesPayment {
                Toggle("Count in available cash", isOn: $countsInAvailable)
                    .toggleStyle(.ink)
                Text(
                    countsInAvailable
                        ? "Scheduled for \(store.formattedDate(date)). This amount is set aside now and posts on that date."
                        : "Scheduled for \(store.formattedDate(date)). Available cash stays the same until it posts."
                )
                .formHint()
            }
            if schedulesRefund {
                Text(
                    "Scheduled for \(store.formattedDate(date)). Counted in your balance now. It posts on that date."
                )
                .formHint()
            }
        }
        .formStyle(.grouped)
        .pageList()
        .frame(width: 440)
        .navigationTitle(sheetTitle)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", action: cancel)
                    .buttonStyle(.pill(.secondary))
            }
            if entry == nil {
                ToolbarItem {
                    Button("Add another", action: addAnother)
                        .disabled(!canSave)
                        .buttonStyle(.pill(.secondary))
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(confirmTitle) {
                    save()
                    dismiss()
                }
                .disabled(!canSave)
                .buttonStyle(.pill(.primary))
            }
        }
        // Escape and ⌘Return are handled here: with a field focused, the sheet's own Escape
        // skips the Cancel button, and a shortcut on a toolbar button does not fire.
        .interactiveDismissDisabled(hasUnsavedInput)
        .onExitCommand(perform: cancel)
        .onKeyPress(.return, phases: .down) { press in
            guard press.modifiers.contains(.command), entry == nil, canSave else { return .ignored }
            addAnother()
            return .handled
        }
        .confirmationDialog(
            entry == nil ? "Discard this entry?" : "Discard your changes?",
            isPresented: $confirmsDiscard, titleVisibility: .visible
        ) {
            Button("Discard", role: .destructive) { dismiss() }
            Button("Keep editing", role: .cancel) {}
        }
        .onAppear {
            if entry == nil {
                accountID = store.accountsByUsage.first?.id
                category = lastUsedCategory(for: kind)
            }
            if spareChangeAccountID == nil {
                spareChangeAccountID = savingsAccounts.first?.id
            }
        }
        .onChange(of: category) { old, new in
            guard new == Self.newCategoryTag else { return }
            category = old
            categoriesBeforeAdding = Set(store.categories.map(\.name))
            isAddingCategory = true
        }
        .onChange(of: accountID) { _, _ in alignSpareChangeAccount() }
        .onChange(of: amount) { old, new in
            // The split stays even until another amount is typed.
            if !isReimbursed, isEven(splitAmount, of: old) {
                splitAmount = others(of: new, people: people)
            }
        }
        .onChange(of: isSplit) {
            if isSplit, splitAmount == 0 { splitAmount = others(of: amount, people: people) }
        }
        .onChange(of: people) { splitAmount = others(of: amount, people: people) }
        .onChange(of: kind) { oldKind, _ in
            if kind != .expense { spareChangeEnabled = false }
            if entry == nil, category.isEmpty || category == lastUsedCategory(for: oldKind) {
                category = lastUsedCategory(for: kind)
            }
        }
        .sheet(isPresented: $isAddingCategory) {
            // Select the category that was just created.
            if let added = store.categories.first(where: {
                !categoriesBeforeAdding.contains($0.name)
            }) {
                category = added.name
            }
        } content: {
            NavigationStack {
                AddCategorySheet(store: store)
            }
        }
    }

    private var canSave: Bool {
        accountID != nil
            && !category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && isAmountValid && amount > 0 && spareChangeIsReady && splitIsReady
    }

    /// An amount or description typed here that closing the sheet would lose.
    private var hasUnsavedInput: Bool {
        amount != (entry?.amount ?? 0) || note != (entry?.note ?? "")
            || (isSplit ? splitAmount : 0) != (entry?.splitAmount ?? 0)
    }

    private func cancel() {
        if hasUnsavedInput { confirmsDiscard = true } else { dismiss() }
    }

    /// Saves and keeps the sheet open on the same account, category and date.
    private func addAnother() {
        save()
        amount = 0
        note = ""
        isSplit = false
        splitAmount = 0
        people = 2
        formRound += 1
    }

    private func save() {
        guard let accountID else { return }
        if let entry {
            store.updateEntry(
                entry, kind: kind, category: category, note: note, amount: amount,
                date: date, accountID: accountID,
                spareChangeAccountID: spareChangeEnabled ? spareChangeAccountID : nil,
                countsInAvailable: countsInAvailable, splitAmount: isSplit ? splitAmount : 0)
        } else {
            store.addEntry(
                kind: kind, category: category, note: note, amount: amount,
                date: date, accountID: accountID,
                spareChangeAccountID: spareChangeEnabled ? spareChangeAccountID : nil,
                countsInAvailable: countsInAvailable, splitAmount: isSplit ? splitAmount : 0)
        }
    }

    /// Empty when nothing of this kind was entered yet, so a category is never picked silently.
    private func lastUsedCategory(for kind: EntryKind) -> String {
        let name = store.entries.first {
            $0.kind == kind && !$0.isTransfer && $0.debtID == nil && $0.reimbursesID == nil
                && $0.source == .manual
        }?.category ?? ""
        return store.categories.contains { $0.name == name } ? name : ""
    }

    private var sheetTitle: String {
        if entry != nil { return "Edit entry" }
        if schedulesPayment { return "Schedule payment" }
        if schedulesRefund { return "Schedule refund" }
        return "New entry"
    }

    private var confirmTitle: String {
        if entry != nil { return "Save" }
        return schedulesPayment || schedulesRefund ? "Schedule" : "Add"
    }

    private var spareChangeSection: some View {
        Section {
            Toggle("Spare change", isOn: $spareChangeEnabled)
                .toggleStyle(.ink)
                .disabled(savingsAccounts.isEmpty)
            if spareChangeEnabled, spareChange > 0 {
                Picker("Save into", selection: $spareChangeAccountID) {
                    Text("Choose a savings account").tag(UUID?.none)
                    ForEach(savingsAccounts) { account in
                        Label(account.name, systemImage: Symbol.outline(account.icon.rawValue)).tag(Optional(account.id))
                    }
                }
                Text(spareChangeSummary)
                    .formHint()
            } else if savingsAccounts.isEmpty {
                Text("Add a savings account to set spare change aside")
                    .formHint()
            }
        }
    }

    private var splitSection: some View {
        Section {
            Toggle("Split this bill", isOn: $isSplit)
                .toggleStyle(.ink)
                .disabled(isReimbursed)
            if isSplit {
                if !isReimbursed {
                    FormRow("People, you included") {
                        NumberScrubber(title: "People", value: $people, range: 2...20)
                    }
                }
                AmountField(
                    "To be reimbursed (\(amountCurrency))", value: $splitAmount,
                    currencyCode: amountCurrency, isValid: $isSplitValid
                )
                .disabled(isReimbursed)
                Text(splitSummary)
                    .formHint()
            }
        }
    }

    private var splitSummary: String {
        if splitAmount > amount { return "This is more than the amount you paid" }
        let share = (amount - splitAmount).formatted(.currency(code: amountCurrency))
        if isReimbursed {
            return "Your share is \(share). To change the split, edit or delete its reimbursement."
        }
        return "Your share is \(share), and only that counts as spending. The rest waits in the Ledger until you mark it as received."
    }

    private var spareChangeSummary: String {
        let formatted = spareChange.formatted(.currency(code: amountCurrency))
        let spare =
            spareChangeMultiplier > 1
            ? "\(formatted) (round-up x\(spareChangeMultiplier))" : formatted
        guard let destination = savingsAccounts.first(where: { $0.id == spareChangeAccountID })
        else { return "\(spare) will leave this account." }
        let destinationCode = store.currencyCode(for: destination)
        let when = "on \(store.formattedDate(date))"
        guard let accountID, destinationCode != amountCurrency else {
            return "\(spare) leaves this account and is saved in \(destination.name) \(when)."
        }
        let received = store.convertedTransferAmount(spareChange, from: accountID, to: destination.id)
        let saved = received.formatted(.currency(code: destinationCode))
        return "\(spare) leaves this account \(when). \(saved) is saved in \(destination.name)."
    }

    private func alignSpareChangeAccount() {
        if savingsAccounts.contains(where: { $0.id == spareChangeAccountID }) { return }
        spareChangeAccountID = savingsAccounts.first?.id
        if savingsAccounts.isEmpty { spareChangeEnabled = false }
    }
}

/// Adds an account, or edits one when `account` is given.
struct AccountSheet: View {
    let store: LedgerStore
    let account: Account?
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isNameFocused: Bool
    @State private var name: String
    @State private var type: AccountType
    @State private var icon: AccountIcon
    @State private var color: AccountColor
    @State private var openingBalance: Double
    @State private var isBalanceValid = true
    @State private var currency: String
    @State private var countsInNetWorth: Bool
    @State private var isClosed: Bool

    init(store: LedgerStore, account: Account? = nil) {
        self.store = store
        self.account = account
        _name = State(initialValue: account?.name ?? "")
        _type = State(initialValue: account?.type ?? .checking)
        _icon = State(initialValue: account?.icon ?? AccountType.checking.defaultIcon)
        _color = State(initialValue: account?.color ?? store.nextAvailableAccountColor)
        _openingBalance = State(initialValue: account?.openingBalance ?? 0)
        _currency = State(initialValue: account?.currencyCode ?? "")
        _countsInNetWorth = State(initialValue: account?.countsInNetWorth ?? true)
        _isClosed = State(initialValue: account?.isClosed ?? false)
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var balanceCurrency: String {
        currency.isEmpty ? store.settings.currencyCode : currency
    }

    var body: some View {
        Form {
            Section {
                TextField("Name", text: $name, prompt: Text("Everyday"))
                    .focused($isNameFocused)
                Picker("Type", selection: $type) {
                    ForEach(AccountType.allCases) { Text($0.rawValue).tag($0) }
                }
                // The icon follows the type until the user picks one of their own.
                .onChange(of: type) { old, new in
                    if icon == old.defaultIcon { icon = new.defaultIcon }
                }
                CurrencyPicker(currency: $currency, store: store)
                AmountField(
                    "Opening balance (\(balanceCurrency))", value: $openingBalance,
                    currencyCode: balanceCurrency, isValid: $isBalanceValid)
                if account != nil {
                    Text("Entries are applied on top of the opening balance")
                        .formHint()
                }
            }
            Section("Appearance") {
                Picker("Icon", selection: $icon) {
                    ForEach(AccountIcon.allCases) { icon in
                        Label(icon.title, systemImage: Symbol.outline(icon.rawValue)).tag(icon)
                    }
                }
                PaletteColorPicker(label: "Color", color: $color)
            }
            Section("Options") {
                Toggle("Count in net worth", isOn: $countsInNetWorth)
                    .toggleStyle(.ink)
                Text("Turn this off for money set aside, such as tax savings")
                    .formHint()
                if account != nil {
                    Toggle("Closed", isOn: $isClosed)
                        .toggleStyle(.ink)
                    Text("A closed account leaves pickers and charts. Its entries and balance stay.")
                        .formHint()
                }
            }
        }
        .formStyle(.grouped)
        .pageList()
        .frame(width: 440)
        .navigationTitle(account == nil ? "New account" : "Edit account")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
                    .buttonStyle(.pill(.secondary))
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(account == nil ? "Add" : "Save", action: save)
                    .disabled(trimmedName.isEmpty || !isBalanceValid)
                    .buttonStyle(.pill(.primary))
            }
        }
        .onAppear { isNameFocused = true }
    }

    private func save() {
        if let account {
            store.updateAccount(
                account, name: trimmedName, type: type, icon: icon, color: color,
                openingBalance: openingBalance, currencyCode: currency,
                countsInNetWorth: countsInNetWorth, isClosed: isClosed)
        } else {
            store.addAccount(
                name: trimmedName, type: type, icon: icon, color: color,
                openingBalance: openingBalance, currencyCode: currency,
                countsInNetWorth: countsInNetWorth)
        }
        dismiss()
    }
}

struct CurrencyPicker: View {
    @Binding var currency: String
    let store: LedgerStore

    var body: some View {
        Picker("Currency", selection: $currency) {
            Text("Same as app (\(store.settings.currencyCode))").tag("")
            ForEach(supportedCurrencies.filter { $0 != store.settings.currencyCode }, id: \.self) {
                Text($0).tag($0)
            }
        }
    }
}

struct ReconcileAccountSheet: View {
    let store: LedgerStore
    @Environment(\.dismiss) private var dismiss
    @State private var accountID: UUID?
    @State private var statedValue: Double
    @State private var isValueValid = true
    @State private var date = Date()
    @State private var note = ""

    init(store: LedgerStore, account: Account?) {
        self.store = store
        let initial = account ?? store.openAccounts.first
        _accountID = State(initialValue: initial?.id)
        _statedValue = State(initialValue: initial.map { store.balance(for: $0) } ?? 0)
    }

    private var selectedAccount: Account? {
        store.accounts.first { $0.id == accountID }
    }

    private var currencyCode: String {
        selectedAccount.map(store.currencyCode(for:)) ?? store.settings.currencyCode
    }

    private var bookBalance: Double {
        selectedAccount.map { store.balance(for: $0) } ?? 0
    }

    private var adjustment: Double {
        let current = AmountExpression.rounded(bookBalance, fractionDigits: 2)
        let stated = AmountExpression.rounded(statedValue, fractionDigits: 2)
        return AmountExpression.rounded(stated - current, fractionDigits: 2)
    }

    private var accountSelection: Binding<UUID?> {
        Binding(
            get: { accountID },
            set: { newValue in
                accountID = newValue
                if let account = store.accounts.first(where: { $0.id == newValue }) {
                    statedValue = store.balance(for: account)
                }
            }
        )
    }

    var body: some View {
        Form {
            Picker("Account", selection: accountSelection) {
                ForEach(store.includingSelection(accountID, in: store.openAccounts)) { account in
                    Label(account.name, systemImage: Symbol.outline(account.icon.rawValue)).tag(Optional(account.id))
                }
            }
            LabeledContent("Balance in Saldo") {
                Text(bookBalance, format: .currency(code: currencyCode))
            }
            AmountField(
                "Current value (\(currencyCode))", value: $statedValue,
                currencyCode: currencyCode, isValid: $isValueValid, focusesOnAppear: true,
                isProminent: true
            )
            .id(accountID)
            if selectedAccount != nil, abs(adjustment) >= 0.01 {
                LabeledContent(adjustment > 0 ? "Gain" : "Loss") {
                    MoneyText(amount: adjustment, currencyCode: currencyCode, signed: true)
                }
            }
            Text(adjustmentSummary)
                .formHint()
            TextField("Description", text: $note, prompt: Text("Optional"))
            FormRow("Date") { DayPicker(title: "Date", date: $date) }
        }
        .formStyle(.grouped)
        .pageList()
        .frame(width: 440)
        .navigationTitle("Update value")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
                .buttonStyle(.pill(.secondary))
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Update") {
                    guard let selectedAccount else { return }
                    store.reconcileAccount(
                        selectedAccount, to: statedValue, note: note, date: date)
                    dismiss()
                }
                .disabled(selectedAccount == nil || !isValueValid || abs(adjustment) < 0.01)
                .buttonStyle(.pill(.primary))
            }
        }
    }

    private var adjustmentSummary: String {
        guard let selectedAccount else { return "Choose an account" }
        let amount = abs(adjustment).formatted(.currency(code: currencyCode))
        if adjustment > 0 {
            return "\(amount) is added to the ledger as a gain, so \(selectedAccount.name) matches."
        }
        if adjustment < 0 {
            return "\(amount) is added to the ledger as a loss, so \(selectedAccount.name) matches."
        }
        return "\(selectedAccount.name) is already at this value."
    }
}
