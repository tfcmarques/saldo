import SwiftUI

/// Where an answer came from: one button that opens into numbered sources.
public struct ReferenceStack: View {
    public struct Reference: Identifiable {
        public let title: String
        public let detail: String
        public let open: () -> Void

        public init(title: String, detail: String, open: @escaping () -> Void) {
            self.title = title
            self.detail = detail
            self.open = open
        }

        public var id: String { title }
    }

    let references: [Reference]
    @State private var isOpen = false

    public init(references: [Reference]) {
        self.references = references
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            Button {
                withAnimation(DS.Motion.flow) { isOpen.toggle() }
            } label: {
                HStack(spacing: 6) {
                    if !isOpen {
                        HStack(spacing: -6) {
                            ForEach(references.prefix(3)) { Avatar(name: $0.title, size: 18) }
                        }
                    }
                    Text(references.count == 1 ? "1 source" : "\(references.count) sources")
                    Image(systemName: "chevron.down")
                        .font(.system(size: 9, weight: .semibold)).opacity(0.6)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
            }
            .buttonStyle(.pill(.secondary, compact: true))
            .accessibilityValue(isOpen ? "Open" : "Closed")
            if isOpen {
                ForEach(Array(references.enumerated()), id: \.element.id) { index, reference in
                    Button(action: reference.open) {
                        HStack(spacing: DS.Space.s) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(reference.title).font(DS.Typeface.bodyStrong)
                                Text(reference.detail).formHint()
                            }
                            Spacer(minLength: DS.Space.m)
                            ValueFlag(text: (index + 1).formatted())
                        }
                        .surface(padding: DS.Space.s)
                    }
                    .buttonStyle(.plain)
                    .transition(
                        .offset(y: -10).combined(with: .opacity)
                            .animation(DS.Motion.flow.delay(Double(index) * 0.04)))
                }
            }
        }
    }
}
