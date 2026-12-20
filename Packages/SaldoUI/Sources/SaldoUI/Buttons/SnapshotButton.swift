import SwiftUI

/// Takes a picture of a view: a flash, then the picture as a small print to drag out.
public struct SnapshotButton<Subject: View>: View {
    let title: String
    @ViewBuilder let subject: Subject
    @State private var shot: Image?
    @State private var flash = 0.0
    @Environment(\.displayScale) private var displayScale
    @Environment(\.colorScheme) private var colorScheme

    public init(title: String, @ViewBuilder subject: () -> Subject) {
        self.title = title
        self.subject = subject()
    }

    public var body: some View {
        VStack(spacing: DS.Space.m) {
            subject.overlay { Color.white.opacity(flash).allowsHitTesting(false) }
            HStack(spacing: DS.Space.m) {
                Button(title, systemImage: "camera", action: take)
                    .buttonStyle(.pill(.secondary, compact: true))
                if let shot {
                    shot.resizable().scaledToFit().frame(height: 48)
                        .padding(3)
                        .background(.white, in: RoundedRectangle(cornerRadius: 6))
                        .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
                        .rotationEffect(.degrees(-4))
                        .draggable(shot)
                        .help("Drag it out to save it")
                        .transition(.offset(y: -60).combined(with: .scale(scale: 1.8)).combined(with: .opacity))
                }
            }
        }
    }

    private func take() {
        let renderer = ImageRenderer(content: subject.environment(\.colorScheme, colorScheme))
        renderer.scale = displayScale
        guard let image = renderer.nsImage else { return }
        flash = DS.Motion.isReduced ? 0 : 0.9
        withAnimation(.easeOut(duration: 0.35)) { flash = 0 }
        withAnimation(DS.Motion.flow) { shot = Image(nsImage: image) }
    }
}
