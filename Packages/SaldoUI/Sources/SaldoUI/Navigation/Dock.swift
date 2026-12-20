import SwiftUI

/// Round buttons side by side, with the name of the one under the pointer above it.
public struct Dock: View {
    public struct Item: Identifiable {
        public let title: String
        public let systemImage: String

        public init(title: String, systemImage: String) {
            self.title = title
            self.systemImage = systemImage
        }

        public var id: String { title }
    }

    let items: [Item]
    @Binding var selection: String
    @State private var pointed: String?
    @Namespace private var space

    public init(items: [Item], selection: Binding<String>) {
        self.items = items
        _selection = selection
    }

    public var body: some View {
        HStack(spacing: DS.Space.xxs) {
            ForEach(items) { item in
                let isOn = item.id == selection
                Button {
                    withAnimation(DS.Motion.flow) { selection = item.id }
                } label: {
                    Image(systemName: item.systemImage)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(isOn ? DS.Palette.accent : DS.Palette.textSecondary)
                        .frame(width: 42, height: 38)
                        .background {
                            if isOn {
                                RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                                    .fill(DS.Palette.textPrimary.opacity(0.1))
                                    .matchedGeometryEffect(id: "selection", in: space)
                            }
                        }
                        .offset(y: pointed == item.id ? -3 : 0)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .overlay(alignment: .top) {
                    if pointed == item.id {
                        ValueFlag(text: item.title).fixedSize().offset(y: -32)
                            .transition(.offset(y: 6).combined(with: .opacity))
                    }
                }
                .onHover { inside in
                    withAnimation(DS.Motion.quick) {
                        if inside { pointed = item.id } else if pointed == item.id { pointed = nil }
                    }
                }
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(DS.Space.xxs)
        .glassFill(
            DS.Palette.surfaceRaised, radius: DS.Radius.control + 4, interactive: false)
    }
}
