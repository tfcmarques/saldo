import SwiftUI

/// How long ago something happened, kept current. Click for the exact time.
public struct AgoText: View {
    let date: Date
    @State private var isExact = false

    public init(date: Date) {
        self.date = date
    }

    public var body: some View {
        TimelineView(.everyMinute) { timeline in
            Text(isExact ? date.formatted(date: .abbreviated, time: .shortened) : ago(timeline.date))
                .formHint()
                .contentTransition(.opacity)
        }
        .onTapGesture { withAnimation(DS.Motion.quick) { isExact.toggle() } }
        .help(date.formatted(date: .complete, time: .shortened))
    }

    private func ago(_ now: Date) -> String {
        if now.timeIntervalSince(date) < 60 { return "Just now" }
        let style = RelativeDateTimeFormatter()
        style.dateTimeStyle = .named
        style.unitsStyle = .short
        return style.localizedString(for: date, relativeTo: now)
    }
}
