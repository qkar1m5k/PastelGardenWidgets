import Cocoa
import CoreGraphics
import CoreText

enum ASCIIImageRenderer {
    static func renderCGImage(
        artwork: ASCIIArtwork,
        palette: PastelPalette,
        cols: Int,
        rows: Int,
        pixelSize: CGSize,
        fontSize: CGFloat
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

        for cell in artwork.cells {
            let x = originX + CGFloat(cell.col) * cellW
            let y = originY + CGFloat(rows - 1 - cell.row) * cellH
            let nsColor = palette.color(for: cell.role, depth: cell.depth).usingColorSpace(.sRGB) ?? palette.accent
            let cgColor = CGColor(
                srgbRed: nsColor.redComponent,
                green: nsColor.greenComponent,
                blue: nsColor.blueComponent,
                alpha: nsColor.alphaComponent
            )

            let attrs: [CFString: Any] = [
                kCTFontAttributeName: font,
                kCTForegroundColorAttributeName: cgColor
            ]
            if let attrStr = CFAttributedStringCreate(kCFAllocatorDefault, String(cell.character) as CFString, attrs as CFDictionary) {
                let line = CTLineCreateWithAttributedString(attrStr)
                ctx.textPosition = CGPoint(x: x, y: y)
                CTLineDraw(line, ctx)
            }
        }

        return ctx.makeImage()
    }

    static func render(
        artwork: ASCIIArtwork,
        palette: PastelPalette,
        cols: Int,
        rows: Int,
        pixelSize: CGSize,
        fontSize: CGFloat
    ) -> NSImage {
        guard let cg = renderCGImage(
            artwork: artwork,
            palette: palette,
            cols: cols,
            rows: rows,
            pixelSize: pixelSize,
            fontSize: fontSize
        ) else {
            return NSImage(size: pixelSize)
        }
        return NSImage(cgImage: cg, size: pixelSize)
    }
}
