// Draws the app icon: a press in the middle, a swipe in each direction.
// Usage: swift scripts/make-icon.swift <folder.iconset>
import CoreGraphics
import Foundation
import ImageIO

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
let space = CGColorSpace(name: CGColorSpace.sRGB)!

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> CGColor {
    CGColor(colorSpace: space, components: [red, green, blue, 1])!
}

func draw(pixels: Int) -> CGImage {
    let context = CGContext(
        data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0, space: space,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    // Everything below is measured on a 1024 grid, with the margin macOS icons have.
    context.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
    let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
    context.addPath(CGPath(roundedRect: tile, cornerWidth: 186, cornerHeight: 186, transform: nil))
    context.clip()
    let gradient = CGGradient(
        colorsSpace: space, colors: [color(0.13, 0.55, 0.53), color(0.05, 0.27, 0.36)] as CFArray, locations: nil
    )!
    context.drawLinearGradient(gradient, start: CGPoint(x: 512, y: 924), end: CGPoint(x: 512, y: 100), options: [])

    context.translateBy(x: 512, y: 512)
    context.setFillColor(color(1, 0.78, 0.36))
    context.fillEllipse(in: CGRect(x: -88, y: -88, width: 176, height: 176))

    context.setStrokeColor(color(1, 1, 1))
    context.setLineWidth(64)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    for _ in 0..<4 {
        context.move(to: CGPoint(x: 200, y: 92))
        context.addLine(to: CGPoint(x: 292, y: 0))
        context.addLine(to: CGPoint(x: 200, y: -92))
        context.strokePath()
        context.rotate(by: .pi / 2)
    }
    return context.makeImage()!
}

try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
// Smaller sizes are left to macOS: given ready-made ones, macOS 27 puts them in a gray frame.
for size in [128, 256, 512] {
    for scale in [1, 2] {
        let name = "icon_\(size)x\(size)\(scale == 2 ? "@2x" : "").png"
        let file = folder.appendingPathComponent(name) as CFURL
        let output = CGImageDestinationCreateWithURL(file, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(output, draw(pixels: size * scale), nil)
        guard CGImageDestinationFinalize(output) else { fatalError("cannot write \(name)") }
    }
}
