import SwiftUI

/// A large title that shrinks into a bar as the page scrolls under it.
public struct CollapsingHeader<Content: View>: View {
    let title: String
    let detail: String
    @ViewBuilder let content: Content
    @State private var offset: CGFloat = 0

    private var collapse: CGFloat { min(max(-offset / 70, 0), 1) }

    public init(title: String, detail: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.detail = detail
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Color.clear.frame(height: 120)
                content
            }
            .background {
                GeometryReader { geometry in
                    Color.clear.preference(
                        key: ScrollOffsetKey.self,
                        value: geometry.frame(in: .named("collapsing")).minY)
                }
            }
        }
        .coordinateSpace(.named("collapsing"))
        .onPreferenceChange(ScrollOffsetKey.self) { value in
            MainActor.assumeIsolated { offset = value }
        }
        .overlay(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(DS.Typeface.display)
                    .scaleEffect(1 - collapse * 0.6, anchor: .bottomLeading)
                Text(detail).formHint().opacity(1 - collapse * 2)
                    .frame(height: 14 * (1 - collapse))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 104 - collapse * 56, alignment: .bottomLeading)
            .padding(.bottom, DS.Space.xs)
            .background(DS.Palette.background)
            .overlay(alignment: .bottom) {
                Rectangle().fill(DS.Palette.border).frame(height: 1).opacity(collapse)
            }
            .allowsHitTesting(false)
        }
    }
}

private struct ScrollOffsetKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}
