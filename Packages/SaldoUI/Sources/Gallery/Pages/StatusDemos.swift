import SaldoUI
import SwiftUI

struct StatusDemos: View {
    @State private var stage = 1

    var body: some View {
        Demo("StatusRing") {
            HStack(spacing: DS.Space.l) {
                StatusRing(phase: .working)
                StatusRing(phase: .done)
                StatusRing(phase: .failed)
            }
        }
        Demo("OutcomeView") {
            OutcomeView(
                phase: .done, title: "Backup saved", message: "It only opens in Saldo on this Mac"
            ) { Button("Show in Finder") {}.buttonStyle(.pill(.primary)) }
        }
        Demo("WorkingIndicator") {
            VStack(alignment: .leading, spacing: DS.Space.l) {
                WorkingIndicator()
                WorkingIndicator(style: .bars)
                WorkingIndicator(style: .label("Reading your entries"))
            }
        }
        Demo(".skeleton(_:)") {
            TransactionRow(
                symbol: "cart", tint: DS.Palette.textPrimary, title: "Groceries",
                details: ["Weekly shop", "Everyday"], amount: -25, currencyCode: "EUR"
            )
            .skeleton(true)
        }
        Demo("ProgressTimeline") {
            ProgressTimeline(
                stages: [
                    .init(title: "Sent"), .init(title: "On its way", detail: "Arrives tomorrow"),
                    .init(title: "Received"),
                ], current: stage
            )
            .onTapGesture { stage = (stage + 1) % 4 }
        }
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
