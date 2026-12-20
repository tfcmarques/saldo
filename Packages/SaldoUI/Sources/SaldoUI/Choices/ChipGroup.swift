import SwiftUI

/// Wrapping chips. One choice filters a list, several describe something. With a limit, the
/// rest dim once it is reached and refuse with a shake.
public struct ChipGroup<Value: Hashable>: View {
    public struct Chip {
        public let value: Value
        public let title: String
        public var count: Int?

        public init(value: Value, title: String, count: Int? = nil) {
            self.value = value
            self.title = title
            self.count = count
        }
    }

    let chips: [Chip]
    @Binding var selection: Set<Value>
    var limit: Int?
    var allowsSeveral = true
    @State private var refused: [Value: Int] = [:]

    private var isFull: Bool { limit.map { selection.count >= $0 } ?? false }

    public init(
        chips: [Chip], selection: Binding<Set<Value>>, limit: Int? = nil,
        allowsSeveral: Bool = true
    ) {
        self.chips = chips
        _selection = selection
        self.limit = limit
        self.allowsSeveral = allowsSeveral
    }

    public var body: some View {
        FlowLayout {
            ForEach(chips, id: \.value) { chip in
                let isOn = selection.contains(chip.value)
                Button {
                    toggle(chip.value, isOn: isOn)
                } label: {
                    HStack(spacing: 5) {
                        Text(chip.title)
                        if let count = chip.count {
                            Text(count, format: .number).monospacedDigit().opacity(0.6)
                        }
                    }
                }
                .buttonStyle(.pill(isOn ? .primary : .secondary, compact: true))
                .opacity(isFull && !isOn && allowsSeveral ? 0.45 : 1)
                .modifier(Shake(animatableData: CGFloat(refused[chip.value] ?? 0)))
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    private func toggle(_ value: Value, isOn: Bool) {
        if !allowsSeveral {
            withAnimation(DS.Motion.quick) { selection = isOn ? [] : [value] }
        } else if isOn {
            withAnimation(DS.Motion.quick) { _ = selection.remove(value) }
        } else if isFull {
            withAnimation(DS.Motion.isReduced ? nil : .linear(duration: 0.35)) {
                refused[value, default: 0] += 1
            }
        } else {
            withAnimation(DS.Motion.quick) { _ = selection.insert(value) }
        }
    }
}
