import SaldoUI
import SwiftUI

struct TextDemos: View {
    @State private var showsRemoved = true
    @State private var time = 1.2

    var body: some View {
        Demo("ClampedText") {
            ClampedText(
                text:
                    "Saldo keeps an encrypted backup on this Mac once a day, for 30 days. A backup only opens in Saldo on this Mac, so keep a copy of your exports somewhere safe as well."
            )
        }
        Demo("FlipClock") { FlipClock(target: .now.addingTimeInterval(3 * 86400 + 4000)) }
        Demo("FrostedText") {
            WaveBackdrop().frame(height: 120)
                .overlay { FrostedText(text: "Saldo") }
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
        }
        Demo("CollageHeadline") {
            CollageHeadline(pieces: [
                .words("Put"), .picture(systemImage: "eurosign", tint: .green),
                .words("aside for the next"), .picture(systemImage: "airplane", tint: .blue),
                .words("trip"),
            ])
        }
        Demo("FollowText, click a word") {
            FollowText(
                words: "Know where your money goes every month".split(separator: " ").enumerated()
                    .map { .init(text: String($0.element), start: Double($0.offset) * 0.4) },
                time: time
            ) { time = $0 }
        }
        Demo("DetectedText") {
            DetectedText(
                text: "Pay at www.example.com or call 020 7946 0018 before 5 January 2027")
        }
        Demo("DiffText") {
            VStack(alignment: .leading) {
                DiffText(
                    old: "Rent is 900 euros a month until June",
                    new: "Rent is 950 euros a month until December", showsRemoved: showsRemoved)
                Toggle("Show changes", isOn: $showsRemoved).toggleStyle(.check)
            }
        }
        Demo("RisingText") { RisingText(text: "You saved more this month", emphasis: "more") }
        Demo("SwapText") {
            SwapText(
                original: "Know where your money goes.", other: "Sabe para onde vai o teu dinheiro.",
                originalTitle: "Show in English", otherTitle: "Show in Portuguese")
        }
        Demo("AgoText") { AgoText(date: .now.addingTimeInterval(-5400)) }
    }
}
