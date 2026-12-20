import Foundation

/// A balance at the end of one day, in the main currency.
struct BalancePoint {
    let date: Date
    let balance: Double
}

// Balances over time, for the charts. Each list has one point per day something changed, oldest
// first, and always ends today.
extension LedgerStore {
    /// `start` is nil for everything there is.
    func balanceHistory(of account: Account, since start: Date?) -> [BalancePoint] {
        let today = startOfDay(.now)
        let past = entries.filter { $0.accountID == account.id && $0.date <= today }
        let first = start ?? min(account.createdAt, past.map(\.date).min() ?? today)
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

    /// The accounts added up.
    func balanceHistory(of accounts: [Account], since start: Date?) -> [BalancePoint] {
        Self.sum(accounts.map { balanceHistory(of: $0, since: start) })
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
