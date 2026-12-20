import SwiftUI

/// Shows the choice, and opens in place into the list of options.
public struct InlineSelect<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [PillOption<Value>]
    @State private var isOpen = false

    public init(title: String, selection: Binding<Value>, options: [PillOption<Value>]) {
        self.title = title
        _selection = selection
        self.options = options
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if isOpen {
                ForEach(options, id: \.value) { option in
                    Button {
                        withAnimation(DS.Motion.flow) { (selection, isOpen) = (option.value, false) }
                    } label: {
                        row(option, isChosen: option.value == selection)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(option.value == selection ? .isSelected : [])
                }
            } else if let chosen = options.first(where: { $0.value == selection }) {
                Button {
                    withAnimation(DS.Motion.flow) { isOpen = true }
                } label: {
                    HStack {
                        label(chosen)
                        Spacer(minLength: DS.Space.l)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 9, weight: .semibold)).opacity(0.6)
                    }
                    .padding(.horizontal, DS.Space.s)
                    .frame(height: 32)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(title), \(chosen.label)")
            }
        }
        .padding(2)
        .frame(width: 220)
        .glassFill(DS.Palette.textPrimary.opacity(0.06), interactive: false)
        .onExitCommand { withAnimation(DS.Motion.flow) { isOpen = false } }
    }

    private func label(_ option: PillOption<Value>) -> some View {
        HStack(spacing: DS.Space.xs) {
            if let image = option.systemImage { Image(systemName: image).frame(width: 16) }
            Text(option.label)
        }
        .font(DS.Typeface.body)
    }

    private func row(_ option: PillOption<Value>, isChosen: Bool) -> some View {
        HStack {
            label(option)
            Spacer()
            if isChosen { Image(systemName: "checkmark").font(.system(size: 11, weight: .semibold)) }
        }
        .foregroundStyle(isChosen ? DS.Palette.onInverse : DS.Palette.textPrimary)
        .padding(.horizontal, DS.Space.s)
        .frame(height: 30)
        .background(
            isChosen ? DS.Palette.inverse : .clear,
            in: RoundedRectangle(cornerRadius: DS.Radius.control - 2, style: .continuous))
        .contentShape(Rectangle())
    }
}
