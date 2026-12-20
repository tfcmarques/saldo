import AppKit
import SwiftUI

/// Saldo stores some SF Symbols in their filled form; the UI draws the outline family.
@MainActor
public enum Symbol {
    private static var cache: [String: String] = [:]

    public static func outline(_ name: String) -> String {
        if let cached = cache[name] { return cached }
        var outline = name
        if name.hasSuffix(".fill") {
            let candidate = String(name.dropLast(5))
            if NSImage(systemSymbolName: candidate, accessibilityDescription: nil) != nil {
                outline = candidate
            }
        }
        if outline == name, name.contains(".fill.") {
            let candidate = name.replacingOccurrences(of: ".fill.", with: ".")
            if NSImage(systemSymbolName: candidate, accessibilityDescription: nil) != nil {
                outline = candidate
            }
        }
        cache[name] = outline
        return outline
    }
}
