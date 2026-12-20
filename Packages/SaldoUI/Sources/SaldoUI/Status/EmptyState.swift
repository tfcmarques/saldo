import SwiftUI

/// Nothing to show yet, or nothing that matches: what this is, and what to do about it.
public struct EmptyState<Actions: View>: View {
    let title: String
    let systemImage: String
    var message = ""
    @ViewBuilder var actions: Actions

    public init(
        title: String, systemImage: String, message: String = "",
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = title
        self.systemImage = systemImage
        self.message = message
        self.actions = actions()
    }

    public var body: some View {
        VStack(spacing: DS.Space.m) {
            IconTile(systemName: systemImage, tint: DS.Palette.textSecondary, size: 56)
            VStack(spacing: DS.Space.xxs) {
                Text(title)
                    .font(DS.Typeface.title2)
                    .foregroundStyle(DS.Palette.textPrimary)
                if !message.isEmpty {
                    Text(message)
                        .font(DS.Typeface.small)
                        .foregroundStyle(DS.Palette.textSecondary)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: 340)
            actions
        }
        .padding(DS.Space.l)
        .frame(maxWidth: .infinity)
    }
}

extension EmptyState where Actions == EmptyView {
    public init(title: String, systemImage: String, message: String = "") {
        self.init(title: title, systemImage: systemImage, message: message) { EmptyView() }
    }
}
