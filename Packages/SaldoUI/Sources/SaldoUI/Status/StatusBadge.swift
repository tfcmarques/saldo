import SwiftUI

/// Compact chip for statuses like "Scheduled" or a change in value. The text carries the
/// tone; the chip itself stays neutral.
public struct StatusBadge: View {
    let text: String
    var systemImage: String?
    var tone: Tone = .neutral

    public init(text: String, systemImage: String? = nil, tone: Tone = .neutral) {
        self.text = text
        self.systemImage = systemImage
        self.tone = tone
    }

    public var body: some View {
        HStack(spacing: 3) {
            if let systemImage { Image(systemName: systemImage).imageScale(.small) }
            Text(text)
        }
        .lineLimit(1)
        .fixedSize()
        .font(DS.Typeface.caption.weight(.semibold))
        .monospacedDigit()
        .foregroundStyle(tone.color)
        .padding(.horizontal, DS.Space.xs)
        .padding(.vertical, 3)
        .background(
            DS.Palette.textPrimary.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 7, style: .continuous))
    }
}
