import SwiftUI

/// Title row at the top of every section, with that section's actions as pills.
public struct PageHeader<Actions: View>: View {
    let title: String
    var subtitle: String?
    @ViewBuilder var actions: Actions

    public init(title: String, subtitle: String? = nil, @ViewBuilder actions: () -> Actions) {
        self.title = title
        self.subtitle = subtitle
        self.actions = actions()
    }

    public var body: some View {
        // Actions centre on the title line, so they sit at the same height on every page
        // whether or not it has a subtitle.
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .center, spacing: DS.Space.m) {
                Text(title)
                    .font(DS.Typeface.pageTitle)
                    .tracking(-0.5)
                    .foregroundStyle(DS.Palette.textPrimary)
                Spacer(minLength: DS.Space.m)
                HStack(spacing: DS.Space.xs) { actions }
            }
            if let subtitle {
                Text(subtitle)
                    .font(DS.Typeface.small)
                    .foregroundStyle(DS.Palette.textSecondary)
            }
        }
        .padding(.horizontal, DS.Space.xl)
        .padding(.top, DS.Layout.chromeTop)
        .padding(.bottom, DS.Space.m)
    }
}

extension PageHeader where Actions == EmptyView {
    public init(title: String, subtitle: String? = nil) {
        self.init(title: title, subtitle: subtitle) { EmptyView() }
    }
}
