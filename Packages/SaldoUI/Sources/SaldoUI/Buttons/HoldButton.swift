import SwiftUI

/// For what cannot be undone: hold it until it fills. A plain click, the keyboard and
/// VoiceOver call `onClick` instead, which should ask first.
public struct HoldButton: View {
    let title: String
    let systemImage: String
    let onClick: () -> Void
    let onHold: () -> Void
    @State private var isFilled = false
    @State private var didHold = false
    @State private var countdown: Task<Void, Never>?

    public init(
        title: String, systemImage: String, onClick: @escaping () -> Void,
        onHold: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.onClick = onClick
        self.onHold = onHold
    }

    public var body: some View {
        Button {
            // Letting go after a full hold also counts as a click; that one is spent.
            if didHold { didHold = false } else { onClick() }
        } label: {
            Label(title, systemImage: systemImage)
        }
        .buttonStyle(Style(isFilled: isFilled) { isPressed in
            countdown?.cancel()
            withAnimation(isPressed ? DS.Motion.hold : DS.Motion.quick) { isFilled = isPressed }
            guard isPressed else { return }
            didHold = false
            countdown = Task {
                try? await Task.sleep(for: .seconds(DS.Motion.holdDuration))
                guard !Task.isCancelled else { return }
                didHold = true
                withAnimation(DS.Motion.quick) { isFilled = false }
                onHold()
            }
        })
        .onDisappear { countdown?.cancel() }
    }

    private struct Style: ButtonStyle {
        let isFilled: Bool
        let onPress: (Bool) -> Void
        @Environment(\.isEnabled) private var isEnabled

        func makeBody(configuration: Configuration) -> some View {
            let shape = RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous)
            let label = configuration.label
                .font(DS.Typeface.small.weight(.medium))
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, DS.Space.s)
                .padding(.vertical, 6)
            label
                .foregroundStyle(DS.Palette.danger)
                .background(DS.Palette.danger.opacity(0.12), in: shape)
                .overlay {
                    label
                        .foregroundStyle(DS.Palette.onInverse)
                        .background(DS.Palette.danger, in: shape)
                        .mask(alignment: .leading) {
                            Rectangle().scaleEffect(x: isFilled ? 1 : 0, anchor: .leading)
                        }
                        .accessibilityHidden(true)
                }
                .contentShape(shape)
                .opacity(isEnabled ? 1 : 0.4)
                .onChange(of: configuration.isPressed) { _, isPressed in onPress(isPressed) }
        }
    }
}
