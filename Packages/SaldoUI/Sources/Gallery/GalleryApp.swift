import AppKit
import SaldoUI
import SwiftUI

/// Shows every component of SaldoUI. `swift run --package-path Packages/SaldoUI Gallery`
@main
struct GalleryApp: App {
    @NSApplicationDelegateAdaptor(GalleryDelegate.self) private var delegate

    var body: some Scene {
        WindowGroup("SaldoUI") { GalleryView().frame(minWidth: 1400, minHeight: 800) }
    }
}

final class GalleryDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_: Notification) {
        if ProcessInfo.processInfo.environment["GALLERY_SNAPSHOT_DIR"] != nil {
            // In the background, so the person's focus stays put.
            NSApp.setActivationPolicy(.accessory)
            Task { @MainActor in
                for window in NSApp.windows { window.alphaValue = 0 }
                await GallerySnapshots.runIfRequested()
            }
            return
        }
        NSApp.setActivationPolicy(.regular)
        Task { @MainActor in
            // Started from a terminal, the window is made before this is a regular app, and macOS
            // can leave it behind or refuse the activation. Show it once, as soon as it exists.
            for _ in 0..<20 {
                try? await Task.sleep(for: .milliseconds(250))
                guard let window = NSApp.windows.first(where: \.canBecomeMain) else { continue }
                window.collectionBehavior.insert(.moveToActiveSpace)
                NSApp.activate(ignoringOtherApps: true)
                window.orderFrontRegardless()
                break
            }
        }
    }
}
