import SwiftUI

/// Text with another version, like a translation, that the words blur into.
public struct SwapText: View {
    let original: String
    let other: String
    let originalTitle: String
    let otherTitle: String
    @State private var showsOther = false

    public init(original: String, other: String, originalTitle: String, otherTitle: String) {
        self.original = original
        self.other = other
        self.originalTitle = originalTitle
        self.otherTitle = otherTitle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            Text(showsOther ? other : original)
                .id(showsOther)
                .transition(.blurReplace)
                .fixedSize(horizontal: false, vertical: true)
            Button(showsOther ? originalTitle : otherTitle, systemImage: "character.bubble") {
                withAnimation(DS.Motion.flow) { showsOther.toggle() }
            }
            .buttonStyle(.pill(.secondary, compact: true))
        }
    }
}
