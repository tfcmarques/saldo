import SwiftUI

/// A row of a `Form` with a control that is taller than its label, centred on it.
/// `LabeledContent` lines the two up by the top instead.
public struct FormRow<Control: View>: View {
    let title: String
    @ViewBuilder let control: Control

    public init(_ title: String, @ViewBuilder control: () -> Control) {
        self.title = title
        self.control = control()
    }

    public var body: some View {
        HStack {
            // The control carries the title for VoiceOver.
            Text(title).fixedSize().accessibilityHidden(true)
            Spacer()
            control
        }
    }
}
