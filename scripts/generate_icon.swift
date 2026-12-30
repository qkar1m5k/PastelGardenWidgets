import Cocoa

let iconsetPath = CommandLine.arguments.dropFirst().first ?? "AppIcon.iconset"
let fm = FileManager.default
try? fm.removeItem(atPath: iconsetPath)
try fm.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

func renderIcon(pixelSize: Int) -> Data? {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: pixelSize, height: pixelSize)

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    let size = CGFloat(pixelSize)
    let margin = size * 0.08
    let rect = NSRect(x: margin, y: margin, width: size - margin * 2, height: size - margin * 2)
    let corner = rect.width * 0.225
    let bgPath = NSBezierPath(roundedRect: rect, xRadius: corner, yRadius: corner)

    // Deep slate gradient background matching PastelGarden aesthetic
    let bgGrad = NSGradient(
        starting: NSColor(srgbRed: 0.11, green: 0.13, blue: 0.16, alpha: 1.0),
        ending: NSColor(srgbRed: 0.075, green: 0.088, blue: 0.105, alpha: 1.0)
    )!
    bgGrad.draw(in: bgPath, angle: -90)

    // Subtle pastel rim highlight
    NSColor(srgbRed: 0.74, green: 0.86, blue: 0.97, alpha: 0.28).setStroke()
    bgPath.lineWidth = max(1.0, size * 0.015)
    bgPath.stroke()

    // Draw crisp ASCII festive tree + star + snowflakes centered inside icon
    let lines: [(String, NSColor)] = [
        ("    ✦    ", NSColor(srgbRed: 0.98, green: 0.93, blue: 0.76, alpha: 1.0)),
        ("  ❅ /^\\ ✧", NSColor(srgbRed: 0.74, green: 0.88, blue: 0.96, alpha: 1.0)),
        ("   /*✿*\\ ", NSColor(srgbRed: 0.65, green: 0.82, blue: 0.72, alpha: 1.0)),
        ("  /~•^~•\\", NSColor(srgbRed: 0.93, green: 0.74, blue: 0.78, alpha: 1.0)),
        (" /*✿~^~✦\\", NSColor(srgbRed: 0.65, green: 0.82, blue: 0.72, alpha: 1.0)),
        ("    |||  ", NSColor(srgbRed: 0.66, green: 0.57, blue: 0.49, alpha: 1.0)),
        (" ✧  ~~~ ❅", NSColor(srgbRed: 0.86, green: 0.84, blue: 0.96, alpha: 1.0))
    ]

    let fontSize = size * 0.095
    let font = NSFont(name: "Menlo-Bold", size: fontSize) ?? NSFont.monospacedSystemFont(ofSize: fontSize, weight: .bold)
    let lineH = fontSize * 1.16
    let totalH = lineH * CGFloat(lines.count)
    let startY = (size + totalH) * 0.5 - lineH

    for (idx, (text, baseColor)) in lines.enumerated() {
        let attr = NSMutableAttributedString(string: text)
        let fullRange = NSRange(location: 0, length: attr.length)
        attr.addAttribute(.font, value: font, range: fullRange)
        attr.addAttribute(.foregroundColor, value: baseColor, range: fullRange)

        // Highlight festive ornaments/stars in warm pastel rose & gold
        for (cIdx, ch) in text.enumerated() {
            let r = NSRange(location: cIdx, length: 1)
            if ch == "✦" || ch == "✧" {
                attr.addAttribute(.foregroundColor, value: NSColor(srgbRed: 0.98, green: 0.93, blue: 0.76, alpha: 1.0), range: r)
            } else if ch == "✿" || ch == "•" {
                attr.addAttribute(.foregroundColor, value: NSColor(srgbRed: 0.95, green: 0.74, blue: 0.79, alpha: 1.0), range: r)
            } else if ch == "❅" {
                attr.addAttribute(.foregroundColor, value: NSColor(srgbRed: 0.80, green: 0.91, blue: 0.99, alpha: 1.0), range: r)
            }
        }

        let strSize = attr.size()
        let x = (size - strSize.width) * 0.5
        let y = startY - CGFloat(idx) * lineH
        attr.draw(at: NSPoint(x: x, y: y))
    }

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

let specs: [(String, Int)] = [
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

for (name, px) in specs {
    if let data = renderIcon(pixelSize: px) {
        let out = (iconsetPath as NSString).appendingPathComponent(name)
        try data.write(to: URL(fileURLWithPath: out))
    }
}
print("Generated iconset at \(iconsetPath)")
