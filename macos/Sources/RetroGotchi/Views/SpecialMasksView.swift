import SwiftUI

// MARK: - Rich Illustrated Collector Shell Artwork (11 Original Patterns)

struct SpecialMaskArtworkView: View {
    let mask: SpecialMask

    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height

            switch mask {
            case .cosmicGalaxy:
                drawCosmicGalaxy(ctx: &ctx, w: w, h: h)
            case .dragonVolcano:
                drawDragonVolcano(ctx: &ctx, w: w, h: h)
            case .coralOcean:
                drawCoralOcean(ctx: &ctx, w: w, h: h)
            case .enchantedJungle:
                drawEnchantedJungle(ctx: &ctx, w: w, h: h)
            case .vaporwave90s:
                drawVaporwave(ctx: &ctx, w: w, h: h)
            case .cyberCircuit:
                drawCyberCircuit(ctx: &ctx, w: w, h: h)
            case .sweetSakura:
                drawSweetSakura(ctx: &ctx, w: w, h: h)
            case .thunderStorm:
                drawThunderStorm(ctx: &ctx, w: w, h: h)
            case .lunarEclipse:
                drawLunarEclipse(ctx: &ctx, w: w, h: h)
            case .retroComicPop:
                drawRetroComicPop(ctx: &ctx, w: w, h: h)
            case .imperialGold:
                drawImperialGold(ctx: &ctx, w: w, h: h)
            }
        }
        .allowsHitTesting(false)
    }

    // 1. COSMIC GALAXY (Nebula shimmer, ringed planets, retro rocket, stardust)
    private func drawCosmicGalaxy(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        // Soft nebula clouds
        let nebulae: [(CGFloat, CGFloat, CGFloat, Color)] = [
            (0.22, 0.25, 0.30, Color(red: 0.72, green: 0.24, blue: 0.92).opacity(0.32)),
            (0.80, 0.42, 0.28, Color(red: 0.16, green: 0.62, blue: 0.98).opacity(0.28)),
            (0.30, 0.80, 0.34, Color(red: 0.96, green: 0.30, blue: 0.68).opacity(0.28)),
            (0.76, 0.76, 0.24, Color(red: 0.30, green: 0.85, blue: 0.96).opacity(0.22))
        ]
        for (nx, ny, nr, col) in nebulae {
            let r = w * nr
            ctx.fill(Path(ellipseIn: CGRect(x: w * nx - r, y: h * ny - r, width: r * 2, height: r * 2)), with: .color(col))
        }

        // Top Golden Ringed Planet (Saturn-style)
        let topCenter = CGPoint(x: w * 0.46, y: h * 0.10)
        ctx.fill(Path(ellipseIn: CGRect(x: topCenter.x - 16, y: topCenter.y - 16, width: 32, height: 32)), with: .color(Color(red: 1.0, green: 0.86, blue: 0.26)))
        var topRing = Path()
        topRing.addEllipse(in: CGRect(x: topCenter.x - 28, y: topCenter.y - 7, width: 56, height: 14))
        ctx.stroke(topRing, with: .color(Color(red: 0.22, green: 0.86, blue: 0.98)), lineWidth: 3.5)

        // Upper-right Striped Turquoise Planet
        let ur = CGRect(x: w * 0.72, y: h * 0.24, width: 38, height: 38)
        ctx.fill(Path(ellipseIn: ur), with: .color(Color(red: 0.16, green: 0.82, blue: 0.86)))
        var stripe = Path()
        stripe.move(to: CGPoint(x: ur.minX + 4, y: ur.midY - 6))
        stripe.addLine(to: CGPoint(x: ur.maxX - 4, y: ur.midY - 2))
        stripe.move(to: CGPoint(x: ur.minX + 3, y: ur.midY + 6))
        stripe.addLine(to: CGPoint(x: ur.maxX - 5, y: ur.midY + 9))
        ctx.stroke(stripe, with: .color(Color(red: 0.96, green: 0.42, blue: 0.72)), lineWidth: 4)

        // Left Crescent & Star Orb
        let ml = CGRect(x: w * 0.06, y: h * 0.28, width: 30, height: 30)
        ctx.fill(Path(ellipseIn: ml), with: .color(Color(red: 1.0, green: 0.92, blue: 0.36)))
        ctx.fill(Path(ellipseIn: CGRect(x: ml.minX + 8, y: ml.minY + 3, width: 10, height: 10)), with: .color(Color(red: 0.22, green: 0.76, blue: 0.96).opacity(0.65)))

        // Bottom-left Giant Magenta Striped Ringed Planet
        let blCenter = CGPoint(x: w * 0.24, y: h * 0.86)
        let blR: CGFloat = 46
        ctx.fill(Path(ellipseIn: CGRect(x: blCenter.x - blR, y: blCenter.y - blR, width: blR * 2, height: blR * 2)), with: .color(Color(red: 0.92, green: 0.26, blue: 0.64)))
        var blStripes = Path()
        for offset in stride(from: -24.0, through: 24.0, by: 12.0) {
            blStripes.move(to: CGPoint(x: blCenter.x - 36, y: blCenter.y + offset - 8))
            blStripes.addLine(to: CGPoint(x: blCenter.x + 36, y: blCenter.y + offset + 8))
        }
        ctx.stroke(blStripes, with: .color(Color(red: 0.34, green: 0.22, blue: 0.74).opacity(0.65)), lineWidth: 5)
        var blRing = Path()
        blRing.addEllipse(in: CGRect(x: blCenter.x - 62, y: blCenter.y - 16, width: 124, height: 32))
        ctx.stroke(blRing, with: .color(Color(red: 1.0, green: 0.78, blue: 0.16)), lineWidth: 6)

        // Bottom-right Retro Rocket Ship with Flame!
        let rx = w * 0.81
        let ry = h * 0.72
        var rocket = Path()
        rocket.move(to: CGPoint(x: rx + 10, y: ry - 20))
        rocket.addLine(to: CGPoint(x: rx + 20, y: ry + 4))
        rocket.addLine(to: CGPoint(x: rx - 2, y: ry + 12))
        rocket.addLine(to: CGPoint(x: rx - 10, y: ry - 10))
        rocket.closeSubpath()
        ctx.fill(rocket, with: .color(Color(red: 0.88, green: 0.95, blue: 1.0)))
        ctx.stroke(rocket, with: .color(Color(red: 0.08, green: 0.45, blue: 0.76)), lineWidth: 2)
        // Porthole window
        ctx.fill(Path(ellipseIn: CGRect(x: rx, y: ry - 7, width: 10, height: 10)), with: .color(Color(red: 0.14, green: 0.76, blue: 0.96)))
        // Flame
        var flame = Path()
        flame.move(to: CGPoint(x: rx - 2, y: ry + 12))
        flame.addLine(to: CGPoint(x: rx + 8, y: ry + 10))
        flame.addLine(to: CGPoint(x: rx - 6, y: ry + 26))
        flame.closeSubpath()
        ctx.fill(flame, with: .color(Color(red: 1.0, green: 0.84, blue: 0.18)))

        // Sparkly Stardust & Cross Stars
        drawStarDots(ctx: &ctx, w: w, h: h, color: .white.opacity(0.85), accent: Color(red: 1.0, green: 0.86, blue: 0.30))
    }

    // 2. DRAGON VOLCANO (Lava cracks, scales & fiery embers)
    private func drawDragonVolcano(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        // Scales background
        for row in 0..<12 {
            for col in 0..<8 {
                let cx = CGFloat(col) * (w / 7.0) + (row % 2 == 0 ? 0 : w / 14.0)
                let cy = CGFloat(row) * (h / 11.0)
                let rect = CGRect(x: cx - 18, y: cy - 12, width: 36, height: 24)
                ctx.stroke(Path(ellipseIn: rect), with: .color(Color.black.opacity(0.25)), lineWidth: 1.5)
            }
        }
        // Glowing magma veins
        var cracks = Path()
        cracks.move(to: CGPoint(x: w * 0.10, y: h * 0.20))
        cracks.addLine(to: CGPoint(x: w * 0.24, y: h * 0.36))
        cracks.addLine(to: CGPoint(x: w * 0.14, y: h * 0.56))
        cracks.addLine(to: CGPoint(x: w * 0.26, y: h * 0.84))
        cracks.move(to: CGPoint(x: w * 0.88, y: h * 0.18))
        cracks.addLine(to: CGPoint(x: w * 0.76, y: h * 0.40))
        cracks.addLine(to: CGPoint(x: w * 0.88, y: h * 0.68))
        cracks.addLine(to: CGPoint(x: w * 0.72, y: h * 0.90))
        ctx.stroke(cracks, with: .color(Color(red: 1.0, green: 0.52, blue: 0.10)), lineWidth: 5)
        ctx.stroke(cracks, with: .color(Color(red: 1.0, green: 0.90, blue: 0.34)), lineWidth: 2)
        drawStarDots(ctx: &ctx, w: w, h: h, color: Color(red: 1.0, green: 0.82, blue: 0.24), accent: Color.orange)
    }

    // 3. CORAL OCEAN (Stylized Ukiyo waves, pearls & starfish)
    private func drawCoralOcean(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        for r in 0..<9 {
            let y = h * 0.12 + CGFloat(r) * (h * 0.105)
            for c in 0..<7 {
                let x = CGFloat(c) * (w / 5.5) + (r % 2 == 0 ? 0 : w / 11.0)
                ctx.stroke(Path(ellipseIn: CGRect(x: x - 26, y: y - 16, width: 52, height: 32)), with: .color(Color.white.opacity(0.28)), lineWidth: 2.5)
                ctx.stroke(Path(ellipseIn: CGRect(x: x - 16, y: y - 10, width: 32, height: 20)), with: .color(Color(red: 0.45, green: 0.96, blue: 0.98).opacity(0.35)), lineWidth: 1.8)
            }
        }
        // Bubbles
        let bubbles: [(CGFloat, CGFloat, CGFloat)] = [(0.16, 0.26, 10), (0.82, 0.24, 12), (0.14, 0.76, 14), (0.84, 0.78, 11), (0.50, 0.10, 9)]
        for (bx, by, br) in bubbles {
            let rect = CGRect(x: w * bx - br, y: h * by - br, width: br * 2, height: br * 2)
            ctx.fill(Path(ellipseIn: rect), with: .color(Color.white.opacity(0.28)))
            ctx.stroke(Path(ellipseIn: rect), with: .color(Color.white.opacity(0.75)), lineWidth: 1.5)
        }
    }

    // 4. ENCHANTED JUNGLE (Leaves, petals & golden fireflies)
    private func drawEnchantedJungle(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        let leaves: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (0.14, 0.24, 46, 20), (0.84, 0.26, 46, 20),
            (0.12, 0.78, 52, 24), (0.86, 0.76, 52, 24),
            (0.48, 0.08, 40, 18), (0.48, 0.92, 44, 18)
        ]
        for (lx, ly, lw, lh) in leaves {
            ctx.fill(Path(ellipseIn: CGRect(x: w * lx - lw * 0.5, y: h * ly - lh * 0.5, width: lw, height: lh)), with: .color(Color(red: 0.34, green: 0.92, blue: 0.44).opacity(0.42)))
        }
        drawStarDots(ctx: &ctx, w: w, h: h, color: Color(red: 1.0, green: 0.94, blue: 0.38), accent: Color(red: 0.70, green: 1.0, blue: 0.48))
    }

    // 5. VAPORWAVE 90s (Neon synthwave grid, striped sun & triangles)
    private func drawVaporwave(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        // Retro striped sun at top
        let sun = CGRect(x: w * 0.5 - 32, y: h * 0.05, width: 64, height: 64)
        ctx.fill(Path(ellipseIn: sun), with: .color(Color(red: 1.0, green: 0.54, blue: 0.28).opacity(0.75)))
        // Perspective neon cyan grid on bottom half
        var grid = Path()
        for y in stride(from: h * 0.62, through: h, by: 14.0) {
            grid.move(to: CGPoint(x: 0, y: y))
            grid.addLine(to: CGPoint(x: w, y: y))
        }
        for i in -5...5 {
            grid.move(to: CGPoint(x: w * 0.5 + CGFloat(i) * 18, y: h * 0.62))
            grid.addLine(to: CGPoint(x: w * 0.5 + CGFloat(i) * 46, y: h))
        }
        ctx.stroke(grid, with: .color(Color(red: 0.14, green: 0.96, blue: 0.96).opacity(0.55)), lineWidth: 1.4)
        drawStarDots(ctx: &ctx, w: w, h: h, color: Color(red: 1.0, green: 0.36, blue: 0.84), accent: .cyan)
    }

    // 6. CYBER CIRCUIT (PCB gold traces & glowing cyan nodes)
    private func drawCyberCircuit(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        var traces = Path()
        let lines: [(CGPoint, CGPoint, CGPoint)] = [
            (CGPoint(x: w * 0.08, y: h * 0.22), CGPoint(x: w * 0.20, y: h * 0.30), CGPoint(x: w * 0.20, y: h * 0.50)),
            (CGPoint(x: w * 0.92, y: h * 0.22), CGPoint(x: w * 0.80, y: h * 0.32), CGPoint(x: w * 0.80, y: h * 0.55)),
            (CGPoint(x: w * 0.12, y: h * 0.86), CGPoint(x: w * 0.26, y: h * 0.74), CGPoint(x: w * 0.42, y: h * 0.74)),
            (CGPoint(x: w * 0.88, y: h * 0.86), CGPoint(x: w * 0.74, y: h * 0.74), CGPoint(x: w * 0.58, y: h * 0.74))
        ]
        for (p1, p2, p3) in lines {
            traces.move(to: p1); traces.addLine(to: p2); traces.addLine(to: p3)
            ctx.fill(Path(ellipseIn: CGRect(x: p1.x - 4, y: p1.y - 4, width: 8, height: 8)), with: .color(Color(red: 0.20, green: 0.98, blue: 0.86)))
            ctx.fill(Path(ellipseIn: CGRect(x: p3.x - 4, y: p3.y - 4, width: 8, height: 8)), with: .color(Color(red: 1.0, green: 0.82, blue: 0.26)))
        }
        ctx.stroke(traces, with: .color(Color(red: 0.22, green: 0.94, blue: 0.84).opacity(0.65)), lineWidth: 2.4)
    }

    // 7. SWEET SAKURA (Floating cherry blossom petals & sparkles)
    private func drawSweetSakura(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        let petals: [(CGFloat, CGFloat)] = [
            (0.18, 0.20), (0.82, 0.22), (0.14, 0.52), (0.86, 0.52),
            (0.20, 0.82), (0.80, 0.82), (0.48, 0.10), (0.52, 0.90)
        ]
        for (px, py) in petals {
            let cx = w * px; let cy = h * py
            for i in 0..<5 {
                let a = Double(i) * (Double.pi * 2.0 / 5.0)
                let ox = cx + CGFloat(cos(a)) * 7
                let oy = cy + CGFloat(sin(a)) * 7
                ctx.fill(Path(ellipseIn: CGRect(x: ox - 5, y: oy - 5, width: 10, height: 10)), with: .color(Color.white.opacity(0.72)))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: cx - 3.5, y: cy - 3.5, width: 7, height: 7)), with: .color(Color(red: 1.0, green: 0.82, blue: 0.24)))
        }
    }

    // 8. THUNDER STORM (Electric plasma lightning bolts)
    private func drawThunderStorm(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        var bolt = Path()
        bolt.move(to: CGPoint(x: w * 0.22, y: h * 0.08))
        bolt.addLine(to: CGPoint(x: w * 0.12, y: h * 0.28))
        bolt.addLine(to: CGPoint(x: w * 0.22, y: h * 0.30))
        bolt.addLine(to: CGPoint(x: w * 0.10, y: h * 0.56))
        bolt.move(to: CGPoint(x: w * 0.78, y: h * 0.12))
        bolt.addLine(to: CGPoint(x: w * 0.88, y: h * 0.34))
        bolt.addLine(to: CGPoint(x: w * 0.76, y: h * 0.38))
        bolt.addLine(to: CGPoint(x: w * 0.88, y: h * 0.68))
        bolt.move(to: CGPoint(x: w * 0.24, y: h * 0.88))
        bolt.addLine(to: CGPoint(x: w * 0.42, y: h * 0.78))
        bolt.addLine(to: CGPoint(x: w * 0.56, y: h * 0.88))
        bolt.addLine(to: CGPoint(x: w * 0.78, y: h * 0.80))
        ctx.stroke(bolt, with: .color(Color(red: 0.20, green: 0.86, blue: 1.0).opacity(0.70)), lineWidth: 5.5)
        ctx.stroke(bolt, with: .color(Color(red: 1.0, green: 0.92, blue: 0.26)), lineWidth: 2.2)
    }

    // 9. LUNAR ECLIPSE (Crimson eclipse & golden constellations)
    private func drawLunarEclipse(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        // Crimson halo eclipse at top-left
        let ec = CGRect(x: w * 0.10, y: h * 0.14, width: 34, height: 34)
        ctx.stroke(Path(ellipseIn: ec), with: .color(Color(red: 1.0, green: 0.26, blue: 0.38)), lineWidth: 4.5)
        ctx.fill(Path(ellipseIn: ec.insetBy(dx: 2, dy: 2)), with: .color(Color(red: 0.06, green: 0.05, blue: 0.12)))

        // Golden constellation lines
        var constell = Path()
        let pts = [
            CGPoint(x: w * 0.74, y: h * 0.16), CGPoint(x: w * 0.86, y: h * 0.28),
            CGPoint(x: w * 0.80, y: h * 0.44), CGPoint(x: w * 0.88, y: h * 0.74),
            CGPoint(x: w * 0.72, y: h * 0.86), CGPoint(x: w * 0.22, y: h * 0.84)
        ]
        for i in 0..<(pts.count - 1) {
            constell.move(to: pts[i]); constell.addLine(to: pts[i + 1])
        }
        ctx.stroke(constell, with: .color(Color(red: 1.0, green: 0.86, blue: 0.42).opacity(0.45)), lineWidth: 1.2)
        for pt in pts {
            ctx.fill(Path(ellipseIn: CGRect(x: pt.x - 3.5, y: pt.y - 3.5, width: 7, height: 7)), with: .color(Color(red: 1.0, green: 0.92, blue: 0.56)))
        }
    }

    // 10. RETRO COMIC POP 90s (Halftone dots + bold pop stars)
    private func drawRetroComicPop(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        // Halftone polka matrix
        for row in stride(from: 10.0, through: h, by: 16.0) {
            for col in stride(from: 10.0, through: w, by: 16.0) {
                ctx.fill(Path(ellipseIn: CGRect(x: col, y: row, width: 4.5, height: 4.5)), with: .color(Color.white.opacity(0.18)))
            }
        }
        // Bold comic burst circles
        ctx.fill(Path(ellipseIn: CGRect(x: w * 0.06, y: h * 0.72, width: 50, height: 50)), with: .color(Color(red: 1.0, green: 0.86, blue: 0.14).opacity(0.85)))
        ctx.fill(Path(ellipseIn: CGRect(x: w * 0.78, y: h * 0.16, width: 40, height: 40)), with: .color(Color(red: 1.0, green: 0.22, blue: 0.36).opacity(0.82)))
    }

    // 11. IMPERIAL GOLD (Royal filigree arcs & diamond glints)
    private func drawImperialGold(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        let gold = Color(red: 0.98, green: 0.82, blue: 0.34)
        for inset in stride(from: 14.0, through: 36.0, by: 11.0) {
            ctx.stroke(
                Path(ellipseIn: CGRect(x: inset, y: inset * 1.1, width: w - inset * 2, height: h - inset * 2.2)),
                with: .color(gold.opacity(0.32)),
                lineWidth: 1.6
            )
        }
        drawStarDots(ctx: &ctx, w: w, h: h, color: gold, accent: .white)
    }

    private func drawStarDots(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat, color: Color, accent: Color) {
        let coords: [(CGFloat, CGFloat, CGFloat, Bool)] = [
            (0.16, 0.14, 3.0, false), (0.30, 0.10, 4.5, true), (0.70, 0.14, 3.5, false),
            (0.86, 0.38, 4.0, true), (0.12, 0.44, 3.5, false), (0.14, 0.66, 4.5, true),
            (0.86, 0.62, 3.0, false), (0.72, 0.88, 4.0, true), (0.50, 0.94, 3.2, false)
        ]
        for (sx, sy, sr, isCross) in coords {
            let cx = w * sx; let cy = h * sy
            if isCross {
                var p = Path()
                p.move(to: CGPoint(x: cx - sr * 1.5, y: cy)); p.addLine(to: CGPoint(x: cx + sr * 1.5, y: cy))
                p.move(to: CGPoint(x: cx, y: cy - sr * 1.5)); p.addLine(to: CGPoint(x: cx, y: cy + sr * 1.5))
                ctx.stroke(p, with: .color(accent), lineWidth: 1.8)
            } else {
                ctx.fill(Path(ellipseIn: CGRect(x: cx - sr, y: cy - sr, width: sr * 2, height: sr * 2)), with: .color(color))
            }
        }
    }
}

// MARK: - Chrome Beaded Ball-Chain Keychain (authentic 90s collector hardware!)

struct BeadedBallChainView: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            // Graceful beaded chain curving from top keyring eyelet toward right edge
            let count = 13
            for i in 0..<count {
                let t = CGFloat(i) / CGFloat(count - 1)
                let x = w * 0.54 + t * (w * 0.42) + sin(t * .pi) * 14
                let y = h * 0.045 + t * (h * 0.42)
                let r: CGFloat = 5.2

                // Drop shadow
                ctx.fill(Path(ellipseIn: CGRect(x: x - r + 1.5, y: y - r + 2, width: r * 2, height: r * 2)), with: .color(.black.opacity(0.28)))
                // Chrome metallic bead
                let beadRect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
                ctx.fill(Path(ellipseIn: beadRect), with: .color(Color(white: 0.78)))
                ctx.stroke(Path(ellipseIn: beadRect), with: .color(Color(white: 0.35)), lineWidth: 0.9)
                // Specular highlight dot
                ctx.fill(Path(ellipseIn: CGRect(x: x - r * 0.45, y: y - r * 0.55, width: r * 0.65, height: r * 0.55)), with: .color(.white.opacity(0.95)))
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Subtle 90s Printed Paper Insert Backdrop behind LCD pixels!

struct RetroLCDPaperBackdrop: View {
    let accent: Color
    let isMono: Bool

    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let waveColor = isMono ? Color.black.opacity(0.055) : accent.opacity(0.18)

            // Groovy retro wavy bands (just like classic collector Tamagotchi paper inserts!)
            for band in 0..<5 {
                var p = Path()
                let baseX = CGFloat(band) * (w / 4.2) - 10
                p.move(to: CGPoint(x: baseX, y: 0))
                p.addCurve(
                    to: CGPoint(x: baseX + 18, y: h),
                    control1: CGPoint(x: baseX + 26, y: h * 0.32),
                    control2: CGPoint(x: baseX - 16, y: h * 0.68)
                )
                ctx.stroke(p, with: .color(waveColor), lineWidth: 11)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Standalone Collector Masks Gallery Window

struct MasksGalleryWindowView: View {
    @ObservedObject var engine: GameEngine

    var body: some View {
        let unlockedCount = SpecialMask.allCases.filter { engine.isMaskUnlocked($0) }.count

        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("GALERÍA DE MÁSCARAS ESPECIALES")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                    Text("Desbloqueadas: \(unlockedCount)/\(SpecialMask.allCases.count) • Gana logros y cuida a tu mascota para desbloquear todas")
                        .font(.system(size: 11.5))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button("Usar Carcasa Lisa") {
                    engine.selectSpecialMask(nil)
                }
                .buttonStyle(.bordered)
                .disabled(engine.settings.activeSpecialMask == nil)
            }
            .padding(14)
            .background(Color(NSColor.windowBackgroundColor))

            Divider()

            ScrollView {
                let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
                LazyVGrid(columns: cols, spacing: 12) {
                    ForEach(SpecialMask.allCases) { mask in
                        let unlocked = engine.isMaskUnlocked(mask)
                        let equipped = engine.settings.activeSpecialMask == mask

                        VStack(spacing: 6) {
                            // Live Miniature Collector Egg Preview!
                            ZStack {
                                ClassicEggShape()
                                    .fill(LinearGradient(colors: mask.baseGradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .overlay(SpecialMaskArtworkView(mask: mask).clipShape(ClassicEggShape()))
                                    .overlay(ClassicEggShape().stroke(Color.white.opacity(0.45), lineWidth: 1.5))
                                    .opacity(unlocked ? 1.0 : 0.35)

                                RoundedRectangle(cornerRadius: 7)
                                    .fill(mask.bezelColor)
                                    .frame(width: 48, height: 42)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color(red: 0.62, green: 0.74, blue: 0.26))
                                            .frame(width: 38, height: 32)
                                    )
                                    .offset(y: -4)

                                HStack(spacing: 6) {
                                    Circle().fill(mask.buttonColor).frame(width: 7, height: 7)
                                    Circle().fill(mask.buttonColor).frame(width: 7, height: 7).offset(y: 3)
                                    Circle().fill(mask.buttonColor).frame(width: 7, height: 7)
                                }
                                .offset(y: 28)

                                if !unlocked {
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                        .shadow(color: .black, radius: 4)
                                }
                            }
                            .frame(width: 82, height: 100)

                            Text(mask.displayName)
                                .font(.system(size: 12, weight: .black))
                                .lineLimit(1)

                            Text(mask.unlockHint)
                                .font(.system(size: 9.8))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .frame(height: 26)

                            Button(action: {
                                if unlocked { engine.selectSpecialMask(mask) }
                            }) {
                                Text(equipped ? "★ EQUIPADA" : (unlocked ? "Equipar" : "Bloqueada"))
                                    .font(.system(size: 10.5, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 4)
                                    .foregroundColor(equipped ? .black : (unlocked ? .white : .secondary))
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(equipped ? Color.yellow : (unlocked ? Color.accentColor : Color.secondary.opacity(0.18)))
                                    )
                            }
                            .buttonStyle(.plain)
                            .disabled(!unlocked)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(equipped ? Color.accentColor.opacity(0.14) : Color.secondary.opacity(0.08))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(equipped ? Color.yellow : Color.clear, lineWidth: 1.5)
                        )
                    }
                }
                .padding(14)
            }
        }
        .frame(minWidth: 660, minHeight: 540)
    }
}
