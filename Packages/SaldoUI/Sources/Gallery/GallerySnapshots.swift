import AppKit
import SaldoUI
import SwiftUI

/// With `GALLERY_SNAPSHOT_DIR` set, saves every page as a picture, light and dark, then quits.
/// docs/COMPONENTS.md uses them.
@MainActor
enum GallerySnapshots {
    static func runIfRequested() async {
        guard let path = ProcessInfo.processInfo.environment["GALLERY_SNAPSHOT_DIR"] else { return }
        let folder = URL(fileURLWithPath: path, isDirectory: true)
        DS.drawsFlat = true
        for (suffix, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            for page in GalleryView.Page.allCases {
                let window = window(for: page, appearance: appearance)
                try? await Task.sleep(for: .seconds(1.2))
                save(window, to: folder.appendingPathComponent("\(page.rawValue)-\(suffix).png"))
                window.close()
            }
        }
        NSApp.terminate(nil)
    }

    static func window(for page: GalleryView.Page, appearance: NSAppearance.Name) -> NSWindow {
        let host = NSHostingView(rootView: GalleryPage(page: page))
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: host.fittingSize), styleMask: .titled,
            backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: appearance)
        window.contentView = host
        // Drawn but see-through, so nothing appears over the person's work.
        window.alphaValue = 0
        window.orderFrontRegardless()
        return window
    }

    static func save(_ window: NSWindow, to url: URL) {
        guard let view = window.contentView,
            let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)
        else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: url)
    }
}
