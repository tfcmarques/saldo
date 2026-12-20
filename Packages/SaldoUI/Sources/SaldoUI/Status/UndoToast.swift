import SwiftUI

/// Offers to bring back what was just deleted. A ring shows the time left, and it waits while
/// the pointer is on it.
public struct UndoToast: View {
    let title: String
    let seconds: Double
    let undo: () -> Void
    let dismiss: () -> Void
    @State private var left = 1.0
    @State private var isHovered = false
    private let tick = 0.1

    public init(
        title: String, seconds: Double = 6, undo: @escaping () -> Void,
        dismiss: @escaping () -> Void
    ) {
        self.title = title
        self.seconds = seconds
        self.undo = undo
        self.dismiss = dismiss
    }

    public var body: some View {
        HStack(spacing: DS.Space.s) {
            Circle().stroke(DS.Palette.textPrimary.opacity(0.12), lineWidth: 2)
                .overlay {
                    Circle().trim(from: 0, to: left)
                        .stroke(DS.Palette.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: tick), value: left)
                }
                .frame(width: 14, height: 14)
                .accessibilityHidden(true)
            Text(title)
                .font(DS.Typeface.bodyStrong)
                .foregroundStyle(DS.Palette.textPrimary)
            Button("Undo", systemImage: "arrow.uturn.backward", action: undo)
                .buttonStyle(.pill(.primary, compact: true))
                .help("Bring it back (⌘Z)")
        }
        .padding(.leading, DS.Space.m)
        .padding([.vertical, .trailing], DS.Space.xs)
        .glassFill(DS.Palette.surfaceRaised, radius: DS.Radius.control + 4, interactive: false)
        .shadow(color: .black.opacity(0.14), radius: 14, y: 6)
        .onHover { isHovered = $0 }
        .task(id: isHovered) {
            while !isHovered, left > 0 {
                try? await Task.sleep(for: .seconds(tick))
                if Task.isCancelled { return }
                left = max(left - tick / seconds, 0)
            }
            if left <= 0 { dismiss() }
        }
    }
}
