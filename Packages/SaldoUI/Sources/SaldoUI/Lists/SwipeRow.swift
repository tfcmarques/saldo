import SwiftUI

/// A row that slides aside to show its actions. They are in the context menu too.
public struct SwipeRow<Content: View>: View {
    public struct Action: Identifiable {
        public let title: String
        public let systemImage: String
        public var isDestructive = false
        public let run: () -> Void

        public init(
            title: String, systemImage: String, isDestructive: Bool = false,
            run: @escaping () -> Void
        ) {
            self.title = title
            self.systemImage = systemImage
            self.isDestructive = isDestructive
            self.run = run
        }

        public var id: String { title }
    }

    let actions: [Action]
    @ViewBuilder let content: Content
    @State private var offset: CGFloat = 0
    @State private var isOpen = false

    private var width: CGFloat { CGFloat(actions.count) * 40 + DS.Space.xs }

    public init(actions: [Action], @ViewBuilder content: () -> Content) {
        self.actions = actions
        self.content = content()
    }

    public var body: some View {
        content
            .surface(padding: DS.Space.s)
            .offset(x: offset)
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { drag in
                        let raw = drag.translation.width + (isOpen ? -width : 0)
                        offset = min(max(raw, -width * 1.15), 0)
                    }
                    .onEnded { _ in settle(open: offset < -width / 2) })
            .background(alignment: .trailing) {
                HStack(spacing: DS.Space.xxs) {
                    ForEach(actions) { action in
                        Button(action.title, systemImage: action.systemImage) {
                            settle(open: false)
                            action.run()
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.plain)
                        .foregroundStyle(
                            action.isDestructive ? DS.Palette.danger : DS.Palette.textPrimary)
                        .frame(width: 36, height: 36)
                        .background(DS.Palette.textPrimary.opacity(0.07), in: Circle())
                        .scaleEffect(min(max(-offset / width, 0), 1))
                        .help(action.title)
                    }
                }
                .accessibilityHidden(!isOpen)
            }
            // The row slides out of view, not over its neighbours.
            .clipped()
            .contextMenu {
                ForEach(actions) { action in
                    Button(
                        action.title, systemImage: action.systemImage,
                        role: action.isDestructive ? .destructive : nil, action: action.run)
                }
            }
    }

    private func settle(open: Bool) {
        withAnimation(DS.Motion.flow) { (isOpen, offset) = (open, open ? -width : 0) }
    }
}
