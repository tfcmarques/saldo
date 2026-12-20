import SwiftUI

/// A few named stops on a track, like Off, Low and High. Click a stop or drag.
public struct LevelSlider: View {
    let title: String
    let levels: [String]
    @Binding var level: Int
    @State private var thumb: Thumb
    @State private var width: CGFloat = 0

    public init(_ title: String, levels: [String], level: Binding<Int>) {
        self.title = title
        self.levels = levels
        _level = level
        _thumb = State(initialValue: Thumb(at: level.wrappedValue))
    }

    private var slot: CGFloat { width / CGFloat(max(levels.count, 1)) }

    public var body: some View {
        VStack(spacing: DS.Space.xs) {
            HStack(spacing: 0) {
                ForEach(levels.indices, id: \.self) { _ in
                    Circle().fill(DS.Palette.textMuted).frame(width: 3, height: 3)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 30)
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: DS.Radius.small - 2, style: .continuous)
                    .fill(DS.Palette.inverse)
                    .padding(.vertical, 2)
                    .frame(width: max(0, (thumb.end - thumb.start) * slot))
                    .offset(x: thumb.start * slot)
            }
            .glassFill(
                DS.Palette.textPrimary.opacity(0.06), radius: DS.Radius.small, interactive: false)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { drag in
                    guard slot > 0 else { return }
                    let next = min(max(Int(drag.location.x / slot), 0), levels.count - 1)
                    if next != level { level = next }
                })
            HStack(spacing: 0) {
                ForEach(levels.indices, id: \.self) { index in
                    Text(levels[index])
                        .font(DS.Typeface.caption.weight(index == level ? .semibold : .regular))
                        .foregroundStyle(
                            index == level ? DS.Palette.textPrimary : DS.Palette.textMuted)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .onChange(of: level) { _, next in Thumb.move($thumb, to: next) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(levels[level])
        .accessibilityAdjustableAction { direction in
            let next = level + (direction == .increment ? 1 : -1)
            if levels.indices.contains(next) { level = next }
        }
    }
}
