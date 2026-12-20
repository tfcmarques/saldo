import SwiftUI

/// The text button: solid ink for the main action, glass for the others, clear for the quiet
/// ones. `compact` is for cards and forms.
public struct PillButtonStyle: ButtonStyle {
    public enum Kind { case primary, secondary, tertiary }
    var kind: Kind = .primary
    var compact = false

    public init(kind: Kind = .primary, compact: Bool = false) {
        self.kind = kind
        self.compact = compact
    }

    public func makeBody(configuration: Configuration) -> some View {
        PillBody(configuration: configuration, kind: kind, compact: compact)
    }

    private struct PillBody: View {
        let configuration: ButtonStyleConfiguration
        let kind: Kind
        let compact: Bool
        @Environment(\.isEnabled) private var isEnabled
        @State private var isHovered = false

        var body: some View {
            label
                .contentShape(shape)
                .opacity(isEnabled ? 1 : 0.4)
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .animation(DS.Motion.leadingEdge, value: configuration.isPressed)
                .animation(DS.Motion.quick, value: isHovered)
                .onHover { isHovered = $0 }
        }

        private var radius: CGFloat { compact ? DS.Radius.small : DS.Radius.control }
        private var shape: RoundedRectangle {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
        }

        @ViewBuilder
        private var label: some View {
            let text = configuration.label
                .font(compact ? DS.Typeface.small.weight(.medium) : DS.Typeface.bodyStrong)
                .labelStyle(PillLabelStyle(iconTint: kind == .primary ? DS.Palette.accent : nil))
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, compact ? DS.Space.s : DS.Space.m)
                .padding(.vertical, compact ? 6 : 9)
                .foregroundStyle(foreground)
            // Ink and clear buttons are flat; only the neutral one is glass.
            if kind == .secondary {
                text.glassFill(background, radius: radius)
            } else {
                text.background(background, in: shape)
            }
        }

        private var foreground: Color {
            switch kind {
            case .primary: DS.Palette.onInverse
            case .secondary, .tertiary: DS.Palette.textPrimary
            }
        }

        private var background: Color {
            let active = isHovered || configuration.isPressed
            switch kind {
            case .primary: return DS.Palette.inverse.opacity(active ? 0.85 : 1)
            case .secondary: return DS.Palette.textPrimary.opacity(active ? 0.12 : 0.06)
            case .tertiary: return DS.Palette.textPrimary.opacity(active ? 0.07 : 0)
            }
        }
    }
}

/// Icon then title. Primary buttons show the icon in the accent: their one touch of colour.
private struct PillLabelStyle: LabelStyle {
    let iconTint: Color?

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: DS.Space.xs) {
            configuration.icon
                .foregroundStyle(iconTint.map(AnyShapeStyle.init) ?? AnyShapeStyle(.primary))
            configuration.title
        }
    }
}

extension ButtonStyle where Self == PillButtonStyle {
    public static func pill(_ kind: PillButtonStyle.Kind = .primary, compact: Bool = false)
        -> PillButtonStyle
    {
        PillButtonStyle(kind: kind, compact: compact)
    }
}
