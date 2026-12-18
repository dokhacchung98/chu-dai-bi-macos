import AppKit
import CoreGraphics
import Foundation

func smoothstep(edge0: Double, edge1: Double, x: Double) -> Double {
    let t = max(0.0, min(1.0, (x - edge0) / (edge1 - edge0)))
    return t * t * (3.0 - 2.0 * t)
}

func makeLotusHaloImage(width: Int, height: Int) -> CGImage? {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return nil }

    let w = CGFloat(width)
    let h = CGFloat(height)

    // Pitch black canvas before radial golden-alpha pass
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))

    // Soft central sacred glow
    let center = CGPoint(x: w * 0.5, y: h * 0.54)
    let glowColors = [
        CGColor(red: 0.98, green: 0.80, blue: 0.45, alpha: 0.62),
        CGColor(red: 0.92, green: 0.68, blue: 0.30, alpha: 0.25),
        CGColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0)
    ] as CFArray
    if let grad = CGGradient(colorsSpace: colorSpace, colors: glowColors, locations: [0.0, 0.52, 1.0]) {
        ctx.drawRadialGradient(grad, startCenter: center, startRadius: w * 0.02, endCenter: center, endRadius: w * 0.44, options: [])
    }

    // Concentric golden halo rings
    ctx.setStrokeColor(CGColor(red: 0.99, green: 0.82, blue: 0.48, alpha: 0.68))
    ctx.setLineWidth(3.0)
    let outerR = w * 0.31
    let innerR = w * 0.24
    ctx.strokeEllipse(in: CGRect(x: center.x - outerR, y: center.y - outerR, width: outerR * 2, height: outerR * 2))
    ctx.setLineWidth(1.8)
    ctx.setStrokeColor(CGColor(red: 0.97, green: 0.77, blue: 0.40, alpha: 0.52))
    ctx.strokeEllipse(in: CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2))

    // 8-spoked Dharma Wheel (Pháp Luân) inside halo
    let hubR = w * 0.045
    ctx.setLineWidth(2.6)
    ctx.setStrokeColor(CGColor(red: 0.99, green: 0.82, blue: 0.48, alpha: 0.72))
    ctx.strokeEllipse(in: CGRect(x: center.x - hubR, y: center.y - hubR, width: hubR * 2, height: hubR * 2))
    for i in 0..<8 {
        let angle = CGFloat(i) * (.pi / 4.0)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: center.x + cos(angle) * hubR, y: center.y + sin(angle) * hubR))
        ctx.addLine(to: CGPoint(x: center.x + cos(angle) * outerR, y: center.y + sin(angle) * outerR))
        ctx.strokePath()

        // Small golden finial bead on outer rim
        let bx = center.x + cos(angle) * (outerR + 8)
        let by = center.y + sin(angle) * (outerR + 8)
        ctx.setFillColor(CGColor(red: 0.99, green: 0.84, blue: 0.50, alpha: 0.75))
        ctx.fillEllipse(in: CGRect(x: bx - 4.5, y: by - 4.5, width: 9, height: 9))
    }

    // Layered blooming lotus pedestal at bottom
    let lotusBaseY = h * 0.23
    func drawPetal(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat, angle: CGFloat, alpha: CGFloat) {
        ctx.saveGState()
        ctx.translateBy(x: cx, y: cy)
        ctx.rotate(by: angle)
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addCurve(to: CGPoint(x: 0, y: ry), control1: CGPoint(x: -rx, y: ry * 0.32), control2: CGPoint(x: -rx * 0.65, y: ry * 0.82))
        path.addCurve(to: CGPoint(x: 0, y: 0), control1: CGPoint(x: rx * 0.65, y: ry * 0.82), control2: CGPoint(x: rx, y: ry * 0.32))
        path.closeSubpath()

        ctx.setFillColor(CGColor(red: 0.96, green: 0.76, blue: 0.40, alpha: alpha * 0.42))
        ctx.addPath(path)
        ctx.fillPath()

        ctx.setStrokeColor(CGColor(red: 0.99, green: 0.84, blue: 0.52, alpha: alpha * 0.85))
        ctx.setLineWidth(2.2)
        ctx.addPath(path)
        ctx.strokePath()
        ctx.restoreGState()
    }

    // Back lotus petals
    for i in -3...3 {
        let f = CGFloat(i)
        drawPetal(
            cx: w * 0.5 + f * 36,
            cy: lotusBaseY - abs(f) * 6,
            rx: 46,
            ry: 138 - abs(f) * 14,
            angle: -f * 0.24,
            alpha: 0.78
        )
    }
    // Front lotus petals
    for i in -2...2 {
        let f = CGFloat(i)
        drawPetal(
            cx: w * 0.5 + f * 32,
            cy: lotusBaseY - 12 - abs(f) * 4,
            rx: 42,
            ry: 112 - abs(f) * 10,
            angle: -f * 0.19,
            alpha: 0.95
        )
    }

    return ctx.makeImage()
}

func makeFallbackBuddhaImage(width: Int, height: Int) -> CGImage? {
    return makeLotusHaloImage(width: width, height: height)
}

func processAndSave(sourceImage: CGImage, outputPath: String, targetWidth: Int = 680, targetHeight: Int = 840) throws {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    var pixels = [UInt8](repeating: 0, count: targetWidth * targetHeight * 4)
    guard let ctx = CGContext(
        data: &pixels,
        width: targetWidth,
        height: targetHeight,
        bitsPerComponent: 8,
        bytesPerRow: targetWidth * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        throw NSError(domain: "PrepareBuddha", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to create CGContext"])
    }

    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: targetWidth, height: targetHeight))

    let srcW = CGFloat(sourceImage.width)
    let srcH = CGFloat(sourceImage.height)
    let scale = min(CGFloat(targetWidth) / srcW, CGFloat(targetHeight) / srcH)
    let drawW = srcW * scale
    let drawH = srcH * scale
    let drawX = (CGFloat(targetWidth) - drawW) * 0.5
    let drawY = (CGFloat(targetHeight) - drawH) * 0.5

    ctx.interpolationQuality = .high
    ctx.draw(sourceImage, in: CGRect(x: drawX, y: drawY, width: drawW, height: drawH))

    for y in 0..<targetHeight {
        let ny = (Double(y) / Double(targetHeight) - 0.48) / 0.48
        for x in 0..<targetWidth {
            let nx = (Double(x) / Double(targetWidth) - 0.50) / 0.48
            let dist = sqrt(nx * nx + ny * ny)
            let radial = 1.0 - smoothstep(edge0: 0.58, edge1: 0.96, x: dist)

            let idx = (y * targetWidth + x) * 4
            let r = Double(pixels[idx]) / 255.0
            let g = Double(pixels[idx + 1]) / 255.0
            let b = Double(pixels[idx + 2]) / 255.0

            let lum = max(r, max(g * 0.95, b * 0.75))
            let clean = max(0.0, (lum - 0.06) / 0.94)
            let alpha = min(1.0, max(0.0, pow(clean, 0.85) * radial))

            let outR = min(255.0, max(0.0, 0.97 * alpha * 255.0))
            let outG = min(255.0, max(0.0, 0.76 * alpha * 255.0))
            let outB = min(255.0, max(0.0, 0.42 * alpha * 255.0))
            let outA = min(255.0, max(0.0, alpha * 255.0))

            pixels[idx] = UInt8(outR)
            pixels[idx + 1] = UInt8(outG)
            pixels[idx + 2] = UInt8(outB)
            pixels[idx + 3] = UInt8(outA)
        }
    }

    guard let outImage = ctx.makeImage() else {
        throw NSError(domain: "PrepareBuddha", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to make CGImage"])
    }

    let rep = NSBitmapImageRep(cgImage: outImage)
    guard let pngData = rep.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "PrepareBuddha", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
    }

    let outURL = URL(fileURLWithPath: outputPath)
    try FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)
    try pngData.write(to: outURL)
    print("Generated processed artwork at \(outputPath) (\(targetWidth)x\(targetHeight), \(pngData.count) bytes)")
}

let args = CommandLine.arguments
guard args.count >= 3 else {
    fputs("Usage: prepare_buddha <input_png|--lotus> <output_png>\n", stderr)
    exit(1)
}

let firstArg = args[1]
let outputPath = args[2]

let sourceImage: CGImage?
if firstArg == "--lotus" {
    sourceImage = makeLotusHaloImage(width: 680, height: 840)
} else if FileManager.default.fileExists(atPath: firstArg),
          let nsImage = NSImage(contentsOfFile: firstArg) {
    var rect = CGRect(origin: .zero, size: nsImage.size)
    sourceImage = nsImage.cgImage(forProposedRect: &rect, context: nil, hints: nil)
} else {
    fputs("Warning: Could not load \(firstArg), falling back to Lotus Halo.\n", stderr)
    sourceImage = makeFallbackBuddhaImage(width: 680, height: 840)
}

guard let src = sourceImage else {
    fputs("Error: Failed to create source image.\n", stderr)
    exit(1)
}

try processAndSave(sourceImage: src, outputPath: outputPath)
