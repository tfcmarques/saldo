import AppKit
import SwiftUI

/// Files added to something, as tiles. Drop them in, or click the plus.
public struct FileTray: View {
    @Binding var files: [URL]
    var limit = 6
    @State private var isTargeted = false

    public init(files: Binding<[URL]>, limit: Int = 6) {
        _files = files
        self.limit = limit
    }

    public var body: some View {
        FlowLayout {
            ForEach(files, id: \.self) { file in
                VStack(spacing: DS.Space.xxs) {
                    Image(nsImage: NSWorkspace.shared.icon(forFile: file.path))
                        .resizable().frame(width: 32, height: 32)
                    Text(file.lastPathComponent).font(DS.Typeface.caption).lineLimit(1)
                        .truncationMode(.middle).frame(width: 62)
                }
                .frame(width: 76, height: 70)
                .background(CardTile())
                .overlay(alignment: .topTrailing) {
                    Button("Remove \(file.lastPathComponent)", systemImage: "xmark") {
                        withAnimation(DS.Motion.flow) { files.removeAll { $0 == file } }
                    }
                    .labelStyle(.iconOnly).buttonStyle(.plain)
                    .font(.system(size: 7, weight: .bold))
                    .foregroundStyle(DS.Palette.onInverse)
                    .frame(width: 16, height: 16)
                    .background(DS.Palette.inverse, in: Circle())
                    .offset(x: 5, y: -5)
                }
                .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
            if files.count < limit {
                Button("Add files", systemImage: "plus", action: choose)
                    .labelStyle(.iconOnly).buttonStyle(.plain)
                    .foregroundStyle(isTargeted ? DS.Palette.accent : DS.Palette.textSecondary)
                    .frame(width: 76, height: 70)
                    .background(CardTile())
                    .contentShape(Rectangle())
                    .help("Add files, or drop them here")
            }
        }
        .dropDestination(for: URL.self) { dropped, _ in
            add(dropped.filter(\.isFileURL))
            return true
        } isTargeted: { isTargeted = $0 }
    }

    private struct CardTile: View {
        var body: some View {
            RoundedRectangle(cornerRadius: DS.Radius.control, style: .continuous)
                .fill(DS.Palette.textPrimary.opacity(0.06))
        }
    }

    private func choose() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        if panel.runModal() == .OK { add(panel.urls) }
    }

    private func add(_ urls: [URL]) {
        withAnimation(DS.Motion.flow) {
            files += urls.filter { !files.contains($0) }.prefix(limit - files.count)
        }
    }
}
