import SaldoUI
import SwiftUI

struct DateDemos: View {
    @State private var date = Date.now

    var body: some View {
        Demo("DayPicker") { DayPicker(title: "Date", date: $date) }
    }
}
