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
var count = 0, mint = 0, dark = 0
for y in h/4 ..< h*3/4 {
    for x in 0 ..< w {
        let i = (y*w+x)*4
        let r = pixels[i], g = pixels[i+1], b = pixels[i+2]
        let red = r > 205 && g < 145 && b < 145
        if r < 160 && g > 210 && b > 150 { mint += 1 }
        if r < 33 && g < 33 && b < 33 { dark += 1 }
        let green = r < 145 && g > 205 && b > 125
        if step % 2 == 0 ? red : green { count += 1 }
    }
}
if CommandLine.arguments.contains("--home") {
    var button = 0
    for y in h/4 ..< h*19/20 {
        for x in w/5 ..< w*4/5 {
            let i = (y*w+x)*4
            // The primary action is the one cream surface on the dark page. White text is brighter than it.
            if pixels[i] > 244 && (236...251).contains(pixels[i+1]) && (224...246).contains(pixels[i+2]) { button += 1 }
        }
    }
    print("Home • cream button pixels \(button), dark background \(dark)")
    exit(dark > w*h/5 && button > w*h/100 ? 0 : 1)
}
if CommandLine.arguments.contains("--review") {
    // A shot under review shows one cream button under its two numbers. That button saves.
    var button = 0
    for y in h/4 ..< h*19/20 {
        for x in w/5 ..< w*4/5 {
            let i = (y*w+x)*4
            if pixels[i] > 244 && (236...251).contains(pixels[i+1]) && (224...246).contains(pixels[i+2]) { button += 1 }
        }
    }
    print("Review of a shot • cream button pixels \(button), dark background \(dark)")
    exit(button > w*h/100 ? 0 : 1)
}
if CommandLine.arguments.contains("--results") || CommandLine.arguments.contains("--large-type") {
    print("Result or large text view • mint pixels \(mint), dark background \(dark)")
    exit(dark > w*h/20 && mint > w*h/12000 ? 0 : 1)
}
if CommandLine.arguments.contains("--scan") {
    let enoughBlack = dark > w*h/20
    // Mint is for a reading in hand. The search, trouble and the distance step show none.
    let ready = (step == 0 || step == 4 || step == 5)
        ? (mint < w*h/1200 && dark < w*h*47/100)
        : mint > w*h/600
    print("Scan \(step) • mint pixels \(mint), dark background \(dark)")
    if ready && enoughBlack {
        try String(mint).write(toFile:CommandLine.arguments[1]+".count",atomically:true,encoding:.utf8)
        exit(0)
    }
    exit(1)
}
// In photo mode, the leading control is the tinted close button above step 1.
// A clipped grey progress caption in this slot must fail the screenshot check.
var closePixels = 0
for y in h*6/100 ..< h*13/100 {
    for x in w*2/100 ..< w*17/100 {
        let i = (y*w+x)*4
        let r = Int(pixels[i]), g = Int(pixels[i+1]), b = Int(pixels[i+2])
        if g-r > 45 && b-r > 30 { closePixels += 1 }
    }
}
let visible = count > w*h/1000 && closePixels > w*h/70000
print("Guide \(step): \(count) outline pixels, \(closePixels) close pixels, visible = \(visible)")
exit(visible ? 0 : 1)
