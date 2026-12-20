import SwiftUI

/// Stages in order, with what is happening now. Earlier ones are ticked.
public struct ProgressTimeline: View {
    public struct Stage: Identifiable {
        public let title: String
        public var detail = ""

        public init(title: String, detail: String = "") {
            self.title = title
            self.detail = detail
        }

        public var id: String { title }
    }

    let stages: [Stage]
    let current: Int

    public init(stages: [Stage], current: Int) {
        self.stages = stages
        self.current = current
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(stages.enumerated()), id: \.element.id) { index, stage in
                HStack(alignment: .top, spacing: DS.Space.s) {
                    VStack(spacing: 0) {
                        node(index)
                        if index < stages.count - 1 {
                            Rectangle()
                                .fill(index < current ? DS.Palette.inverse : DS.Palette.border)
                                .frame(width: 2).frame(minHeight: 22)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stage.title)
                            .font(DS.Typeface.bodyStrong)
                            .foregroundStyle(
                                index > current ? DS.Palette.textMuted : DS.Palette.textPrimary)
                        if index == current, !stage.detail.isEmpty {
                            Text(stage.detail).formHint().transition(.opacity)
                        }
                    }
                    .padding(.bottom, DS.Space.s)
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue(
                    index < current ? "Done" : index == current ? "Now" : "Not started")
            }
        }
        .animation(DS.Motion.flow, value: current)
    }

    @ViewBuilder
    private func node(_ index: Int) -> some View {
        if index < current {
            CheckMark(isOn: true, size: 18)
        } else {
            Circle()
                .strokeBorder(
                    index == current ? DS.Palette.accent : DS.Palette.textMuted,
                    lineWidth: index == current ? 5 : 1.5
                )
                .frame(width: 18, height: 18)
        }
    }
}
