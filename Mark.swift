import AppKit

// The check doubles as the tail of the Q.
func drawMark(ring: NSColor, tick: NSColor) {
    let arc = NSBezierPath()
    arc.appendArc(withCenter: NSPoint(x: 487, y: 535), radius: 224, startAngle: 358, endAngle: 629)
    arc.lineWidth = 96
    arc.lineCapStyle = .round
    ring.setStroke()
    arc.stroke()
    let check = NSBezierPath()
    check.move(to: NSPoint(x: 472,y: 510))
    check.line(to: NSPoint(x: 620,y: 354))
    check.line(to: NSPoint(x: 829,y: 538))
    check.lineWidth = 92
    check.lineCapStyle = .round
    check.lineJoinStyle = .round
    tick.setStroke()
    check.stroke()
}

func menuIcon() -> NSImage {
    let image = NSImage(size: NSSize(width: 19, height: 19), flipped: false) { _ in
        let t = NSAffineTransform()
        t.scale(by: 0.028)
        t.translateX(by: -188, yBy: -196)
        t.concat()
        drawMark(ring: .black, tick: .black)
        return true
    }
    image.accessibilityDescription = "EzQ"
    return image
}
