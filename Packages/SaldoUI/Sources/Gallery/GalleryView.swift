import SaldoUI
import SwiftUI

/// Every component, working, on one page per folder of the package.
struct GalleryView: View {
    enum Page: String, CaseIterable {
        case core = "Core", actions = "Actions", choices = "Choices", sliders = "Sliders"
        case fields = "Fields", dates = "Dates", data = "Data", status = "Status"
        case lists = "Lists", cards = "Cards", navigation = "Navigation", panels = "Panels"
        case text = "Text", assistant = "Assistant", media = "Media", backgrounds = "Backgrounds"
    }

    @State private var page = Page.core

    var body: some View {
        HStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(Page.allCases, id: \.self) { item in
                        Button(item.rawValue) { page = item }
                            .buttonStyle(
                                .pill(item == page ? .primary : .tertiary, compact: true))
                    }
                }
                .padding(DS.Space.m)
                
            }
            .frame(width: 150)
            ScrollView { GalleryPage(page: page).id(page) }
        }
        .background(DS.Palette.background)
    }
}
