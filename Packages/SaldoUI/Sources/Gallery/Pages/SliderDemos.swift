import SaldoUI
import SwiftUI

struct SliderDemos: View {
    @State private var count = 3

    var body: some View {
        Demo("NumberScrubber") { NumberScrubber(title: "Count", value: $count, range: 0...20) }
    }
}
