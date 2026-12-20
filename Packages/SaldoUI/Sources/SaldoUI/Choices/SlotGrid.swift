import SwiftUI

/// A grid of things to pick one of, like times or sizes, where some are taken.
public struct SlotGrid: View {
    public struct Slot: Identifiable {
        public let title: String
        public var isAvailable = true

        public init(title: String, isAvailable: Bool = true) {
            self.title = title
            self.isAvailable = isAvailable
        }

        public var id: String { title }
    }

    let slots: [Slot]
    @Binding var selection: String?

    public init(slots: [Slot], selection: Binding<String?>) {
        self.slots = slots
        _selection = selection
    }

    public var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 68), spacing: DS.Space.xs)], spacing: DS.Space.xs
        ) {
            ForEach(slots) { slot in
                let isOn = selection == slot.id
                Button {
                    withAnimation(DS.Motion.quick) { selection = isOn ? nil : slot.id }
                } label: {
                    Text(slot.title)
                        .font(DS.Typeface.small.weight(.medium).monospacedDigit())
                        .strikethrough(!slot.isAvailable)
                        .foregroundStyle(
                            isOn ? DS.Palette.onInverse
                                : slot.isAvailable ? DS.Palette.textPrimary : DS.Palette.textMuted)
                        .frame(maxWidth: .infinity)
                        .frame(height: 30)
                        .background(
                            isOn ? DS.Palette.inverse
                                : DS.Palette.textPrimary.opacity(slot.isAvailable ? 0.06 : 0.02),
                            in: RoundedRectangle(cornerRadius: DS.Radius.small, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!slot.isAvailable)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }
}
