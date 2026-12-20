import SwiftUI

/// One round button whose actions fan out above it, each with its name.
public struct ActionFan: View {
    public struct Item: Identifiable {
        public let title: String
        public let systemImage: String
        public let action: () -> Void

        public init(title: String, systemImage: String, action: @escaping () -> Void) {
            self.title = title
            self.systemImage = systemImage
            self.action = action
        }

        public var id: String { title }
    }

    let title: String
    let items: [Item]
    @State private var isOpen = false

    public init(title: String, items: [Item]) {
        self.title = title
        self.items = items
    }

    public var body: some View {
        VStack(alignment: .trailing, spacing: DS.Space.xs) {
            if isOpen {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    Button {
                        toggle()
                        item.action()
                    } label: {
                        HStack(spacing: DS.Space.xs) {
                            Text(item.title).font(DS.Typeface.small.weight(.medium))
                            Image(systemName: item.systemImage).frame(width: 18)
                        }
                        .foregroundStyle(DS.Palette.textPrimary)
                        .padding(.horizontal, DS.Space.s)
                        .padding(.vertical, 9)
                        .glassFill(DS.Palette.textPrimary.opacity(0.06))
                    }
                    .buttonStyle(.plain)
                    .transition(
                        .offset(y: 16).combined(with: .opacity)
                            .animation(
                                DS.Motion.flow.delay(Double(items.count - 1 - index) * 0.04)))
                }
            }
            Button(title, systemImage: "plus", action: toggle)
                .labelStyle(.iconOnly)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(DS.Palette.accent)
                .rotationEffect(.degrees(isOpen ? 45 : 0))
                .frame(width: 42, height: 42)
                .background(
                    DS.Palette.inverse,
                    in: RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous))
                .buttonStyle(.plain)
                .accessibilityValue(isOpen ? "Open" : "Closed")
                .help(title)
        }
        .onExitCommand { if isOpen { toggle() } }
    }

    private func toggle() { withAnimation(DS.Motion.flow) { isOpen.toggle() } }
}
