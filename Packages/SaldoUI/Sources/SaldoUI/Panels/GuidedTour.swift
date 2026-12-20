import SwiftUI

/// The stops of a guided tour, collected from the views marked with `tourStop`.
private struct TourStopsKey: PreferenceKey {
    static let defaultValue: [Int: Anchor<CGRect>] = [:]
    static func reduce(
        value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>]
    ) { value.merge(nextValue()) { $1 } }
}

extension View {
    /// Marks this view as a stop of the `guidedTour` around it.
    public func tourStop(_ index: Int) -> some View {
        anchorPreference(key: TourStopsKey.self, value: .bounds) { [index: $0] }
    }

    /// Walks through the marked views, dimming the rest. `current` is nil when it is over.
    public func guidedTour(_ texts: [String], current: Binding<Int?>) -> some View {
        overlayPreferenceValue(TourStopsKey.self) { stops in
            GeometryReader { geometry in
                if let index = current.wrappedValue, texts.indices.contains(index),
                    let anchor = stops[index]
                {
                    let rect = geometry[anchor].insetBy(dx: -6, dy: -6)
                    Path { path in
                        path.addRect(CGRect(origin: .zero, size: geometry.size))
                        path.addRoundedRect(
                            in: rect,
                            cornerSize: CGSize(
                                width: DS.Radius.control, height: DS.Radius.control))
                    }
                    .fill(.black.opacity(0.45), style: FillStyle(eoFill: true))
                    RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                        .strokeBorder(DS.Palette.accent, lineWidth: 2)
                        .frame(width: rect.width, height: rect.height)
                        .position(x: rect.midX, y: rect.midY)
                    VStack(alignment: .leading, spacing: DS.Space.s) {
                        Text(texts[index]).font(DS.Typeface.body)
                        HStack {
                            Text("\(index + 1) of \(texts.count)").formHint()
                            Spacer()
                            Button("Skip") { current.wrappedValue = nil }
                                .buttonStyle(.pill(.tertiary, compact: true))
                            Button(index == texts.count - 1 ? "Done" : "Next") {
                                current.wrappedValue = index == texts.count - 1 ? nil : index + 1
                            }
                            .buttonStyle(.pill(.primary, compact: true))
                        }
                    }
                    .padding(DS.Space.m)
                    .frame(width: 250)
                    .glassFill(DS.Palette.surfaceRaised, radius: 18, interactive: false)
                    .position(
                        x: min(max(rect.midX, 133), max(geometry.size.width - 133, 133)),
                        y: rect.maxY + 130 < geometry.size.height ? rect.maxY + 64 : rect.minY - 64)
                }
            }
            .animation(DS.Motion.flow, value: current.wrappedValue)
        }
    }
}
