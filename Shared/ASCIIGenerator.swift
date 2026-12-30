import Foundation

enum ArtKind: String, CaseIterable {
    case peony = "peony"
    case roseCurve = "rose_curve"
    case hydrangea = "hydrangea"
    case blossomTree = "blossom_tree"
    case mandalaFlower = "mandala_flower"
    case wildflowers = "wildflowers"
    case dandelion = "dandelion"
    case butterfly = "butterfly"
    case jellyfish = "jellyfish"
    case celestialMoon = "celestial_moon"
    case starburst = "starburst"
    case crystalGeometry = "crystal_geometry"
    case willowFern = "willow_fern"
    case fibonacciSpiral = "fibonacci_spiral"

    // New Year Collection (15 festive artworks)
    case nyPineTree = "ny_pine_tree"
    case nySpiralTree = "ny_spiral_tree"
    case nyCrystalSnowflake = "ny_crystal_snowflake"
    case nyLaceSnowflake = "ny_lace_snowflake"
    case nySnowflakeConstellation = "ny_snowflake_cluster"
    case nySnowman = "ny_snowman"
    case nyMidnightClock = "ny_midnight_clock"
    case nyFireworks = "ny_fireworks"
    case nyChampagne = "ny_champagne"
    case nyGiftBox = "ny_gift_box"
    case nyHollyWreath = "ny_holly_wreath"
    case nyOrnaments = "ny_ornaments"
    case nySnowGlobe = "ny_snow_globe"
    case nyCozyCabin = "ny_cozy_cabin"
    case nyCandleLight = "ny_candle_light"

    var isNewYear: Bool {
        rawValue.hasPrefix("ny_")
    }

    static var classicCases: [ArtKind] {
        allCases.filter { !$0.isNewYear }
    }

    static var newYearCases: [ArtKind] {
        allCases.filter { $0.isNewYear }
    }

    var displayName: String {
        switch self {
        case .peony: return "Lush Peony"
        case .roseCurve: return "Rose Curve"
        case .hydrangea: return "Hydrangea Cloud"
        case .blossomTree: return "Blossom Tree"
        case .mandalaFlower: return "Mandala Lotus"
        case .wildflowers: return "Wildflowers"
        case .dandelion: return "Dandelion Puff"
        case .butterfly: return "Pastel Butterfly"
        case .jellyfish: return "Sea Jellyfish"
        case .celestialMoon: return "Crescent & Stars"
        case .starburst: return "Starburst & Stars"
        case .crystalGeometry: return "Crystal Geometry"
        case .willowFern: return "Willow & Fern"
        case .fibonacciSpiral: return "Pastel Spiral"
        case .nyPineTree: return "Festive Pine Tree"
        case .nySpiralTree: return "Spiral Garland Tree"
        case .nyCrystalSnowflake: return "Crystal Snowflake"
        case .nyLaceSnowflake: return "Frost Lace Snowflake"
        case .nySnowflakeConstellation: return "Snowflake Cluster"
        case .nySnowman: return "Winter Snowman"
        case .nyMidnightClock: return "Midnight Clock"
        case .nyFireworks: return "Midnight Fireworks"
        case .nyChampagne: return "Champagne Flutes"
        case .nyGiftBox: return "Wrapped Gift Box"
        case .nyHollyWreath: return "Holiday Wreath"
        case .nyOrnaments: return "Hanging Ornaments"
        case .nySnowGlobe: return "Winter Snow Globe"
        case .nyCozyCabin: return "Snowy Winter Cabin"
        case .nyCandleLight: return "New Year Candle"
        }
    }
}

struct ASCIICell {
    let col: Int
    let row: Int
    let character: Character
    let role: CellRole
    /// Normalized order from seed (0.0 = seed, 1.0 = outermost tip)
    let depth: Double
    let shimmerPhase: Double
}

struct ASCIIArtwork {
    let kind: ArtKind
    let seedCol: Int
    let seedRow: Int
    let cells: [ASCIICell]
}

final class ASCIIGenerator {
    private var lastKind: ArtKind?

    func generateRandom(cols: Int, rows: Int, enabledKinds: Set<ArtKind>, density: ArtDensity) -> ASCIIArtwork {
        let candidates = enabledKinds.isEmpty ? ArtKind.allCases : ArtKind.allCases.filter { enabledKinds.contains($0) }
        let filtered = candidates.count > 1 ? candidates.filter { $0 != lastKind } : candidates
        let kind = filtered.randomElement() ?? .peony
        lastKind = kind

        let safeCols = max(36, cols)
        let safeRows = max(20, rows)
        let mult = density.multiplier

        switch kind {
        case .peony:
            return generateLushPeony(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .roseCurve:
            return generateRoseCurve(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .hydrangea:
            return generateHydrangea(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .blossomTree:
            return generateBlossomTree(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .mandalaFlower:
            return generateMandalaFlower(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .wildflowers:
            return generateWildflowers(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .dandelion:
            return generateDandelion(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .butterfly:
            return generateButterfly(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .jellyfish:
            return generateJellyfish(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .celestialMoon:
            return generateCelestialMoon(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .starburst:
            return generateStarburst(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .crystalGeometry:
            return generateCrystalGeometry(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .willowFern:
            return generateWillowFern(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .fibonacciSpiral:
            return generateFibonacciSpiral(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyPineTree:
            return generateNYPineTree(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nySpiralTree:
            return generateNYSpiralTree(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyCrystalSnowflake:
            return generateNYCrystalSnowflake(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyLaceSnowflake:
            return generateNYLaceSnowflake(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nySnowflakeConstellation:
            return generateNYSnowflakeCluster(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nySnowman:
            return generateNYSnowman(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyMidnightClock:
            return generateNYMidnightClock(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyFireworks:
            return generateNYFireworks(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyChampagne:
            return generateNYChampagne(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyGiftBox:
            return generateNYGiftBox(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyHollyWreath:
            return generateNYHollyWreath(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyOrnaments:
            return generateNYOrnaments(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nySnowGlobe:
            return generateNYSnowGlobe(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyCozyCabin:
            return generateNYCozyCabin(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        case .nyCandleLight:
            return generateNYCandleLight(cols: safeCols, rows: safeRows, densityMultiplier: mult)
        }
    }

    // MARK: - 1. Lush Peony (TikTok-style layered code peony)

    private func generateLushPeony(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let maxR = Double(min(rows - 6, (cols - 8) / 2)) * 0.45
        let layerCount = max(6, Int(round(8.0 * densityMultiplier)))
        let innerChars: [Character] = ["❀", "✿", "·", "•", "◦", "*"]
        let midChars: [Character] = ["✿", "❀", "❁", "(", ")", "~", "·", "°"]
        let outerChars: [Character] = ["❁", "❀", "✿", "✧", "·", "~", "°"]

        // Subtle curved stem & leaves underneath the peony bloom
        let stemHeight = Int(maxR * 0.85)
        for s in 1...max(4, stemHeight) {
            let frac = Double(s) / Double(stemHeight)
            let sx = seedCol + Int(round(sin(frac * 1.4) * 1.5))
            let sy = seedRow + Int(maxR * 0.45) + s / 2
            if sy < rows - 1 {
                putCell(&grid, col: sx, row: sy, char: "|", role: .stem, depth: 0.45 + frac * 0.35)
                if s % 3 == 0 {
                    let dir = (s % 6 == 0) ? 1 : -1
                    for l in 1...3 {
                        putCell(&grid, col: sx + dir * l, row: sy - (l / 2), char: l == 3 ? "·" : "~", role: .leaf, depth: 0.55 + Double(l) * 0.08)
                    }
                }
            }
        }

        // Dense golden/cream center
        putCell(&grid, col: seedCol, row: seedRow, char: "✦", role: .accent, depth: 0.01)
        for ring in 1...2 {
            let r = Double(ring) * 1.2
            let pts = ring * 8
            for i in 0..<pts {
                let a = (Double(i) / Double(pts)) * 2.0 * .pi
                let cx = seedCol + Int(round(cos(a) * r * 1.85))
                let cy = seedRow + Int(round(sin(a) * r * 0.95))
                putCell(&grid, col: cx, row: cy, char: i % 2 == 0 ? "•" : "·", role: .accent, depth: 0.03 + Double(ring) * 0.03)
            }
        }

        // Concentric overlapping ruffled peony petals
        for layer in 1...layerCount {
            let frac = Double(layer) / Double(layerCount)
            let baseR = maxR * (0.18 + 0.82 * frac)
            let lobes = 5 + (layer % 3) * 2
            let phaseShift = Double(layer) * 0.72 + Double.random(in: -0.15...0.15)
            let samples = Int(baseR * 26.0 * max(0.85, densityMultiplier)) + 36

            for i in 0..<samples {
                let theta = (Double(i) / Double(samples)) * 2.0 * .pi
                // Ruffled double-wave petal silhouette
                let wave1 = sin(Double(lobes) * theta + phaseShift)
                let wave2 = cos(Double(lobes * 2) * theta - phaseShift * 0.5) * 0.35
                let petalRadius = baseR * (0.76 + 0.18 * wave1 + 0.06 * wave2)

                // Fill slightly inward from each petal edge for lush volume
                let fillSteps = frac > 0.35 ? 2 : 1
                for f in 0..<fillSteps {
                    let r = petalRadius * (1.0 - Double(f) * 0.14)
                    let col = seedCol + Int(round(cos(theta) * r * 1.85))
                    let row = seedRow + Int(round(sin(theta) * r * 0.95))

                    let ch: Character
                    let role: CellRole
                    if frac < 0.35 {
                        ch = innerChars[i % innerChars.count]
                        role = (i % 3 == 0) ? .accent : .petalPrimary
                    } else if frac < 0.72 {
                        ch = midChars[i % midChars.count]
                        role = (f == 0) ? .petalPrimary : .petalSecondary
                    } else {
                        ch = outerChars[i % outerChars.count]
                        role = (i % 2 == 0) ? .petalSecondary : .petalPrimary
                    }
                    let depth = min(1.0, 0.08 + (r / maxR) * 0.90)
                    putCell(&grid, col: col, row: row, char: ch, role: role, depth: depth)
                }
            }
        }

        // Framing calyx leaves around lower sides of the peony
        for side in [-1.0, 1.0] {
            for k in 0..<8 {
                let t = Double(k) / 7.0
                let angle = (.pi * 0.5) - side * (0.55 + t * 0.55)
                let r = maxR * (0.85 + t * 0.25)
                let lx = seedCol + Int(round(cos(angle) * r * 1.85))
                let ly = seedRow + Int(round(sin(angle) * r * 0.95))
                putCell(&grid, col: lx, row: ly, char: k % 2 == 0 ? "~" : "v", role: .leaf, depth: 0.75 + t * 0.2)
            }
        }

        return finalizeArtwork(kind: .peony, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 2. Blossom Tree (Lush Sakura / Pastel Bonsai)

    private func generateBlossomTree(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2 + Int.random(in: -cols / 10 ... cols / 10)
        let seedRow = Int(Double(rows) * 0.84)
        var grid: [GridKey: ASCIICell] = [:]

        // Soft ground moss
        let groundChars: [Character] = ["~", ".", "·", "_", ",", " "]
        let groundWidth = Int.random(in: 10...16)
        for dx in -groundWidth...groundWidth {
            let ch = groundChars.randomElement() ?? "~"
            if ch != " " {
                putCell(&grid, col: seedCol + dx, row: seedRow + 1, char: ch, role: .leaf, depth: 0.08 + Double(abs(dx)) * 0.012)
            }
        }

        let initialLength = Double(min(rows, cols / 2)) * Double.random(in: 0.26...0.33)
        let initialAngle = -Double.pi / 2 + Double.random(in: -0.14...0.14)
        let maxLevel = densityMultiplier >= 1.2 ? 4 : 3

        func growBranch(x: Double, y: Double, angle: Double, length: Double, level: Int, baseDepth: Double) {
            let steps = max(3, Int(length))
            var curX = x
            var curY = y
            let curve = Double.random(in: -0.045...0.045)

            for s in 1...steps {
                let frac = Double(s) / Double(steps)
                let curAngle = angle + curve * Double(s)
                curX += cos(curAngle) * 1.15
                curY += sin(curAngle) * 0.72

                let col = Int(round(curX))
                let row = Int(round(curY))
                let ch = branchChar(for: curAngle, level: level)
                let d = min(0.84, baseDepth + frac * (0.62 / Double(maxLevel)))
                putCell(&grid, col: col, row: row, char: ch, role: .stem, depth: d)

                if level <= 1 && s < steps - 1 {
                    putCell(&grid, col: col + 1, row: row, char: ch, role: .stem, depth: d + 0.02)
                }
            }

            let nextBaseDepth = min(0.82, baseDepth + (0.62 / Double(maxLevel)))
            if level >= maxLevel {
                let clusterRadius = Double.random(in: 2.8...4.4)
                let count = max(12, Int(Double(Int.random(in: 20...32)) * densityMultiplier))
                let blossomChars: [Character] = ["✿", "❀", "❁", "*", "·", "°", "o", "✦"]
                for _ in 0..<count {
                    let a = Double.random(in: 0...(2 * .pi))
                    let r = Double.random(in: 0.2...clusterRadius)
                    let bx = Int(round(curX + cos(a) * r * 1.55))
                    let by = Int(round(curY + sin(a) * r * 0.88))
                    let isLeaf = Double.random(in: 0...1) < 0.24
                    let ch: Character = isLeaf ? (["~", "v", "·", ","].randomElement() ?? "~") : (blossomChars.randomElement() ?? "✿")
                    let role: CellRole = isLeaf ? .leaf : (Double.random(in: 0...1) < 0.62 ? .petalPrimary : .petalSecondary)
                    let d = min(1.0, nextBaseDepth + (r / clusterRadius) * 0.18)
                    putCell(&grid, col: bx, row: by, char: ch, role: role, depth: d)
                }
                return
            }

            let branches = level == 0 ? 2 : Int.random(in: 2...3)
            for b in 0..<branches {
                let spread = Double.random(in: 0.26...0.58) * (b % 2 == 0 ? -1.0 : 1.0)
                let jitter = Double.random(in: -0.15...0.15)
                let nextLen = length * Double.random(in: 0.68...0.82)
                growBranch(
                    x: curX,
                    y: curY,
                    angle: angle + spread + jitter,
                    length: nextLen,
                    level: level + 1,
                    baseDepth: nextBaseDepth
                )
            }
        }

        growBranch(x: Double(seedCol), y: Double(seedRow), angle: initialAngle, length: initialLength, level: 0, baseDepth: 0.05)

        // Drifting pastel petals around canopy
        let driftCount = max(8, Int(round(14.0 * densityMultiplier)))
        for _ in 0..<driftCount {
            let px = seedCol + Int.random(in: -cols / 4 ... cols / 4)
            let py = Int.random(in: Int(Double(rows) * 0.2) ... seedRow)
            putCell(&grid, col: px, row: py, char: ["·", "°", "✿", "✧"].randomElement() ?? "·", role: .petalSecondary, depth: Double.random(in: 0.88...1.0))
        }

        return finalizeArtwork(kind: .blossomTree, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 3. Mandala Flower (Lush Symmetric Lotus)

    private func generateMandalaFlower(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let maxRadius = Double(min(rows - 6, (cols - 8) / 2)) * 0.45
        let petals = [8, 10, 12, 14].randomElement() ?? 10
        let layers = densityMultiplier > 1.2 ? 5 : (densityMultiplier < 0.8 ? 3 : 4)
        let petalChars: [Character] = ["❀", "✿", "❁", "✦", "✧", "*", "·", "◦"]
        let ringChars: [Character] = ["~", "·", "•", "◦", "*", "✿"]

        putCell(&grid, col: seedCol, row: seedRow, char: "✦", role: .accent, depth: 0.02)

        for layer in 1...layers {
            let layerFrac = Double(layer) / Double(layers)
            let rOuter = maxRadius * layerFrac
            let samples = Int(rOuter * 24.0 * max(0.85, densityMultiplier)) + 32

            for i in 0..<samples {
                let theta = (Double(i) / Double(samples)) * 2.0 * .pi
                let wave = 0.68 + 0.32 * cos(Double(petals) * theta + (layer % 2 == 0 ? .pi / Double(petals) : 0))
                let r = rOuter * wave

                for sub in 0..<(layer >= 2 ? 2 : 1) {
                    let rr = r * (1.0 - Double(sub) * 0.12)
                    let col = seedCol + Int(round(cos(theta) * rr * 1.85))
                    let row = seedRow + Int(round(sin(theta) * rr * 0.95))

                    let ch: Character
                    let role: CellRole
                    if layer == 1 {
                        ch = "·"
                        role = .accent
                    } else if layer == layers {
                        ch = petalChars[i % petalChars.count]
                        role = (i % 2 == 0) ? .petalPrimary : .petalSecondary
                    } else {
                        ch = ringChars[i % ringChars.count]
                        role = (layer % 2 == 0) ? .leaf : .petalPrimary
                    }

                    let depth = min(1.0, 0.08 + (rr / maxRadius) * 0.92)
                    putCell(&grid, col: col, row: row, char: ch, role: role, depth: depth)
                }
            }
        }

        // Delicate outer pollen & starlets
        for k in 0..<(petals * 2) {
            let theta = (Double(k) / Double(petals * 2)) * 2.0 * .pi
            let r = maxRadius * 1.08
            let col = seedCol + Int(round(cos(theta) * r * 1.85))
            let row = seedRow + Int(round(sin(theta) * r * 0.95))
            putCell(&grid, col: col, row: row, char: k % 2 == 0 ? "✦" : "·", role: .accent, depth: 0.98)
        }

        return finalizeArtwork(kind: .mandalaFlower, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 4. Wildflowers (Lush Pastel Meadow Bouquet)

    private func generateWildflowers(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.86)
        var grid: [GridKey: ASCIICell] = [:]

        let stemCount = max(5, Int(round(Double(Int.random(in: 7...10)) * densityMultiplier)))
        let maxHeight = Double(rows) * 0.60
        let flowerHeads: [[String]] = [
            [
                " .✿❀✿. ",
                "✿( • )✿",
                " '✿❀✿' "
            ],
            [
                "  .✦.  ",
                " ❀*o*❀ ",
                "  `*'  "
            ],
            [
                " /✿✧✿\\ ",
                "( ·✦· )",
                " \\_~_/ "
            ],
            [
                " .°❀°. ",
                "(✿o✿o✿)",
                " `~*~' "
            ]
        ]

        // Lush grass tufts at base
        for dx in -12...12 {
            if abs(dx) % 2 == 0 {
                putCell(&grid, col: seedCol + dx, row: seedRow, char: dx < 0 ? "\\" : "/", role: .leaf, depth: 0.06 + Double(abs(dx)) * 0.01)
            }
        }

        for idx in 0..<stemCount {
            let offsetFrac = (Double(idx) / Double(max(1, stemCount - 1))) - 0.5
            let targetSpread = offsetFrac * Double(cols) * 0.52
            let height = maxHeight * Double.random(in: 0.50...1.0)
            let steps = max(8, Int(height))

            var curX = Double(seedCol)
            var curY = Double(seedRow)

            for s in 1...steps {
                let frac = Double(s) / Double(steps)
                let sway = sin(frac * .pi * 1.3) * (targetSpread * 0.14)
                curX = Double(seedCol) + targetSpread * pow(frac, 0.85) + sway
                curY = Double(seedRow) - height * frac

                let col = Int(round(curX))
                let row = Int(round(curY))
                let ch: Character = targetSpread > 2 ? "/" : (targetSpread < -2 ? "\\" : "|")
                let d = min(0.75, 0.05 + frac * 0.70)
                putCell(&grid, col: col, row: row, char: ch, role: .stem, depth: d)

                if s > 2 && s < steps - 2 && s % 3 == 0 {
                    let dir = (s % 6 == 0) ? 1 : -1
                    putCell(&grid, col: col + dir, row: row, char: dir > 0 ? "/" : "\\", role: .leaf, depth: d + 0.04)
                    putCell(&grid, col: col + dir * 2, row: row, char: "~", role: .leaf, depth: d + 0.06)
                }
            }

            let template = flowerHeads.randomElement() ?? flowerHeads[0]
            let headCenterCol = Int(round(curX))
            let headCenterRow = Int(round(curY))
            for (rIdx, line) in template.enumerated() {
                for (cIdx, ch) in line.enumerated() where ch != " " {
                    let col = headCenterCol + cIdx - (line.count / 2)
                    let row = headCenterRow + rIdx - (template.count / 2)
                    let role: CellRole = (ch == "o" || ch == "·" || ch == "•" || ch == "✦") ? .accent : (idx % 2 == 0 ? .petalPrimary : .petalSecondary)
                    putCell(&grid, col: col, row: row, char: ch, role: role, depth: 0.80 + Double(abs(cIdx - 3)) * 0.04)
                }
            }
        }

        return finalizeArtwork(kind: .wildflowers, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 5. Starburst & Stars (Pastel Nova / Constellation Burst)

    private func generateStarburst(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let maxR = Double(min(rows - 6, (cols - 8) / 2)) * 0.46
        let rays = max(8, Int(round(Double([8, 12, 16].randomElement() ?? 12) * max(0.85, densityMultiplier))))
        let starChars: [Character] = ["✦", "✧", "⋆", "∗", "*", "·", "°", "◦"]

        putCell(&grid, col: seedCol, row: seedRow, char: "✦", role: .accent, depth: 0.01)

        for rIdx in 0..<rays {
            let angle = (Double(rIdx) / Double(rays)) * 2.0 * .pi
            let isMajor = (rIdx % 2 == 0)
            let rayLen = maxR * (isMajor ? 1.0 : 0.65)
            let steps = max(6, Int(rayLen * 1.4))

            for s in 1...steps {
                let frac = Double(s) / Double(steps)
                let dist = rayLen * frac
                let col = seedCol + Int(round(cos(angle) * dist * 1.85))
                let row = seedRow + Int(round(sin(angle) * dist * 0.95))

                let ch: Character
                let role: CellRole
                if s == steps {
                    ch = isMajor ? "✦" : "✧"
                    role = .accent
                } else if frac < 0.35 {
                    ch = "*"
                    role = .accent
                } else {
                    ch = starChars[s % starChars.count]
                    role = isMajor ? .petalPrimary : .petalSecondary
                }
                putCell(&grid, col: col, row: row, char: ch, role: role, depth: min(1.0, 0.04 + frac * 0.94))
            }
        }

        // Sparkling stardust rings
        let dustCount = max(25, Int(round(48.0 * densityMultiplier)))
        for _ in 0..<dustCount {
            let a = Double.random(in: 0...(2 * .pi))
            let r = maxR * Double.random(in: 0.25...1.05)
            let col = seedCol + Int(round(cos(a) * r * 1.85))
            let row = seedRow + Int(round(sin(a) * r * 0.95))
            let ch: Character = (["·", "°", "✧", "⋆", "◦"] as [Character]).randomElement() ?? "·"
            let role: CellRole = Double.random(in: 0...1) < 0.4 ? .accent : .petalSecondary
            putCell(&grid, col: col, row: row, char: ch, role: role, depth: min(1.0, 0.1 + (r / maxR) * 0.88))
        }

        return finalizeArtwork(kind: .starburst, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 6. Crystal / Sacred Geometry

    private func generateCrystalGeometry(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let maxR = Double(min(rows - 6, (cols - 8) / 2)) * 0.45
        let sides = [6, 8, 10].randomElement() ?? 6
        let rings = max(3, Int(round(Double(Int.random(in: 3...5)) * densityMultiplier)))

        putCell(&grid, col: seedCol, row: seedRow, char: "◈", role: .accent, depth: 0.02)

        for ring in 1...rings {
            let r = maxR * (Double(ring) / Double(rings))
            let rot = (ring % 2 == 0) ? (.pi / Double(sides)) : 0.0

            for s in 0..<sides {
                let a1 = rot + (Double(s) / Double(sides)) * 2.0 * .pi
                let a2 = rot + (Double(s + 1) / Double(sides)) * 2.0 * .pi
                let x1 = cos(a1) * r * 1.85
                let y1 = sin(a1) * r * 0.95
                let x2 = cos(a2) * r * 1.85
                let y2 = sin(a2) * r * 0.95

                let edgeSteps = max(6, Int(hypot(x2 - x1, y2 - y1)))
                for e in 0...edgeSteps {
                    let t = Double(e) / Double(edgeSteps)
                    let px = seedCol + Int(round(x1 + (x2 - x1) * t))
                    let py = seedRow + Int(round(y1 + (y2 - y1) * t))

                    let isVertex = (e == 0 || e == edgeSteps)
                    let ch: Character = isVertex ? "✦" : lineChar(dx: x2 - x1, dy: y2 - y1)
                    let role: CellRole = isVertex ? .accent : (ring % 2 == 0 ? .petalPrimary : .petalSecondary)
                    let depth = min(1.0, 0.06 + (Double(ring) / Double(rings)) * 0.92)
                    putCell(&grid, col: px, row: py, char: ch, role: role, depth: depth)
                }

                // Connecting radial spoke on outer ring
                if ring == rings && s % 2 == 0 {
                    let spokeSteps = max(4, Int(r))
                    for k in 1..<spokeSteps {
                        let frac = Double(k) / Double(spokeSteps)
                        let sx = seedCol + Int(round(x1 * frac))
                        let sy = seedRow + Int(round(y1 * frac))
                        putCell(&grid, col: sx, row: sy, char: "·", role: .leaf, depth: 0.1 + frac * 0.8)
                    }
                }
            }
        }

        return finalizeArtwork(kind: .crystalGeometry, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 7. Willow / Fern

    private func generateWillowFern(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.85)
        var grid: [GridKey: ASCIICell] = [:]

        let fronds = max(6, Int(round(Double(Int.random(in: 7...10)) * densityMultiplier)))
        let maxLen = Double(rows) * 0.64

        for f in 0..<fronds {
            let side = (f % 2 == 0) ? 1.0 : -1.0
            let spread = Double(f / 2 + 1) * 0.22 * side
            let len = maxLen * Double.random(in: 0.72...1.0)
            let steps = max(12, Int(len))

            var curX = Double(seedCol)
            var curY = Double(seedRow)

            for s in 1...steps {
                let frac = Double(s) / Double(steps)
                let archAngle = -Double.pi / 2 + spread * pow(frac, 0.7) + side * pow(frac, 2.0) * 0.65
                curX += cos(archAngle) * 1.35
                curY += sin(archAngle) * 0.72

                let col = Int(round(curX))
                let row = Int(round(curY))
                let d = min(0.9, 0.05 + frac * 0.82)
                putCell(&grid, col: col, row: row, char: branchChar(for: archAngle, level: 1), role: .stem, depth: d)

                if s > 2 && s % 2 == 0 {
                    let leafletLen = Int(round((1.0 - frac * 0.45) * 3.5))
                    for l in 1...max(1, leafletLen) {
                        let lx = col + Int(side) * l
                        let ly = row + (l / 2)
                        let ch: Character = l == leafletLen ? "·" : "~"
                        let role: CellRole = l == leafletLen ? .petalSecondary : .leaf
                        putCell(&grid, col: lx, row: ly, char: ch, role: role, depth: min(1.0, d + Double(l) * 0.03))
                    }
                }
            }
        }

        return finalizeArtwork(kind: .willowFern, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 8. Fibonacci Spiral / Pastel Constellation

    private func generateFibonacciSpiral(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let maxR = Double(min(rows - 6, (cols - 8) / 2)) * 0.46
        let count = max(90, Int(Double(Int.random(in: 140...200)) * densityMultiplier))
        let goldenAngle = Double.pi * (3.0 - sqrt(5.0))
        let chars: [Character] = ["·", "◦", "•", "*", "✦", "✧", "❀", "✿"]

        putCell(&grid, col: seedCol, row: seedRow, char: "✦", role: .accent, depth: 0.01)

        for i in 1...count {
            let frac = Double(i) / Double(count)
            let r = maxR * sqrt(frac)
            let theta = Double(i) * goldenAngle

            let col = seedCol + Int(round(cos(theta) * r * 1.85))
            let row = seedRow + Int(round(sin(theta) * r * 0.95))

            let ch = chars[i % chars.count]
            let role: CellRole
            switch i % 4 {
            case 0: role = .petalPrimary
            case 1: role = .petalSecondary
            case 2: role = .leaf
            default: role = .accent
            }
            putCell(&grid, col: col, row: row, char: ch, role: role, depth: min(1.0, 0.04 + frac * 0.96))
        }

        return finalizeArtwork(kind: .fibonacciSpiral, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 9. Mathematical Rose Curve

    private func generateRoseCurve(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let maxR = Double(min(rows - 6, (cols - 8) / 2)) * 0.45
        let kValues = [2.5, 3.0, 3.5, 4.0, 5.0, 7.0]
        let k = kValues.randomElement() ?? 3.5
        let layers = max(3, Int(round(4.0 * densityMultiplier)))
        let chars: [Character] = ["❀", "✿", "❁", "~", "·", "◦", "✦"]

        putCell(&grid, col: seedCol, row: seedRow, char: "✦", role: .accent, depth: 0.01)

        for layer in 1...layers {
            let scale = Double(layer) / Double(layers)
            let samples = Int(maxR * 45.0 * max(0.85, densityMultiplier))
            let rot = Double(layer) * 0.35

            for i in 0..<samples {
                let theta = (Double(i) / Double(samples)) * 4.0 * .pi
                let r = maxR * scale * abs(cos(k * theta))
                if r < 0.6 { continue }

                let col = seedCol + Int(round(cos(theta + rot) * r * 1.85))
                let row = seedRow + Int(round(sin(theta + rot) * r * 0.95))
                let ch = chars[(i + layer) % chars.count]
                let role: CellRole = layer == 1 ? .accent : (layer % 2 == 0 ? .petalPrimary : .petalSecondary)
                putCell(&grid, col: col, row: row, char: ch, role: role, depth: min(1.0, 0.05 + (r / maxR) * 0.93))
            }
        }

        return finalizeArtwork(kind: .roseCurve, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 10. Hydrangea Cloud

    private func generateHydrangea(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.78)
        var grid: [GridKey: ASCIICell] = [:]

        let headCenterRow = Int(Double(rows) * 0.40)
        let maxR = Double(min(rows - 8, (cols - 10) / 2)) * 0.38

        // Stem and broad leaves
        for sy in stride(from: seedRow, through: headCenterRow + 2, by: -1) {
            let frac = Double(seedRow - sy) / Double(max(1, seedRow - headCenterRow))
            let sx = seedCol + Int(round(sin(frac * 2.0) * 1.2))
            putCell(&grid, col: sx, row: sy, char: "|", role: .stem, depth: 0.05 + frac * 0.35)
        }
        for side in [-1, 1] {
            for dx in 1...7 {
                for dy in -1...1 {
                    if abs(dy) == 1 && (dx < 2 || dx > 6) { continue }
                    putCell(&grid, col: seedCol + side * dx, row: seedRow - 4 + dy, char: "~", role: .leaf, depth: 0.25 + Double(dx) * 0.04)
                }
            }
        }

        // Dense dome of 4-petal florets
        let floretCount = max(14, Int(round(24.0 * densityMultiplier)))
        let floretChars: [Character] = ["❀", "✿", "❁", "✦", "◦"]
        for i in 0..<floretCount {
            let a = Double(i) * 2.39996
            let r = maxR * sqrt(Double(i + 1) / Double(floretCount))
            let fx = seedCol + Int(round(cos(a) * r * 1.75))
            let fy = headCenterRow + Int(round(sin(a) * r * 0.85))
            let baseDepth = 0.40 + (r / maxR) * 0.45

            putCell(&grid, col: fx, row: fy, char: "•", role: .accent, depth: baseDepth)
            let pChar = floretChars[i % floretChars.count]
            let pRole: CellRole = i % 2 == 0 ? .petalPrimary : .petalSecondary
            putCell(&grid, col: fx - 1, row: fy, char: pChar, role: pRole, depth: min(1.0, baseDepth + 0.08))
            putCell(&grid, col: fx + 1, row: fy, char: pChar, role: pRole, depth: min(1.0, baseDepth + 0.08))
            putCell(&grid, col: fx, row: fy - 1, char: "·", role: pRole, depth: min(1.0, baseDepth + 0.12))
            putCell(&grid, col: fx, row: fy + 1, char: "·", role: pRole, depth: min(1.0, baseDepth + 0.12))
        }

        return finalizeArtwork(kind: .hydrangea, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 11. Dandelion Puff

    private func generateDandelion(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2 - cols / 12
        let seedRow = Int(Double(rows) * 0.84)
        var grid: [GridKey: ASCIICell] = [:]

        let headRow = Int(Double(rows) * 0.38)
        let maxR = Double(min(rows - 8, (cols - 10) / 2)) * 0.34

        for sy in stride(from: seedRow, through: headRow, by: -1) {
            let frac = Double(seedRow - sy) / Double(max(1, seedRow - headRow))
            let sx = seedCol + Int(round(sin(frac * 1.8) * 1.4))
            putCell(&grid, col: sx, row: sy, char: "|", role: .stem, depth: 0.04 + frac * 0.38)
        }

        putCell(&grid, col: seedCol, row: headRow, char: "◉", role: .accent, depth: 0.42)
        let rays = max(20, Int(round(32.0 * densityMultiplier)))
        for i in 0..<rays {
            let theta = (Double(i) / Double(rays)) * 2.0 * .pi
            let rLen = maxR * Double.random(in: 0.85...1.05)
            let steps = max(4, Int(rLen))
            for s in 1...steps {
                let frac = Double(s) / Double(steps)
                let col = seedCol + Int(round(cos(theta) * rLen * frac * 1.85))
                let row = headRow + Int(round(sin(theta) * rLen * frac * 0.95))
                let ch: Character = s == steps ? (i % 2 == 0 ? "✦" : "*") : "·"
                let role: CellRole = s == steps ? .petalSecondary : .accent
                putCell(&grid, col: col, row: row, char: ch, role: role, depth: min(1.0, 0.44 + frac * 0.48))
            }
        }

        // Drifting seeds carried by breeze
        let driftCount = max(6, Int(round(10.0 * densityMultiplier)))
        for d in 0..<driftCount {
            let dx = seedCol + Int(maxR * 1.9) + d * 2 + Int.random(in: 0...3)
            let dy = headRow - Int.random(in: -3...5) - d / 2
            putCell(&grid, col: dx, row: dy, char: "*", role: .petalPrimary, depth: min(1.0, 0.88 + Double(d) * 0.01))
            putCell(&grid, col: dx - 1, row: dy + 1, char: "·", role: .accent, depth: 0.95)
        }

        return finalizeArtwork(kind: .dandelion, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 12. Pastel Butterfly

    private func generateButterfly(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let scale = Double(min(rows - 6, (cols - 8) / 2)) * 0.14
        let samples = max(240, Int(round(360.0 * densityMultiplier)))
        let wingChars: [Character] = ["✿", "❀", "·", "◦", "✦", "~", "°"]

        // Body & antennae
        for by in -4...4 {
            putCell(&grid, col: seedCol, row: seedRow + by, char: by == -4 ? "o" : "|", role: .stem, depth: 0.04 + Double(abs(by)) * 0.03)
        }
        putCell(&grid, col: seedCol - 1, row: seedRow - 5, char: "\\", role: .accent, depth: 0.18)
        putCell(&grid, col: seedCol + 1, row: seedRow - 5, char: "/", role: .accent, depth: 0.18)

        // Parametric butterfly curve
        for layer in 0..<2 {
            let layerScale = layer == 0 ? scale : scale * 0.68
            for i in 0..<samples {
                let t = (Double(i) / Double(samples)) * 2.0 * .pi
                let r = (exp(cos(t)) - 2.0 * cos(4.0 * t) - pow(sin(t / 12.0), 5.0)) * layerScale
                let x = sin(t) * r * 1.75
                let y = -cos(t) * r * 0.85

                let col = seedCol + Int(round(x))
                let row = seedRow + Int(round(y))
                let normDist = min(1.0, hypot(x / 1.75, y) / (scale * 3.2))
                let ch = wingChars[(i + layer) % wingChars.count]
                let role: CellRole = layer == 1 ? .accent : (normDist > 0.7 ? .petalSecondary : .petalPrimary)
                putCell(&grid, col: col, row: row, char: ch, role: role, depth: min(1.0, 0.12 + normDist * 0.86))
            }
        }

        return finalizeArtwork(kind: .butterfly, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 13. Sea Jellyfish

    private func generateJellyfish(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = Int(Double(rows) * 0.34)
        var grid: [GridKey: ASCIICell] = [:]

        let bellRadius = Double(min(rows / 2, cols / 4)) * 0.65
        let bellChars: [Character] = ["❀", "✿", "◦", "·", "~", "✦"]

        // Glowing bell dome
        let rings = max(4, Int(round(5.0 * densityMultiplier)))
        for rStep in 1...rings {
            let r = bellRadius * (Double(rStep) / Double(rings))
            let pts = Int(r * 16) + 12
            for i in 0...pts {
                let a = .pi + (Double(i) / Double(pts)) * .pi
                let col = seedCol + Int(round(cos(a) * r * 1.85))
                let row = seedRow + Int(round(sin(a) * r * 0.90))
                let ch = bellChars[(i + rStep) % bellChars.count]
                let role: CellRole = rStep == 1 ? .accent : (rStep % 2 == 0 ? .petalPrimary : .petalSecondary)
                putCell(&grid, col: col, row: row, char: ch, role: role, depth: 0.05 + (Double(rStep) / Double(rings)) * 0.38)
            }
        }

        // Flowing wavy tentacles
        let tentacleCount = max(6, Int(round(9.0 * densityMultiplier)))
        let tentacleLen = Int(Double(rows) * 0.44)
        for t in 0..<tentacleCount {
            let frac = (Double(t) / Double(max(1, tentacleCount - 1))) - 0.5
            let startX = Double(seedCol) + frac * bellRadius * 2.8
            let phase = Double.random(in: 0...(2 * .pi))
            for s in 1...tentacleLen {
                let sFrac = Double(s) / Double(tentacleLen)
                let wave = sin(sFrac * 5.0 + phase) * 2.2
                let col = Int(round(startX + wave))
                let row = seedRow + s
                if row >= rows - 1 { break }
                let ch: Character = s % 4 == 0 ? "·" : (s % 2 == 0 ? "~" : ":")
                let role: CellRole = sFrac > 0.7 ? .accent : (t % 2 == 0 ? .leaf : .petalSecondary)
                putCell(&grid, col: col, row: row, char: ch, role: role, depth: min(1.0, 0.42 + sFrac * 0.56))
            }
        }

        return finalizeArtwork(kind: .jellyfish, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - 14. Crescent Moon & Stars

    private func generateCelestialMoon(cols: Int, rows: Int, densityMultiplier: Double) -> ASCIIArtwork {
        let seedCol = cols / 2
        let seedRow = rows / 2
        var grid: [GridKey: ASCIICell] = [:]

        let maxR = Double(min(rows - 6, (cols - 8) / 2)) * 0.42
        let moonCenterCol = seedCol - Int(maxR * 0.25)

        // Crescent moon filled with soft symbols
        let moonChars: [Character] = ["✦", "·", "◦", "°", "*", "✧"]
        let rInt = Int(maxR)
        for dy in -rInt...rInt {
            for dx in -(rInt * 2)...(rInt * 2) {
                let nx = Double(dx) / 1.85
                let ny = Double(dy) / 0.95
                let distOuter = hypot(nx, ny)
                let distInner = hypot(nx - maxR * 0.42, ny + maxR * 0.12)
                if distOuter <= maxR && distInner >= maxR * 0.82 {
                    let norm = distOuter / maxR
                    let ch = moonChars[abs(dx + dy) % moonChars.count]
                    let role: CellRole = distOuter > maxR * 0.88 ? .accent : .petalSecondary
                    putCell(&grid, col: moonCenterCol + dx, row: seedRow + dy, char: ch, role: role, depth: min(0.75, 0.05 + norm * 0.65))
                }
            }
        }

        // Surrounding constellation & stardust
        let starCount = max(28, Int(round(48.0 * densityMultiplier)))
        for i in 0..<starCount {
            let a = Double.random(in: 0...(2 * .pi))
            let r = maxR * Double.random(in: 0.55...1.30)
            let sx = seedCol + Int(round(cos(a) * r * 1.85))
            let sy = seedRow + Int(round(sin(a) * r * 0.95))
            let ch: Character = (["✦", "✧", "⋆", "·", "°", "*"] as [Character])[i % 6]
            let role: CellRole = i % 3 == 0 ? .accent : .petalPrimary
            putCell(&grid, col: sx, row: sy, char: ch, role: role, depth: min(1.0, 0.35 + (r / (maxR * 1.3)) * 0.65))
        }

        return finalizeArtwork(kind: .celestialMoon, seedCol: seedCol, seedRow: seedRow, grid: grid)
    }

    // MARK: - Helpers

    struct GridKey: Hashable {
        let col: Int
        let row: Int
    }

    func putCell(_ grid: inout [GridKey: ASCIICell], col: Int, row: Int, char: Character, role: CellRole, depth: Double, overwrite: Bool = false) {
        let key = GridKey(col: col, row: row)
        if !overwrite, let existing = grid[key], existing.depth < depth {
            return
        }
        grid[key] = ASCIICell(
            col: col,
            row: row,
            character: char,
            role: role,
            depth: depth,
            shimmerPhase: Double.random(in: 0...(2 * .pi))
        )
    }

    func branchChar(for angle: Double, level: Int) -> Character {
        let norm = atan2(sin(angle), cos(angle))
        if abs(norm + .pi / 2) < 0.28 {
            return level == 0 ? "|" : "│"
        } else if norm < -.pi / 2 {
            return "\\"
        } else if norm > -.pi / 2 && norm < 0 {
            return "/"
        } else {
            return "~"
        }
    }

    func lineChar(dx: Double, dy: Double) -> Character {
        let angle = abs(atan2(dy, dx))
        if angle < 0.35 || angle > (.pi - 0.35) {
            return "-"
        } else if abs(angle - .pi / 2) < 0.35 {
            return "|"
        } else if (dx * dy) > 0 {
            return "\\"
        } else {
            return "/"
        }
    }

    func finalizeArtwork(kind: ArtKind, seedCol: Int, seedRow: Int, grid: [GridKey: ASCIICell]) -> ASCIIArtwork {
        let sorted = grid.values.sorted { $0.depth < $1.depth }
        return ASCIIArtwork(kind: kind, seedCol: seedCol, seedRow: seedRow, cells: sorted)
    }
}
