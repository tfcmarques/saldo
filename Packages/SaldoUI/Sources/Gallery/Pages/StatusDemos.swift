import SaldoUI
import SwiftUI

struct StatusDemos: View {
    var body: some View {
        Demo("EmptyState") {
            EmptyState(
                title: "No bills yet", systemImage: "checklist",
                message: "List what you pay every month to see how much you have left"
            ) { Button("Add bill", systemImage: "plus") {}.buttonStyle(.pill(.primary)) }
        }
        Demo("UndoToast") { UndoToast(title: "Entry deleted", seconds: 60, undo: {}, dismiss: {}) }
        Demo("Notice") {
            Notice(text: "Set an exchange rate for USD", systemImage: "exclamationmark.triangle") {}
        }
    }
}
