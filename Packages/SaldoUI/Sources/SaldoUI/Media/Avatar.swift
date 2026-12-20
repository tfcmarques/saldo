import AppKit
import SwiftUI

/// A person: their picture, or their initials. Ink is for the owner, grey for everyone else.
public struct Avatar: View {
    let name: String
    let picture: NSImage?
    let size: CGFloat
    let isOwner: Bool

    public init(name: String, picture: NSImage? = nil, size: CGFloat = 32, isOwner: Bool = false) {
        self.name = name
        self.picture = picture
        self.size = size
        self.isOwner = isOwner
    }

    public var body: some View {
        Group {
            if let picture {
                Image(nsImage: picture).resizable().scaledToFill()
            } else {
                Text(initials)
                    .font(.system(size: size * 0.38, weight: .semibold))
                    .foregroundStyle(isOwner ? DS.Palette.onInverse : DS.Palette.textPrimary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(
                        isOwner ? DS.Palette.inverse : DS.Palette.textPrimary.opacity(0.09))
            }
        }
        .frame(width: size, height: size)
        // Opaque underneath, so overlapping avatars do not show through each other.
        .background(DS.Palette.background)
        .clipShape(Circle())
        .accessibilityLabel(name)
    }

    private var initials: String {
        let letters = name.split(separator: " ").prefix(2).compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}
