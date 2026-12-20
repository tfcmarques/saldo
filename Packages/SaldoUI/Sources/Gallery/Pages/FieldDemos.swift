import SaldoUI
import SwiftUI

struct FieldDemos: View {
    @State private var items = [Named("Oat milk"), Named("Lemons")]

    var body: some View {
        Demo("InlineAddRow") {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(items) { Text($0.id).frame(height: 30) }
                InlineAddRow(title: "New item") { items.append(Named($0)) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
