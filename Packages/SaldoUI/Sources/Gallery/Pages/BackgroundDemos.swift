import SaldoUI
import SwiftUI

struct BackgroundDemos: View {
    var body: some View {
        Demo("WaveBackdrop") {
            WaveBackdrop().frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
        }
        Demo("DotField, point at it") { DotField().frame(height: 200) }
    }
}
