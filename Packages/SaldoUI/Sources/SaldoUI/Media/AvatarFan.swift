import SwiftUI

/// Overlapping avatars that spread apart under the pointer, with how many more there are.
public struct AvatarFan: View {
    let names: [String]
    var limit = 4
    @State private var isSpread = false

    public init(names: [String], limit: Int = 4) {
        self.names = names
        self.limit = limit
    }

    public var body: some View {
        HStack(spacing: isSpread ? DS.Space.xs : -7) {
            ForEach(names.prefix(isSpread ? names.count : limit), id: \.self) { name in
                Avatar(name: name)
                    .overlay(Circle().strokeBorder(DS.Palette.background, lineWidth: 2))
                    .help(name)
                    .transition(.scale.combined(with: .opacity))
            }
            if names.count > limit, !isSpread {
                Text("+\(names.count - limit)")
                    .font(DS.Typeface.caption.weight(.semibold))
                    .foregroundStyle(DS.Palette.textSecondary)
                    .padding(.leading, 12)
            }
        }
        .contentShape(Rectangle())
        .onHover { inside in withAnimation(DS.Motion.flow) { isSpread = inside } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(names.formatted())
    }
}
