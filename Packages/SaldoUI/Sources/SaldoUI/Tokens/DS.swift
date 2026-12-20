import AppKit
import SwiftUI

/// Saldo's design tokens. Colours, type, spacing and radii come from here, not from views.
/// The rules for using them are in docs/DESIGN.md.
public enum DS {
    /// The accent the person chose in Settings, or nil for the built-in red. The app sets it
    /// and rebuilds its window.
    public nonisolated(unsafe) static var customAccent: Color?

    /// Set it before drawing offscreen: AppKit cannot draw Liquid Glass into an image.
    public nonisolated(unsafe) static var drawsFlat = false

    /// Liquid Glass needs macOS 26.
    public static var usesLiquidGlass: Bool {
        if #available(macOS 26, *) { !drawsFlat } else { false }
    }

    /// Ink on paper, with one red. Each token is a light and dark pair.
    public enum Palette {
        public static let background = Color(light: 0xFFFFFF, dark: 0x111111)
        public static let surface = Color(light: 0xF5F5F5, dark: 0x1C1C1C)
        public static let surfaceSubtle = Color(light: 0xF7F7F7, dark: 0x191919)
        public static let surfaceRaised = Color(light: 0xFFFFFF, dark: 0x333335)
        public static let border = Color(light: 0xE4E4E4, dark: 0x2E2E2E)
        public static let textPrimary = Color(light: 0x141414, dark: 0xFAFAFA)
        public static let textSecondary = Color(light: 0x5A5A5A, dark: 0xA8A8A8)
        public static let textMuted = Color(light: 0x6E6E6E, dark: 0x8A8A8A)
        private static let red = Color(light: 0xDB2E1C, dark: 0xFF4B36)
        // One dynamic colour, resolved at draw time, so it follows a custom accent too.
        public static let accent = Color(nsColor: NSColor(name: nil) { appearance in
            let color = DS.customAccent ?? red
            var result = NSColor(color)
            appearance.performAsCurrentDrawingAppearance {
                result = NSColor(color).usingColorSpace(.sRGB) ?? result
            }
            return result
        })
        public static let success = Color(light: 0x1B7F46, dark: 0x5FD07A)
        public static let warning = Color(light: 0xA85B00, dark: 0xFFA63D)
        public static let danger = Color(light: 0xB9151B, dark: 0xFF7A6E)
        /// Primary buttons: dark on light, light on dark.
        public static let inverse = textPrimary
        public static let onInverse = Color(light: 0xFFFFFF, dark: 0x141414)
    }

    /// 4-point scale.
    public enum Space {
        public static let xxs: CGFloat = 4
        public static let xs: CGFloat = 8
        public static let s: CGFloat = 12
        public static let m: CGFloat = 16
        public static let l: CGFloat = 24
        public static let xl: CGFloat = 32
        public static let xxl: CGFloat = 48
    }

    public enum Layout {
        /// Top inset of the sidebar brand and every page title, clear of the window buttons.
        public static let chromeTop: CGFloat = 44
    }

    public enum Radius {
        /// Compact controls, icon buttons, tooltips and row hover fills.
        public static let small: CGFloat = 10
        /// Buttons, the search field and sidebar rows.
        public static let control: CGFloat = 13
        /// Surfaces, account cards and the sidebar panel.
        public static let card: CGFloat = 24
    }

    /// Sizes are macOS points at the Standard text size. The Text size setting multiplies
    /// them by `scale`; the app sets it and rebuilds its window when it changes.
    @MainActor
    public enum Typeface {
        public static var scale: CGFloat = 1

        public static func size(_ points: CGFloat) -> CGFloat { (points * scale).rounded() }

        // Figures and page titles are large and regular; size carries them, not weight.
        public static var display: Font { .system(size: size(48)) }
        public static var pageTitle: Font { .system(size: size(28)) }
        public static var figure: Font { .system(size: size(28)) }
        public static var title1: Font { .system(size: size(22)) }
        public static var title2: Font { .system(size: size(17), weight: .medium) }
        public static var title3: Font { .system(size: size(15), weight: .medium) }
        public static var body: Font { .system(size: size(13)) }
        public static var bodyStrong: Font { .system(size: size(13), weight: .medium) }
        public static var small: Font { .system(size: size(12)) }
        public static var caption: Font { .system(size: size(10)) }
        public static var micro: Font { .system(size: size(10)) }
    }

    /// Every animation comes from here, so Reduce Motion is handled once: springs become a
    /// short ease with nothing overshooting.
    @MainActor
    public enum Motion {
        /// For the few views that move on their own, like `WorkingIndicator`: they hold still.
        public static var isReduced: Bool {
            NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        }

        /// Hover, press and focus.
        public static let quick = Animation.easeOut(duration: 0.18)
        /// Things that travel: figures rolling, checks, rows changing group.
        public static var flow: Animation {
            isReduced ? quick : .spring(response: 0.38, dampingFraction: 0.82)
        }
        /// The two edges of a thumb. The edge in front leaves first and the one behind catches
        /// up, so the thumb stretches towards its target and gathers in.
        public static var leadingEdge: Animation {
            isReduced ? quick : .spring(response: 0.26, dampingFraction: 0.86)
        }
        public static var trailingEdge: Animation {
            isReduced ? quick : .spring(response: 0.46, dampingFraction: 0.8)
        }
        /// How long `HoldButton` is held, and its fill. It shows progress, so it always runs.
        public static let holdDuration = 1.2
        public static let hold = Animation.linear(duration: holdDuration)
    }
}

extension Color {
    /// A colour that follows the window's light or dark appearance.
    public init(light: UInt32, dark: UInt32) {
        self.init(
            nsColor: NSColor(name: nil) { appearance in
                let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                let hex = isDark ? dark : light
                return NSColor(
                    srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                    green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255,
                    alpha: 1)
            })
    }
}
