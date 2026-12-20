import SwiftUI

extension View {
    /// The words in an empty field. The system draws its own prompt almost invisibly on dark
    /// glass, so fields pass it an empty one and use this.
    func fieldPrompt(_ prompt: String, isShown: Bool) -> some View {
        overlay(alignment: .leading) {
            if isShown {
                Text(prompt)
                    .foregroundStyle(DS.Palette.textSecondary)
                    .lineLimit(1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }
}
