import SwiftUI

/// Splits an amount between people: what each one pays, and a dot per person.
public struct ShareSplitter: View {
    let total: Double
    let currencyCode: String
    @Binding var people: Int
    var limit = 12

    public init(total: Double, currencyCode: String, people: Binding<Int>, limit: Int = 12) {
        self.total = total
        self.currencyCode = currencyCode
        _people = people
        self.limit = limit
    }

    public var body: some View {
        VStack(spacing: DS.Space.s) {
            FigureText(amount: total / Double(max(people, 1)), currencyCode: currencyCode)
            Text("each").formHint()
            HStack(spacing: 5) {
                ForEach(0..<people, id: \.self) { index in
                    Circle().fill(index == 0 ? DS.Palette.accent : DS.Palette.inverse)
                        .frame(width: 8, height: 8)
                        .transition(.scale)
                }
            }
            .animation(DS.Motion.flow, value: people)
            NumberScrubber(title: "People", value: $people, range: 1...limit)
        }
    }
}
