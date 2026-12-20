import SwiftUI

/// Small grey heading above a group of rows.
public struct SectionLabel: View {
    let title: String

    public init(_ title: String) { self.title = title }

    public var body: some View {
        Text(title)
            .font(DS.Typeface.small.weight(.semibold))
            .foregroundStyle(DS.Palette.textSecondary)
    }
}
