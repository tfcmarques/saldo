import SaldoUI
import SwiftUI

struct SliderDemos: View {
    @State private var value = 0.6
    @State private var span = 20.0...80.0
    @State private var count = 3
    @State private var people = 4
    @State private var seconds = 25
    @State private var rating = 4

    var body: some View {
        Demo("SwellSlider") { SwellSlider(title: "Volume", value: $value) }
        Demo("SpanSlider") {
            SpanSlider(span: $span, range: 0...120, step: 5) {
                $0.formatted(.currency(code: "EUR").precision(.fractionLength(0)))
            }
        }
        Demo("NumberScrubber") { NumberScrubber(title: "Count", value: $count, range: 0...20) }
        Demo("ShareSplitter") { ShareSplitter(total: 186.4, currencyCode: "EUR", people: $people) }
        Demo("DialTimer") { DialTimer(seconds: $seconds) }
        Demo("StarRating") { StarRating(rating: $rating) }
    }
}
