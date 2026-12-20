import SwiftUI

/// Named colours to pick one of. The ring travels to the one you click.
public struct ColorSwatches: View {
    public struct Swatch: Identifiable {
        public let id: String
        public let title: String
        public let color: Color

        public init(id: String, title: String, color: Color) {
            self.id = id
            self.title = title
            self.color = color
        }
    }

    let swatches: [Swatch]
    let selection: String?
    let columns: Int
    let pick: (String) -> Void
    @Namespace private var space

    public init(
        swatches: [Swatch], selection: String?, columns: Int = 6, pick: @escaping (String) -> Void
    ) {
        self.swatches = swatches
        self.selection = selection
        self.columns = columns
        self.pick = pick
    }

    public var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.fixed(28), spacing: DS.Space.xs), count: columns),
            spacing: DS.Space.xs
        ) {
            ForEach(swatches) { swatch in
                let isOn = swatch.id == selection
                Button {
                    pick(swatch.id)
                } label: {
                    Circle()
                        .fill(swatch.color)
                        .frame(width: 20, height: 20)
                        .padding(DS.Space.xxs)
                        .overlay {
                            if isOn {
                                Circle().strokeBorder(DS.Palette.textPrimary, lineWidth: 1.5)
                                    .matchedGeometryEffect(id: "ring", in: space)
                            }
                        }
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(swatch.title)
                .accessibilityAddTraits(isOn ? .isSelected : [])
                .help(swatch.title)
            }
        }
        .animation(DS.Motion.flow, value: selection)
    }
}
