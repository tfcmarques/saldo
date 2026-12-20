import SwiftUI

/// Names the part of a long page being read and how far along it is, with a way back up.
public struct ReadingIsland: View {
    let title: String
    /// From 0 to 1.
    let progress: Double
    let backToTop: () -> Void

    public init(title: String, progress: Double, backToTop: @escaping () -> Void) {
        self.title = title
        self.progress = progress
        self.backToTop = backToTop
    }

    public var body: some View {
        HStack(spacing: DS.Space.s) {
            Circle().stroke(DS.Palette.textPrimary.opacity(0.12), lineWidth: 2.5)
                .overlay {
                    Circle().trim(from: 0, to: progress)
                        .stroke(
                            DS.Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                }
                .frame(width: 16, height: 16)
            Text(title).font(DS.Typeface.bodyStrong)
                .contentTransition(.opacity)
            if progress > 0.1 {
                Button("Back to top", systemImage: "arrow.up", action: backToTop)
                    .buttonStyle(.icon)
                    .help("Back to top")
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.leading, DS.Space.s)
        .padding(.trailing, progress > 0.1 ? DS.Space.xxs : DS.Space.s)
        .frame(height: 36)
        .glassFill(DS.Palette.surfaceRaised, interactive: false)
        .animation(DS.Motion.flow, value: title)
        .animation(DS.Motion.flow, value: progress > 0.1)
        .accessibilityElement(children: .contain)
        .accessibilityValue(progress.formatted(.percent.precision(.fractionLength(0))))
    }
}
