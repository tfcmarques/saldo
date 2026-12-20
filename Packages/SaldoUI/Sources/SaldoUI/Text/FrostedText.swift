import SwiftUI

/// Large words cut out of frosted glass, for a title over a picture.
public struct FrostedText: View {
    let text: String
    var font: Font = .system(size: 64, weight: .semibold)

    public init(text: String, font: Font = .system(size: 64, weight: .semibold)) {
        self.text = text
        self.font = font
    }

    public var body: some View {
        Text(text).font(font).foregroundStyle(.clear)
            .overlay {
                Rectangle().fill(.ultraThinMaterial)
                    .overlay(
                        LinearGradient(
                            colors: [.white.opacity(0.5), .white.opacity(0.1)], startPoint: .top,
                            endPoint: .bottom))
                    .mask { Text(text).font(font) }
                    // Frosted glass is pale whatever the window's appearance.
                    .environment(\.colorScheme, .light)
            }
            .accessibilityLabel(text)
    }
}
