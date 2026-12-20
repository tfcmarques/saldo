import SwiftUI

/// How something ended, filling the space it had: the ring, what happened and the next step.
public struct OutcomeView<Actions: View>: View {
    let phase: AsyncButton.Phase
    let title: String
    let message: String
    @ViewBuilder let actions: Actions
    @State private var isShown = false

    public init(
        phase: AsyncButton.Phase, title: String, message: String,
        @ViewBuilder actions: () -> Actions
    ) {
        self.phase = phase
        self.title = title
        self.message = message
        self.actions = actions()
    }

    public var body: some View {
        VStack(spacing: DS.Space.m) {
            StatusRing(phase: isShown ? phase : .idle, size: 56)
            VStack(spacing: DS.Space.xxs) {
                Text(title).font(DS.Typeface.title2)
                Text(message).font(DS.Typeface.small).foregroundStyle(DS.Palette.textSecondary)
            }
            .multilineTextAlignment(.center)
            actions
        }
        .frame(maxWidth: 320)
        .onAppear { isShown = true }
        .accessibilityElement(children: .contain)
    }
}
