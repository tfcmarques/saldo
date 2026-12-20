import SwiftUI

/// Pause for something that is running. Pausing splits it into Resume and Finish.
public struct PauseControl: View {
    @Binding var isRunning: Bool
    let finish: () -> Void

    public init(isRunning: Binding<Bool>, finish: @escaping () -> Void) {
        _isRunning = isRunning
        self.finish = finish
    }

    public var body: some View {
        HStack(spacing: DS.Space.xs) {
            Button(
                isRunning ? "Pause" : "Resume", systemImage: isRunning ? "pause.fill" : "play.fill"
            ) {
                withAnimation(DS.Motion.flow) { isRunning.toggle() }
            }
            .buttonStyle(.pill(.secondary))
            if !isRunning {
                Button("Finish", systemImage: "stop.fill", action: finish)
                    .buttonStyle(.pill(.primary))
                    .transition(.scale(scale: 0.5, anchor: .leading).combined(with: .opacity))
            }
        }
    }
}
