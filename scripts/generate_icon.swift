import AppKit
import CoreGraphics
import Foundation

func renderIconImage(pixelSize: Int) -> CGImage? {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil,
        width: pixelSize,
        height: pixelSize,
        bitsPerComponent: 8,
        bytesPerRow: pixelSize * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return nil }

    let s = CGFloat(pixelSize)
    ctx.clear(CGRect(x: 0, y: 0, width: s, height: s))

    // Standard macOS Big Sur / Sequoia icon inset (~10% padding) and rounded squircle
    let inset = s * 0.095
    let cardRect = CGRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2)
    let cornerRadius = cardRect.width * 0.225
    let squirclePath = CGPath(roundedRect: cardRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

    // Clip to squircle for dark temple background & golden glow
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()

    let bgColors = [
        CGColor(srgbRed: 0.19, green: 0.13, blue: 0.06, alpha: 1.0),
        CGColor(srgbRed: 0.10, green: 0.07, blue: 0.03, alpha: 1.0)
    ] as CFArray
    if let bgGrad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(
            bgGrad,
            start: CGPoint(x: s * 0.5, y: cardRect.maxY),
            end: CGPoint(x: s * 0.5, y: cardRect.minY),
            options: []
        )
    }

    // Soft pale-golden center halo
    let haloCenter = CGPoint(x: s * 0.5, y: s * 0.54)
    let haloColors = [
        CGColor(srgbRed: 1.00, green: 0.87, blue: 0.50, alpha: 0.42),
        CGColor(srgbRed: 0.96, green: 0.72, blue: 0.28, alpha: 0.16),
        CGColor(srgbRed: 0.92, green: 0.64, blue: 0.20, alpha: 0.0)
    ] as CFArray
    if let haloGrad = CGGradient(colorsSpace: colorSpace, colors: haloColors, locations: [0.0, 0.52, 1.0]) {
        ctx.drawRadialGradient(haloGrad, startCenter: haloCenter, startRadius: s * 0.02, endCenter: haloCenter, endRadius: s * 0.38, options: [])
    }

    // 8-spoked golden Dharma Wheel (☸)
    let wheelCenter = CGPoint(x: s * 0.5, y: s * 0.56)
    let outerR = s * 0.225
    let innerR = s * 0.170
    let hubR = s * 0.048
    let goldBright = CGColor(srgbRed: 1.00, green: 0.85, blue: 0.48, alpha: 1.0)
    let goldWarm = CGColor(srgbRed: 0.95, green: 0.72, blue: 0.30, alpha: 0.92)

    ctx.setStrokeColor(goldBright)
    ctx.setLineWidth(max(1.5, s * 0.024))
    ctx.strokeEllipse(in: CGRect(x: wheelCenter.x - outerR, y: wheelCenter.y - outerR, width: outerR * 2, height: outerR * 2))

    ctx.setStrokeColor(goldWarm)
    ctx.setLineWidth(max(1.0, s * 0.012))
    ctx.strokeEllipse(in: CGRect(x: wheelCenter.x - innerR, y: wheelCenter.y - innerR, width: innerR * 2, height: innerR * 2))

    ctx.setStrokeColor(goldBright)
    ctx.setLineWidth(max(1.2, s * 0.018))
    ctx.strokeEllipse(in: CGRect(x: wheelCenter.x - hubR, y: wheelCenter.y - hubR, width: hubR * 2, height: hubR * 2))

    for i in 0..<8 {
        let angle = CGFloat(i) * (.pi / 4.0)
        ctx.beginPath()
        ctx.setLineWidth(max(1.2, s * 0.017))
        ctx.setStrokeColor(goldBright)
        ctx.move(to: CGPoint(x: wheelCenter.x + cos(angle) * hubR, y: wheelCenter.y + sin(angle) * hubR))
        ctx.addLine(to: CGPoint(x: wheelCenter.x + cos(angle) * (outerR + s * 0.032), y: wheelCenter.y + sin(angle) * (outerR + s * 0.032)))
        ctx.strokePath()

        let beadX = wheelCenter.x + cos(angle) * (outerR + s * 0.036)
        let beadY = wheelCenter.y + sin(angle) * (outerR + s * 0.036)
        let beadR = max(1.2, s * 0.015)
        ctx.setFillColor(goldBright)
        ctx.fillEllipse(in: CGRect(x: beadX - beadR, y: beadY - beadR, width: beadR * 2, height: beadR * 2))
    }

    // Blooming golden lotus petals beneath the Dharma wheel
    let lotusY = s * 0.215
    func drawPetal(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat, angle: CGFloat, fillAlpha: CGFloat) {
        ctx.saveGState()
        ctx.translateBy(x: cx, y: cy)
        ctx.rotate(by: angle)
        let p = CGMutablePath()
        p.move(to: .zero)
        p.addCurve(to: CGPoint(x: 0, y: ry), control1: CGPoint(x: -rx, y: ry * 0.34), control2: CGPoint(x: -rx * 0.62, y: ry * 0.82))
        p.addCurve(to: .zero, control1: CGPoint(x: rx * 0.62, y: ry * 0.82), control2: CGPoint(x: rx, y: ry * 0.34))
        p.closeSubpath()

        ctx.setFillColor(CGColor(srgbRed: 0.96, green: 0.74, blue: 0.32, alpha: fillAlpha))
        ctx.addPath(p)
        ctx.fillPath()

        ctx.setStrokeColor(goldBright)
        ctx.setLineWidth(max(1.0, s * 0.010))
        ctx.addPath(p)
        ctx.strokePath()
        ctx.restoreGState()
    }

    for i in -2...2 {
        let f = CGFloat(i)
        drawPetal(
            cx: s * 0.5 + f * s * 0.056,
            cy: lotusY - abs(f) * s * 0.008,
            rx: s * 0.062,
            ry: s * (0.145 - abs(f) * 0.016),
            angle: -f * 0.28,
            fillAlpha: 0.42
        )
    }
    for i in -1...1 {
        let f = CGFloat(i)
        drawPetal(
            cx: s * 0.5 + f * s * 0.044,
            cy: lotusY - s * 0.012,
            rx: s * 0.056,
            ry: s * (0.125 - abs(f) * 0.012),
            angle: -f * 0.20,
            fillAlpha: 0.65
        )
    }

    ctx.restoreGState()

    // Subtle golden outer squircle rim
    ctx.setStrokeColor(CGColor(srgbRed: 1.00, green: 0.82, blue: 0.44, alpha: 0.52))
    ctx.setLineWidth(max(1.0, s * 0.014))
    ctx.addPath(squirclePath)
    ctx.strokePath()

    return ctx.makeImage()
}

let args = CommandLine.arguments
guard args.count >= 2 else {
    fputs("Usage: generate_icon <output.icns>\n", stderr)
    exit(1)
}

let outputICNS = URL(fileURLWithPath: args[1])
let tmpDir = FileManager.default.temporaryDirectory.appendingPathComponent("ChuDaiBiIcon_\(UUID().uuidString).iconset")
try FileManager.default.createDirectory(at: tmpDir, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: tmpDir) }

let entries: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (name, px) in entries {
    guard let img = renderIconImage(pixelSize: px) else {
        fputs("Failed to render \(name)\n", stderr)
        exit(1)
    }
    let rep = NSBitmapImageRep(cgImage: img)
    guard let png = rep.representation(using: .png, properties: [:]) else {
        fputs("Failed to encode \(name)\n", stderr)
        exit(1)
    }
    try png.write(to: tmpDir.appendingPathComponent(name))
}

try FileManager.default.createDirectory(at: outputICNS.deletingLastPathComponent(), withIntermediateDirectories: true)
let proc = Process()
proc.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
proc.arguments = ["-c", "icns", tmpDir.path, "-o", outputICNS.path]
try proc.run()
proc.waitUntilExit()
guard proc.terminationStatus == 0 else {
    fputs("iconutil failed with code \(proc.terminationStatus)\n", stderr)
    exit(1)
}
print("Generated AppIcon.icns at \(outputICNS.path)")
