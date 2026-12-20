import Charts
import SwiftUI

/// Parts of a whole as a ring with its list. Pointing at a part, or its row, lifts it and shows
/// its amount and share in the middle.
public struct BreakdownRing: View {
    public struct Part: Identifiable {
        public let title: String
        public let amount: Double
        public let color: Color

        public init(title: String, amount: Double, color: Color) {
            self.title = title
            self.amount = amount
            self.color = color
        }

        public var id: String { title }
    }

    let parts: [Part]
    let totalTitle: String
    let axis: Axis
    let columnWidth: CGFloat?
    let format: (Double) -> String
    let pick: ((Part) -> Void)?
    /// The part under the pointer, on the ring or in the list.
    @State private var pointed: String?

    /// - Parameters:
    ///   - axis: Where the list goes: beside the ring, or under it.
    ///   - columnWidth: Lays the list out in as many columns of at least this width as fit,
    ///     for a long list. Nil for one column.
    ///   - pick: Called with the part whose slice or row is clicked.
    public init(
        parts: [Part], totalTitle: String = "total", axis: Axis = .horizontal,
        columnWidth: CGFloat? = nil,
        format: @escaping (Double) -> String, pick: ((Part) -> Void)? = nil
    ) {
        self.parts = parts
        self.totalTitle = totalTitle
        self.axis = axis
        self.columnWidth = columnWidth
        self.format = format
        self.pick = pick
    }

    private var total: Double { parts.reduce(0) { $0 + $1.amount } }

    public var body: some View {
        let layout =
            axis == .horizontal
            ? AnyLayout(HStackLayout(spacing: DS.Space.s))
            : AnyLayout(VStackLayout(spacing: DS.Space.m))
        layout {
            ring.frame(width: 132, height: 132)
            Group {
                if let columnWidth {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: columnWidth), spacing: DS.Space.l)],
                        spacing: 2
                    ) { ForEach(parts) { row($0) } }
                } else {
                    VStack(spacing: 2) { ForEach(parts) { row($0) } }
                }
            }
                // The fill reaches past the text, so the text stays on the container's edge.
                .padding(.horizontal, axis == .vertical ? -DS.Space.xs : 0)
        }
        .animation(DS.Motion.quick, value: pointed)
    }

    private var ring: some View {
        Chart(parts) { part in
            let isLifted = part.id == pointed
            SectorMark(
                angle: .value("Amount", part.amount), innerRadius: .ratio(0.68),
                outerRadius: .ratio(isLifted ? 1 : 0.94), angularInset: 1.5
            )
            .cornerRadius(4)
            .foregroundStyle(part.color)
            .opacity(pointed == nil || isLifted ? 1 : 0.35)
            .accessibilityLabel(part.title)
            .accessibilityValue(format(part.amount))
        }
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Rectangle().fill(.clear).contentShape(Rectangle())
                    .onContinuousHover { phase in
                        var next: String?
                        if case .active(let place) = phase {
                            next = part(at: place, proxy: proxy, geometry: geometry)
                        }
                        if pointed != next { pointed = next }
                    }
                    .onTapGesture { place in
                        let id = part(at: place, proxy: proxy, geometry: geometry)
                        if let chosen = parts.first(where: { $0.id == id }) { pick?(chosen) }
                    }
            }
        }
        .overlay {
            let part = parts.first { $0.id == pointed }
            VStack(spacing: 2) {
                Text(format(part?.amount ?? total))
                    .font(DS.Typeface.title3.monospacedDigit())
                    .minimumScaleFactor(0.6)
                Text(
                    part.map {
                        ($0.amount / total).formatted(.percent.precision(.fractionLength(0)))
                    } ?? totalTitle
                )
                .font(DS.Typeface.micro)
                .foregroundStyle(DS.Palette.textSecondary)
            }
            .lineLimit(1)
            .frame(maxWidth: 82)
            .allowsHitTesting(false)
        }
    }

    private func row(_ part: Part) -> some View {
        HStack(spacing: DS.Space.xs) {
            RoundedRectangle(cornerRadius: 3, style: .continuous).fill(part.color)
                .frame(width: 9, height: 9)
            Text(part.title)
            Spacer(minLength: DS.Space.xs)
            Text(format(part.amount)).fontWeight(.medium).monospacedDigit()
        }
        .font(DS.Typeface.small)
        .lineLimit(1)
        .padding(.horizontal, DS.Space.xs)
        .padding(.vertical, 3)
        .background(
            DS.Palette.textPrimary.opacity(pointed == part.id ? 0.07 : 0),
            in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .contentShape(Rectangle())
        .onHover { inside in
            if inside { pointed = part.id } else if pointed == part.id { pointed = nil }
        }
        .onTapGesture { pick?(part) }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(pick == nil ? [] : .isButton)
    }

    private func part(at place: CGPoint, proxy: ChartProxy, geometry: GeometryProxy) -> String? {
        guard total > 0, let plotFrame = proxy.plotFrame else { return nil }
        let frame = geometry[plotFrame]
        let dx = place.x - frame.midX
        let dy = place.y - frame.midY
        let outer = min(frame.width, frame.height) / 2
        guard (outer * 0.5...outer * 1.08).contains(hypot(dx, dy)) else { return nil }
        // Clockwise from the top, the way the ring is drawn.
        var angle = atan2(dx, -dy)
        if angle < 0 { angle += 2 * .pi }
        var covered = 0.0
        return parts.first { part in
            covered += part.amount / total
            return angle / (2 * .pi) <= covered
        }?.id
    }
}
