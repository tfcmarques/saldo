import SwiftUI

/// Small icon-only button for row actions like edit and delete.
public struct IconButtonStyle: ButtonStyle {
    public init() {
    }

    public func makeBody(configuration: Configuration) -> some View {
        IconBody(configuration: configuration)
    }

    private struct IconBody: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.isEnabled) private var isEnabled
        @State private var isHovered = false

        var body: some View {
            configuration.label
                .labelStyle(.iconOnly)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(DS.Palette.textSecondary)
                .frame(width: 28, height: 28)
                .background(
                    DS.Palette.textPrimary.opacity(
                        configuration.isPressed ? 0.12 : isHovered ? 0.07 : 0),
                    in: RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous)
                )
                .contentShape(Rectangle())
                .opacity(isEnabled ? 1 : 0.35)
                .animation(DS.Motion.quick, value: isHovered)
                .onHover { isHovered = $0 }
        }
    }
}

extension ButtonStyle where Self == IconButtonStyle {
    public static var icon: IconButtonStyle { IconButtonStyle() }
}
