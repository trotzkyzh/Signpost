// Signpost app icon generator
// Copyright © 2026 timmelsjoch SW productions
// Usage: swift icon.swift <output.png>
import AppKit

let S: CGFloat = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S), bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let c = NSGraphicsContext.current!.cgContext

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: a)
}
func gradient(_ colors: [CGColor], _ locs: [CGFloat]) -> CGGradient {
    CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors as CFArray, locations: locs)!
}

// macOS icon grid: 824×824 squircle, centered
let inset: CGFloat = 100
let tile = CGRect(x: inset, y: inset, width: S - 2 * inset, height: S - 2 * inset)
let tilePath = CGPath(roundedRect: tile, cornerWidth: 185, cornerHeight: 185, transform: nil)

// Drop shadow under the tile
c.saveGState()
c.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: rgb(0x000000, 0.35))
c.addPath(tilePath); c.setFillColor(rgb(0x1B3C78)); c.fillPath()
c.restoreGState()

c.saveGState()
c.addPath(tilePath); c.clip()

// Sky: alpine dawn
c.drawLinearGradient(gradient([rgb(0x173A7A), rgb(0x3D7BD9), rgb(0xF6B48C)], [0, 0.55, 1]),
                     start: CGPoint(x: 0, y: tile.maxY), end: CGPoint(x: 0, y: tile.minY + 330), options: [.drawsAfterEndLocation])

// Sun glow behind the pass
c.drawRadialGradient(gradient([rgb(0xFFE3B0, 0.9), rgb(0xFFE3B0, 0)], [0, 1]),
                     startCenter: CGPoint(x: 330, y: 520), startRadius: 0,
                     endCenter: CGPoint(x: 330, y: 520), endRadius: 300, options: [])

func ridge(_ pts: [(CGFloat, CGFloat)], _ fill: CGGradient, top: CGFloat) {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: tile.minX - 10, y: tile.minY - 10))
    for (x, y) in pts { p.addLine(to: CGPoint(x: x, y: y)) }
    p.addLine(to: CGPoint(x: tile.maxX + 10, y: tile.minY - 10))
    p.closeSubpath()
    c.saveGState(); c.addPath(p); c.clip()
    c.drawLinearGradient(fill, start: CGPoint(x: 0, y: top), end: CGPoint(x: 0, y: tile.minY), options: [])
    c.restoreGState()
}

// Back range
ridge([(90, 430), (230, 560), (330, 500), (470, 660), (560, 590), (700, 720), (830, 560), (940, 610)],
      gradient([rgb(0x7E93C9), rgb(0x5A6FA8)], [0, 1]), top: 720)
// Snow caps on back range
let snow = CGMutablePath()
snow.move(to: CGPoint(x: 420, y: 600)); snow.addLine(to: CGPoint(x: 470, y: 660)); snow.addLine(to: CGPoint(x: 512, y: 627))
snow.addLine(to: CGPoint(x: 490, y: 618)); snow.addLine(to: CGPoint(x: 465, y: 632)); snow.addLine(to: CGPoint(x: 445, y: 606)); snow.closeSubpath()
snow.move(to: CGPoint(x: 645, y: 660)); snow.addLine(to: CGPoint(x: 700, y: 720)); snow.addLine(to: CGPoint(x: 760, y: 645))
snow.addLine(to: CGPoint(x: 735, y: 652)); snow.addLine(to: CGPoint(x: 712, y: 630)); snow.addLine(to: CGPoint(x: 688, y: 655)); snow.addLine(to: CGPoint(x: 668, y: 640)); snow.closeSubpath()
c.addPath(snow); c.setFillColor(rgb(0xF4F7FF)); c.fillPath()

// Front range (the pass)
ridge([(90, 360), (250, 470), (420, 380), (540, 410), (700, 330), (940, 450)],
      gradient([rgb(0x2E4A7D), rgb(0x1B2E55)], [0, 1]), top: 470)

// Winding road over the pass
let road = CGMutablePath()
road.move(to: CGPoint(x: 360, y: 90))
road.addCurve(to: CGPoint(x: 600, y: 250), control1: CGPoint(x: 700, y: 140), control2: CGPoint(x: 760, y: 220))
road.addCurve(to: CGPoint(x: 560, y: 395), control1: CGPoint(x: 420, y: 280), control2: CGPoint(x: 440, y: 360))
c.addPath(road); c.setStrokeColor(rgb(0xF3DFC8, 0.5)); c.setLineWidth(26); c.setLineCap(.round); c.strokePath()

// Signpost
let poleX: CGFloat = 495
c.saveGState()
c.setShadow(offset: CGSize(width: 8, height: -10), blur: 18, color: rgb(0x000000, 0.35))
let pole = CGPath(roundedRect: CGRect(x: poleX - 22, y: 120, width: 44, height: 560), cornerWidth: 10, cornerHeight: 10, transform: nil)
c.addPath(pole); c.setFillColor(rgb(0x8A5A34)); c.fillPath()

func board(y: CGFloat, height: CGFloat, from x0: CGFloat, to x1: CGFloat, right: Bool) {
    let tip: CGFloat = 70, r: CGFloat = 14
    let p = CGMutablePath()
    if right {
        p.move(to: CGPoint(x: x0 + r, y: y))
        p.addLine(to: CGPoint(x: x1 - tip, y: y))
        p.addLine(to: CGPoint(x: x1, y: y + height / 2))
        p.addLine(to: CGPoint(x: x1 - tip, y: y + height))
        p.addLine(to: CGPoint(x: x0 + r, y: y + height))
        p.addArc(tangent1End: CGPoint(x: x0, y: y + height), tangent2End: CGPoint(x: x0, y: y), radius: r)
        p.addArc(tangent1End: CGPoint(x: x0, y: y), tangent2End: CGPoint(x: x0 + r, y: y), radius: r)
    } else {
        p.move(to: CGPoint(x: x1 - r, y: y))
        p.addLine(to: CGPoint(x: x0 + tip, y: y))
        p.addLine(to: CGPoint(x: x0, y: y + height / 2))
        p.addLine(to: CGPoint(x: x0 + tip, y: y + height))
        p.addLine(to: CGPoint(x: x1 - r, y: y + height))
        p.addArc(tangent1End: CGPoint(x: x1, y: y + height), tangent2End: CGPoint(x: x1, y: y), radius: r)
        p.addArc(tangent1End: CGPoint(x: x1, y: y), tangent2End: CGPoint(x: x1 - r, y: y), radius: r)
    }
    p.closeSubpath()
    c.saveGState(); c.addPath(p); c.clip()
    c.drawLinearGradient(gradient([rgb(0xFFD54A), rgb(0xF2B10C)], [0, 1]),
                         start: CGPoint(x: 0, y: y + height), end: CGPoint(x: 0, y: y), options: [])
    c.restoreGState()
    c.addPath(p); c.setStrokeColor(rgb(0xB57E00, 0.6)); c.setLineWidth(4); c.strokePath()
    // abstract lettering
    let tx = right ? x0 + 40 : x0 + tip + 10
    let lines: [(CGFloat, CGFloat)] = [(0.62, 0.62), (0.32, 0.4)]
    for (fy, fw) in lines {
        let w = (x1 - x0 - tip - 50) * fw
        let lr = CGPath(roundedRect: CGRect(x: tx, y: y + height * fy - 9, width: w, height: 18), cornerWidth: 9, cornerHeight: 9, transform: nil)
        c.addPath(lr); c.setFillColor(rgb(0x2A2A2A, 0.85)); c.fillPath()
    }
}
board(y: 560, height: 110, from: poleX - 60, to: poleX + 340, right: true)
board(y: 420, height: 110, from: poleX - 300, to: poleX + 60, right: false)

// Pole cap
c.addEllipse(in: CGRect(x: poleX - 26, y: 668, width: 52, height: 30)); c.setFillColor(rgb(0x6E4526)); c.fillPath()
c.restoreGState()

// Subtle top highlight
c.drawLinearGradient(gradient([rgb(0xFFFFFF, 0.18), rgb(0xFFFFFF, 0)], [0, 1]),
                     start: CGPoint(x: 0, y: tile.maxY), end: CGPoint(x: 0, y: tile.maxY - 300), options: [])
c.restoreGState()

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon.png"
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
