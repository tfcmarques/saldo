import SaldoUI
import SwiftUI

/// Full-height navigation in a narrow floating glass rail: each page an icon with its name under
/// it. Replaces the system's sidebar.
struct Sidebar: View {
    let store: LedgerStore
    let appLock: AppLock
    @Environment(AppRouter.self) private var router
    @Namespace private var highlight

    var body: some View {
        VStack(spacing: DS.Space.s) {
            SaldoMark(size: 36)
                .padding(.top, DS.Space.m)
                .padding(.bottom, DS.Space.s)
                .accessibilityLabel(SaldoBrand.name)

            ForEach(AppSection.main) { item($0) }
            // Ink, not the border colour, which disappears on glass in the dark.
            Rectangle()
                .fill(DS.Palette.textPrimary.opacity(0.15))
                .frame(width: 40, height: 1)
                .padding(.vertical, DS.Space.xxs)
            item(.settings)

            Spacer(minLength: DS.Space.l)

            Button {
                appLock.lock()
            } label: {
                Image(systemName: "lock")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(DS.Palette.textSecondary)
                    .frame(width: 40, height: 40)
                    .background(DS.Palette.textPrimary.opacity(0.08), in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("Lock Saldo (⌘L)")
            .accessibilityLabel("Lock Saldo")

            Avatar(name: store.settings.ownerName, picture: MacUser.picture, size: 36, isOwner: true)
                .help(store.settings.ownerName)
                .padding(.bottom, DS.Space.m)
        }
        .frame(width: 76)
        .frame(maxHeight: .infinity, alignment: .top)
        .glassFill(DS.Palette.surfaceSubtle, radius: DS.Radius.card, interactive: false)
        .padding([.horizontal, .bottom], DS.Space.xs)
        // The window buttons sit above the rail.
        .padding(.top, DS.Layout.chromeTop - DS.Space.s)
        .animation(DS.Motion.flow, value: router.selection)
        .ignoresSafeArea()
    }

    private func item(_ section: AppSection) -> some View {
        Button {
            router.selection = section
        } label: {
            RailItem(
                title: section.rawValue, symbol: section.symbol,
                isSelected: router.selection == section, highlight: highlight)
        }
        .buttonStyle(.plain)
        .help(shortcutHint(for: section))
        .accessibilityLabel(section.rawValue)
        .accessibilityAddTraits(router.selection == section ? .isSelected : [])
    }

    private func shortcutHint(for section: AppSection) -> String {
        if section == .settings { return "Settings (⌘,)" }
        guard let index = AppSection.main.firstIndex(of: section) else { return section.rawValue }
        return "\(section.rawValue) (⌘\(index + 1))"
    }
}

/// An icon on a tile with its name under it. The tile shows where you are.
private struct RailItem: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    /// Shared by every item, so the selected tile slides from one to the next.
    let highlight: Namespace.ID
    @State private var isHovered = false

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(isSelected ? DS.Palette.accent : DS.Palette.textSecondary)
                .frame(width: 44, height: 36)
                .background {
                    let shape = RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                    if isSelected {
                        shape.fill(DS.Palette.textPrimary.opacity(0.1))
                            .matchedGeometryEffect(id: "highlight", in: highlight)
                    } else {
                        shape.fill(DS.Palette.textPrimary.opacity(isHovered ? 0.05 : 0))
                    }
                }
            Text(title)
                .font(DS.Typeface.micro.weight(.semibold))
                .foregroundStyle(isSelected ? DS.Palette.textPrimary : DS.Palette.textSecondary)
                .lineLimit(1)
                .fixedSize()
        }
        .frame(width: 68)
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .animation(DS.Motion.quick, value: isHovered)
    }
}
