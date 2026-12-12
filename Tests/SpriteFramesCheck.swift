import Foundation
import CoreGraphics
import ImageIO

@main struct SpriteFramesCheck {
    static func main() {
        let synthetic = URL(fileURLWithPath: "/private/tmp/swiftpet-v3-atlas.png")
        let context = CGContext(data: nil, width: 1536, height: 3536, bitsPerComponent: 8,
                                bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        for row in 0..<17 {
            for column in 0..<8 {
                context.setFillColor(CGColor(red: CGFloat(row + 1) / 18, green: CGFloat(column + 1) / 9, blue: 0.5, alpha: 1))
                context.fill(CGRect(x: column * 192, y: row * 208, width: 192, height: 208))
            }
        }
        let image = context.makeImage()!
        let destination = CGImageDestinationCreateWithURL(synthetic as CFURL, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        precondition(CGImageDestinationFinalize(destination))
        check(synthetic, rows: 17)

        let oldSheet = URL(fileURLWithPath: "/private/tmp/swiftpet-v1-atlas.png")
        let oldDestination = CGImageDestinationCreateWithURL(oldSheet as CFURL, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(oldDestination, image.cropping(to: CGRect(x: 0, y: 0, width: 1536, height: 1872))!, nil)
        precondition(CGImageDestinationFinalize(oldDestination))
        check(oldSheet, rows: 9)
    }

    static func check(_ url: URL, rows: Int) {
        let source = CGImageSourceCreateWithURL(url as CFURL, nil)!
        let original = CGImageSourceCreateImageAtIndex(source, 0, nil)!
        let sprites = SpriteFrames(url: url)!
        for row in 0..<rows where row != 10 {
            let count = row == 9 ? 16 : 4
            for frame in 0..<count {
                let expectedRow = row == 9 ? 9 + frame / 8 : row
                let column = row == 9 ? frame % 8 : frame
                let expected = original.cropping(to: CGRect(x: column * 192, y: expectedRow * 208, width: 192, height: 208))!
                let actual = sprites.frame(row: row, index: frame)!
                precondition(actual.width == 192 && actual.height == 208)
                precondition(pixels(expected) == pixels(actual), "Incorrect sprite at row \(row), frame \(frame)")
            }
        }
    }

    static func pixels(_ image: CGImage) -> [UInt8] {
        var data = [UInt8](repeating: 0, count: 192 * 208 * 4)
        data.withUnsafeMutableBytes { bytes in
            let context = CGContext(data: bytes.baseAddress, width: 192, height: 208, bitsPerComponent: 8,
                                    bytesPerRow: 192 * 4, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image, in: CGRect(x: 0, y: 0, width: 192, height: 208))
        }
        return data
    }
}
