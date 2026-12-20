import SwiftUI

/// A section title that folds its rows away. The chevron points at the rows when they show.
public struct FoldHeader: View {
    let title: String
    @Binding var isOpen: Bool
    let help: String

    public init(title: String, isOpen: Binding<Bool>, help: String) {
        self.title = title
        _isOpen = isOpen
        self.help = help
    }

    public var body: some View {
        Button {
            withAnimation(DS.Motion.flow) { isOpen.toggle() }
        } label: {
            HStack(spacing: DS.Space.xs) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(DS.Palette.textMuted)
                    .rotationEffect(.degrees(isOpen ? 90 : 0))
                SectionLabel(title)
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
        .help(help)
    }
}
