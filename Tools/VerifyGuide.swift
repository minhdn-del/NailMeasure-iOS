import Foundation
import CoreGraphics
import ImageIO

// Cold simulator launches can still be showing the white splash screen.
// Check the actual red or green guide pixels, excluding the toolbar and shutter.
let url = URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL
let step = Int(CommandLine.arguments[2])!
guard let source = CGImageSourceCreateWithURL(url, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { exit(1) }
let w = image.width, h = image.height
let format = CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
guard let ctx = CGContext(data:nil, width:w, height:h, bitsPerComponent:8, bytesPerRow:w*4,
                          space:CGColorSpaceCreateDeviceRGB(), bitmapInfo:format) else { exit(1) }
ctx.draw(image, in: CGRect(x:0, y:0, width:w, height:h))
let pixels = ctx.data!.assumingMemoryBound(to: UInt8.self)
var count = 0
for y in h/4 ..< h*3/4 {
    for x in 0 ..< w {
        let i = (y*w+x)*4
        let r = pixels[i], g = pixels[i+1], b = pixels[i+2]
        let red = r > 205 && g < 145 && b < 145
        let green = r < 145 && g > 205 && b > 125
        if step % 2 == 0 ? red : green { count += 1 }
    }
}
let visible = count > w*h/1000
print("Guide \(step): \(count) outline pixels, visible = \(visible)")
exit(visible ? 0 : 1)
