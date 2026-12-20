import SaldoUI
import SwiftUI

struct ChoiceDemos: View {
    @State private var chips: Set<String> = ["Groceries", "Travel"]

    var body: some View {
        Demo("ChipGroup, up to three") {
            ChipGroup(
                chips: [("Groceries", 16), ("Travel", 4), ("Coffee", 9), ("Health", 7), ("Home", 2)]
                    .map { .init(value: $0.0, title: $0.0, count: $0.1) },
                selection: $chips, limit: 3)
        }
    }
}
