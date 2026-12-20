import Charts
import SwiftUI

/// Amounts over time as step lines, each with a fill in its colour fading out below it. Pointing
/// anywhere reads that day. The pointer's state lives
/// here, so moving it never rebuilds the data.
public struct HistoryChart: View {
    public struct Series: Identifiable {
        public let id: String
        public let title: String
        public let color: Color

        public init(id: String, title: String, color: Color) {
            self.id = id
            self.title = title
            self.color = color
        }
    }

    public struct Point: Identifiable {
        public let seriesID: String
        public let date: Date
        public let value: Double

        public init(seriesID: String, date: Date, value: Double) {
            self.seriesID = seriesID
            self.date = date
            self.value = value
        }

        public var id: String { "\(seriesID) \(date.timeIntervalSinceReferenceDate) \(value)" }
    }

    private struct Reading: Equatable {
        let title: String
        let date: Date
        let value: Double
        let location: CGPoint
    }

    let series: [Series]
    let points: [Point]
    let marksEnds: Bool
    let format: (Double) -> String
    let formatDate: (Date) -> String
    @State private var reading: Reading?

    /// - Parameters:
    ///   - points: Oldest first within each series.
    ///   - marksEnds: For a single line, a dotted line where it started and a dot where it is now.
    public init(
        series: [Series], points: [Point], marksEnds: Bool = false,
        format: @escaping (Double) -> String,
        formatDate: @escaping (Date) -> String = { $0.formatted(date: .abbreviated, time: .omitted) }
    ) {
        self.series = series
        self.points = points
        self.marksEnds = marksEnds
        self.format = format
        self.formatDate = formatDate
    }

    public var body: some View {
        Chart {
            if marksEnds, let first = points.first {
                // Where the period started, so the line reads as above or below it.
                RuleMark(y: .value("At the start", first.value))
                    .lineStyle(StrokeStyle(lineWidth: 1, lineCap: .round, dash: [1, 4]))
                    .foregroundStyle(DS.Palette.textMuted)
                    .accessibilityHidden(true)
            }
            if let reading {
                RuleMark(x: .value("Date", reading.date))
                    .lineStyle(StrokeStyle(lineWidth: 1))
                    .foregroundStyle(DS.Palette.textMuted)
                    .accessibilityHidden(true)
            }
            if let floor {
                ForEach(points) { point in
                    AreaMark(
                        x: .value("Date", point.date),
                        yStart: .value("Amount", floor), yEnd: .value("Amount", point.value),
                        series: .value("Series", point.seriesID)
                    )
                    .interpolationMethod(.stepEnd)
                    .foregroundStyle(fill(for: point.seriesID))
                    .accessibilityHidden(true)
                }
            }
            ForEach(points) { point in
                LineMark(
                    x: .value("Date", point.date), y: .value("Amount", point.value),
                    series: .value("Series", point.seriesID)
                )
                .interpolationMethod(.stepEnd)
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .foregroundStyle(by: .value("Series", point.seriesID))
            }
            // After the lines, so it draws on top of them: the reading, or today.
            if let reading {
                marker(date: reading.date, value: reading.value)
            } else if marksEnds, let last = points.last {
                marker(date: last.date, value: last.value)
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                AxisValueLabel().foregroundStyle(DS.Palette.textMuted)
            }
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartYAxis { quietYAxis() }
        .chartForegroundStyleScale(domain: series.map(\.id), range: series.map(\.color))
        .chartLegend(.hidden)
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Rectangle()
                    .fill(.clear)
                    .contentShape(Rectangle())
                    .onContinuousHover { phase in
                        var next: Reading?
                        if case .active(let location) = phase {
                            next = read(at: location, proxy: proxy, geometry: geometry)
                        }
                        if reading != next { reading = next }
                    }
                if let reading {
                    ChartTooltip(
                        title: reading.title, value: format(reading.value),
                        detail: formatDate(reading.date)
                    )
                    .position(chartTooltipPosition(reading.location, in: geometry.size))
                }
            }
        }
    }

    /// Fainter with several lines, where the fills overlap.
    private func fill(for seriesID: String) -> LinearGradient {
        let color = series.first { $0.id == seriesID }?.color ?? DS.Palette.textPrimary
        let strength = series.count == 1 ? 0.16 : 0.1
        return LinearGradient(
            colors: [color.opacity(strength), color.opacity(0)], startPoint: .top,
            endPoint: .bottom)
    }

    /// Where the fill ends: a little under the lowest amount, so the lowest stretch still has
    /// some. Not zero, which would stretch the scale down to it.
    private var floor: Double? {
        guard let low = points.map(\.value).min(), let high = points.map(\.value).max()
        else { return nil }
        let floor = low - max((high - low) * 0.15, abs(low) * 0.005, 1)
        // Never below zero when nothing is: the scale would grow a negative half for nothing.
        return low >= 0 ? max(floor, 0) : floor
    }

    private func marker(date: Date, value: Double) -> some ChartContent {
        PointMark(x: .value("Date", date), y: .value("Amount", value))
            .symbolSize(70)
            .foregroundStyle(DS.Palette.accent)
            .accessibilityHidden(true)
    }

    /// The amount on the pointer's day. With several lines, the one nearest the pointer.
    private func read(
        at location: CGPoint, proxy: ChartProxy, geometry: GeometryProxy
    ) -> Reading? {
        guard let plotFrame = proxy.plotFrame else { return nil }
        let frame = geometry[plotFrame]
        guard frame.insetBy(dx: -4, dy: 0).contains(location),
            let date: Date = proxy.value(atX: location.x - frame.minX)
        else { return nil }
        return series.compactMap { line -> (reading: Reading, distance: CGFloat)? in
            // Amounts hold until the next point, so the last one on or before the day counts.
            guard
                let point = points.last(where: { $0.seriesID == line.id && $0.date <= date }),
                let x = proxy.position(forX: point.date),
                let y = proxy.position(forY: point.value)
            else { return nil }
            let anchor = CGPoint(x: frame.minX + x, y: frame.minY + y)
            return (
                Reading(title: line.title, date: point.date, value: point.value, location: anchor),
                abs(anchor.y - location.y)
            )
        }
        .min { $0.distance < $1.distance }?.reading
    }
}
