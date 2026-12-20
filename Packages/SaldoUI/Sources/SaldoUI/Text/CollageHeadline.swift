import SwiftUI

/// A headline with small tilted pictures between its words.
public struct CollageHeadline: View {
    public enum Piece {
        case words(String)
        case picture(systemImage: String, tint: Color)
    }

    let pieces: [Piece]
    @State private var isShown = false

    public init(pieces: [Piece]) {
        self.pieces = pieces
    }

    private var parts: [Piece] {
        pieces.flatMap { piece -> [Piece] in
            guard case .words(let text) = piece else { return [piece] }
            return text.split(separator: " ").map { .words(String($0)) }
        }
    }

    public var body: some View {
        FlowLayout(spacing: 9) {
            ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                Group {
                    switch part {
                    case .words(let word): Text(word).font(DS.Typeface.figure)
                    case .picture(let image, let tint):
                        Image(systemName: image)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 42, height: 32)
                            .background(tint, in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.white, lineWidth: 2))
                            .shadow(color: .black.opacity(0.16), radius: 4, y: 2)
                            .rotationEffect(.degrees(index.isMultiple(of: 2) ? -6 : 5))
                            .accessibilityHidden(true)
                    }
                }
                .offset(y: isShown ? 0 : 12)
                .opacity(isShown ? 1 : 0)
                .animation(DS.Motion.flow.delay(Double(index) * 0.04), value: isShown)
            }
        }
        .onAppear { isShown = true }
    }
}
