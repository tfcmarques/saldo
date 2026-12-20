import SwiftUI

extension View {
    /// Page background for a section's root view, and behind a pinned `PageHeader` so
    /// scrolled content does not show through the title.
    public func pageBackground() -> some View {
        // Inside a sheet the second line colours the whole sheet, bars included.
        background(DS.Palette.background)
            .presentationBackground(DS.Palette.background)
    }

    /// Lists drawn on the page background instead of the system's grouped grey.
    public func pageList() -> some View {
        scrollContentBackground(.hidden).pageBackground()
    }
}
