import SwiftUI

/// A paragraph cut to a few lines, with a button only when there is more to read.
public struct ClampedText: View {
    let text: String
    var lines = 2
    @State private var isOpen = false
    @State private var fullHeight: CGFloat = 0
    @State private var cutHeight: CGFloat = 0

    public init(text: String, lines: Int = 2) {
        self.text = text
        self.lines = lines
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.xxs) {
            Text(text)
                .lineLimit(isOpen ? nil : lines)
                .fixedSize(horizontal: false, vertical: true)
                .background {
                    // The same text uncut and cut, unseen, to learn whether anything is missing.
                    ZStack {
                        Text(text).fixedSize(horizontal: false, vertical: true)
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                                fullHeight = $0
                            }
                        Text(text).lineLimit(lines).fixedSize(horizontal: false, vertical: true)
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                                cutHeight = $0
                            }
                    }
                    .hidden()
                }
            if fullHeight > cutHeight + 1 {
                Button(isOpen ? "Less" : "More") {
                    withAnimation(DS.Motion.flow) { isOpen.toggle() }
                }
                .buttonStyle(.pill(.secondary, compact: true))
            }
        }
    }
}
