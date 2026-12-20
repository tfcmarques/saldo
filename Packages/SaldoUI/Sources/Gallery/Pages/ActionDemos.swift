import SaldoUI
import SwiftUI

struct ActionDemos: View {
    var body: some View {
        Demo("HoldButton") {
            HoldButton(
                title: "Hold to delete all data", systemImage: "trash", onClick: {}, onHold: {})
        }
    }
}
