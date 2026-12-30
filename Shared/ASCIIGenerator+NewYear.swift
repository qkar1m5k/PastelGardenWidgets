import Foundation

extension ASCIIGenerator {

    // MARK: - 1. Festive Pine Tree (Layered Evergreen + Ornaments + Star)

    func generateNYPineTree(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.86)
        var grid: [GridKey: ASCIICell] = [:]

        let treeHeight = max(12, Int(Double(rows) * 0.66))
        let topRow = max(2, seedRow - treeHeight)
        let trunkHeight = max(2, treeHeight / 7)
        let foliageHeight = max(8, treeHeight - trunkHeight)
        let maxHalfWidth = min(Double(cols) * 0.28, Double(foliageHeight) * 1.15)

        // Snow drift ground
        let snowHalf = Int(maxHalfWidth * 1.15)
        for dx in -snowHalf...snowHalf {
            let norm = Double(abs(dx)) / Double(max(1, snowHalf))
            let ch: Character = abs(dx) % 3 == 0 ? "·" : (abs(dx) % 2 == 0 ? "~" : "_")
            putCell(&grid, col: seedCol + dx, row: seedRow + 1, char: ch, role: .petalSecondary, depth: 0.04 + norm * 0.08)
        }

        // Trunk
        for t in 0..<trunkHeight {
            let r = seedRow - t
            let d = 0.05 + Double(t) / Double(max(1, trunkHeight)) * 0.10
            putCell(&grid, col: seedCol - 1, row: r, char: "|", role: .stem, depth: d)
            putCell(&grid, col: seedCol, row: r, char: "|", role: .stem, depth: d)
            putCell(&grid, col: seedCol + 1, row: r, char: "|", role: .stem, depth: d)
        }

        // Layered pine boughs from bottom up to tip
        let foliageBaseRow = seedRow - trunkHeight
        let tierCount = 4
        let ornamentChars: [Character] = ["•", "◦", "✿", "❀", "✦"]
        let needleChars: [Character] = ["^", "*", "~", "v", "·"]

        for dy in 0...foliageHeight {
            let row = foliageBaseRow - dy
            if row <= topRow { break }
            let heightFrac = Double(dy) / Double(foliageHeight) // 0 bottom -> 1 top
            // Sawtooth tier modulation for classic pine boughs
            let tierPhase = (heightFrac * Double(tierCount)).truncatingRemainder(dividingBy: 1.0)
            let tierBoost = 1.0 + (1.0 - tierPhase) * 0.24
            let halfW = max(0, Int(round((1.0 - heightFrac * 0.92) * maxHalfWidth * tierBoost)))

            let baseDepth = 0.15 + heightFrac * 0.65
            for dx in -halfW...halfW {
                let col = seedCol + dx
                let edge = abs(dx) == halfW
                let edgeDist = halfW > 0 ? Double(abs(dx)) / Double(halfW) : 0.0
                let d = min(0.92, baseDepth + edgeDist * 0.08)

                if edge && halfW > 0 {
                    let ch: Character = dx < 0 ? "/" : "\\"
                    putCell(&grid, col: col, row: row, char: ch, role: .leaf, depth: d)
                } else {
                    let isGarland = ((dy + dx) % 5 == 0) && halfW >= 3
                    let isOrnament = ((dy * 7 + dx * 13) % 11 == 0) && densityMultiplier >= 0.75
                    if isOrnament {
                        let ch = ornamentChars[abs(dy + dx) % ornamentChars.count]
                        let role: CellRole = (dx % 2 == 0) ? .petalPrimary : .accent
                        putCell(&grid, col: col, row: row, char: ch, role: role, depth: min(0.96, d + 0.06))
                    } else if isGarland {
                        putCell(&grid, col: col, row: row, char: "~", role: .petalSecondary, depth: d + 0.03)
                    } else {
                        let ch = needleChars[abs(dy * 3 + dx) % needleChars.count]
                        putCell(&grid, col: col, row: row, char: ch, role: .leaf, depth: d)
                    }
                }
            }
        }

        // Glowing Star Topper
        let starRow = foliageBaseRow - foliageHeight
        putCell(&grid, col: seedCol, row: starRow, char: "✦", role: .accent, depth: 0.90)
        let haloOffsets = [(-1, 0, "·"), (1, 0, "·"), (0, -1, "✧"), (-2, -1, "·"), (2, -1, "·")]
        for (ox, oy, ch) in haloOffsets {
            putCell(&grid, col: seedCol + ox, row: starRow + oy, char: Character(ch), role: .accent, depth: 0.96)
        }

        // Small gift silhouettes beside trunk
        for side in [-1, 1] {
            let gx = seedCol + side * max(4, Int(maxHalfWidth * 0.38))
            drawMiniGift(&grid, centerCol: gx, bottomRow: seedRow, width: 3, height: 2, depth: 0.85, primaryRole: side < 0 ? .petalPrimary : .petalSecondary)
        }

        return finalizeArtwork(kind: .nyPineTree, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 2. Spiral Garland Tree (Ribbon Cone + Starlight)

    func generateNYSpiralTree(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.86)
        var grid: [GridKey: ASCIICell] = [:]

        let height = max(12, Int(Double(rows) * 0.66))
        let maxR = min(Double(cols) * 0.25, Double(height) * 0.72)
        let turns = 5.5
        let samples = max(140, Int(round(220.0 * densityMultiplier)))
        let ribbonChars: [Character] = ["✦", "✧", "✿", "·", "◦", "*", "~"]

        // Subtle vertical stem axis
        for s in 0..<(height / 3) {
            putCell(&grid, col: seedCol, row: seedRow - s, char: "│", role: .stem, depth: 0.04 + Double(s) * 0.02)
        }

        // Double helix festive ribbon spiraling upward
        for strand in 0..<2 {
            let phaseOffset = Double(strand) * .pi
            for i in 0...samples {
                let frac = Double(i) / Double(samples) // 0 base -> 1 apex
                let radius = maxR * (1.0 - frac * 0.95)
                let angle = frac * turns * 2.0 * .pi + phaseOffset
                let x = cos(angle) * radius * 1.45
                let y = Double(seedRow) - frac * Double(height)

                // Back side slightly sparser & leaf-toned; front side bright petals/accent
                let isFront = sin(angle) >= -0.15
                if !isFront && i % 2 != 0 { continue }

                let col = seedCol + Int(round(x))
                let row = Int(round(y))
                let ch = isFront ? ribbonChars[(i + strand) % ribbonChars.count] : "·"
                let role: CellRole = isFront ? (strand == 0 ? .petalPrimary : .petalSecondary) : .leaf
                putCell(&grid, col: col, row: row, char: ch, role: role, depth: min(0.94, 0.08 + frac * 0.84))

                if isFront && i % 11 == 0 {
                    putCell(&grid, col: col, row: row + 1, char: "°", role: .accent, depth: min(0.96, 0.12 + frac * 0.84))
                }
            }
        }

        // Apex starburst
        let apexRow = seedRow - height
        putCell(&grid, col: seedCol, row: apexRow, char: "✦", role: .accent, depth: 0.95)
        for a in 0..<8 {
            let ang = (Double(a) / 8.0) * 2.0 * .pi
            putCell(&grid, col: seedCol + Int(round(cos(ang) * 2.2)), row: apexRow + Int(round(sin(ang) * 1.1)), char: "✧", role: .accent, depth: 0.98)
        }

        return finalizeArtwork(kind: .nySpiralTree, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 3. Crystal Snowflake (6-Fold Dendrite)

    func generateNYCrystalSnowflake(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let maxR = Double(min(rows - 6, (cols - 8) / 2)) * 0.45
        putCell(&grid, col: seedCol, row: seedRow, char: "◈", role: .accent, depth: 0.01)

        drawSnowflake(
            &grid,
            centerCol: seedCol,
            centerRow: seedRow,
            radius: maxR,
            arms: 6,
            branchesPerArm: densityMultiplier >= 1.1 ? 3 : 2,
            baseDepth: 0.05,
            depthSpan: 0.90,
            tipChar: "❅"
        )

        // Inner hexagonal ring
        let ringR = maxR * 0.28
        for i in 0..<24 {
            let a = (Double(i) / 24.0) * 2.0 * .pi
            let col = seedCol + Int(round(cos(a) * ringR * 1.85))
            let row = seedRow + Int(round(sin(a) * ringR * 0.95))
            putCell(&grid, col: col, row: row, char: i % 4 == 0 ? "✦" : "·", role: .petalSecondary, depth: 0.30)
        }

        return finalizeArtwork(kind: .nyCrystalSnowflake, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 4. Frost Lace Snowflake (Ornate Hexagonal Mandalic Frost)

    func generateNYLaceSnowflake(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let maxR = Double(min(rows - 6, (cols - 8) / 2)) * 0.46
        let sym = 6
        let ringCount = max(3, Int(round(4.0 * densityMultiplier)))
        let laceChars: [Character] = ["❆", "❅", "✻", "✽", "✦", "◇", "·", "◦"]

        putCell(&grid, col: seedCol, row: seedRow, char: "✦", role: .accent, depth: 0.01)

        // 12 radial spokes (6 primary + 6 secondary)
        for s in 0..<(sym * 2) {
            let angle = (Double(s) / Double(sym * 2)) * 2.0 * .pi
            let isPrimary = (s % 2 == 0)
            let spokeLen = maxR * (isPrimary ? 1.0 : 0.72)
            let steps = max(6, Int(spokeLen * 1.5))
            for k in 1...steps {
                let f = Double(k) / Double(steps)
                let col = seedCol + Int(round(cos(angle) * spokeLen * f * 1.85))
                let row = seedRow + Int(round(sin(angle) * spokeLen * f * 0.95))
                let ch: Character = k == steps ? (isPrimary ? "❆" : "✧") : (isPrimary ? "*" : "·")
                let role: CellRole = k == steps ? .accent : (isPrimary ? .petalPrimary : .petalSecondary)
                putCell(&grid, col: col, row: row, char: ch, role: role, depth: 0.05 + f * 0.90)
            }
        }

        // Hexagonal frost lace polygons
        for rIdx in 1...ringCount {
            let frac = Double(rIdx) / Double(ringCount)
            let r = maxR * frac * 0.88
            for s in 0..<sym {
                let a1 = (Double(s) / Double(sym)) * 2.0 * .pi
                let a2 = (Double(s + 1) / Double(sym)) * 2.0 * .pi
                let x1 = cos(a1) * r * 1.85
                let y1 = sin(a1) * r * 0.95
                let x2 = cos(a2) * r * 1.85
                let y2 = sin(a2) * r * 0.95
                let steps = max(4, Int(hypot(x2 - x1, y2 - y1)))
                for e in 0...steps {
                    let t = Double(e) / Double(steps)
                    let px = seedCol + Int(round(x1 + (x2 - x1) * t))
                    let py = seedRow + Int(round(y1 + (y2 - y1) * t))
                    let ch = laceChars[(rIdx + e) % laceChars.count]
                    let role: CellRole = (e == 0 || e == steps) ? .accent : (rIdx % 2 == 0 ? .petalSecondary : .leaf)
                    putCell(&grid, col: px, row: py, char: ch, role: role, depth: 0.12 + frac * 0.82)
                }
            }
        }

        return finalizeArtwork(kind: .nyLaceSnowflake, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 5. Snowflake Cluster (Constellation of Multi-Sized Snowflakes)

    func generateNYSnowflakeCluster(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let mainR = Double(min(rows - 6, (cols - 8) / 2)) * 0.25
        // Central primary crystal
        putCell(&grid, col: seedCol, row: seedRow, char: "✦", role: .accent, depth: 0.02)
        drawSnowflake(&grid, centerCol: seedCol, centerRow: seedRow, radius: mainR, arms: 6, branchesPerArm: 2, baseDepth: 0.05, depthSpan: 0.45, tipChar: "❅")

        // Satellite snowflakes arranged around center
        let satelliteCount = max(4, Int(round(6.0 * densityMultiplier)))
        let orbitR = Double(min(rows - 6, (cols - 8) / 2)) * 0.36
        for i in 0..<satelliteCount {
            let angle = (Double(i) / Double(satelliteCount)) * 2.0 * .pi + 0.35
            let cx = seedCol + Int(round(cos(angle) * orbitR * 1.9))
            let cy = seedRow + Int(round(sin(angle) * orbitR * 0.92))
            let r = mainR * (i % 2 == 0 ? 0.56 : 0.44)
            let baseD = 0.35 + (Double(i) / Double(satelliteCount)) * 0.35
            drawSnowflake(&grid, centerCol: cx, centerRow: cy, radius: r, arms: 6, branchesPerArm: 1, baseDepth: baseD, depthSpan: 0.25, tipChar: i % 2 == 0 ? "❆" : "✻")
        }

        // Sparkling frost dust
        let dust = max(20, Int(round(36.0 * densityMultiplier)))
        for d in 0..<dust {
            let a = Double.random(in: 0...(2 * .pi))
            let r = orbitR * Double.random(in: 0.2...1.35)
            let px = seedCol + Int(round(cos(a) * r * 1.85))
            let py = seedRow + Int(round(sin(a) * r * 0.95))
            putCell(&grid, col: px, row: py, char: d % 2 == 0 ? "·" : "°", role: .petalSecondary, depth: Double.random(in: 0.72...0.98))
        }

        return finalizeArtwork(kind: .nySnowflakeConstellation, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 6. Winter Snowman

    func generateNYSnowman(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.84)
        var grid: [GridKey: ASCIICell] = [:]

        let scale = max(0.75, min(1.35, Double(rows) / 30.0))
        let r1 = max(3.2, 4.4 * scale) // bottom sphere
        let r2 = max(2.5, 3.3 * scale) // torso
        let r3 = max(1.8, 2.3 * scale) // head

        let c1Row = seedRow - Int(round(r1 * 0.95))
        let c2Row = c1Row - Int(round((r1 + r2) * 0.78))
        let c3Row = c2Row - Int(round((r2 + r3) * 0.78))

        // Snow ground
        for dx in -12...12 {
            putCell(&grid, col: seedCol + dx, row: seedRow + 1, char: dx % 2 == 0 ? "~" : "·", role: .petalSecondary, depth: 0.04 + Double(abs(dx)) * 0.008)
        }

        // Three stacked snowballs
        drawSnowSphere(&grid, cx: seedCol, cy: c1Row, radius: r1, baseDepth: 0.08, depthSpan: 0.25)
        drawSnowSphere(&grid, cx: seedCol, cy: c2Row, radius: r2, baseDepth: 0.32, depthSpan: 0.25)
        drawSnowSphere(&grid, cx: seedCol, cy: c3Row, radius: r3, baseDepth: 0.56, depthSpan: 0.22)

        // Buttons on torso
        for b in -1...1 {
            putCell(&grid, col: seedCol, row: c2Row + b, char: "•", role: .stem, depth: 0.62, overwrite: true)
        }

        // Cozy scarf around neck
        let neckRow = (c2Row + c3Row) / 2 + 1
        let scarfW = max(3, Int(round(r3 * 1.4)))
        for dx in -scarfW...scarfW {
            putCell(&grid, col: seedCol + dx, row: neckRow, char: "=", role: .petalPrimary, depth: 0.74, overwrite: true)
        }
        for tail in 1...3 {
            putCell(&grid, col: seedCol + scarfW - 1 + tail / 2, row: neckRow + tail, char: "~", role: .petalPrimary, depth: 0.78 + Double(tail) * 0.02, overwrite: true)
        }

        // Face
        putCell(&grid, col: seedCol - 1, row: c3Row - 1, char: "•", role: .stem, depth: 0.80, overwrite: true)
        putCell(&grid, col: seedCol + 1, row: c3Row - 1, char: "•", role: .stem, depth: 0.80, overwrite: true)
        putCell(&grid, col: seedCol, row: c3Row, char: ">", role: .accent, depth: 0.82, overwrite: true)

        // Top Hat
        let brimRow = c3Row - Int(round(r3))
        let brimW = max(3, Int(round(r3 * 1.55)))
        for dx in -brimW...brimW {
            putCell(&grid, col: seedCol + dx, row: brimRow, char: "─", role: .stem, depth: 0.84)
        }
        for hy in 1...2 {
            for dx in -(brimW - 1)...(brimW - 1) {
                putCell(&grid, col: seedCol + dx, row: brimRow - hy, char: hy == 1 ? "#" : "_", role: hy == 1 ? .petalSecondary : .stem, depth: 0.87 + Double(hy) * 0.02)
            }
        }

        // Twig arms
        let armReach = max(4, Int(round(r2 * 1.9)))
        for side in [-1, 1] {
            for s in 1...armReach {
                let ax = seedCol + side * (Int(round(r2 * 1.5)) + s)
                let ay = c2Row - (s / 2)
                putCell(&grid, col: ax, row: ay, char: side > 0 ? "/" : "\\", role: .stem, depth: 0.75 + Double(s) * 0.03)
                if s == armReach {
                    putCell(&grid, col: ax + side, row: ay - 1, char: "·", role: .accent, depth: 0.94)
                    putCell(&grid, col: ax + side, row: ay + 1, char: "·", role: .accent, depth: 0.94)
                }
            }
        }

        // Surrounding drifting snow sparkle
        if densityMultiplier >= 0.9 {
            for i in 0..<12 {
                let fx = seedCol + Int.random(in: -16...16)
                let fy = Int.random(in: max(2, brimRow - 4)...seedRow)
                putCell(&grid, col: fx, row: fy, char: i % 2 == 0 ? "❅" : "·", role: .petalSecondary, depth: 0.96)
            }
        }

        return finalizeArtwork(kind: .nySnowman, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 7. Midnight Clock (12:00 New Year Strike)

    func generateNYMidnightClock(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let radius = Double(min(rows - 6, (cols - 8) / 2)) * 0.42
        putCell(&grid, col: seedCol, row: seedRow, char: "◈", role: .accent, depth: 0.02)

        // Clock hands pointing at 12:00 (both upward, subtle twin highlight)
        let hourLen = max(3, Int(radius * 0.55))
        let minLen = max(4, Int(radius * 0.82))
        for h in 1...minLen {
            let frac = Double(h) / Double(minLen)
            putCell(&grid, col: seedCol, row: seedRow - h, char: h == minLen ? "▲" : "│", role: h <= hourLen ? .accent : .petalPrimary, depth: 0.06 + frac * 0.25)
        }
        // Subtle "12" sparkle at top of dial
        putCell(&grid, col: seedCol - 1, row: seedRow - Int(round(radius * 0.78)), char: "✦", role: .accent, depth: 0.34)
        putCell(&grid, col: seedCol + 1, row: seedRow - Int(round(radius * 0.78)), char: "✦", role: .accent, depth: 0.34)

        // Dial ring & 12 hour markers
        let ringSteps = max(48, Int(radius * 18))
        for i in 0..<ringSteps {
            let a = (Double(i) / Double(ringSteps)) * 2.0 * .pi
            let col = seedCol + Int(round(cos(a) * radius * 1.85))
            let row = seedRow + Int(round(sin(a) * radius * 0.95))
            putCell(&grid, col: col, row: row, char: i % 2 == 0 ? "·" : "◦", role: .petalSecondary, depth: 0.40)
        }
        for hr in 0..<12 {
            let a = -.pi / 2.0 + (Double(hr) / 12.0) * 2.0 * .pi
            let col = seedCol + Int(round(cos(a) * radius * 1.85))
            let row = seedRow + Int(round(sin(a) * radius * 0.95))
            putCell(&grid, col: col, row: row, char: hr % 3 == 0 ? "✦" : "•", role: .accent, depth: 0.55)
        }

        // Midnight chime radiating sparks outside the clock
        let sparkRays = max(12, Int(round(16.0 * densityMultiplier)))
        for r in 0..<sparkRays {
            let a = (Double(r) / Double(sparkRays)) * 2.0 * .pi
            for step in 1...3 {
                let dist = radius * (1.10 + Double(step) * 0.14)
                let sx = seedCol + Int(round(cos(a) * dist * 1.85))
                let sy = seedRow + Int(round(sin(a) * dist * 0.95))
                let ch: Character = step == 3 ? "✧" : (step == 2 ? "*" : "·")
                let role: CellRole = step == 1 ? .petalPrimary : .accent
                putCell(&grid, col: sx, row: sy, char: ch, role: role, depth: 0.65 + Double(step) * 0.10)
            }
        }

        return finalizeArtwork(kind: .nyMidnightClock, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 8. Midnight Fireworks (Multi-Burst Willow & Chrysanthemum)

    func generateNYFireworks(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.86)
        var grid: [GridKey: ASCIICell] = [:]

        let burstCount = densityMultiplier >= 1.2 ? 4 : 3
        let mainBurstRow = Int(Double(rows) * 0.34)
        let burstSpecs: [(dxFrac: Double, rowFrac: Double, rScale: Double, primary: Bool)] = [
            (0.0, 0.34, 1.0, true),
            (-0.26, 0.44, 0.72, false),
            (0.26, 0.42, 0.76, false),
            (-0.14, 0.24, 0.56, true)
        ]

        let maxBurstR = Double(min(rows - 8, (cols - 10) / 2)) * 0.34

        for bIdx in 0..<min(burstCount, burstSpecs.count) {
            let spec = burstSpecs[bIdx]
            let bx = seedCol + Int(round(Double(cols) * spec.dxFrac))
            let by = Int(round(Double(rows) * spec.rowFrac))
            let bRadius = maxBurstR * spec.rScale
            let startDepth = Double(bIdx) * 0.14

            // Launch trail from ground seed up to burst center
            let trailSteps = max(5, (seedRow - by) / 2)
            for t in 0...trailSteps {
                let f = Double(t) / Double(trailSteps)
                let tx = Int(round(Double(seedCol) + Double(bx - seedCol) * pow(f, 0.8)))
                let ty = Int(round(Double(seedRow) + Double(by - seedRow) * f))
                putCell(&grid, col: tx, row: ty, char: t % 2 == 0 ? ":" : "·", role: .stem, depth: min(0.45, startDepth + f * 0.25))
            }

            // Radiant burst arcs with gentle gravity droop
            let rays = max(12, Int(round(18.0 * spec.rScale * max(0.85, densityMultiplier))))
            putCell(&grid, col: bx, row: by, char: "✦", role: .accent, depth: startDepth + 0.26)
            for r in 0..<rays {
                let angle = (Double(r) / Double(rays)) * 2.0 * .pi
                let rayLen = bRadius * Double.random(in: 0.78...1.05)
                let steps = max(4, Int(rayLen * 1.3))
                for s in 1...steps {
                    let sf = Double(s) / Double(steps)
                    let px = Double(bx) + cos(angle) * rayLen * sf * 1.85
                    let py = Double(by) + sin(angle) * rayLen * sf * 0.92 + pow(sf, 2.2) * (bRadius * 0.28)
                    let ch: Character = s == steps ? "✦" : (sf > 0.6 ? "*" : "·")
                    let role: CellRole = s == steps ? .accent : (spec.primary ? .petalPrimary : .petalSecondary)
                    putCell(&grid, col: Int(round(px)), row: Int(round(py)), char: ch, role: role, depth: min(0.99, startDepth + 0.28 + sf * 0.42))
                }
            }
        }

        // Horizon glow line
        _ = mainBurstRow
        return finalizeArtwork(kind: .nyFireworks, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 9. Champagne Flutes & Effervescence

    func generateNYChampagne(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.84)
        var grid: [GridKey: ASCIICell] = [:]

        let glassH = max(10, Int(Double(rows) * 0.42))
        let stemH = max(4, glassH / 2)
        let bowlH = glassH - stemH
        let fluteOffsets = [-6, 6]

        for (idx, offset) in fluteOffsets.enumerated() {
            let tilt = idx == 0 ? 1.0 : -1.0
            let baseCol = seedCol + offset

            // Base foot
            for bx in -2...2 {
                putCell(&grid, col: baseCol + bx, row: seedRow, char: "─", role: .stem, depth: 0.04 + Double(abs(bx)) * 0.02)
            }
            // Slender stem
            for s in 1...stemH {
                let d = 0.08 + Double(s) / Double(stemH) * 0.18
                putCell(&grid, col: baseCol + Int(round(tilt * Double(s) * 0.12)), row: seedRow - s, char: "│", role: .stem, depth: d)
            }

            // Champagne flute bowl
            let bowlBaseRow = seedRow - stemH
            let bowlBaseCol = baseCol + Int(round(tilt * Double(stemH) * 0.12))
            for b in 0...bowlH {
                let bf = Double(b) / Double(max(1, bowlH))
                let halfW = max(1, Int(round(1.0 + bf * 2.3)))
                let centerShift = Int(round(tilt * bf * 1.4))
                let r = bowlBaseRow - b
                let c = bowlBaseCol + centerShift
                let d = 0.28 + bf * 0.34

                putCell(&grid, col: c - halfW, row: r, char: "\\", role: .petalSecondary, depth: d)
                putCell(&grid, col: c + halfW, row: r, char: "/", role: .petalSecondary, depth: d)

                // Golden champagne fill in lower 70% of bowl
                if bf < 0.72 && halfW > 1 {
                    for fx in -(halfW - 1)...(halfW - 1) {
                        let ch: Character = bf > 0.60 ? "~" : ((b + fx) % 3 == 0 ? "°" : "·")
                        putCell(&grid, col: c + fx, row: r, char: ch, role: .accent, depth: d + 0.04)
                    }
                }
            }
        }

        // Clink point sparkle + rising effervescent bubbles
        let clinkRow = seedRow - glassH
        putCell(&grid, col: seedCol, row: clinkRow, char: "✦", role: .accent, depth: 0.64)

        let bubbleCount = max(24, Int(round(40.0 * densityMultiplier)))
        let maxBubbleRise = max(6, clinkRow - 3)
        for i in 0..<bubbleCount {
            let f = Double(i) / Double(bubbleCount)
            let spread = Double.random(in: -1.0...1.0) * (3.0 + f * 10.0)
            let bx = seedCol + Int(round(spread))
            let by = clinkRow - 1 - Int(round(f * Double(maxBubbleRise)))
            if by < 2 { continue }
            let ch: Character = (["◦", "°", "·", "✦", "✧"] as [Character])[i % 5]
            let role: CellRole = i % 3 == 0 ? .accent : (i % 2 == 0 ? .petalPrimary : .petalSecondary)
            putCell(&grid, col: bx, row: by, char: ch, role: role, depth: min(0.99, 0.66 + f * 0.33))
        }

        return finalizeArtwork(kind: .nyChampagne, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 10. Wrapped Gift Box

    func generateNYGiftBox(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.78)
        var grid: [GridKey: ASCIICell] = [:]

        let boxHalfW = max(7, min(14, cols / 6))
        let boxH = max(7, min(13, rows / 3))
        let topRow = seedRow - boxH
        let lidRow = topRow + max(2, boxH / 4)

        // Box outline & wrapping fill
        for r in topRow...seedRow {
            let isEdgeRow = (r == topRow || r == seedRow || r == lidRow)
            let halfW = (r <= lidRow) ? boxHalfW + 1 : boxHalfW
            let heightFrac = Double(seedRow - r) / Double(max(1, boxH))
            for dx in -halfW...halfW {
                let isVertRibbon = abs(dx) <= 1
                let isHorizRibbon = abs(r - (lidRow + seedRow) / 2) == 0
                let isSideEdge = abs(dx) == halfW

                let ch: Character
                let role: CellRole
                if isSideEdge && isEdgeRow {
                    ch = "+"
                    role = .petalSecondary
                } else if isSideEdge {
                    ch = "│"
                    role = .petalSecondary
                } else if isEdgeRow {
                    ch = "─"
                    role = .petalSecondary
                } else if isVertRibbon || isHorizRibbon {
                    ch = isVertRibbon && isHorizRibbon ? "✦" : (isVertRibbon ? "║" : "═")
                    role = .accent
                } else {
                    ch = ((r + dx) % 3 == 0) ? "·" : "░"
                    role = .petalPrimary
                }
                putCell(&grid, col: seedCol + dx, row: r, char: ch, role: role, depth: 0.06 + heightFrac * 0.50)
            }
        }

        // Lush bow on top of lid
        let bowRow = topRow - 1
        putCell(&grid, col: seedCol, row: bowRow, char: "✿", role: .accent, depth: 0.60)
        for side in [-1.0, 1.0] {
            for i in 0...14 {
                let t = (Double(i) / 14.0) * 2.0 * .pi
                let lx = side * (2.6 + cos(t) * 2.2)
                let ly = -1.1 + sin(t) * 1.1
                putCell(&grid, col: seedCol + Int(round(lx)), row: bowRow + Int(round(ly)), char: i % 2 == 0 ? "~" : "❀", role: .accent, depth: 0.64 + Double(i) * 0.01)
            }
        }

        // Magic sparkles rising from the present
        let sparkCount = max(14, Int(round(24.0 * densityMultiplier)))
        for i in 0..<sparkCount {
            let f = Double(i) / Double(sparkCount)
            let sx = seedCol + Int(round(Double.random(in: -1.0...1.0) * Double(boxHalfW) * 1.3))
            let sy = bowRow - 2 - Int(round(f * Double(rows) * 0.25))
            if sy < 2 { continue }
            putCell(&grid, col: sx, row: sy, char: i % 2 == 0 ? "✦" : "·", role: i % 3 == 0 ? .accent : .petalSecondary, depth: min(0.99, 0.78 + f * 0.20))
        }

        return finalizeArtwork(kind: .nyGiftBox, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 11. Holiday Holly Wreath

    func generateNYHollyWreath(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let outerR = Double(min(rows - 6, (cols - 8) / 2)) * 0.44
        let innerR = outerR * 0.56
        let midR = (outerR + innerR) * 0.5
        let leafCount = max(120, Int(round(200.0 * densityMultiplier)))
        let wreathChars: [Character] = ["❀", "✿", "~", "*", "v", "^", "·"]

        // Circular evergreen bough ring growing outward from bottom center (seed)
        for i in 0..<leafCount {
            let frac = Double(i) / Double(leafCount)
            let theta = .pi / 2.0 + frac * 2.0 * .pi
            let radial = midR + Double.random(in: -(outerR - innerR) * 0.48 ... (outerR - innerR) * 0.48)
            let col = seedCol + Int(round(cos(theta) * radial * 1.85))
            let row = seedRow + Int(round(sin(theta) * radial * 0.95))

            let isBerry = (i % 9 == 0)
            let isSpark = (i % 13 == 0)
            let ch: Character = isBerry ? "•" : (isSpark ? "✦" : wreathChars[i % wreathChars.count])
            let role: CellRole = isBerry ? .petalPrimary : (isSpark ? .accent : .leaf)
            // Grow symmetrically around both sides from bottom bow
            let symFrac = abs(frac - 0.5) * 2.0
            let depth = min(0.86, 0.05 + (1.0 - symFrac) * 0.78)
            putCell(&grid, col: col, row: row, char: ch, role: role, depth: depth)
        }

        // Festive ribbon bow at bottom of wreath
        let bowRow = seedRow + Int(round(midR * 0.95))
        putCell(&grid, col: seedCol, row: bowRow, char: "✿", role: .petalPrimary, depth: 0.88)
        for side in [-1, 1] {
            for k in 1...4 {
                putCell(&grid, col: seedCol + side * k, row: bowRow - (k % 2), char: "~", role: .petalPrimary, depth: 0.90)
                putCell(&grid, col: seedCol + side * (k / 2 + 1), row: bowRow + k, char: side > 0 ? "\\" : "/", role: .petalSecondary, depth: 0.92 + Double(k) * 0.015)
            }
        }

        return finalizeArtwork(kind: .nyHollyWreath, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 12. Hanging Ornaments (Three Baubles on Evergreen Bough)

    func generateNYOrnaments(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = max(3, Int(Double(rows) * 0.16))
        var grid: [GridKey: ASCIICell] = [:]

        let boughHalf = max(12, min(28, Int(Double(cols) * 0.34)))
        // Top pine bough
        for dx in -boughHalf...boughHalf {
            let sway = Int(round(sin(Double(dx) * 0.22) * 0.8))
            let dist = Double(abs(dx)) / Double(boughHalf)
            putCell(&grid, col: seedCol + dx, row: seedRow + sway, char: dx % 2 == 0 ? "~" : "^", role: .leaf, depth: 0.04 + dist * 0.16)
            if abs(dx) % 2 == 0 {
                putCell(&grid, col: seedCol + dx, row: seedRow + sway + 1, char: "v", role: .leaf, depth: 0.08 + dist * 0.16)
            }
        }

        let specs: [(dxFrac: Double, cordLen: Int, radius: Double, pattern: Int)] = [
            (-0.55, max(5, rows / 5), max(2.8, Double(rows) * 0.12), 0),
            (0.0, max(7, rows / 3), max(3.6, Double(rows) * 0.16), 1),
            (0.55, max(4, rows / 6), max(2.8, Double(rows) * 0.12), 2)
        ]

        for (idx, spec) in specs.enumerated() {
            let cx = seedCol + Int(round(Double(boughHalf) * spec.dxFrac))
            let baseD = 0.22 + Double(idx) * 0.10
            for c in 1...spec.cordLen {
                putCell(&grid, col: cx, row: seedRow + c, char: "│", role: .stem, depth: baseD + Double(c) * 0.02)
            }
            let capRow = seedRow + spec.cordLen + 1
            putCell(&grid, col: cx, row: capRow, char: "╦", role: .accent, depth: baseD + 0.24)

            let centerRow = capRow + Int(round(spec.radius)) + 1
            let rInt = Int(ceil(spec.radius))
            for dy in -rInt...rInt {
                for dx in -(rInt * 2)...(rInt * 2) {
                    let nx = Double(dx) / 1.85
                    let ny = Double(dy) / 0.95
                    let dist = hypot(nx, ny)
                    if dist <= spec.radius {
                        let isRim = dist > spec.radius * 0.82
                        let ch: Character
                        let role: CellRole
                        if isRim {
                            ch = "◦"
                            role = idx == 1 ? .petalPrimary : .petalSecondary
                        } else if spec.pattern == 0 {
                            ch = dy % 2 == 0 ? "~" : "·"
                            role = dy % 2 == 0 ? .accent : .petalPrimary
                        } else if spec.pattern == 1 {
                            ch = (abs(dx) + abs(dy)) % 3 == 0 ? "✦" : "·"
                            role = (abs(dx) + abs(dy)) % 3 == 0 ? .accent : .petalPrimary
                        } else {
                            ch = dx % 2 == 0 ? "*" : "°"
                            role = .petalSecondary
                        }
                        let d = min(0.96, baseD + 0.28 + (dist / spec.radius) * 0.28)
                        putCell(&grid, col: cx + dx, row: centerRow + dy, char: ch, role: role, depth: d)
                    }
                }
            }
        }

        if densityMultiplier >= 1.1 {
            for k in 0..<12 {
                let sx = seedCol + Int.random(in: -boughHalf...boughHalf)
                let sy = seedRow + Int.random(in: 2...max(4, rows / 2))
                putCell(&grid, col: sx, row: sy, char: k % 2 == 0 ? "✧" : "·", role: .accent, depth: 0.95)
            }
        }

        return finalizeArtwork(kind: .nyOrnaments, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 13. Winter Snow Globe

    func generateNYSnowGlobe(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.80)
        var grid: [GridKey: ASCIICell] = [:]

        let radius = Double(min(rows - 8, (cols - 8) / 2)) * 0.38
        let centerRow = seedRow - Int(round(radius * 0.95)) - 2
        let baseHalfW = max(5, Int(round(radius * 1.15)))

        // Wooden/pastel pedestal base
        for r in 0...2 {
            let w = baseHalfW + r
            for dx in -w...w {
                let ch: Character = (r == 1 && abs(dx) < w - 1) ? "✦" : (r == 0 ? "═" : "─")
                let role: CellRole = (r == 1 && abs(dx) < w - 1 && dx % 3 == 0) ? .accent : .stem
                putCell(&grid, col: seedCol + dx, row: seedRow + r - 1, char: ch, role: role, depth: 0.04 + Double(abs(dx)) * 0.01)
            }
        }

        // Miniature pine tree inside the globe
        let miniH = max(4, Int(round(radius * 0.95)))
        let miniBaseRow = centerRow + Int(round(radius * 0.65))
        for dy in 0..<miniH {
            let frac = Double(dy) / Double(miniH)
            let w = max(0, Int(round((1.0 - frac) * radius * 0.72)))
            for dx in -w...w {
                let ch: Character = (dy == miniH - 1) ? "✦" : (abs(dx) == w && w > 0 ? (dx < 0 ? "/" : "\\") : "^")
                let role: CellRole = (dy == miniH - 1) ? .accent : .leaf
                putCell(&grid, col: seedCol + dx, row: miniBaseRow - dy, char: ch, role: role, depth: 0.16 + frac * 0.28)
            }
        }

        // Swirling snow inside globe
        let swirlCount = max(18, Int(round(32.0 * densityMultiplier)))
        for i in 0..<swirlCount {
            let a = Double.random(in: 0...(2 * .pi))
            let r = radius * Double.random(in: 0.2...0.85)
            let sx = seedCol + Int(round(cos(a) * r * 1.85))
            let sy = centerRow + Int(round(sin(a) * r * 0.92))
            if sy < miniBaseRow {
                putCell(&grid, col: sx, row: sy, char: i % 3 == 0 ? "❅" : "·", role: .petalSecondary, depth: 0.45 + Double(i % 5) * 0.04)
            }
        }

        // Glass dome arc
        let domeSteps = max(48, Int(radius * 20))
        for i in 0...domeSteps {
            let a = -.pi * 1.12 + (Double(i) / Double(domeSteps)) * (.pi * 1.24)
            let gx = seedCol + Int(round(cos(a) * radius * 1.85))
            let gy = centerRow + Int(round(sin(a) * radius * 0.95))
            let ch: Character = i % 6 == 0 ? "✧" : "◦"
            let role: CellRole = i % 6 == 0 ? .accent : .petalPrimary
            putCell(&grid, col: gx, row: gy, char: ch, role: role, depth: 0.70 + (Double(i) / Double(domeSteps)) * 0.25)
        }

        return finalizeArtwork(kind: .nySnowGlobe, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 14. Snowy Winter Cabin

    func generateNYCozyCabin(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.80)
        var grid: [GridKey: ASCIICell] = [:]

        let halfW = max(7, min(12, cols / 6))
        let wallH = max(4, min(7, rows / 5))
        let roofH = max(4, min(7, rows / 5))
        let roofBaseRow = seedRow - wallH

        // Snowy foreground
        for dx in -(halfW + 8)...(halfW + 8) {
            putCell(&grid, col: seedCol + dx, row: seedRow + 1, char: dx % 2 == 0 ? "~" : "_", role: .petalSecondary, depth: 0.03 + Double(abs(dx)) * 0.008)
        }

        // Cabin walls + warm glowing window + door
        for r in 0..<wallH {
            let row = seedRow - r
            for dx in -halfW...halfW {
                let isDoor = abs(dx) <= 1 && r < max(2, wallH - 1)
                let isWindow = (dx >= 3 && dx <= 5) && (r >= 1 && r <= 2)
                let ch: Character
                let role: CellRole
                if abs(dx) == halfW {
                    ch = "│"
                    role = .stem
                } else if isDoor {
                    ch = "▓"
                    role = .stem
                } else if isWindow {
                    ch = "✦"
                    role = .accent
                } else {
                    ch = "="
                    role = .stem
                }
                putCell(&grid, col: seedCol + dx, row: row, char: ch, role: role, depth: 0.12 + Double(r) * 0.05)
            }
        }

        // Snow-blanketed pitched roof
        for ry in 0...roofH {
            let frac = Double(ry) / Double(roofH)
            let w = max(0, Int(round((1.0 - frac) * Double(halfW + 2))))
            let row = roofBaseRow - ry
            for dx in -w...w {
                let isEdge = abs(dx) == w
                let ch: Character = isEdge ? (dx < 0 ? "/" : "\\") : (ry % 2 == 0 ? "~" : "·")
                let role: CellRole = isEdge ? .petalSecondary : .petalPrimary
                putCell(&grid, col: seedCol + dx, row: row, char: ch, role: role, depth: 0.42 + frac * 0.24)
            }
        }

        // Chimney + curling warm smoke
        let chimCol = seedCol + halfW / 2
        let chimBaseRow = roofBaseRow - roofH / 2
        for c in 0...2 {
            putCell(&grid, col: chimCol, row: chimBaseRow - c, char: "║", role: .stem, depth: 0.68)
        }
        let smokeLen = max(4, Int(round(6.0 * densityMultiplier)))
        for s in 1...smokeLen {
            let sx = chimCol + Int(round(sin(Double(s) * 0.8) * 1.5)) + s / 3
            let sy = chimBaseRow - 2 - s
            if sy < 2 { break }
            putCell(&grid, col: sx, row: sy, char: s % 2 == 0 ? "◦" : "·", role: .petalSecondary, depth: min(0.95, 0.72 + Double(s) * 0.03))
        }

        // Flanking snow pines + winter stars
        for side in [-1, 1] {
            let px = seedCol + side * (halfW + 5)
            for dy in 0...5 {
                let w = max(0, (5 - dy) / 2)
                for dx in -w...w {
                    putCell(&grid, col: px + dx, row: seedRow - dy, char: dy == 5 ? "✦" : "^", role: dy == 5 ? .accent : .leaf, depth: 0.55 + Double(dy) * 0.05)
                }
            }
        }

        return finalizeArtwork(kind: .nyCozyCabin, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 15. New Year Candlelight (Warm Candle + Pine Sprig + Halo)

    func generateNYCandleLight(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.78)
        var grid: [GridKey: ASCIICell] = [:]

        let candleH = max(7, min(14, rows / 3))
        let halfW = 2

        // Pine sprig & berries at base
        for side in [-1, 1] {
            for dx in 1...7 {
                let ch: Character = dx % 3 == 0 ? "•" : "~"
                let role: CellRole = dx % 3 == 0 ? .petalPrimary : .leaf
                putCell(&grid, col: seedCol + side * (halfW + dx), row: seedRow, char: ch, role: role, depth: 0.06 + Double(dx) * 0.03)
            }
        }

        // Candle body
        for c in 0..<candleH {
            let frac = Double(c) / Double(candleH)
            let row = seedRow - c
            for dx in -halfW...halfW {
                let ch: Character = abs(dx) == halfW ? "│" : (c == candleH - 1 ? "~" : "░")
                let role: CellRole = c == candleH - 1 ? .petalSecondary : .petalPrimary
                putCell(&grid, col: seedCol + dx, row: row, char: ch, role: role, depth: 0.14 + frac * 0.34)
            }
        }

        // Wick + teardrop flame
        let wickRow = seedRow - candleH
        putCell(&grid, col: seedCol, row: wickRow, char: "|", role: .stem, depth: 0.50)
        putCell(&grid, col: seedCol, row: wickRow - 1, char: "(", role: .accent, depth: 0.54)
        putCell(&grid, col: seedCol + 1, row: wickRow - 1, char: ")", role: .accent, depth: 0.54)
        putCell(&grid, col: seedCol, row: wickRow - 2, char: "✦", role: .accent, depth: 0.58)
        putCell(&grid, col: seedCol, row: wickRow - 3, char: "^", role: .accent, depth: 0.62)

        // Concentric warm candlelight halo
        let haloCenterRow = wickRow - 2
        let haloRings = max(3, Int(round(4.0 * densityMultiplier)))
        for ring in 1...haloRings {
            let r = Double(ring) * 2.4
            let pts = ring * 10
            for i in 0..<pts {
                let a = (Double(i) / Double(pts)) * 2.0 * .pi
                let hx = seedCol + Int(round(cos(a) * r * 1.8))
                let hy = haloCenterRow + Int(round(sin(a) * r * 0.9))
                let ch: Character = ring == 1 ? "*" : (i % 2 == 0 ? "·" : "✧")
                putCell(&grid, col: hx, row: hy, char: ch, role: ring == 1 ? .accent : .petalSecondary, depth: min(0.98, 0.64 + Double(ring) * 0.08))
            }
        }

        return finalizeArtwork(kind: .nyCandleLight, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - Shared New Year Geometry Helpers

    private func drawSnowflake(
        _ grid: inout [GridKey: ASCIICell],
        centerCol: Int,
        centerRow: Int,
        radius: Double,
        arms: Int,
        branchesPerArm: Int,
        baseDepth: Double,
        depthSpan: Double,
        tipChar: Character
    ) {
        let steps = max(3, Int(round(radius * 1.4)))
        for aIdx in 0..<arms {
            let angle = (Double(aIdx) / Double(arms)) * 2.0 * .pi - .pi / 2.0
            for s in 1...steps {
                let f = Double(s) / Double(steps)
                let dist = radius * f
                let px = Double(centerCol) + cos(angle) * dist * 1.85
                let py = Double(centerRow) + sin(angle) * dist * 0.95
                let isTip = (s == steps)
                let ch: Character = isTip ? tipChar : (s % 2 == 0 ? "*" : "·")
                let role: CellRole = isTip ? .accent : .petalPrimary
                putCell(&grid, col: Int(round(px)), row: Int(round(py)), char: ch, role: role, depth: min(0.99, baseDepth + f * depthSpan))

                // Side crystalline barbs along each arm
                if branchesPerArm > 0 && s > 1 && s < steps && (s % max(2, steps / (branchesPerArm + 1)) == 0) {
                    let barbLen = max(1.5, radius * (1.0 - f * 0.5) * 0.34)
                    for side in [-1.0, 1.0] {
                        let bAngle = angle + side * (.pi / 3.0)
                        let bSteps = max(1, Int(round(barbLen)))
                        for b in 1...bSteps {
                            let bf = Double(b) / Double(bSteps)
                            let bx = px + cos(bAngle) * barbLen * bf * 1.85
                            let by = py + sin(bAngle) * barbLen * bf * 0.95
                            putCell(&grid, col: Int(round(bx)), row: Int(round(by)), char: b == bSteps ? "✧" : "·", role: .petalSecondary, depth: min(0.99, baseDepth + (f + bf * 0.15) * depthSpan))
                        }
                    }
                }
            }
        }
    }

    private func drawSnowSphere(
        _ grid: inout [GridKey: ASCIICell],
        cx: Int,
        cy: Int,
        radius: Double,
        baseDepth: Double,
        depthSpan: Double
    ) {
        let rInt = Int(ceil(radius))
        for dy in -rInt...rInt {
            for dx in -(rInt * 2)...(rInt * 2) {
                let nx = Double(dx) / 1.85
                let ny = Double(dy) / 0.95
                let dist = hypot(nx, ny)
                if dist <= radius {
                    let norm = dist / max(0.1, radius)
                    let ch: Character
                    if norm > 0.80 {
                        ch = abs(dx) > abs(dy) * 2 ? (dx < 0 ? "(" : ")") : "·"
                    } else {
                        ch = (abs(dx + dy) % 3 == 0) ? "◦" : "·"
                    }
                    let role: CellRole = norm > 0.82 ? .petalPrimary : .petalSecondary
                    putCell(&grid, col: cx + dx, row: cy + dy, char: ch, role: role, depth: min(0.98, baseDepth + norm * depthSpan))
                }
            }
        }
    }

    private func drawMiniGift(
        _ grid: inout [GridKey: ASCIICell],
        centerCol: Int,
        bottomRow: Int,
        width: Int,
        height: Int,
        depth: Double,
        primaryRole: CellRole
    ) {
        for r in 0..<height {
            for dx in -(width / 2)...(width / 2) {
                let ch: Character = (dx == 0) ? "│" : (r == height - 1 ? "─" : "░")
                let role: CellRole = (dx == 0) ? .accent : primaryRole
                putCell(&grid, col: centerCol + dx, row: bottomRow - r, char: ch, role: role, depth: depth + Double(r) * 0.02, overwrite: true)
            }
        }
        putCell(&grid, col: centerCol, row: bottomRow - height, char: "✿", role: .accent, depth: min(0.98, depth + 0.06), overwrite: true)
    }
}
