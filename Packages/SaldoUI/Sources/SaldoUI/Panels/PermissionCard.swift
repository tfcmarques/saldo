import SwiftUI

/// Explains a permission with examples of what it brings, before macOS asks for it.
public struct PermissionCard: View {
    let title: String
    let message: String
    let examples: [String]
    let systemImage: String
    /// Returns whether it was allowed.
    let request: () async -> Bool
    let later: () -> Void
    @State private var front = 0

    public init(
        title: String, message: String, examples: [String], systemImage: String,
        request: @escaping () async -> Bool, later: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.examples = examples
        self.systemImage = systemImage
        self.request = request
        self.later = later
    }

    public var body: some View {
        VStack(spacing: DS.Space.l) {
            ZStack {
                ForEach(examples.indices, id: \.self) { index in
                    let place = (index - front + examples.count) % examples.count
                    HStack(spacing: DS.Space.xs) {
                        IconTile(systemName: systemImage, size: 26)
                        Text(examples[index]).font(DS.Typeface.small).lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .padding(DS.Space.xs)
                    .frame(width: 250)
                    .background(
                        DS.Palette.surfaceRaised,
                        in: RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 6, y: 2)
                    .scaleEffect(1 - CGFloat(place) * 0.06)
                    .offset(y: CGFloat(place) * 10)
                    .opacity(1 - Double(place) * 0.3)
                    .zIndex(Double(-place))
                }
            }
            .frame(height: 70)
            VStack(spacing: DS.Space.xxs) {
                Text(title).font(DS.Typeface.title2)
                Text(message).font(DS.Typeface.small).foregroundStyle(DS.Palette.textSecondary)
            }
            .multilineTextAlignment(.center)
            HStack(spacing: DS.Space.xs) {
                Button("Not now", action: later).buttonStyle(.pill(.secondary))
                AsyncButton(
                    title: "Allow", workingTitle: "Asking", doneTitle: "Allowed",
                    failedTitle: "Not allowed"
                ) {
                    if await !request() { throw CancellationError() }
                }
            }
        }
        .frame(width: 290)
        .padding(DS.Space.l)
        .background(CardBackground())
        .task {
            while !Task.isCancelled, !DS.Motion.isReduced, examples.count > 1 {
                try? await Task.sleep(for: .seconds(2.4))
                withAnimation(DS.Motion.flow) { front = (front + 1) % examples.count }
            }
        }
    }
}
