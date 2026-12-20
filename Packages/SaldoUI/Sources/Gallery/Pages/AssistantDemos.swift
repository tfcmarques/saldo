import SaldoUI
import SwiftUI

struct AssistantDemos: View {
    var body: some View {
        Demo("PulseOrb") { PulseOrb() }
        Demo("OrbStatus") { OrbStatus(text: "Reading your entries") }
        Demo("SuggestionChips") {
            SuggestionChips(suggestions: [
                .init(title: "Where did my money go?", systemImage: "chart.pie"),
                .init(title: "Compare two months", systemImage: "calendar"),
                .init(title: "Find subscriptions", systemImage: "repeat"),
            ]) { _ in }
        }
        Demo("ReferenceStack") {
            ReferenceStack(
                references: ["Groceries", "Transport", "Eating out"].map {
                    .init(title: $0, detail: "12 entries in December") {}
                })
        }
        Demo("ChatBubble, TypedText") {
            VStack(alignment: .leading, spacing: DS.Space.s) {
                ChatBubble(text: "How much did I save?", isMine: true)
                TypedText(text: "You kept 82% of what you earned this month, which is", isWriting: true)
            }
        }
    }
}
