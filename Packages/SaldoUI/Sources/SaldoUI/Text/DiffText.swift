import SwiftUI

/// What changed between two texts, word by word.
public struct DiffText: View {
    let old: String
    let new: String
    var showsRemoved = true

    public init(old: String, new: String, showsRemoved: Bool = true) {
        self.old = old
        self.new = new
        self.showsRemoved = showsRemoved
    }

    public var body: some View {
        Text(marked).animation(DS.Motion.quick, value: showsRemoved)
    }

    private var marked: AttributedString {
        let before = old.split(separator: " ").map(String.init)
        let after = new.split(separator: " ").map(String.init)
        var removed: [Int: String] = [:]
        var inserted = Set<Int>()
        for change in after.difference(from: before) {
            switch change {
            case .remove(let offset, let word, _): removed[offset] = word
            case .insert(let offset, _, _): inserted.insert(offset)
            }
        }
        var words: [AttributedString] = []
        var (i, j) = (0, 0)
        while i < before.count || j < after.count {
            if let word = removed[i] {
                i += 1
                guard showsRemoved else { continue }
                var gone = AttributedString(word)
                gone.strikethroughStyle = .single
                gone.foregroundColor = DS.Palette.textMuted
                words.append(gone)
            } else if j < after.count {
                var word = AttributedString(after[j])
                if inserted.contains(j) {
                    if showsRemoved {
                        word.underlineStyle = .single
                        word.foregroundColor = DS.Palette.accent
                    }
                } else {
                    i += 1
                }
                words.append(word)
                j += 1
            } else {
                break
            }
        }
        return words.reduce(into: AttributedString()) { text, word in
            if !text.characters.isEmpty { text += AttributedString(" ") }
            text += word
        }
    }
}
