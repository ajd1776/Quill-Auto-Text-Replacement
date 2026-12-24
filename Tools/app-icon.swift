// Renders Quill's app icon: a geometric quill in white, light gray, black and #0000FF blue.
//   swift Tools/app-icon.swift concepts <folder>          the three colourways at 1024 px
//   swift Tools/app-icon.swift <blue|white|black> <appiconset folder>   every macOS size
import AppKit

func rgb(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

struct Style {
    let top, bottom: NSColor      // tile
    let light, shade: NSColor     // the feather's two halves
    let point: NSColor            // the writing point
    let edge: NSColor
}

let styles: [String: Style] = [
    "blue": Style(top: rgb(0x2A2AFF), bottom: rgb(0x0000F0), light: rgb(0xFFFFFF), shade: rgb(0xCFD0E6), point: rgb(0xFFFFFF), edge: rgb(0xFFFFFF, 0.22)),
    "white": Style(top: rgb(0xFFFFFF), bottom: rgb(0xE6E6EC), light: rgb(0x0000FF), shade: rgb(0x0000B8), point: rgb(0x000000), edge: rgb(0x000000, 0.10)),
    "black": Style(top: rgb(0x2A2A2D), bottom: rgb(0x000000), light: rgb(0xFFFFFF), shade: rgb(0x0000FF), point: rgb(0xFFFFFF), edge: rgb(0xFFFFFF, 0.20)),
]

func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

/// The quill upright, its point at (0, -430) and its top at (0, 430).
func drawQuill(_ ctx: CGContext, _ style: Style, isSmall: Bool) {
    let gap: CGFloat = isSmall ? 0 : 9        // half the clear line down the spine

    let left = NSBezierPath()
    left.move(to: pt(-gap, 430))
    left.curve(to: pt(-112, 90), controlPoint1: pt(-70, 360), controlPoint2: pt(-116, 230))
    left.curve(to: pt(-gap, -235), controlPoint1: pt(-108, -50), controlPoint2: pt(-70, -160))
    left.close()

    let right = NSBezierPath()
    right.move(to: pt(gap, 430))
    right.curve(to: pt(158, 60), controlPoint1: pt(110, 350), controlPoint2: pt(168, 210))
    right.curve(to: pt(gap, -235), controlPoint1: pt(148, -60), controlPoint2: pt(90, -160))
    right.close()

    style.light.setFill(); left.fill()

    // Three clean cuts in the shaded half: the splits in a feather. Too fine for the smallest sizes.
    ctx.saveGState()
    if !isSmall {
        let clip = NSBezierPath(rect: CGRect(x: -500, y: -500, width: 1000, height: 1000))
        for y in [CGFloat(-62), 74, 210] {
            let cut = NSBezierPath()
            cut.move(to: pt(30, y - 74)); cut.line(to: pt(230, y + 76)); cut.line(to: pt(230, y + 132)); cut.close()
            clip.append(cut)
        }
        clip.windingRule = .evenOdd
        clip.addClip()
    }
    style.shade.setFill(); right.fill()
    ctx.restoreGState()

    // The point: a slim shaft that narrows to a tip.
    let w: CGFloat = isSmall ? 34 : 22
    let point = NSBezierPath()
    point.move(to: pt(-w, isSmall ? -190 : -258))
    point.line(to: pt(w, isSmall ? -190 : -258))
    point.line(to: pt(isSmall ? 14 : 5, -430))
    point.line(to: pt(isSmall ? -14 : -5, -430))
    point.close()
    point.lineJoinStyle = .round; point.lineWidth = 10
    style.point.setFill(); style.point.setStroke(); point.fill(); point.stroke()
}

func render(_ style: Style, _ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        .retagging(with: .sRGB)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let ctx = NSGraphicsContext.current!.cgContext
    ctx.scaleBy(x: CGFloat(px) / 1024, y: CGFloat(px) / 1024)

    // macOS icon grid: an 824 pt body on a 1024 canvas.
    let body = CGRect(x: 100, y: 100, width: 824, height: 824)
    let tile = NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185)
    ctx.saveGState()
    // Shadows ignore the canvas scale, so scale them here.
    let k = CGFloat(px) / 1024
    ctx.setShadow(offset: CGSize(width: 0, height: -10 * k), blur: 24 * k, color: rgb(0x000000, 0.3).cgColor)
    style.bottom.setFill(); tile.fill()
    ctx.restoreGState()
    NSGradient(starting: style.top, ending: style.bottom)!.draw(in: tile, angle: -90)

    ctx.saveGState()
    ctx.translateBy(x: 512, y: 512)
    ctx.rotate(by: -38 * .pi / 180)
    let scale: CGFloat = px <= 32 ? 0.94 : 0.86
    ctx.scaleBy(x: scale, y: scale)
    drawQuill(ctx, style, isSmall: px <= 32)
    ctx.restoreGState()

    let edge = NSBezierPath(roundedRect: body.insetBy(dx: 2, dy: 2), xRadius: 183, yRadius: 183)
    edge.lineWidth = 4; style.edge.setStroke(); edge.stroke()
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let mode = CommandLine.arguments[1]
let out = URL(fileURLWithPath: CommandLine.arguments[2])
if mode == "concepts" {
    for (name, style) in styles {
        try! render(style, 1024).write(to: out.appendingPathComponent("\(name).png"))
        try! render(style, 32).write(to: out.appendingPathComponent("\(name)-32.png"))
        try! render(style, 64).write(to: out.appendingPathComponent("\(name)-64.png"))
    }
} else {
    // The appiconset's Contents.json already names these files.
    for points in [16, 32, 128, 256, 512] {
        for scale in [1, 2] {
            let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
            try! render(styles[mode]!, points * scale).write(to: out.appendingPathComponent(name))
        }
    }
}
