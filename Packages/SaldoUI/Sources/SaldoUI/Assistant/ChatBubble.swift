import SwiftUI

/// One side of a conversation: ink for the person, plain for the answer.
public struct ChatBubble: View {
    let text: String
    let isMine: Bool

    public init(text: String, isMine: Bool) {
        self.text = text
        self.isMine = isMine
    }

    public var body: some View {
        Text(text)
            .foregroundStyle(isMine ? DS.Palette.onInverse : DS.Palette.textPrimary)
            .padding(.horizontal, DS.Space.s).padding(.vertical, DS.Space.xs)
            .background(
                isMine ? DS.Palette.inverse : DS.Palette.textPrimary.opacity(0.07),
                in: UnevenRoundedRectangle(
                    topLeadingRadius: 16, bottomLeadingRadius: isMine ? 16 : 5,
                    bottomTrailingRadius: isMine ? 5 : 16, topTrailingRadius: 16,
                    style: .continuous))
            .frame(maxWidth: .infinity, alignment: isMine ? .trailing : .leading)
    }
}
