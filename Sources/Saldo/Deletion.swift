import SaldoUI
import SwiftUI

/// Entries that were just deleted, and the words `UndoToast` uses for them.
struct Deletion: Identifiable {
    let id = UUID()
    let rows: [LedgerEntry]

    /// Counts what the person deleted: a transfer is one thing, and an expense takes its spare
    /// change and reimbursement with it.
    var title: String {
        let ids = Set(rows.map(\.id))
        let spareChange = Set(rows.compactMap(\.spareChangeTransferID))
        let deleted = rows.filter {
            !($0.transferID.map(spareChange.contains) ?? false)
                && !($0.reimbursesID.map(ids.contains) ?? false)
        }
        let count = Set(deleted.map { $0.transferID ?? $0.id }).count
        if count > 1 { return "\(count) entries deleted" }
        return deleted.allSatisfy(\.isTransfer) ? "Transfer deleted" : "Entry deleted"
    }
}

private struct UndoToastHost: ViewModifier {
    let store: LedgerStore
    @Environment(\.undoManager) private var undoManager

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let deletion = store.lastDeletion {
                    UndoToast(title: deletion.title) {
                        store.restoreLastDeletion(undoManager: undoManager)
                    } dismiss: {
                        if store.lastDeletion?.id == deletion.id { store.lastDeletion = nil }
                    }
                    .padding(.bottom, DS.Space.l)
                    .transition(.offset(y: DS.Space.l).combined(with: .opacity))
                    .id(deletion.id)
                }
            }
            .animation(DS.Motion.flow, value: store.lastDeletion?.id)
            .onChange(of: store.lastDeletion?.id) {
                if let title = store.lastDeletion?.title {
                    AccessibilityNotification.Announcement("\(title). Press Command Z to undo.").post()
                }
            }
    }
}

extension View {
    /// Shows `UndoToast` over this view after entries are deleted.
    func undoToast(_ store: LedgerStore) -> some View { modifier(UndoToastHost(store: store)) }
}
