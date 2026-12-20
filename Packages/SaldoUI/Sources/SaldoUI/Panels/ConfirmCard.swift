import SwiftUI

/// A question that has to be answered, as a card in the page.
public struct ConfirmCard: View {
    let title: String
    let message: String
    let systemImage: String
    let confirmTitle: String
    var isDestructive = false
    let confirm: () -> Void
    let cancel: () -> Void

    public init(
        title: String, message: String, systemImage: String, confirmTitle: String,
        isDestructive: Bool = false, confirm: @escaping () -> Void, cancel: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.systemImage = systemImage
        self.confirmTitle = confirmTitle
        self.isDestructive = isDestructive
        self.confirm = confirm
        self.cancel = cancel
    }

    public var body: some View {
        VStack(spacing: DS.Space.m) {
            IconTile(
                systemName: systemImage,
                tint: isDestructive ? DS.Palette.danger : DS.Palette.textPrimary, size: 48)
            VStack(spacing: DS.Space.xxs) {
                Text(title).font(DS.Typeface.title2)
                Text(message).font(DS.Typeface.small).foregroundStyle(DS.Palette.textSecondary)
            }
            .multilineTextAlignment(.center)
            HStack(spacing: DS.Space.xs) {
                Button("Cancel", role: .cancel, action: cancel)
                    .buttonStyle(.pill(.secondary))
                    .keyboardShortcut(.cancelAction)
                if isDestructive {
                    HoldButton(
                        title: "Hold to \(confirmTitle.lowercased())", systemImage: "trash",
                        onClick: {}, onHold: confirm)
                } else {
                    Button(confirmTitle, action: confirm)
                        .buttonStyle(.pill(.primary))
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .frame(width: 280)
        .padding(DS.Space.l)
        .glassFill(DS.Palette.surfaceRaised, radius: DS.Radius.card, interactive: false)
        .accessibilityAddTraits(.isModal)
    }
}
