import AppKit
import CoreImage.CIFilterBuiltins
import SwiftUI

/// A QR code drawn as round dots, with room for a symbol in the middle.
public struct QRCode: View {
    let text: String
    var systemImage: String?
    var size: CGFloat = 150

    public init(text: String, systemImage: String? = nil, size: CGFloat = 150) {
        self.text = text
        self.systemImage = systemImage
        self.size = size
    }

    public var body: some View {
        let modules = Self.modules(for: text)
        Canvas { context, canvas in
            let step = canvas.width / CGFloat(max(modules.count, 1))
            for (y, row) in modules.enumerated() {
                for (x, isDark) in row.enumerated() where isDark {
                    // The three corner eyes stay square so cameras find them.
                    let isEye =
                        (x < 8 && y < 8) || (x >= modules.count - 8 && y < 8)
                        || (x < 8 && y >= modules.count - 8)
                    let rect = CGRect(
                        x: CGFloat(x) * step, y: CGFloat(y) * step, width: step, height: step)
                    context.fill(
                        isEye
                            ? Path(rect.insetBy(dx: -0.2, dy: -0.2))
                            : Path(ellipseIn: rect.insetBy(dx: step * 0.06, dy: step * 0.06)),
                        with: .color(.black))
                }
            }
        }
        .frame(width: size, height: size)
        .overlay {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: size * 0.1, weight: .semibold)).foregroundStyle(.white)
                    .frame(width: size * 0.2, height: size * 0.2)
                    .background(DS.Palette.accent, in: RoundedRectangle(cornerRadius: size * 0.05))
                    .padding(size * 0.02)
                    .background(.white, in: RoundedRectangle(cornerRadius: size * 0.06))
            }
        }
        // Always dark on white: codes on dark backgrounds do not scan everywhere.
        .padding(size * 0.09)
        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement()
        .accessibilityLabel("QR code")
        .accessibilityValue(text)
    }

    /// The code's squares. The highest error correction leaves room for the symbol.
    private static func modules(for text: String) -> [[Bool]] {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "H"
        guard let output = filter.outputImage,
            let image = CIContext().createCGImage(output, from: output.extent)
        else { return [] }
        let bitmap = NSBitmapImageRep(cgImage: image)
        // Core Image leaves one empty square around the code.
        return (1..<bitmap.pixelsHigh - 1).map { y in
            (1..<bitmap.pixelsWide - 1).map { x in
                (bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceGray)?.whiteComponent ?? 1) < 0.5
            }
        }
    }
}
