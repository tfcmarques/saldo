import SwiftUI

/// A choice shown as a pill that opens a native menu with checkmarks, icons and a header.
/// `allOption` ("All accounts") sits first, above a divider; any other choice is a filter in
/// effect, so the button turns to ink.
public struct PillPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    var allOption: PillOption<Value>?
    let options: [PillOption<Value>]
    var help: String?

    public init(
        title: String, selection: Binding<Value>, allOption: PillOption<Value>? = nil,
        options: [PillOption<Value>], help: String? = nil
    ) {
        self.title = title
        _selection = selection
        self.allOption = allOption
        self.options = options
        self.help = help
    }

    private var selected: PillOption<Value>? {
        ([allOption].compactMap { $0 } + options).first { $0.value == selection }
    }

    private var isFiltering: Bool { allOption.map { $0.value != selection } ?? false }

    public var body: some View {
        Menu {
            Picker(title, selection: $selection) {
                if let allOption {
                    row(allOption)
                    Divider()
                }
                ForEach(options, id: \.value) { row($0) }
            }
            .pickerStyle(.inline)
        } label: {
            HStack(spacing: DS.Space.xxs) {
                if let image = selected?.systemImage {
                    Image(systemName: Symbol.outline(image))
                }
                Text(selected?.label ?? title)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .semibold))
                    .opacity(0.6)
            }
        }
        .menuStyle(.button)
        .menuIndicator(.hidden)
        .buttonStyle(.pill(isFiltering ? .primary : .secondary, compact: true))
        .fixedSize()
        .help(help ?? title)
        .accessibilityLabel(title)
    }

    @ViewBuilder
    private func row(_ option: PillOption<Value>) -> some View {
        if let image = option.systemImage {
            Label(option.label, systemImage: Symbol.outline(image)).tag(option.value)
        } else {
            Text(option.label).tag(option.value)
        }
    }
}
