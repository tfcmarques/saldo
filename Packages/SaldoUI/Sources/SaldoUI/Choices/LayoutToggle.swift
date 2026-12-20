import SwiftUI

/// Switches a collection between rows and tiles. Give items a `matchedGeometryEffect` and they
/// travel from one layout to the other.
public struct LayoutToggle: View {
    @Binding var showsGrid: Bool

    public init(showsGrid: Binding<Bool>) {
        _showsGrid = showsGrid
    }

    public var body: some View {
        HStack(spacing: 2) {
            choice("List", "list.bullet", isOn: !showsGrid) { showsGrid = false }
            choice("Grid", "square.grid.2x2", isOn: showsGrid) { showsGrid = true }
        }
        .padding(2)
        .glassFill(
            DS.Palette.textPrimary.opacity(0.06), radius: DS.Radius.small, interactive: false)
    }

    private func choice(
        _ title: String, _ image: String, isOn: Bool, action: @escaping () -> Void
    ) -> some View {
        Button {
            withAnimation(DS.Motion.flow, action)
        } label: {
            Image(systemName: image)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(isOn ? DS.Palette.onInverse : DS.Palette.textSecondary)
                .frame(width: 32, height: 26)
                .background(
                    isOn ? DS.Palette.inverse : .clear,
                    in: RoundedRectangle(cornerRadius: DS.Radius.small - 2, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .help(title)
    }
}
