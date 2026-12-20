import SwiftUI

/// A button for work that takes a moment. It shows the work in its own label, then the result,
/// and goes back to its title so a failure can be tried again.
public struct AsyncButton: View {
    public enum Phase { case idle, working, done, failed }

    let title: String
    var systemImage: String?
    var workingTitle = "Working"
    var doneTitle = "Done"
    var failedTitle = "Try again"
    /// Throws when it did not work.
    let action: () async throws -> Void
    @State private var phase = Phase.idle
    @State private var shakes = 0

    public init(
        title: String, systemImage: String? = nil, workingTitle: String = "Working",
        doneTitle: String = "Done", failedTitle: String = "Try again",
        action: @escaping () async throws -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.workingTitle = workingTitle
        self.doneTitle = doneTitle
        self.failedTitle = failedTitle
        self.action = action
    }

    public var body: some View {
        Button {
            run()
        } label: {
            HStack(spacing: DS.Space.xs) {
                if phase != .idle {
                    StatusRing(phase: phase, size: 15, lineWidth: 2)
                } else if let systemImage {
                    Image(systemName: systemImage).foregroundStyle(DS.Palette.accent)
                }
                Text(label).contentTransition(.opacity)
            }
        }
        .buttonStyle(.pill(.primary))
        .allowsHitTesting(phase == .idle || phase == .failed)
        .modifier(Shake(animatableData: CGFloat(shakes)))
        .animation(DS.Motion.flow, value: phase)
        .accessibilityLabel(label)
    }

    private var label: String {
        switch phase {
        case .idle: title
        case .working: workingTitle
        case .done: doneTitle
        case .failed: failedTitle
        }
    }

    private func run() {
        phase = .working
        Task {
            do {
                try await action()
                phase = .done
                try? await Task.sleep(for: .seconds(1.6))
                phase = .idle
            } catch {
                phase = .failed
                withAnimation(DS.Motion.isReduced ? nil : .linear(duration: 0.35)) { shakes += 1 }
            }
        }
    }
}
