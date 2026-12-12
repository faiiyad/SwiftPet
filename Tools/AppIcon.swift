import AppKit

@main struct AppIcon {
    static func main() throws {
        let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for points in [16, 32, 128, 256, 512] {
            for scale in [1, 2] {
                let side = points * scale
                let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: side, pixelsHigh: side, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
                let context = NSGraphicsContext.current!.cgContext
                let size = CGFloat(side)
                let square = CGPath(roundedRect: CGRect(x: 0, y: 0, width: size, height: size), cornerWidth: size * 0.21, cornerHeight: size * 0.21, transform: nil)
                context.addPath(square)
                context.clip()
                let colors = [NSColor(srgbRed: 0.67, green: 0.65, blue: 0.98, alpha: 1).cgColor,
                              NSColor(srgbRed: 0.18, green: 0.25, blue: 0.97, alpha: 1).cgColor] as CFArray
                let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1])!
                context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: size), end: .zero, options: [])
                context.translateBy(x: size * 0.14, y: size * 0.14)
                context.scaleBy(x: size * 0.72 / 20, y: size * 0.72 / 20)
                drawSmiley(in: context, color: .white)
                NSGraphicsContext.restoreGraphicsState()
                let suffix = scale == 2 ? "@2x" : ""
                let url = folder.appendingPathComponent("icon_\(points)x\(points)\(suffix).png")
                try bitmap.representation(using: .png, properties: [:])!.write(to: url)
            }
        }
    }
}
