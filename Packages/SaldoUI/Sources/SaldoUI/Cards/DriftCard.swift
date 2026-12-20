import SwiftUI

/// A picture that drifts slower than the page, under a caption. Use it inside a scroll view.
public struct DriftCard<Picture: View>: View {
    let title: String
    let detail: String
    var height: CGFloat = 200
    @ViewBuilder let picture: Picture

    public init(
        title: String, detail: String, height: CGFloat = 200, @ViewBuilder picture: () -> Picture
    ) {
        self.title = title
        self.detail = detail
        self.height = height
        self.picture = picture()
    }

    public var body: some View {
        let moves = !DS.Motion.isReduced
        picture
            .frame(height: height * 1.3)
            .visualEffect { content, proxy in
                content.offset(y: moves ? -proxy.frame(in: .scrollView).minY * 0.12 : 0)
            }
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .clipped()
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(DS.Typeface.title3).foregroundStyle(DS.Palette.textPrimary)
                    Text(detail).formHint()
                }
                .padding(DS.Space.s)
                .glassFill(DS.Palette.surfaceRaised, interactive: false)
                .padding(DS.Space.s)
            }
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous))
    }
}
