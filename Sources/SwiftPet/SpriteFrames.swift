import Foundation
import CoreGraphics
import ImageIO

final class SpriteFrames {
    private let packed: CGImage
    private let extraGaze: CGImage?

    init?(url: URL) {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
              let packed = Self.copy(image, rect: CGRect(x: 0, y: 0, width: 768, height: image.height))
        else { return nil }
        self.packed = packed
        if image.height == 3536 {
            guard let extraGaze = Self.copy(image, rect: CGRect(x: 768, y: 9 * 208, width: 768, height: 416)) else { return nil }
            self.extraGaze = extraGaze
        } else {
            self.extraGaze = nil
        }
    }

    func frame(row: Int, index: Int) -> CGImage? {
        let imageRow = row == 9 ? 9 + index / 8 : row
        let column = row == 9 ? index % 8 : index
        if row == 9 && column >= 4 {
            return extraGaze?.cropping(to: CGRect(x: (column - 4) * 192, y: (imageRow - 9) * 208, width: 192, height: 208))
        }
        return packed.cropping(to: CGRect(x: column * 192, y: imageRow * 208, width: 192, height: 208))
    }

    private static func copy(_ image: CGImage, rect: CGRect) -> CGImage? {
        guard let cropped = image.cropping(to: rect),
              let context = CGContext(data: nil, width: cropped.width, height: cropped.height,
                                      bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return nil }
        context.draw(cropped, in: CGRect(x: 0, y: 0, width: cropped.width, height: cropped.height))
        return context.makeImage()
    }
}
