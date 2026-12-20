import SwiftUI

/// A short flow in one panel that resizes between steps. The button keeps its place.
public struct StepPanel<Step: View>: View {
    let titles: [String]
    let buttonTitles: [String]
    @Binding var step: Int
    let finish: () -> Void
    @ViewBuilder let content: (Int) -> Step

    public init(
        titles: [String], buttonTitles: [String], step: Binding<Int>,
        finish: @escaping () -> Void, @ViewBuilder content: @escaping (Int) -> Step
    ) {
        self.titles = titles
        self.buttonTitles = buttonTitles
        _step = step
        self.finish = finish
        self.content = content
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.m) {
            HStack {
                if step > 0 {
                    Button("Back", systemImage: "chevron.left") { go(step - 1) }
                        .buttonStyle(.icon)
                        .transition(.opacity)
                }
                Text(titles[step]).font(DS.Typeface.title2).contentTransition(.opacity)
                Spacer()
                PageMarks(count: titles.count, current: .constant(step)).allowsHitTesting(false)
            }
            .frame(height: 28)
            content(step)
                .id(step)
                .transition(.blurReplace)
            Button(buttonTitles[step]) { step == titles.count - 1 ? finish() : go(step + 1) }
                .buttonStyle(.pill(.primary))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(width: 300)
        .padding(DS.Space.l)
        .glassFill(DS.Palette.surfaceRaised, radius: DS.Radius.card, interactive: false)
    }

    private func go(_ next: Int) { withAnimation(DS.Motion.flow) { step = next } }
}
