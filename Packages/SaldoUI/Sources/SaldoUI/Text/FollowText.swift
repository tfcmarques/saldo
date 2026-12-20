import SwiftUI

/// Text that follows a recording. The word being said sits on ink.
public struct FollowText: View {
    public struct Word {
        public let text: String
        public let start: TimeInterval

        public init(text: String, start: TimeInterval) {
            self.text = text
            self.start = start
        }
    }

    let words: [Word]
    let time: TimeInterval
    var seek: (TimeInterval) -> Void = { _ in }

    public init(
        words: [Word], time: TimeInterval, seek: @escaping (TimeInterval) -> Void = { _ in }
    ) {
        self.words = words
        self.time = time
        self.seek = seek
    }

    public var body: some View {
        let current = words.lastIndex { $0.start <= time }
        FlowLayout(spacing: 2) {
            ForEach(words.indices, id: \.self) { index in
                let isNow = index == current
                Text(words[index].text)
                    .font(DS.Typeface.title3)
                    .foregroundStyle(
                        isNow ? DS.Palette.onInverse
                            : index < current ?? -1 ? DS.Palette.textPrimary : DS.Palette.textMuted
                    )
                    .padding(.horizontal, 5).padding(.vertical, 2)
                    .background(
                        isNow ? DS.Palette.inverse : .clear,
                        in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                    .onTapGesture { seek(words[index].start) }
            }
        }
        .animation(DS.Motion.quick, value: current)
        .accessibilityElement()
        .accessibilityLabel(words.map(\.text).joined(separator: " "))
    }
}
