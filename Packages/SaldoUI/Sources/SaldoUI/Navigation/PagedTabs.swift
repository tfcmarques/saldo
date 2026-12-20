import SwiftUI

/// Tabs whose underline travels, over pages that slide the same way.
public struct PagedTabs<Page: View>: View {
    let tabs: [String]
    @Binding var current: Int
    @ViewBuilder let page: (Int) -> Page
    @Namespace private var space
    @State private var goesForward = true

    public init(tabs: [String], current: Binding<Int>, @ViewBuilder page: @escaping (Int) -> Page) {
        self.tabs = tabs
        _current = current
        self.page = page
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.m) {
            HStack(spacing: DS.Space.l) {
                ForEach(tabs.indices, id: \.self) { tab in
                    Button {
                        goesForward = tab > current
                        withAnimation(DS.Motion.flow) { current = tab }
                    } label: {
                        VStack(spacing: 6) {
                            Text(tabs[tab])
                                .font(DS.Typeface.bodyStrong)
                                .foregroundStyle(
                                    tab == current ? DS.Palette.textPrimary : DS.Palette.textMuted)
                            ZStack {
                                Color.clear
                                if tab == current {
                                    Capsule().fill(DS.Palette.accent)
                                        .matchedGeometryEffect(id: "underline", in: space)
                                }
                            }
                            .frame(height: 2)
                        }
                        .fixedSize()
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(tab == current ? .isSelected : [])
                }
            }
            page(current)
                .id(current)
                .transition(
                    .asymmetric(
                        insertion: .offset(x: goesForward ? 40 : -40).combined(with: .opacity),
                        removal: .offset(x: goesForward ? -40 : 40).combined(with: .opacity)))
        }
    }
}
