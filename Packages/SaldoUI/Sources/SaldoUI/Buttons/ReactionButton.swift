import SwiftUI

/// Like or keep something. The count rolls and the symbol fills.
public struct ReactionButton: View {
    let title: String
    var systemImage = "heart"
    let count: Int
    @Binding var isOn: Bool

    public init(title: String, systemImage: String = "heart", count: Int, isOn: Binding<Bool>) {
        self.title = title
        self.systemImage = systemImage
        self.count = count
        _isOn = isOn
    }

    public var body: some View {
        Button {
            withAnimation(DS.Motion.flow) { isOn.toggle() }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: isOn ? "\(systemImage).fill" : systemImage)
                    .foregroundStyle(isOn ? DS.Palette.accent : DS.Palette.textSecondary)
                    .symbolEffect(.bounce, value: isOn)
                Text(count + (isOn ? 1 : 0), format: .number)
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
        }
        .buttonStyle(.pill(.secondary, compact: true))
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .help(title)
    }
}
