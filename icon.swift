import AppKit

func color(_ rgb: UInt32) -> NSColor {
    NSColor(srgbRed: CGFloat(rgb >> 16) / 255,
            green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255, alpha: 1)
}
let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:1024,pixelsHigh:1024,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:bitmap)
let path = NSBezierPath(roundedRect:NSRect(x:92,y:92,width:840,height:840),xRadius:192,yRadius:192)
NSGradient(colors: [color(0x8598A5), color(0x506679), color(0x283948)])!.draw(in:path,angle:-65)
NSColor.white.withAlphaComponent(0.28).setStroke()
path.lineWidth = 5
path.stroke()
drawMark(ring: color(0xF9F8F3), tick: color(0xC6DFD7))
try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"Icon.png"))
