import SaldoUI
import SwiftUI

struct MediaDemos: View {
    @State private var files = [URL(fileURLWithPath: "/Applications/Safari.app")]
    @State private var time = 42.0
    @State private var isPlaying = false
    @State private var zoom: CGFloat = 1.3
    @State private var offset = CGSize.zero
    @State private var story = 0
    @State private var spot = UnitPoint(x: 0.4, y: 0.5)

    private let levels = (0..<80).map { CGFloat(abs(sin(Double($0) * 0.43) * cos(Double($0) * 0.11))) }

    var body: some View {
        Demo("FileTray") { FileTray(files: $files) }
        Demo("LinkCard, loaded and loading") {
            VStack {
                LinkCard(url: URL(string: "https://example.com/report")!, title: "Yearly report")
                LinkCard(url: URL(string: "https://example.com")!, title: nil)
            }
        }
        Demo("PlayerBar, click it") {
            PlayerBar(
                title: "Voice note", detail: "Recorded today", duration: 180, time: $time,
                isPlaying: $isPlaying)
        }
        Demo("WaveformScrubber") {
            WaveformScrubber(levels: levels, duration: 120, time: $time, isPlaying: $isPlaying)
        }
        if let icon = NSImage(named: NSImage.computerName) {
            Demo("ImageCropper") {
                ImageCropper(image: icon, isRound: true, side: 150, zoom: $zoom, offset: $offset)
            }
            Demo("ImageViewer, double-click to zoom") {
                ImageViewer(image: Image(nsImage: icon)) {}.frame(height: 170)
            }
        }
        Demo("QRCode") { QRCode(text: "https://example.com/pay", systemImage: "eurosign") }
        Demo("SnapshotButton") {
            SnapshotButton(title: "Take picture") {
                FigureText(amount: 120, currencyCode: "EUR").surface(padding: DS.Space.m)
            }
        }
        Demo("StoryBars") {
            StoryBars(count: 3, current: $story) { page in
                Text(["Earned", "Spent", "Saved"][page]).font(DS.Typeface.figure)
                    .frame(maxWidth: .infinity).frame(height: 130).background(CardBackground())
            }
        }
        Demo("PinPlacer, drag the picture") {
            PinPlacer(spot: $spot, pictureSize: CGSize(width: 600, height: 400)) {
                DotField().background(DS.Palette.surface)
            }
            .frame(height: 170)
        }
    }
}
