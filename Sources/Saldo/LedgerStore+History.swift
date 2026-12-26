import Foundation

/// A balance at the end of one day, in the main currency.
struct BalancePoint {
    let date: Date
    let balance: Double
}

// Balances over time, for the charts. Each list has one point per day something changed, oldest
// first, and always ends today.
extension LedgerStore {
    /// `start` is nil for everything there is. Never earlier than the account's history: before
    /// that there is nothing to draw, only the opening balance repeated.
    func balanceHistory(of account: Account, since start: Date?) -> [BalancePoint] {
        let begin = historyStart(of: account)
        return balanceHistory(of: account, from: max(start ?? begin, begin))
    }

    /// The accounts added up, from the first day any of them has history.
    func balanceHistory(of accounts: [Account], since start: Date?) -> [BalancePoint] {
        guard let begin = accounts.map(historyStart(of:)).min() else { return [] }
        let first = max(start ?? begin, begin)
        return Self.sum(accounts.map { balanceHistory(of: $0, from: first) })
    }

    /// When the account was added, or its oldest entry if that is earlier.
    private func historyStart(of account: Account) -> Date {
        let today = startOfDay(.now)
        let oldest = entries.filter { $0.accountID == account.id && $0.date <= today }
            .map(\.date).min()
        return startOfDay(min(account.createdAt, oldest ?? today))
    }

    private func balanceHistory(of account: Account, from first: Date) -> [BalancePoint] {
        let today = startOfDay(.now)
        let past = entries.filter { $0.accountID == account.id && $0.date <= today }
        let rate = rate(for: currencyCode(for: account))
        var balance = balance(for: account, before: first)
        // Keyed by day, so several entries on one day leave only the balance they end on.
        var byDay = [startOfDay(first): balance * rate]
        for entry in past.filter({ $0.date >= first }).sorted(by: { $0.date < $1.date }) {
            balance += entry.kind == .income ? entry.amount : -entry.amount
            byDay[startOfDay(entry.date)] = balance * rate
        }
        // Today also counts what is scheduled, like every other current balance.
        byDay[today] = baseBalance(for: account)
        return byDay.sorted { $0.key < $1.key }.map { BalancePoint(date: $0.key, balance: $0.value) }
    }

    /// What `netWorth` was on each day: the accounts that count, debts, and money others still
    /// owe you for split expenses.
    func netWorthHistory(since start: Date?) -> [BalancePoint] {
        let counted = accounts.filter(\.countsInNetWorth)
        let cash = balanceHistory(of: counted, since: start)
        guard let first = cash.first?.date else { return [] }
        let today = startOfDay(.now)
        let ids = Set(counted.map(\.id))

        func owed(before date: Date) -> Double {
            waitingReimbursements(before: date).filter { ids.contains($0.accountID) }
                .reduce(0) { $0 + toBase($1.splitAmount, accountID: $1.accountID) }
                + debts.reduce(0) { $0 + signedRemaining(for: $1, before: date) }
        }
        // Debts and splits only change on a few days, so only those are worked out.
        let changes = entries.filter {
            $0.debtID != nil || $0.splitAmount > 0 || $0.reimbursesID != nil
        }.map { startOfDay($0.date) }
        let days = Set(changes + debts.map { startOfDay($0.startedAt) } + [first, today])
            .filter { $0 >= first && $0 <= today }
        let others = days.sorted().map { day in
            let next = Calendar.current.date(byAdding: .day, value: 1, to: day) ?? day
            return BalancePoint(
                date: day, balance: owed(before: day == today ? .distantFuture : next))
        }
        return Self.sum([cash, others])
    }

    /// How far net worth moved from the first point of its history, so it always agrees with the
    /// chart. Opening balances are no baseline: they leave out debts and money moved on day one.
    func netWorthChange(since start: Date?) -> Double {
        let history = netWorthHistory(since: start)
        guard let first = history.first else { return 0 }
        // A single day has no earlier point, so it is measured from the end of the day before.
        return netWorth - (history.count > 1 ? first.balance : netWorth(before: first.date))
    }

    /// Adds lines up day by day. Each holds its last balance until its next point.
    private static func sum(_ lines: [[BalancePoint]]) -> [BalancePoint] {
        var changes: [Date: [(line: Int, balance: Double)]] = [:]
        for (line, points) in lines.enumerated() {
            for point in points { changes[point.date, default: []].append((line, point.balance)) }
        }
        var current = Array(repeating: 0.0, count: lines.count)
        return changes.sorted { $0.key < $1.key }.map { date, changes in
            for change in changes { current[change.line] = change.balance }
            return BalancePoint(date: date, balance: current.reduce(0, +))
        }
    }
}
