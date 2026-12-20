import SwiftUI

/// Text arriving as it is written, with each new word fading in and a caret at the end.
public struct TypedText: View {
    /// Everything written so far.
    let text: String
    let isWriting: Bool

    public init(text: String, isWriting: Bool) {
        self.text = text
        self.isWriting = isWriting
    }

    public var body: some View {
        let words = text.split(separator: " ").map(String.init)
        FlowLayout(spacing: 4) {
            ForEach(words.indices, id: \.self) { Text(words[$0]).transition(.opacity) }
            if isWriting {
                RoundedRectangle(cornerRadius: 2).fill(DS.Palette.accent)
                    .frame(width: 7, height: 14)
            }
        }
        .animation(DS.Motion.quick, value: words.count)
        .accessibilityElement()
        .accessibilityLabel(text)
    }
}
