import AppKit

func makeStatusIcon() -> NSImage {
    let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
        guard let context = NSGraphicsContext.current?.cgContext else { return false }
        context.scaleBy(x: 0.9, y: 0.9)
        drawSmiley(in: context, color: .black)
        return true
    }
    image.isTemplate = true
    return image
}

func drawSmiley(in context: CGContext, color: NSColor) {
        context.setFillColor(color.cgColor)
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(1.25)
        context.setLineJoin(.round)
        context.move(to: CGPoint(x: 10, y: 18.3))
        context.addCurve(to: CGPoint(x: 5.2, y: 16.8), control1: CGPoint(x: 7.9, y: 18.3), control2: CGPoint(x: 5.8, y: 18.5))
        context.addCurve(to: CGPoint(x: 2.6, y: 12.8), control1: CGPoint(x: 2.8, y: 16.8), control2: CGPoint(x: 2, y: 14.8))
        context.addCurve(to: CGPoint(x: 3.8, y: 7.1), control1: CGPoint(x: 0.8, y: 10.8), control2: CGPoint(x: 1.5, y: 7.9))
        context.addCurve(to: CGPoint(x: 7.5, y: 3.7), control1: CGPoint(x: 3.5, y: 4.8), control2: CGPoint(x: 5.4, y: 3.3))
        context.addCurve(to: CGPoint(x: 13, y: 3.3), control1: CGPoint(x: 8.7, y: 1.8), control2: CGPoint(x: 11.4, y: 1.6))
        context.addCurve(to: CGPoint(x: 17.2, y: 6.9), control1: CGPoint(x: 15.7, y: 2.7), control2: CGPoint(x: 17.4, y: 4.7))
        context.addCurve(to: CGPoint(x: 17.5, y: 12), control1: CGPoint(x: 19.1, y: 8.2), control2: CGPoint(x: 18.7, y: 10.7))
        context.addCurve(to: CGPoint(x: 14.5, y: 16.4), control1: CGPoint(x: 18.2, y: 14.5), control2: CGPoint(x: 16.6, y: 16.3))
        context.addCurve(to: CGPoint(x: 10, y: 18.3), control1: CGPoint(x: 13.8, y: 18.3), control2: CGPoint(x: 11.7, y: 18.3))
        context.strokePath()

        context.fillEllipse(in: CGRect(x: 6.6, y: 10.6, width: 1.5, height: 1.5))
        context.fillEllipse(in: CGRect(x: 11.9, y: 10.6, width: 1.5, height: 1.5))
        context.setLineWidth(1.25)
        context.setLineCap(.round)
        context.move(to: CGPoint(x: 7.3, y: 8.8))
        context.addQuadCurve(to: CGPoint(x: 12.7, y: 8.8), control: CGPoint(x: 10, y: 5.9))
        context.strokePath()
}
