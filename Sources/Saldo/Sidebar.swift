import SaldoUI
import SwiftUI

/// Full-height navigation in a floating glass panel. Replaces the system's sidebar.
struct Sidebar: View {
    let store: LedgerStore
    let appLock: AppLock
    @Environment(AppRouter.self) private var router
    @Namespace private var highlight

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: DS.Space.xs) {
                SaldoMark(size: 26)
                Text(SaldoBrand.name)
                    .font(DS.Typeface.title3)
                    .foregroundStyle(DS.Palette.textPrimary)
            }
            .padding(.horizontal, DS.Space.m)
            .padding(.top, DS.Space.m)
            .padding(.bottom, DS.Space.l)

            VStack(spacing: 2) {
                ForEach(AppSection.main) { section in
                    item(section)
                }
            }

            Spacer(minLength: DS.Space.l)

            VStack(spacing: 2) {
                item(.settings)
                Button {
                    appLock.lock()
                } label: {
                    SidebarRow(title: "Lock Saldo", symbol: "lock", isSelected: false, highlight: highlight)
                }
                .buttonStyle(.plain)
                .help("Lock Saldo (⌘L)")
            }

            Rectangle()
                .fill(DS.Palette.border)
                .frame(height: 1)
                .padding(.vertical, DS.Space.s)

            HStack(spacing: DS.Space.xs) {
                Avatar(
                    name: store.settings.ownerName, picture: MacUser.picture, size: 30, isOwner: true)
                Text(store.settings.ownerName)
                    .font(DS.Typeface.caption.weight(.semibold))
                    .foregroundStyle(DS.Palette.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, DS.Space.xs)
            .padding(.bottom, DS.Space.m)
        }
        .padding(.horizontal, DS.Space.xs)
        .frame(width: 224)
        .frame(maxHeight: .infinity, alignment: .top)
        .glassFill(DS.Palette.surfaceSubtle, radius: DS.Radius.card, interactive: false)
        .padding([.horizontal, .bottom], DS.Space.xs)
        // The window buttons sit above the panel. The brand lands on the page title's line.
        .padding(.top, DS.Layout.chromeTop - DS.Space.s)
        .animation(DS.Motion.flow, value: router.selection)
        .ignoresSafeArea()
    }

    private func item(_ section: AppSection) -> some View {
        Button {
            router.selection = section
        } label: {
            SidebarRow(
                title: section.rawValue, symbol: section.symbol,
                isSelected: router.selection == section, highlight: highlight)
        }
        .buttonStyle(.plain)
        .help(shortcutHint(for: section))
        .accessibilityAddTraits(router.selection == section ? .isSelected : [])
    }

    private func shortcutHint(for section: AppSection) -> String {
        if section == .settings { return "Settings (⌘,)" }
        guard let index = AppSection.main.firstIndex(of: section) else { return section.rawValue }
        return "\(section.rawValue) (⌘\(index + 1))"
    }
}

private struct SidebarRow: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    /// Shared by every row, so the selected row's highlight slides from one to the next.
    let highlight: Namespace.ID
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: DS.Space.s) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .medium))
                .frame(width: 20)
                .foregroundStyle(isSelected ? DS.Palette.accent : DS.Palette.textSecondary)
            Text(title)
                .font(DS.Typeface.bodyStrong)
            Spacer(minLength: 0)
        }
        .foregroundStyle(isSelected ? DS.Palette.textPrimary : DS.Palette.textSecondary)
        .padding(.horizontal, DS.Space.s)
        .padding(.vertical, DS.Space.xs)
        .background {
            let shape = RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
            if isSelected {
                shape.fill(DS.Palette.textPrimary.opacity(0.1))
                    .matchedGeometryEffect(id: "highlight", in: highlight)
            } else {
                shape.fill(DS.Palette.textPrimary.opacity(isHovered ? 0.05 : 0))
            }
        }
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .animation(DS.Motion.quick, value: isHovered)
    }
}
