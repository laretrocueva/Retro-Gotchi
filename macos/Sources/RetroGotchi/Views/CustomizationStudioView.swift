import AppKit
import SwiftUI

// MARK: - 50 Collectible LCD Paper Inserts Vector Renderer

struct LCDPaperInsertCanvasView: View {
    let insert: LCDPaperInsert
    let isMono: Bool
    var previewFullStrength: Bool = false

    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let alpha: Double = previewFullStrength ? 0.85 : (isMono ? 0.14 : 0.24)
            let cA = isMono && !previewFullStrength ? Color.black.opacity(alpha) : insert.colorA.opacity(alpha)
            let cB = isMono && !previewFullStrength ? Color.black.opacity(alpha * 0.65) : insert.colorB.opacity(alpha)

            switch insert.motif {
            case .groovyWaves:
                for band in 0..<5 {
                    var p = Path()
                    let bx = CGFloat(band) * (w / 4.2) - 8
                    p.move(to: CGPoint(x: bx, y: 0))
                    p.addCurve(to: CGPoint(x: bx + 14, y: h), control1: CGPoint(x: bx + 26, y: h * 0.33), control2: CGPoint(x: bx - 16, y: h * 0.67))
                    ctx.stroke(p, with: .color(band % 2 == 0 ? cA : cB), lineWidth: 10)
                }

            case .softStars:
                for i in 0..<12 {
                    let x = CGFloat((i * 37 + 13) % Int(max(20, w)))
                    let y = CGFloat((i * 29 + 11) % Int(max(20, h)))
                    let r: CGFloat = i % 2 == 0 ? 5.5 : 3.5
                    var p = Path()
                    p.move(to: CGPoint(x: x - r, y: y)); p.addLine(to: CGPoint(x: x + r, y: y))
                    p.move(to: CGPoint(x: x, y: y - r)); p.addLine(to: CGPoint(x: x, y: y + r))
                    ctx.stroke(p, with: .color(i % 2 == 0 ? cA : cB), lineWidth: 2.0)
                }

            case .retroChecker:
                let s: CGFloat = 14
                var row = 0
                var y: CGFloat = 0
                while y < h {
                    var col = 0
                    var x: CGFloat = 0
                    while x < w {
                        if (row + col) % 2 == 0 {
                            ctx.fill(Path(CGRect(x: x, y: y, width: s, height: s)), with: .color(cA))
                        } else {
                            ctx.fill(Path(CGRect(x: x, y: y, width: s, height: s)), with: .color(cB.opacity(0.4)))
                        }
                        x += s; col += 1
                    }
                    y += s; row += 1
                }

            case .cyberGrid:
                var p = Path()
                for x in stride(from: 0.0, through: w, by: 14.0) { p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: h)) }
                for y in stride(from: 0.0, through: h, by: 14.0) { p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: w, y: y)) }
                ctx.stroke(p, with: .color(cA), lineWidth: 1.4)

            case .dreamyClouds:
                let locs: [(CGFloat, CGFloat, CGFloat)] = [(0.2, 0.25, 22), (0.75, 0.22, 26), (0.45, 0.55, 28), (0.2, 0.80, 24), (0.8, 0.78, 22)]
                for (i, (cx, cy, r)) in locs.enumerated() {
                    ctx.fill(Path(ellipseIn: CGRect(x: w * cx - r, y: h * cy - r * 0.55, width: r * 2, height: r * 1.1)), with: .color(i % 2 == 0 ? cA : cB))
                }

            case .diagonalStripes:
                for i in stride(from: -h, through: w + h, by: 16.0) {
                    var p = Path()
                    p.move(to: CGPoint(x: i, y: 0)); p.addLine(to: CGPoint(x: i - h * 0.7, y: h))
                    ctx.stroke(p, with: .color(Int(i) % 32 == 0 ? cA : cB), lineWidth: 5)
                }

            case .polkaDots:
                var row = 0
                for y in stride(from: 8.0, through: h, by: 18.0) {
                    let offset: CGFloat = row % 2 == 0 ? 0 : 9
                    for x in stride(from: 8.0 + offset, through: w, by: 18.0) {
                        ctx.fill(Path(ellipseIn: CGRect(x: x - 4, y: y - 4, width: 8, height: 8)), with: .color(row % 2 == 0 ? cA : cB))
                    }
                    row += 1
                }

            case .diamondLattice:
                var p = Path()
                for i in stride(from: -h, through: w + h, by: 18.0) {
                    p.move(to: CGPoint(x: i, y: 0)); p.addLine(to: CGPoint(x: i + h, y: h))
                    p.move(to: CGPoint(x: i, y: 0)); p.addLine(to: CGPoint(x: i - h, y: h))
                }
                ctx.stroke(p, with: .color(cA), lineWidth: 1.5)

            case .concentricRings:
                let cx = w * 0.5; let cy = h * 0.5
                for (i, r) in stride(from: 12.0, through: max(w, h), by: 14.0).enumerated() {
                    ctx.stroke(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(i % 2 == 0 ? cA : cB), lineWidth: 2.2)
                }

            case .zigzagBolts:
                for (idx, y) in stride(from: 14.0, through: h, by: 22.0).enumerated() {
                    var p = Path()
                    p.move(to: CGPoint(x: 0, y: y))
                    var up = true
                    for x in stride(from: 12.0, through: w + 12, by: 12.0) {
                        p.addLine(to: CGPoint(x: x, y: y + (up ? -7 : 7)))
                        up.toggle()
                    }
                    ctx.stroke(p, with: .color(idx % 2 == 0 ? cA : cB), lineWidth: 2.2)
                }

            case .honeycombHex:
                let r: CGFloat = 10
                for row in 0..<10 {
                    for col in 0..<10 {
                        let cx = CGFloat(col) * r * 1.8 + (row % 2 == 0 ? 0 : r * 0.9)
                        let cy = CGFloat(row) * r * 1.55
                        var hex = Path()
                        for k in 0..<6 {
                            let a = Double(k) * Double.pi / 3.0
                            let pt = CGPoint(x: cx + CGFloat(cos(a)) * r, y: cy + CGFloat(sin(a)) * r)
                            if k == 0 { hex.move(to: pt) } else { hex.addLine(to: pt) }
                        }
                        hex.closeSubpath()
                        ctx.stroke(hex, with: .color(row % 2 == 0 ? cA : cB), lineWidth: 1.3)
                    }
                }

            case .miniHearts:
                for i in 0..<10 {
                    let cx = CGFloat((i * 41 + 16) % Int(max(24, w)))
                    let cy = CGFloat((i * 33 + 14) % Int(max(24, h)))
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - 5, y: cy - 3, width: 6, height: 6)), with: .color(i % 2 == 0 ? cA : cB))
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - 1, y: cy - 3, width: 6, height: 6)), with: .color(i % 2 == 0 ? cA : cB))
                    var tri = Path()
                    tri.move(to: CGPoint(x: cx - 5, y: cy + 1)); tri.addLine(to: CGPoint(x: cx + 5, y: cy + 1)); tri.addLine(to: CGPoint(x: cx, y: cy + 7)); tri.closeSubpath()
                    ctx.fill(tri, with: .color(i % 2 == 0 ? cA : cB))
                }

            case .blossomPetals:
                for i in 0..<8 {
                    let cx = CGFloat((i * 47 + 18) % Int(max(24, w)))
                    let cy = CGFloat((i * 39 + 16) % Int(max(24, h)))
                    for k in 0..<5 {
                        let a = Double(k) * (Double.pi * 2.0 / 5.0)
                        ctx.fill(Path(ellipseIn: CGRect(x: cx + CGFloat(cos(a)) * 4.5 - 3, y: cy + CGFloat(sin(a)) * 4.5 - 3, width: 6, height: 6)), with: .color(i % 2 == 0 ? cA : cB))
                    }
                }

            case .pixelFlames:
                for i in 0..<7 {
                    let bx = CGFloat(i) * (w / 6.0)
                    var fl = Path()
                    fl.move(to: CGPoint(x: bx - 12, y: h))
                    fl.addQuadCurve(to: CGPoint(x: bx, y: h * 0.45), control: CGPoint(x: bx - 10, y: h * 0.72))
                    fl.addQuadCurve(to: CGPoint(x: bx + 12, y: h), control: CGPoint(x: bx + 10, y: h * 0.72))
                    fl.closeSubpath()
                    ctx.fill(fl, with: .color(i % 2 == 0 ? cA : cB))
                }

            case .oceanRipples:
                for r in 0..<7 {
                    let y = CGFloat(r) * (h / 6.0) + 10
                    for c in 0..<6 {
                        let x = CGFloat(c) * (w / 4.5) + (r % 2 == 0 ? 0 : 14)
                        ctx.stroke(Path(ellipseIn: CGRect(x: x - 18, y: y - 10, width: 36, height: 20)), with: .color(r % 2 == 0 ? cA : cB), lineWidth: 2.0)
                    }
                }

            case .triangleMosaic:
                let s: CGFloat = 18
                for row in 0..<10 {
                    for col in 0..<12 {
                        let x = CGFloat(col) * s; let y = CGFloat(row) * s
                        var tri = Path()
                        tri.move(to: CGPoint(x: x, y: y + s)); tri.addLine(to: CGPoint(x: x + s * 0.5, y: y)); tri.addLine(to: CGPoint(x: x + s, y: y + s)); tri.closeSubpath()
                        ctx.fill(tri, with: .color((row + col) % 2 == 0 ? cA : cB))
                    }
                }

            case .radarSweep:
                let cx = w * 0.5; let cy = h * 0.5
                for r in stride(from: 16.0, through: max(w, h) * 0.65, by: 16.0) {
                    ctx.stroke(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(cA), lineWidth: 1.2)
                }
                var axes = Path()
                axes.move(to: CGPoint(x: 0, y: cy)); axes.addLine(to: CGPoint(x: w, y: cy))
                axes.move(to: CGPoint(x: cx, y: 0)); axes.addLine(to: CGPoint(x: cx, y: h))
                ctx.stroke(axes, with: .color(cB), lineWidth: 1.2)

            case .starryConstellation:
                let pts: [CGPoint] = [
                    CGPoint(x: w * 0.14, y: h * 0.20), CGPoint(x: w * 0.36, y: h * 0.30),
                    CGPoint(x: w * 0.58, y: h * 0.18), CGPoint(x: w * 0.82, y: h * 0.38),
                    CGPoint(x: w * 0.70, y: h * 0.72), CGPoint(x: w * 0.28, y: h * 0.78)
                ]
                var p = Path()
                for i in 0..<(pts.count - 1) { p.move(to: pts[i]); p.addLine(to: pts[i + 1]) }
                ctx.stroke(p, with: .color(cB), lineWidth: 1.2)
                for pt in pts { ctx.fill(Path(ellipseIn: CGRect(x: pt.x - 3, y: pt.y - 3, width: 6, height: 6)), with: .color(cA)) }

            case .sunburstRays:
                let cx = w * 0.5; let cy = h * 0.5
                for i in 0..<12 {
                    let a = Double(i) * (Double.pi * 2.0 / 12.0)
                    var ray = Path()
                    ray.move(to: CGPoint(x: cx, y: cy))
                    ray.addLine(to: CGPoint(x: cx + CGFloat(cos(a)) * w, y: cy + CGFloat(sin(a)) * h))
                    ctx.stroke(ray, with: .color(i % 2 == 0 ? cA : cB), lineWidth: 5)
                }

            case .pixelCrosses:
                for y in stride(from: 10.0, through: h, by: 20.0) {
                    for x in stride(from: 10.0, through: w, by: 20.0) {
                        ctx.fill(Path(CGRect(x: x - 4, y: y - 1, width: 8, height: 2)), with: .color(cA))
                        ctx.fill(Path(CGRect(x: x - 1, y: y - 4, width: 2, height: 8)), with: .color(cB))
                    }
                }

            case .mountainPeaks:
                for (idx, offset) in [(0, h * 0.65), (1, h * 0.80)] {
                    var m = Path()
                    m.move(to: CGPoint(x: 0, y: h))
                    m.addLine(to: CGPoint(x: w * 0.22, y: offset - 28))
                    m.addLine(to: CGPoint(x: w * 0.48, y: offset))
                    m.addLine(to: CGPoint(x: w * 0.74, y: offset - 34))
                    m.addLine(to: CGPoint(x: w, y: h))
                    m.closeSubpath()
                    ctx.fill(m, with: .color(idx == 0 ? cA : cB))
                }

            case .spiralVortex:
                let cx = w * 0.5; let cy = h * 0.5
                var p = Path()
                for step in 0..<90 {
                    let t = Double(step) * 0.25
                    let r = CGFloat(t) * 3.8
                    let pt = CGPoint(x: cx + CGFloat(cos(t)) * r, y: cy + CGFloat(sin(t)) * r)
                    if step == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                }
                ctx.stroke(p, with: .color(cA), lineWidth: 2.2)

            case .crystalShards:
                for i in 0..<7 {
                    let x = CGFloat(i) * (w / 6.0) + 8
                    let y = CGFloat((i * 31) % Int(max(20, h)))
                    var shard = Path()
                    shard.move(to: CGPoint(x: x, y: y - 12)); shard.addLine(to: CGPoint(x: x + 8, y: y))
                    shard.addLine(to: CGPoint(x: x, y: y + 12)); shard.addLine(to: CGPoint(x: x - 8, y: y)); shard.closeSubpath()
                    ctx.fill(shard, with: .color(i % 2 == 0 ? cA : cB))
                }

            case .circuitLines:
                var p = Path()
                for y in stride(from: 16.0, through: h, by: 24.0) {
                    p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: w * 0.4, y: y))
                    p.addLine(to: CGPoint(x: w * 0.55, y: y + 10)); p.addLine(to: CGPoint(x: w, y: y + 10))
                }
                ctx.stroke(p, with: .color(cA), lineWidth: 1.8)

            case .confettiSparkles:
                for i in 0..<18 {
                    let x = CGFloat((i * 29 + 7) % Int(max(20, w)))
                    let y = CGFloat((i * 43 + 9) % Int(max(20, h)))
                    ctx.fill(Path(CGRect(x: x, y: y, width: 5, height: 3)), with: .color(i % 2 == 0 ? cA : cB))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Dangling Keychain Charm View (Attached to tip of Beaded Ball-Chain with gentle sway!)

struct KeychainCharmView: View {
    let charm: KeychainCharm
    let swingAngle: Double

    var body: some View {
        if charm != .none {
            Canvas { ctx, size in
                let cx = size.width * 0.5
                let cy = size.height * 0.55

                // Jump ring
                ctx.stroke(Path(ellipseIn: CGRect(x: cx - 4, y: 2, width: 8, height: 8)), with: .color(Color(white: 0.85)), lineWidth: 1.8)

                switch charm {
                case .star:
                    var p = Path()
                    for i in 0..<10 {
                        let a = Double(i) * Double.pi / 5.0 - Double.pi / 2.0
                        let r: CGFloat = i % 2 == 0 ? 13 : 6
                        let pt = CGPoint(x: cx + CGFloat(cos(a)) * r, y: cy + CGFloat(sin(a)) * r)
                        if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                    }
                    p.closeSubpath()
                    ctx.fill(p, with: .color(Color(red: 1.0, green: 0.85, blue: 0.18)))
                    ctx.stroke(p, with: .color(Color(red: 0.55, green: 0.34, blue: 0.04)), lineWidth: 1.5)

                case .rocket:
                    var body = Path()
                    body.move(to: CGPoint(x: cx, y: cy - 13))
                    body.addLine(to: CGPoint(x: cx + 7, y: cy + 5))
                    body.addLine(to: CGPoint(x: cx - 7, y: cy + 5))
                    body.closeSubpath()
                    ctx.fill(body, with: .color(.white))
                    ctx.stroke(body, with: .color(Color(red: 0.12, green: 0.45, blue: 0.82)), lineWidth: 1.5)
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - 3, y: cy - 4, width: 6, height: 6)), with: .color(.cyan))
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - 4, y: cy + 5, width: 8, height: 7)), with: .color(.orange))

                case .miniEgg:
                    let r = CGRect(x: cx - 9, y: cy - 11, width: 18, height: 22)
                    ctx.fill(Path(ellipseIn: r), with: .color(Color(red: 0.96, green: 0.30, blue: 0.24)))
                    ctx.stroke(Path(ellipseIn: r), with: .color(.white), lineWidth: 1.5)
                    ctx.fill(Path(CGRect(x: cx - 4, y: cy - 4, width: 8, height: 7)), with: .color(Color(red: 0.62, green: 0.78, blue: 0.26)))

                case .heart:
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - 10, y: cy - 8, width: 11, height: 11)), with: .color(Color(red: 0.98, green: 0.24, blue: 0.46)))
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - 1, y: cy - 8, width: 11, height: 11)), with: .color(Color(red: 0.98, green: 0.24, blue: 0.46)))
                    var tri = Path()
                    tri.move(to: CGPoint(x: cx - 10, y: cy - 1)); tri.addLine(to: CGPoint(x: cx + 10, y: cy - 1)); tri.addLine(to: CGPoint(x: cx, y: cy + 12)); tri.closeSubpath()
                    ctx.fill(tri, with: .color(Color(red: 0.98, green: 0.24, blue: 0.46)))

                case .sword:
                    ctx.fill(Path(CGRect(x: cx - 2.5, y: cy - 12, width: 5, height: 18)), with: .color(Color(red: 0.76, green: 0.90, blue: 1.0)))
                    ctx.fill(Path(CGRect(x: cx - 8, y: cy + 4, width: 16, height: 3.5)), with: .color(Color(red: 1.0, green: 0.80, blue: 0.20)))
                    ctx.fill(Path(CGRect(x: cx - 2, y: cy + 7.5, width: 4, height: 6)), with: .color(Color(red: 0.56, green: 0.28, blue: 0.14)))

                case .trophy:
                    ctx.fill(Path(CGRect(x: cx - 8, y: cy - 10, width: 16, height: 12)), with: .color(Color(red: 1.0, green: 0.82, blue: 0.16)))
                    ctx.fill(Path(CGRect(x: cx - 2.5, y: cy + 2, width: 5, height: 6)), with: .color(Color(red: 0.90, green: 0.68, blue: 0.10)))
                    ctx.fill(Path(CGRect(x: cx - 7, y: cy + 8, width: 14, height: 4)), with: .color(Color(red: 0.44, green: 0.28, blue: 0.12)))

                case .crystal:
                    var gem = Path()
                    gem.move(to: CGPoint(x: cx, y: cy - 13)); gem.addLine(to: CGPoint(x: cx + 9, y: cy))
                    gem.addLine(to: CGPoint(x: cx, y: cy + 13)); gem.addLine(to: CGPoint(x: cx - 9, y: cy)); gem.closeSubpath()
                    ctx.fill(gem, with: .color(Color(red: 0.28, green: 0.94, blue: 0.96)))
                    ctx.stroke(gem, with: .color(.white), lineWidth: 1.4)

                case .none:
                    break
                }
            }
            .frame(width: 32, height: 34)
            .shadow(color: .black.opacity(0.35), radius: 2, y: 2)
            .rotationEffect(.degrees(swingAngle), anchor: .top)
            .animation(.spring(response: 0.38, dampingFraction: 0.48), value: swingAngle)
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Custom Shell Workshop Artwork (Strict Bounds-Locked Gradient + Imported PNG/JPG + Overlay)

struct CustomShellArtworkView: View {
    let design: CustomShellDesign
    let importedImage: NSImage?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let relScale = w / 307.0 // Matches desktop shell coordinate space 1:1 with preview!

            ZStack {
                LinearGradient(
                    colors: [Color(hex: design.topColorHex), Color(hex: design.bottomColorHex)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                if design.hasImportedImage, let nsImg = importedImage {
                    Image(nsImage: nsImg)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: w, height: h)
                        .scaleEffect(CGFloat(design.imageScale))
                        .offset(
                            x: CGFloat(design.imageOffsetX) * relScale,
                            y: CGFloat(design.imageOffsetY) * relScale
                        )
                        .opacity(design.imageOpacity)
                        .frame(width: w, height: h)
                        .clipped()
                }

                if design.pattern != .none {
                    workshopOverlayPattern(design.pattern)
                        .frame(width: w, height: h)
                        .clipped()
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func workshopOverlayPattern(_ pat: WorkshopPattern) -> some View {
        switch pat {
        case .none:      EmptyView()
        case .stars:     LCDPaperInsertCanvasView(insert: LCDPaperCatalog.insert(byId: 1), isMono: false, previewFullStrength: false)
        case .bolts:     SpecialMaskArtworkView(mask: .thunderStorm).opacity(0.60)
        case .bubbles:   SpecialMaskArtworkView(mask: .coralOcean).opacity(0.55)
        case .neonGrid:  SpecialMaskArtworkView(mask: .vaporwave90s).opacity(0.60)
        case .polkaDots: SpecialMaskArtworkView(mask: .retroComicPop).opacity(0.55)
        case .sakura:    SpecialMaskArtworkView(mask: .sweetSakura).opacity(0.70)
        case .circuits:  SpecialMaskArtworkView(mask: .cyberCircuit).opacity(0.75)
        }
    }
}

// MARK: - Unified 4-Tab Collector Customization Studio Window (Masks, 50 Paper Inserts, Charms, PNG Workshop!)

@MainActor
final class StudioViewModel: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var draft: CustomShellDesign = CustomShellDesign()
    @Published var topColor: Color = Color(hex: "#5B2CE0")
    @Published var bottomColor: Color = Color(hex: "#1D8CF8")
    @Published var bezelColor: Color = Color(hex: "#1CE5D8")
    @Published var buttonColor: Color = .white
    @Published var logoColor: Color = .white

    func syncFrom(_ design: CustomShellDesign) {
        draft = design
        topColor = Color(hex: design.topColorHex)
        bottomColor = Color(hex: design.bottomColorHex)
        bezelColor = Color(hex: design.bezelColorHex)
        buttonColor = Color(hex: design.buttonColorHex)
        logoColor = Color(hex: design.logoColorHex)
    }

    func commitColorsIntoDraft() {
        draft.topColorHex = topColor.toHexString()
        draft.bottomColorHex = bottomColor.toHexString()
        draft.bezelColorHex = bezelColor.toHexString()
        draft.buttonColorHex = buttonColor.toHexString()
        draft.logoColorHex = logoColor.toHexString()
    }
}

struct CustomizationStudioWindowView: View {
    @ObservedObject var engine: GameEngine
    @ObservedObject var vm: StudioViewModel
    var onPickImage: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("ESTUDIO DE PERSONALIZACIÓN RETRO-GOTCHI")
                        .font(.system(size: 15.5, weight: .black, design: .rounded))
                    let mCount = SpecialMask.allCases.filter { engine.isMaskUnlocked($0) }.count
                    let pCount = LCDPaperCatalog.all.filter { engine.isPaperInsertUnlocked($0) }.count
                    let cCount = KeychainCharm.allCases.filter { engine.isCharmUnlocked($0) }.count
                    Text("Máscaras: \(mCount)/11 • Cartulinas LCD: \(pCount)/50 • Colgantes: \(cCount)/8 • Taller PNG")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer()
                HStack(spacing: 5) {
                    tabBtn("Máscaras (11)", idx: 0)
                    tabBtn("Cartulinas (50)", idx: 1)
                    tabBtn("Colgantes (8)", idx: 2)
                    tabBtn("Taller + PNG", idx: 3)
                }
            }
            .padding(14)
            .background(Color(NSColor.windowBackgroundColor))

            Divider()

            switch vm.selectedTab {
            case 0: masksTab
            case 1: paperInsertsTab
            case 2: charmsTab
            default: workshopTab
            }
        }
        .frame(minWidth: 740, minHeight: 580)
    }

    private func tabBtn(_ title: String, idx: Int) -> some View {
        let active = vm.selectedTab == idx
        return Button(action: {
            if idx == 3 { vm.syncFrom(engine.settings.customShell) }
            vm.selectedTab = idx
        }) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .padding(.horizontal, 9).padding(.vertical, 5.5)
                .foregroundColor(active ? .white : .primary)
                .background(RoundedRectangle(cornerRadius: 7).fill(active ? Color.accentColor : Color.secondary.opacity(0.15)))
        }.buttonStyle(.plain)
    }

    // MARK: - Tab 0: 11 Special Collector Masks

    private var masksTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("11 Máscaras Ilustradas de Coleccionista (1 inicial + 10 por logros)")
                        .font(.system(size: 12.5, weight: .bold))
                    Spacer()
                    Button("Usar Carcasa Lisa") {
                        engine.selectSpecialMask(nil)
                    }.buttonStyle(.bordered)
                }

                let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
                LazyVGrid(columns: cols, spacing: 12) {
                    ForEach(SpecialMask.allCases) { mask in
                        let unlocked = engine.isMaskUnlocked(mask)
                        let equipped = !engine.settings.customShell.enabled && engine.settings.activeSpecialMask == mask

                        VStack(spacing: 6) {
                            ZStack {
                                ClassicEggShape()
                                    .fill(LinearGradient(colors: mask.baseGradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .overlay(SpecialMaskArtworkView(mask: mask).clipShape(ClassicEggShape()))
                                    .overlay(ClassicEggShape().stroke(Color.white.opacity(0.45), lineWidth: 1.5))
                                    .opacity(unlocked ? 1.0 : 0.35)

                                RoundedRectangle(cornerRadius: 7)
                                    .fill(mask.bezelColor)
                                    .frame(width: 48, height: 42)
                                    .overlay(RoundedRectangle(cornerRadius: 4).fill(Color(red: 0.62, green: 0.74, blue: 0.26)).frame(width: 38, height: 32))
                                    .offset(y: -4)

                                HStack(spacing: 6) {
                                    Circle().fill(mask.buttonColor).frame(width: 7, height: 7)
                                    Circle().fill(mask.buttonColor).frame(width: 7, height: 7).offset(y: 3)
                                    Circle().fill(mask.buttonColor).frame(width: 7, height: 7)
                                }.offset(y: 28)

                                if !unlocked {
                                    Image(systemName: "lock.fill").font(.system(size: 20, weight: .bold)).foregroundColor(.white).shadow(color: .black, radius: 4)
                                }
                            }
                            .frame(width: 82, height: 100)

                            Text(mask.displayName).font(.system(size: 12, weight: .black)).lineLimit(1)
                            Text(mask.unlockHint).font(.system(size: 9.8)).foregroundColor(.secondary).multilineTextAlignment(.center).lineLimit(2).frame(height: 26)

                            Button(action: { if unlocked { engine.selectSpecialMask(mask) } }) {
                                Text(equipped ? "★ EQUIPADA" : (unlocked ? "Equipar" : "Bloqueada"))
                                    .font(.system(size: 10.5, weight: .bold))
                                    .frame(maxWidth: .infinity).padding(.vertical, 4)
                                    .foregroundColor(equipped ? .black : (unlocked ? .white : .secondary))
                                    .background(RoundedRectangle(cornerRadius: 6).fill(equipped ? Color.yellow : (unlocked ? Color.accentColor : Color.secondary.opacity(0.18))))
                            }.buttonStyle(.plain).disabled(!unlocked)
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(equipped ? Color.accentColor.opacity(0.14) : Color.secondary.opacity(0.08)))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(equipped ? Color.yellow : Color.clear, lineWidth: 1.5))
                    }
                }
            }
            .padding(14)
        }
    }

    // MARK: - Tab 1: 50 Collectible LCD Paper Inserts (5 Starter + 45 Unlockables!)

    private var paperInsertsTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("50 Cartulinas / Fondos Impresos del LCD (5 iniciales + 45 desbloqueables por logros y progreso)")
                        .font(.system(size: 12.5, weight: .bold))
                    Spacer()
                    Button(engine.settings.showRetroLCDPaper ? "Fondo LCD: ACTIVADO" : "Fondo LCD: OCULTO") {
                        engine.toggleRetroLCDPaper()
                    }.buttonStyle(.bordered)
                }

                let cols = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
                LazyVGrid(columns: cols, spacing: 10) {
                    ForEach(LCDPaperCatalog.all) { ins in
                        let unlocked = engine.isPaperInsertUnlocked(ins)
                        let equipped = engine.settings.activePaperInsertId == ins.id

                        VStack(spacing: 5) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 7)
                                    .fill(Color(red: 0.62, green: 0.74, blue: 0.34))
                                LCDPaperInsertCanvasView(insert: ins, isMono: false, previewFullStrength: true)
                                    .clipShape(RoundedRectangle(cornerRadius: 7))
                                    .opacity(unlocked ? 1.0 : 0.30)
                                RoundedRectangle(cornerRadius: 7).stroke(Color.black.opacity(0.25), lineWidth: 1)

                                if !unlocked {
                                    Image(systemName: "lock.fill").font(.system(size: 15, weight: .bold)).foregroundColor(.white).shadow(color: .black, radius: 3)
                                }
                            }
                            .frame(height: 54)

                            Text("#\(ins.id + 1) \(ins.name)")
                                .font(.system(size: 10.5, weight: .bold))
                                .lineLimit(1)
                            Text(ins.rule.hintText)
                                .font(.system(size: 9.2))
                                .foregroundColor(unlocked ? .green : .secondary)
                                .lineLimit(1)

                            Button(action: { if unlocked { engine.selectPaperInsert(ins.id) } }) {
                                Text(equipped ? "★ EN USO" : (unlocked ? "Usar" : "Bloqueada"))
                                    .font(.system(size: 9.8, weight: .bold))
                                    .frame(maxWidth: .infinity).padding(.vertical, 3)
                                    .foregroundColor(equipped ? .black : (unlocked ? .white : .secondary))
                                    .background(RoundedRectangle(cornerRadius: 5).fill(equipped ? Color.yellow : (unlocked ? Color.accentColor : Color.secondary.opacity(0.18))))
                            }.buttonStyle(.plain).disabled(!unlocked)
                        }
                        .padding(8)
                        .background(RoundedRectangle(cornerRadius: 10).fill(equipped ? Color.accentColor.opacity(0.14) : Color.secondary.opacity(0.08)))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(equipped ? Color.yellow : Color.clear, lineWidth: 1.5))
                    }
                }
            }
            .padding(14)
        }
    }

    // MARK: - Tab 2: 8 Keychain Charms

    private var charmsTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Colgantes (Charms) para la Cadena Cromada de Bolitas")
                        .font(.system(size: 12.5, weight: .bold))
                    Spacer()
                    Button(engine.settings.showBeadedChain ? "Cadena: VISIBLE" : "Cadena: OCULTA") {
                        engine.toggleBeadedChain()
                    }.buttonStyle(.bordered)
                }

                let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
                LazyVGrid(columns: cols, spacing: 12) {
                    ForEach(KeychainCharm.allCases) { charm in
                        let unlocked = engine.isCharmUnlocked(charm)
                        let equipped = engine.settings.activeCharm == charm

                        VStack(spacing: 6) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10).fill(Color.black.opacity(0.16)).frame(height: 68)
                                if charm == .none {
                                    Text("—").font(.system(size: 20, weight: .bold)).foregroundColor(.secondary)
                                } else {
                                    KeychainCharmView(charm: charm, swingAngle: 0)
                                        .scaleEffect(1.45)
                                        .opacity(unlocked ? 1.0 : 0.30)
                                }
                                if !unlocked {
                                    Image(systemName: "lock.fill").foregroundColor(.white).shadow(color: .black, radius: 3)
                                }
                            }
                            Text(charm.displayName).font(.system(size: 11.5, weight: .bold)).lineLimit(1)
                            Text(charm.unlockHint).font(.system(size: 9.5)).foregroundColor(.secondary).lineLimit(1)
                            Button(action: { if unlocked { engine.selectCharm(charm) } }) {
                                Text(equipped ? "★ EQUIPADO" : (unlocked ? "Equipar" : "Bloqueado"))
                                    .font(.system(size: 10, weight: .bold))
                                    .frame(maxWidth: .infinity).padding(.vertical, 4)
                                    .foregroundColor(equipped ? .black : (unlocked ? .white : .secondary))
                                    .background(RoundedRectangle(cornerRadius: 6).fill(equipped ? Color.yellow : (unlocked ? Color.accentColor : Color.secondary.opacity(0.18))))
                            }.buttonStyle(.plain).disabled(!unlocked)
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 11).fill(equipped ? Color.accentColor.opacity(0.14) : Color.secondary.opacity(0.08)))
                        .overlay(RoundedRectangle(cornerRadius: 11).stroke(equipped ? Color.yellow : Color.clear, lineWidth: 1.5))
                    }
                }
            }
            .padding(14)
        }
    }

    // MARK: - Tab 3: Custom Shell Workshop (+ Import PNG / JPG!)

    private var workshopTab: some View {
        HStack(spacing: 18) {
            // Left Live Shell Preview
            VStack(spacing: 10) {
                Text("VISTA PREVIA EN VIVO")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(.secondary)

                ZStack {
                    CustomShellArtworkView(
                        design: previewDesign,
                        importedImage: engine.customShellImage
                    )
                    .frame(width: 204, height: 256)
                    .clipShape(previewClipShape)
                    .overlay(
                        previewClipShape
                            .fill(
                                RadialGradient(
                                    colors: [Color.white.opacity(0.32), Color.white.opacity(0.05), Color.clear],
                                    center: UnitPoint(x: 0.28, y: 0.16),
                                    startRadius: 4,
                                    endRadius: 110
                                )
                            )
                    )
                    .overlay(previewStrokeShape)
                    .shadow(color: .black.opacity(0.35), radius: 10, y: 6)

                    // Bezel + Mini LCD
                    RoundedRectangle(cornerRadius: 14)
                        .fill(vm.bezelColor)
                        .frame(width: 130, height: 114)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(red: 0.62, green: 0.74, blue: 0.30))
                                .frame(width: 108, height: 94)
                                .overlay(
                                    Text("RETRO★GOTCHI")
                                        .font(.system(size: 8.5, weight: .black, design: .monospaced))
                                        .foregroundColor(Color(red: 0.08, green: 0.22, blue: 0.08))
                                )
                        )
                        .offset(y: -8)

                    // Buttons preview
                    HStack(spacing: 18) {
                        Circle().fill(vm.buttonColor).frame(width: 18, height: 18).shadow(radius: 1)
                        Circle().fill(vm.buttonColor).frame(width: 18, height: 18).offset(y: 6).shadow(radius: 1)
                        Circle().fill(vm.buttonColor).frame(width: 18, height: 18).shadow(radius: 1)
                    }
                    .offset(y: 78)
                }
                .frame(width: 210, height: 266)
                .clipped()

                Button(action: {
                    vm.commitColorsIntoDraft()
                    var d = vm.draft
                    d.enabled = true
                    engine.applyCustomShell(d)
                }) {
                    Text("★ APLICAR MI CARCASA")
                        .font(.system(size: 11.5, weight: .black))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(width: 240)
            .padding(14)

            Divider()

            // Right Controls: PNG Importer + Framing + Colors + Overlay Pattern
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    // 1. Custom PNG / JPG Importer (Anime, Fan-Art, Texture!)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("1. IMAGEN PERSONALIZADA (PNG / JPG — ANIME, FAN-ART, FOTO)")
                            .font(.system(size: 11.5, weight: .black, design: .monospaced))
                            .foregroundColor(.accentColor)

                        HStack(spacing: 10) {
                            Button("Importar PNG / JPG...") {
                                onPickImage()
                            }
                            .buttonStyle(.borderedProminent)

                            if engine.customShellImage != nil {
                                Button("Quitar Imagen") {
                                    engine.clearCustomShellImage()
                                    vm.draft.hasImportedImage = false
                                }
                                .buttonStyle(.bordered)
                            }
                        }

                        if engine.customShellImage != nil {
                            VStack(spacing: 6) {
                                sliderRow("Zoom", value: $vm.draft.imageScale, range: 0.6...2.6)
                                sliderRow("Mover X", value: $vm.draft.imageOffsetX, range: -140...140)
                                sliderRow("Mover Y", value: $vm.draft.imageOffsetY, range: -140...140)
                                sliderRow("Opacidad", value: $vm.draft.imageOpacity, range: 0.25...1.0)
                            }
                            .padding(.top, 4)
                        } else {
                            Text("Importa cualquier imagen PNG o JPG y se adaptará automáticamente a tu carcasa.")
                                .font(.system(size: 11)).foregroundColor(.secondary)
                        }
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.08)))

                    // 2. Colors Customization
                    VStack(alignment: .leading, spacing: 8) {
                        Text("2. COLORES DE CARCASA, BISEL Y BOTONES")
                            .font(.system(size: 11.5, weight: .black, design: .monospaced))
                            .foregroundColor(.accentColor)

                        HStack(spacing: 16) {
                            ColorPicker("Superior", selection: $vm.topColor, supportsOpacity: false)
                            ColorPicker("Inferior", selection: $vm.bottomColor, supportsOpacity: false)
                        }
                        HStack(spacing: 16) {
                            ColorPicker("Bisel", selection: $vm.bezelColor, supportsOpacity: false)
                            ColorPicker("Botones", selection: $vm.buttonColor, supportsOpacity: false)
                            ColorPicker("Logo", selection: $vm.logoColor, supportsOpacity: false)
                        }
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.08)))

                    // 3. Pattern Overlay
                    VStack(alignment: .leading, spacing: 8) {
                        Text("3. ESTAMPADO SUPERPUESTO")
                            .font(.system(size: 11.5, weight: .black, design: .monospaced))
                            .foregroundColor(.accentColor)

                        let pCols = [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)]
                        LazyVGrid(columns: pCols, spacing: 6) {
                            ForEach(WorkshopPattern.allCases) { pat in
                                let sel = vm.draft.pattern == pat
                                Button(action: { vm.draft.pattern = pat }) {
                                    Text(pat.displayName)
                                        .font(.system(size: 10.5, weight: .bold))
                                        .frame(maxWidth: .infinity).padding(.vertical, 5)
                                        .foregroundColor(sel ? .white : .primary)
                                        .background(RoundedRectangle(cornerRadius: 6).fill(sel ? Color.accentColor : Color.secondary.opacity(0.14)))
                                }.buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.08)))
                }
                .padding(14)
            }
        }
    }

    private var previewDesign: CustomShellDesign {
        var d = vm.draft
        d.topColorHex = vm.topColor.toHexString()
        d.bottomColorHex = vm.bottomColor.toHexString()
        d.bezelColorHex = vm.bezelColor.toHexString()
        d.buttonColorHex = vm.buttonColor.toHexString()
        d.logoColorHex = vm.logoColor.toHexString()
        d.hasImportedImage = (engine.customShellImage != nil)
        return d
    }

    private func sliderRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        HStack {
            Text(title).font(.system(size: 11, weight: .semibold)).frame(width: 68, alignment: .leading)
            Slider(value: value, in: range)
        }
    }

    private var previewClipShape: AnyShape {
        switch engine.settings.shellForm {
        case .classicEgg:    return AnyShape(ClassicEggShape())
        case .tacticalBrick: return AnyShape(TacticalBrickShape())
        case .chronoCore:    return AnyShape(ChronoCoreShape())
        case .pocketCapsule: return AnyShape(PocketCapsuleShape())
        }
    }

    private var livePreviewShape: some View {
        previewClipShape.fill(Color.clear)
    }

    private var previewStrokeShape: some View {
        previewClipShape.stroke(Color.white.opacity(0.45), lineWidth: 2.5)
    }
}
