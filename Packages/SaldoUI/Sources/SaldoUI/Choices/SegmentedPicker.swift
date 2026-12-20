import SwiftUI

/// A choice between a few short options, all visible. Click, drag across, or use the arrow
/// keys. For more than five options or long names use `PillPicker`.
public struct SegmentedPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [PillOption<Value>]
    @State private var thumb: Thumb
    @State private var width: CGFloat = 0
    @Environment(\.isEnabled) private var isEnabled

    public init(_ title: String, selection: Binding<Value>, options: [PillOption<Value>]) {
        self.title = title
        _selection = selection
        self.options = options
        let index = options.firstIndex { $0.value == selection.wrappedValue } ?? 0
        _thumb = State(initialValue: Thumb(at: index))
    }

    private var selectedIndex: Int { options.firstIndex { $0.value == selection } ?? 0 }

    public var body: some View {
        let slot = width / CGFloat(max(options.count, 1))
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                ZStack {
                    // Every slot is as wide as the longest label, so the thumb never resizes.
                    ForEach(options, id: \.value) { Text($0.label).hidden() }
                    Text(option.label)
                        .foregroundStyle(
                            option.value == selection ? DS.Palette.onInverse : DS.Palette.textSecondary)
                }
                .padding(.horizontal, DS.Space.s)
                .padding(.vertical, 5)
            }
        }
        .font(DS.Typeface.small.weight(.medium))
        .lineLimit(1)
        .fixedSize()
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .background(alignment: .leading) {
            RoundedRectangle(cornerRadius: DS.Radius.small - 2, style: .continuous)
                .fill(DS.Palette.inverse)
                .frame(width: max(0, (thumb.end - thumb.start) * slot))
                .offset(x: thumb.start * slot)
        }
        .padding(2)
        .glassFill(
            DS.Palette.textPrimary.opacity(0.06), radius: DS.Radius.small, interactive: false)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0).onChanged { drag in
                guard isEnabled, slot > 0 else { return }
                let index = min(max(Int((drag.location.x - 2) / slot), 0), options.count - 1)
                if options[index].value != selection { selection = options[index].value }
            }
        )
        .opacity(isEnabled ? 1 : 0.4)
        .focusable(interactions: .activate)
        .onMoveCommand { direction in
            let step = direction == .left ? -1 : direction == .right ? 1 : 0
            let index = selectedIndex + step
            if step != 0, options.indices.contains(index) { selection = options[index].value }
        }
        .onChange(of: selectedIndex) { _, index in Thumb.move($thumb, to: index) }
        .accessibilityRepresentation {
            Picker(title, selection: $selection) {
                ForEach(options, id: \.value) { Text($0.label).tag($0.value) }
            }
            .pickerStyle(.segmented)
        }
    }
}
