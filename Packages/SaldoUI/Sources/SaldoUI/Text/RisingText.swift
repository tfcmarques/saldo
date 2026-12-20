import SwiftUI

/// A headline that rises into place word by word, with ink behind the phrase that matters.
public struct RisingText: View {
    let text: String
    var emphasis = ""
    @State private var isShown = false

    public init(text: String, emphasis: String = "") {
        self.text = text
        self.emphasis = emphasis
    }

    public var body: some View {
        let words = text.split(separator: " ").map(String.init)
        let marked = Set(emphasis.split(separator: " ").map(String.init))
        FlowLayout(spacing: 6) {
            ForEach(words.indices, id: \.self) { index in
                let isMarked = marked.contains(words[index])
                Text(words[index])
                    .font(DS.Typeface.figure)
                    .foregroundStyle(
                        isMarked && isShown ? DS.Palette.onInverse : DS.Palette.textPrimary
                    )
                    .padding(.horizontal, isMarked ? 7 : 0)
                    .background(alignment: .leading) {
                        if isMarked {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(DS.Palette.inverse)
                                .scaleEffect(x: isShown ? 1 : 0, anchor: .leading)
                                .animation(DS.Motion.trailingEdge.delay(0.5), value: isShown)
                        }
                    }
                    .offset(y: isShown ? 0 : 34)
                    .clipped()
                    .animation(DS.Motion.flow.delay(Double(index) * 0.05), value: isShown)
            }
        }
        .onAppear { isShown = true }
        .accessibilityElement()
        .accessibilityLabel(text)
    }
}
