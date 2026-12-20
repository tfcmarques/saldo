import SwiftUI

/// Letters down the side of a long list. Click or drag to jump.
public struct LetterRail: View {
    let letters: [String]
    @Binding var current: String
    @State private var isHeld = false
    private let step: CGFloat = 15

    public init(letters: [String], current: Binding<String>) {
        self.letters = letters
        _current = current
    }

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(letters, id: \.self) { letter in
                Text(letter)
                    .font(.system(size: 9, weight: letter == current ? .bold : .medium))
                    .foregroundStyle(letter == current ? DS.Palette.accent : DS.Palette.textSecondary)
                    .frame(width: 20, height: step)
            }
        }
        .padding(.vertical, DS.Space.xxs)
        .glassFill(DS.Palette.surfaceRaised, in: Capsule(), interactive: false)
        .overlay(alignment: .topLeading) {
            if isHeld, let index = letters.firstIndex(of: current) {
                Text(current).font(DS.Typeface.title1)
                    .frame(width: 44, height: 44)
                    .glassFill(DS.Palette.surfaceRaised, interactive: false)
                    .offset(x: -54, y: CGFloat(index) * step - 12)
                    .transition(.scale(scale: 0.5, anchor: .trailing).combined(with: .opacity))
            }
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    withAnimation(DS.Motion.quick) { isHeld = true }
                    let index = min(max(Int((drag.location.y - 4) / step), 0), letters.count - 1)
                    if letters[index] != current { current = letters[index] }
                }
                .onEnded { _ in withAnimation(DS.Motion.quick) { isHeld = false } })
        .accessibilityElement()
        .accessibilityLabel("Sections")
        .accessibilityValue(current)
        .accessibilityAdjustableAction { direction in
            guard let index = letters.firstIndex(of: current) else { return }
            let next = index + (direction == .increment ? 1 : -1)
            if letters.indices.contains(next) { current = letters[next] }
        }
    }
}
