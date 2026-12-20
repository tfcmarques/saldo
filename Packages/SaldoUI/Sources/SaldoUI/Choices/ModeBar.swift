import SwiftUI

/// A row of capsule modes. Picking one folds the others away and shows that mode's controls.
public struct ModeBar<Controls: View>: View {
    public struct Mode: Identifiable {
        public let title: String
        public let systemImage: String

        public init(title: String, systemImage: String) {
            self.title = title
            self.systemImage = systemImage
        }

        public var id: String { title }
    }

    let modes: [Mode]
    @Binding var selection: String?
    @ViewBuilder let controls: (String) -> Controls

    public init(
        modes: [Mode], selection: Binding<String?>,
        @ViewBuilder controls: @escaping (String) -> Controls
    ) {
        self.modes = modes
        _selection = selection
        self.controls = controls
    }

    public var body: some View {
        HStack(spacing: DS.Space.xxs) {
            ForEach(modes) { mode in
                if selection == nil || selection == mode.id {
                    let isOn = selection == mode.id
                    Button(mode.title, systemImage: mode.systemImage) {
                        withAnimation(DS.Motion.flow) { selection = isOn ? nil : mode.id }
                    }
                    .labelStyle(.iconOnly)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(isOn ? DS.Palette.onInverse : DS.Palette.textPrimary)
                    .frame(width: 40, height: 32)
                    .background(
                        isOn ? DS.Palette.inverse : .clear,
                        in: RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous))
                    .contentShape(Rectangle())
                    .buttonStyle(.plain)
                    .help(isOn ? "Close \(mode.title)" : mode.title)
                }
            }
            if let selection {
                controls(selection)
                    .padding(.horizontal, DS.Space.xs)
                    .transition(.opacity.combined(with: .offset(x: 12)))
            }
        }
        .padding(DS.Space.xxs)
        .glassFill(DS.Palette.textPrimary.opacity(0.06), interactive: false)
    }
}
