import AppKit

@main struct IconPreview {
    static func main() throws {
        let icon = makeStatusIcon()
        precondition(icon.isTemplate)
        let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 180, pixelsHigh: 180, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        NSColor.white.setFill()
        NSBezierPath(rect: NSRect(x: 0, y: 0, width: 180, height: 180)).fill()
        icon.draw(in: NSRect(x: 0, y: 0, width: 180, height: 180))
        NSGraphicsContext.restoreGraphicsState()
        for y in [20, 60, 90, 140] {
            let darkPixels = (0..<180).filter { (bitmap.colorAt(x: $0, y: y)?.redComponent ?? 1) < 0.5 }.count
            precondition(darkPixels > 0 && darkPixels < 100)
        }
        try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "/private/tmp/swiftpet-icon-preview.png"))
    }
}
