import SwiftUI

extension View {
    /// Explanation under a form field: small, secondary, never the main message.
    public func formHint() -> some View {
        font(DS.Typeface.caption).foregroundStyle(DS.Palette.textSecondary)
    }
}
