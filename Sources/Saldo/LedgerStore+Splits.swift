import Foundation

// A split expense keeps the full amount paid, so balances and spare change stay true. Only your
// share counts as spending, and the money that comes back never counts as income.
extension LedgerStore {
    /// Split expenses whose money had not come back yet on that date.
    func waitingReimbursements(before date: Date = .distantFuture) -> [LedgerEntry] {
        let received = Set(entries.filter { $0.date < date }.compactMap(\.reimbursesID))
        return entries.filter {
            $0.splitAmount > 0 && $0.date < date && !isPending($0) && !received.contains($0.id)
        }
    }

    /// What others still owe you for split expenses, in the app currency.
    var waitingReimbursementTotal: Double {
        waitingReimbursements().reduce(0) { $0 + toBase($1.splitAmount, accountID: $1.accountID) }
    }

    func reimbursement(for entry: LedgerEntry) -> LedgerEntry? {
        guard entry.splitAmount > 0 else { return nil }
        return entries.first { $0.reimbursesID == entry.id }
    }

    func isWaitingForReimbursement(_ entry: LedgerEntry) -> Bool {
        entry.splitAmount > 0 && !isPending(entry) && reimbursement(for: entry) == nil
    }

    /// Posts the money today, in the account that paid. Deleting that entry puts it back to waiting.
    func markReimbursed(_ entry: LedgerEntry) {
        guard isWaitingForReimbursement(entry) else { return }
        insertEntry(
            LedgerEntry(
                kind: .income, category: entry.category, note: entry.note,
                amount: entry.splitAmount, date: startOfDay(.now), accountID: entry.accountID,
                reimbursesID: entry.id))
        reload()
    }
}
