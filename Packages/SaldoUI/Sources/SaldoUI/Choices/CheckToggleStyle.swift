import SwiftUI

/// A small check beside its label, for a toggle inside a row.
public struct CheckToggleStyle: ToggleStyle {
    public init() {
    }

    public func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 6) {
                CheckMark(isOn: configuration.isOn, size: 16)
                configuration.label
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.checkbox)
        }
    }
}

extension ToggleStyle where Self == CheckToggleStyle {
    public static var check: CheckToggleStyle { CheckToggleStyle() }
}
