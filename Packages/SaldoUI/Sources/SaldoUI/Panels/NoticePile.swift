import SwiftUI

/// Several notices as one pile. Click it to read them all.
public struct NoticePile: View {
    public struct Item: Identifiable {
        public let id = UUID()
        public let title: String
        public let message: String
        public let systemImage: String
        public let date: Date

        public init(title: String, message: String, systemImage: String, date: Date) {
            self.title = title
            self.message = message
            self.systemImage = systemImage
            self.date = date
        }
    }

    @Binding var items: [Item]
    @State private var isSpread = false

    public init(items: Binding<[Item]>) {
        _items = items
    }

    public var body: some View {
        VStack(alignment: .trailing, spacing: DS.Space.xs) {
            ZStack(alignment: .top) {
                ForEach(Array(items.prefix(isSpread ? items.count : 3).enumerated()), id: \.element.id)
                { index, item in
                    card(item)
                        .opacity(isSpread || index == 0 ? 1 : 0.9 - Double(index) * 0.3)
                        .scaleEffect(x: isSpread ? 1 : 1 - CGFloat(index) * 0.06, anchor: .top)
                        .offset(y: CGFloat(index) * (isSpread ? 66 : 8))
                        .zIndex(Double(-index))
                        .transition(.offset(y: -20).combined(with: .opacity))
                }
            }
            .frame(
                height: isSpread ? CGFloat(items.count) * 66 : 74, alignment: .top)
            if isSpread, items.count > 1 {
                HStack(spacing: DS.Space.xs) {
                    Button("Show less") { spread(false) }
                    Button("Clear all") {
                        spread(false)
                        withAnimation(DS.Motion.flow) { items = [] }
                    }
                }
                .buttonStyle(.pill(.secondary, compact: true))
            }
        }
        .frame(width: 320)
        .contentShape(Rectangle())
        .onTapGesture { if !isSpread, items.count > 1 { spread(true) } }
    }

    private func spread(_ isOn: Bool) { withAnimation(DS.Motion.flow) { isSpread = isOn } }

    private func card(_ item: Item) -> some View {
        HStack(spacing: DS.Space.s) {
            IconTile(systemName: item.systemImage, size: 32)
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(item.title).font(DS.Typeface.bodyStrong)
                    Spacer()
                    AgoText(date: item.date)
                }
                Text(item.message).formHint().lineLimit(1)
            }
        }
        .padding(DS.Space.s)
        .frame(height: 58)
        .background(
            DS.Palette.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .background(
            DS.Palette.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(DS.Palette.textPrimary.opacity(0.08)))
    }
}
