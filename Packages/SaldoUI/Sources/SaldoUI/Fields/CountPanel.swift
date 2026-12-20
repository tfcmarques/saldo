import SwiftUI

/// Counts of a few kinds in one button, like two adults and one child.
public struct CountPanel: View {
    public struct Kind: Identifiable {
        public let title: String
        public var detail = ""
        public var range = 0...9

        public init(title: String, detail: String = "", range: ClosedRange<Int> = 0...9) {
            self.title = title
            self.detail = detail
            self.range = range
        }

        public var id: String { title }
    }

    let kinds: [Kind]
    @Binding var counts: [String: Int]
    let summary: ([String: Int]) -> String
    @State private var isOpen = false

    public init(
        kinds: [Kind], counts: Binding<[String: Int]>,
        summary: @escaping ([String: Int]) -> String
    ) {
        self.kinds = kinds
        _counts = counts
        self.summary = summary
    }

    public var body: some View {
        Button {
            isOpen.toggle()
        } label: {
            HStack(spacing: DS.Space.xxs) {
                Text(summary(counts))
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .semibold)).opacity(0.6)
            }
        }
        .buttonStyle(.pill(.secondary, compact: true))
        .popover(isPresented: $isOpen, arrowEdge: .bottom) {
            VStack(spacing: DS.Space.s) {
                ForEach(kinds) { kind in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(kind.title).font(DS.Typeface.bodyStrong)
                            if !kind.detail.isEmpty { Text(kind.detail).formHint() }
                        }
                        Spacer(minLength: DS.Space.l)
                        NumberScrubber(
                            title: kind.title,
                            value: Binding(
                                get: { counts[kind.id] ?? kind.range.lowerBound },
                                set: { counts[kind.id] = $0 }),
                            range: kind.range)
                    }
                }
            }
            .padding(DS.Space.m)
        }
    }
}
