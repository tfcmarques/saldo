import SwiftUI

/// Something on this page needs attention. Clicking it goes to where it is fixed.
public struct Notice: View {
    let text: String
    let systemImage: String
    var tone: Tone = .warning
    let action: () -> Void

    public init(
        text: String, systemImage: String, tone: Tone = .warning, action: @escaping () -> Void
    ) {
        self.text = text
        self.systemImage = systemImage
        self.tone = tone
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DS.Space.xs) {
                Image(systemName: systemImage).foregroundStyle(tone.color)
                Text(text).foregroundStyle(DS.Palette.textPrimary)
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(DS.Palette.textMuted)
            }
            .font(DS.Typeface.small)
            .padding(.horizontal, DS.Space.s)
            .padding(.vertical, DS.Space.xs)
            .background(
                tone.color.opacity(0.1),
                in: RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
