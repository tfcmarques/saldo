import SwiftUI

/// Parts of a story that move on by themselves. Hold to pause, click a side to go back or on.
public struct StoryBars<Page: View>: View {
    let count: Int
    @Binding var current: Int
    var seconds: Double = 4
    @ViewBuilder let page: (Int) -> Page
    @State private var elapsed: Double = 0
    @State private var isHeld = false
    private let tick = 0.05

    public init(
        count: Int, current: Binding<Int>, seconds: Double = 4,
        @ViewBuilder page: @escaping (Int) -> Page
    ) {
        self.count = count
        _current = current
        self.seconds = seconds
        self.page = page
    }

    public var body: some View {
        page(current)
            .overlay(alignment: .top) {
                HStack(spacing: 4) {
                    ForEach(0..<count, id: \.self) { index in
                        ProgressBar(
                            value: index < current ? 1 : index == current ? elapsed / seconds : 0,
                            total: 1
                        )
                        .scaleEffect(y: 0.5)
                    }
                }
                .padding(DS.Space.s)
            }
            .overlay {
                GeometryReader { geometry in
                    Color.clear.contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in isHeld = true }
                                .onEnded { drag in
                                    isHeld = false
                                    if elapsed < 0.1 || abs(drag.translation.width) < 4 {
                                        go(drag.location.x < geometry.size.width / 3 ? -1 : 1)
                                    }
                                })
                }
            }
            .task(id: "\(current) \(isHeld)") {
                while !Task.isCancelled, !isHeld, !DS.Motion.isReduced {
                    try? await Task.sleep(for: .seconds(tick))
                    if Task.isCancelled { return }
                    elapsed += tick
                    if elapsed >= seconds { return go(1) }
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityAction(named: "Next") { go(1) }
            .accessibilityAction(named: "Previous") { go(-1) }
    }

    private func go(_ step: Int) {
        let next = current + step
        guard (0..<count).contains(next) else { return elapsed = step > 0 ? seconds : 0 }
        (current, elapsed) = (next, 0)
    }
}
