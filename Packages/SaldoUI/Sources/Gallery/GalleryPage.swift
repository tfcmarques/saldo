import SaldoUI
import SwiftUI

struct GalleryPage: View {
    let page: GalleryView.Page

    var body: some View {
        Masonry {
            switch page {
            case .core: CoreDemos()
            case .actions: ActionDemos()
            case .choices: ChoiceDemos()
            case .sliders: SliderDemos()
            case .fields: FieldDemos()
            case .dates: DateDemos()
            case .data: DataDemos()
            case .status: StatusDemos()
            case .backgrounds: BackgroundDemos()
            }
        }
        .font(DS.Typeface.body)
        .foregroundStyle(DS.Palette.textPrimary)
        .tint(DS.Palette.textPrimary)
        .padding(DS.Space.l)
        .frame(width: 1240)
        .background(DS.Palette.background)
    }
}
