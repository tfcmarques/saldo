import SwiftUI

extension EnvironmentValues {
    /// What the person is searching for. `HighlightedText` below it marks the matches.
    @Entry public var searchTerm = ""
}

/// Text that marks where it matches the current search, so a result shows why it is there.
public struct HighlightedText: View {
    let text: String
    @Environment(\.searchTerm) private var searchTerm

    public init(_ text: String) { self.text = text }

    public var body: some View { Text(marked) }

    private var marked: AttributedString {
        var result = AttributedString(text)
        let term = searchTerm.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return result }
        var start = text.startIndex
        // The same comparison the Ledger filters with.
        while let match = text.range(
            of: term, options: .caseInsensitive, range: start..<text.endIndex, locale: .current)
        {
            if let range = Range(match, in: result) {
                result[range].backgroundColor = DS.Palette.textPrimary.opacity(0.16)
                result[range].foregroundColor = DS.Palette.textPrimary
            }
            start = match.upperBound
        }
        return result
    }
}
