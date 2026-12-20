import SwiftUI

/// Where you are in a few pages. Click or drag along it.
public struct PageMarks: View {
    let count: Int
    @Binding var current: Int

    public init(count: Int, current: Binding<Int>) {
        self.count = count
        _current = current
    }

    public var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { page in
                Capsule()
                    .fill(page == current ? DS.Palette.accent : DS.Palette.textMuted.opacity(0.4))
                    .frame(width: page == current ? 20 : 7, height: 7)
            }
        }
        .animation(DS.Motion.flow, value: current)
        .padding(6)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0).onChanged { drag in
                let next = min(max(Int((drag.location.x - 6) / 14), 0), count - 1)
                if next != current { current = next }
            })
        .accessibilityElement()
        .accessibilityLabel("Page")
        .accessibilityValue("\(current + 1) of \(count)")
        .accessibilityAdjustableAction { direction in
            let next = current + (direction == .increment ? 1 : -1)
            if (0..<count).contains(next) { current = next }
        }
    }
}
