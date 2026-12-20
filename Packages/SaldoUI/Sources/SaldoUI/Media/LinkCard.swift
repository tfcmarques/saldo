import AppKit
import SwiftUI

/// A link with its title and picture. The app supplies both; this never loads anything.
public struct LinkCard: View {
    let url: URL
    let title: String?
    var picture: NSImage?

    public init(url: URL, title: String?, picture: NSImage? = nil) {
        self.url = url
        self.title = title
        self.picture = picture
    }

    public var body: some View {
        Link(destination: url) {
            HStack(spacing: DS.Space.s) {
                Group {
                    if let picture {
                        Image(nsImage: picture).resizable().scaledToFill()
                    } else {
                        Image(systemName: "link").foregroundStyle(DS.Palette.textSecondary)
                    }
                }
                .frame(width: 52, height: 52)
                .background(DS.Palette.textPrimary.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title ?? "Loading the title of this page")
                        .font(DS.Typeface.bodyStrong).foregroundStyle(DS.Palette.textPrimary)
                        .lineLimit(2).multilineTextAlignment(.leading)
                        .skeleton(title == nil)
                    Text(url.host() ?? url.absoluteString).formHint()
                }
                Spacer(minLength: 0)
            }
            .surface(padding: DS.Space.s)
        }
        .buttonStyle(.plain)
    }
}
