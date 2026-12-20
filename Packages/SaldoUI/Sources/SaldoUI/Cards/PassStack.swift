import SwiftUI

/// Passes stacked so each header shows. Clicking one brings it out whole.
public struct PassStack<Item: Identifiable, Header: View, Details: View>: View {
    let items: [Item]
    let color: (Item) -> Color
    @ViewBuilder let header: (Item) -> Header
    @ViewBuilder let details: (Item) -> Details
    @State private var open: Item.ID?
    private let headerHeight: CGFloat = 46

    public init(
        items: [Item], color: @escaping (Item) -> Color,
        @ViewBuilder header: @escaping (Item) -> Header,
        @ViewBuilder details: @escaping (Item) -> Details
    ) {
        self.items = items
        self.color = color
        self.header = header
        self.details = details
    }

    public var body: some View {
        VStack(spacing: -14) {
            ForEach(items) { item in
                let isOpen = open == item.id
                VStack(alignment: .leading, spacing: 0) {
                    header(item)
                        .frame(height: headerHeight - 14)
                        .padding(.top, 7)
                    if isOpen {
                        details(item)
                            .padding(.vertical, DS.Space.s)
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, DS.Space.m)
                .padding(.bottom, 21)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(.white)
                .background(
                    color(item), in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(.white.opacity(0.14)))
                .opacity(open == nil || isOpen ? 1 : 0.55)
                .contentShape(Rectangle())
                .onTapGesture { withAnimation(DS.Motion.flow) { open = isOpen ? nil : item.id } }
                .accessibilityAddTraits(.isButton)
                .accessibilityValue(isOpen ? "Open" : "Closed")
            }
        }
    }
}
