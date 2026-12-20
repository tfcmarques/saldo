import SwiftUI

/// An on and off switch whose thumb stretches across and gathers in. Ink when on. A `Form`
/// resets the toggle style, so set it on each `Toggle`.
public struct InkToggleStyle: ToggleStyle {
    public init() {
    }

    public func makeBody(configuration: Configuration) -> some View {
        Switch(configuration: configuration)
    }

    private struct Switch: View {
        let configuration: ToggleStyleConfiguration
        @State private var thumb: Thumb
        @Environment(\.isEnabled) private var isEnabled

        init(configuration: ToggleStyleConfiguration) {
            self.configuration = configuration
            _thumb = State(initialValue: Thumb(at: configuration.isOn ? 1 : 0))
        }

        var body: some View {
            let slot: CGFloat = 17
            LabeledContent {
                Button {
                    configuration.isOn.toggle()
                } label: {
                    Capsule()
                        .fill(
                            configuration.isOn
                                ? DS.Palette.inverse : DS.Palette.textPrimary.opacity(0.16)
                        )
                        .frame(width: slot * 2 + 4, height: 21)
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(configuration.isOn ? DS.Palette.onInverse : .white)
                                .shadow(color: .black.opacity(0.18), radius: 1.5, y: 0.5)
                                .frame(width: max(0, (thumb.end - thumb.start) * slot), height: slot)
                                .offset(x: 2 + thumb.start * slot)
                        }
                        .animation(DS.Motion.quick, value: configuration.isOn)
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            } label: {
                configuration.label
            }
            .opacity(isEnabled ? 1 : 0.4)
            .onChange(of: configuration.isOn) { _, isOn in Thumb.move($thumb, to: isOn ? 1 : 0) }
            .accessibilityRepresentation {
                Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch)
            }
        }
    }
}

extension ToggleStyle where Self == InkToggleStyle {
    public static var ink: InkToggleStyle { InkToggleStyle() }
}
