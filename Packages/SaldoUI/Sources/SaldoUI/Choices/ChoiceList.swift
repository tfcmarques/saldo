import SwiftUI

/// One or several answers from a short list, each with room for an explanation.
public struct ChoiceList<Value: Hashable>: View {
    public struct Option {
        public let value: Value
        public let title: String
        public var detail = ""

        public init(value: Value, title: String, detail: String = "") {
            self.value = value
            self.title = title
            self.detail = detail
        }
    }

    let options: [Option]
    @Binding var selection: Set<Value>
    var allowsSeveral = false

    public init(options: [Option], selection: Binding<Set<Value>>, allowsSeveral: Bool = false) {
        self.options = options
        _selection = selection
        self.allowsSeveral = allowsSeveral
    }

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isOn = selection.contains(option.value)
                Button {
                    if !allowsSeveral { selection = [option.value] } else if isOn {
                        selection.remove(option.value)
                    } else {
                        selection.insert(option.value)
                    }
                } label: {
                    HStack(spacing: DS.Space.s) {
                        if allowsSeveral {
                            CheckMark(isOn: isOn, size: 18)
                        } else {
                            Circle()
                                .strokeBorder(
                                    isOn ? DS.Palette.inverse : DS.Palette.textMuted,
                                    lineWidth: isOn ? 5.5 : 1.5
                                )
                                .frame(width: 18, height: 18)
                                .animation(DS.Motion.flow, value: isOn)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.title).font(DS.Typeface.bodyStrong)
                            if !option.detail.isEmpty { Text(option.detail).formHint() }
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, DS.Space.xs)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
                if option.value != options.last?.value { Divider().padding(.leading, 30) }
            }
        }
        .surface(padding: DS.Space.s)
    }
}
