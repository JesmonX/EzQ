import AppKit
let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:1024,pixelsHigh:1024,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:bitmap)
let path = NSBezierPath(roundedRect:NSRect(x:92,y:92,width:840,height:840),xRadius:192,yRadius:192)
NSGradient(colors:[NSColor(srgbRed:0.38,green:0.69,blue:1,alpha:1),NSColor(srgbRed:0.19,green:0.37,blue:0.98,alpha:1),NSColor(srgbRed:0.20,green:0.12,blue:0.72,alpha:1)])!.draw(in:path,angle:-65)
NSColor.white.withAlphaComponent(0.28).setStroke()
path.lineWidth = 5
path.stroke()
drawMark(ring:.white,tick:NSColor(srgbRed:0.58,green:1,blue:0.86,alpha:1))
try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"Icon.png"))
