import SaldoUI
import SwiftUI

struct ActionDemos: View {
    @State private var isRunning = true
    @State private var isPaused = false
    @State private var liked = true

    var body: some View {
        Demo("AsyncButton") {
            HStack {
                AsyncButton(title: "Save", systemImage: "square.and.arrow.down") {
                    try await Task.sleep(for: .seconds(1.2))
                }
                AsyncButton(title: "Fail") {
                    try await Task.sleep(for: .seconds(0.8))
                    throw CancellationError()
                }
            }
        }
        Demo("HoldButton") {
            HoldButton(
                title: "Hold to delete all data", systemImage: "trash", onClick: {}, onHold: {})
        }
        Demo("SlideToConfirm") { SlideToConfirm(title: "Slide to transfer", doneTitle: "Sent") {} }
        Demo("PauseControl, running and paused") {
            HStack {
                PauseControl(isRunning: $isRunning) {}
                PauseControl(isRunning: $isPaused) {}
            }
        }
        Demo("ActionFan") {
            ActionFan(
                title: "New",
                items: [
                    .init(title: "Expense", systemImage: "arrow.up.right") {},
                    .init(title: "Income", systemImage: "arrow.down.left") {},
                    .init(title: "Transfer", systemImage: "arrow.left.arrow.right") {},
                ])
        }
        Demo("AvatarFan") {
            AvatarFan(names: ["Ana Reis", "Sam Cole", "Li Wei", "Omar Haddad", "Eva Lund", "Jo Park"])
        }
        Demo("ReactionButton") { ReactionButton(title: "Like", count: 12, isOn: $liked) }
        Demo("RecordButton") {
            RecordButton(
                levels: (0..<30).map { CGFloat(abs(sin(Double($0) * 0.7))) }, start: {}, stop: {})
        }
    }
}
