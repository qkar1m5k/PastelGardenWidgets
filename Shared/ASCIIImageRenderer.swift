import Cocoa
import CoreGraphics
import CoreText

enum ASCIIImageRenderer {
    private struct CellCoord: Hashable {
        let col: Int
        let row: Int
    }

    static func renderCGImage(
        artwork: ASCIIArtwork,
        palette: PastelPalette,
        cols: Int,
        rows: Int,
        pixelSize: CGSize,
        fontSize: CGFloat,
        snowflakesEnabled: Bool = false
    ) -> CGImage? {
        let scale: CGFloat = 2.0
        let width = max(1, Int(pixelSize.width * scale))
        let height = max(1, Int(pixelSize.height * scale))

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
        guard let ctx = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) else {
            return nil
        }

        ctx.scaleBy(x: scale, y: scale)

        let font = CTFontCreateWithName("Menlo-Regular" as CFString, fontSize, nil)
        let sampleAttr = CFAttributedStringCreate(
            kCFAllocatorDefault,
            "W" as CFString,
            [kCTFontAttributeName: font] as CFDictionary
        )!
        let sampleLine = CTLineCreateWithAttributedString(sampleAttr)
        let sampleBounds = CTLineGetBoundsWithOptions(sampleLine, .useOpticalBounds)
        let cellW = max(4.0, ceil(max(sampleBounds.width, fontSize * 0.62) * 1.04))
        let cellH = max(7.0, ceil(fontSize * 1.18))

        let gridW = CGFloat(cols) * cellW
        let gridH = CGFloat(rows) * cellH
        let originX = (pixelSize.width - gridW) * 0.5
        let originY = (pixelSize.height - gridH) * 0.5

        var occupied: Set<CellCoord> = []
        if snowflakesEnabled {
            occupied.reserveCapacity(artwork.cells.count)
            for cell in artwork.cells {
                occupied.insert(CellCoord(col: cell.col, row: cell.row))
            }
        }

        // Static pastel snowflakes scattered gently in empty cells around the artwork
        if snowflakesEnabled && cols > 4 && rows > 4 {
            let snowFont = CTFontCreateWithName("Menlo-Regular" as CFString, max(6.0, fontSize * 0.92), nil)
            let flakeChars: [Character] = ["❅", "❆", "✻", "✽", "·", "°", "*"]
            let baseTint = PastelPalette.lerp(palette.petalSecondary, palette.accent, t: 0.45)
            let frostTint = PastelPalette.lerp(baseTint, NSColor.white, t: 0.35).usingColorSpace(.sRGB) ?? palette.accent
            let targetFlakes = max(12, min(68, (cols * rows) / 26))

            var placed = 0
            var attempts = 0
            while placed < targetFlakes && attempts < targetFlakes * 5 {
                attempts += 1
                let c = Int.random(in: 0..<cols)
                let r = Int.random(in: 0..<rows)
                let coord = CellCoord(col: c, row: r)
                if occupied.contains(coord) { continue }
                occupied.insert(coord)

                let ch = flakeChars[placed % flakeChars.count]
                let alpha = CGFloat(Double.random(in: 0.38...0.78))
                let flakeColor = CGColor(
                    srgbRed: frostTint.redComponent,
                    green: frostTint.greenComponent,
                    blue: frostTint.blueComponent,
                    alpha: alpha
                )
                drawChar(ch, col: c, row: r, rows: rows, originX: originX, originY: originY, cellW: cellW, cellH: cellH, font: snowFont, color: flakeColor, in: ctx)
                placed += 1
            }
        }

        for cell in artwork.cells {
            let nsColor = palette.color(for: cell.role, depth: cell.depth).usingColorSpace(.sRGB) ?? palette.accent
            let cgColor = CGColor(
                srgbRed: nsColor.redComponent,
                green: nsColor.greenComponent,
                blue: nsColor.blueComponent,
                alpha: nsColor.alphaComponent
            )
            drawChar(cell.character, col: cell.col, row: cell.row, rows: rows, originX: originX, originY: originY, cellW: cellW, cellH: cellH, font: font, color: cgColor, in: ctx)
        }

        return ctx.makeImage()
    }

    private static func drawChar(
        _ ch: Character,
        col: Int,
        row: Int,
        rows: Int,
        originX: CGFloat,
        originY: CGFloat,
        cellW: CGFloat,
        cellH: CGFloat,
        font: CTFont,
        color: CGColor,
        in ctx: CGContext
    ) {
        let x = originX + CGFloat(col) * cellW
        let y = originY + CGFloat(rows - 1 - row) * cellH
        let attrs: [CFString: Any] = [
            kCTFontAttributeName: font,
            kCTForegroundColorAttributeName: color
        ]
        if let attrStr = CFAttributedStringCreate(kCFAllocatorDefault, String(ch) as CFString, attrs as CFDictionary) {
            let line = CTLineCreateWithAttributedString(attrStr)
            ctx.textPosition = CGPoint(x: x, y: y)
            CTLineDraw(line, ctx)
        }
    }

    static func render(
        artwork: ASCIIArtwork,
        palette: PastelPalette,
        cols: Int,
        rows: Int,
        pixelSize: CGSize,
        fontSize: CGFloat,
        snowflakesEnabled: Bool = false
    ) -> NSImage {
        guard let cg = renderCGImage(
            artwork: artwork,
            palette: palette,
            cols: cols,
            rows: rows,
            pixelSize: pixelSize,
            fontSize: fontSize,
            snowflakesEnabled: snowflakesEnabled
        ) else {
            return NSImage(size: pixelSize)
        }
        return NSImage(cgImage: cg, size: pixelSize)
    }
}
