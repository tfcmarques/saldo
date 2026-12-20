import SwiftUI

/// What a badge or notice means, and the colour that says so.
public enum Tone {
    case neutral, success, warning, danger

    public var color: Color {
        switch self {
        case .neutral: DS.Palette.textSecondary
        case .success: DS.Palette.success
        case .warning: DS.Palette.warning
        case .danger: DS.Palette.danger
        }
    }
}
