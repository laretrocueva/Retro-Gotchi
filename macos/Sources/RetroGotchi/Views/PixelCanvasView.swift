import SwiftUI

/// Subpixel-seam-free pixel-art renderer using integer-snapped cell bounds (`floor`..`ceil`).
struct PixelSpriteView: View {
    let sprite: PixelSprite
    let palette: SpritePalette
    let lcdMode: LCDMode
    var flipX: Bool = false
    var flashWhite: Bool = false
    var silhouetteOnly: Bool = false

    var body: some View {
        Canvas { ctx, size in
            let cols = max(1, sprite.width)
            let rows = max(1, sprite.height)
            let cellW = size.width / CGFloat(cols)
            let cellH = size.height / CGFloat(rows)
            let theme = lcdMode.themeColors

            if theme.hasPixelDropShadow && !flashWhite {
                let shadowShift = max(1.0, floor(min(cellW, cellH) * 0.25))
                for (rIndex, rowStr) in sprite.rows.enumerated() {
                    let y0 = floor(CGFloat(rIndex) * cellH)
                    let y1 = ceil(CGFloat(rIndex + 1) * cellH)
                    for (cIndex, ch) in rowStr.enumerated() {
                        guard palette.resolve(ch, lcdMode: lcdMode) != nil else { continue }
                        let drawCol = flipX ? (cols - 1 - cIndex) : cIndex
                        let x0 = floor(CGFloat(drawCol) * cellW)
                        let x1 = ceil(CGFloat(drawCol + 1) * cellW)
                        let rect = CGRect(x: x0 + shadowShift, y: y0 + shadowShift, width: x1 - x0, height: y1 - y0)
                        ctx.fill(Path(rect), with: .color(theme.inkPrimary.opacity(0.14)))
                    }
                }
            }

            for (rIndex, rowStr) in sprite.rows.enumerated() {
                let y0 = floor(CGFloat(rIndex) * cellH)
                let y1 = ceil(CGFloat(rIndex + 1) * cellH)
                for (cIndex, ch) in rowStr.enumerated() {
                    guard let resolved = palette.resolve(ch, lcdMode: lcdMode) else { continue }
                    let drawCol = flipX ? (cols - 1 - cIndex) : cIndex
                    let x0 = floor(CGFloat(drawCol) * cellW)
                    let x1 = ceil(CGFloat(drawCol + 1) * cellW)
                    let rect = CGRect(x: x0, y: y0, width: max(1, x1 - x0), height: max(1, y1 - y0))

                    let finalColor: Color
                    if flashWhite {
                        finalColor = lcdMode.isMonochromeTheme ? theme.shadeLightest : .white
                    } else if silhouetteOnly {
                        finalColor = lcdMode.isMonochromeTheme ? theme.shadeDarkest : .white.opacity(0.95)
                    } else {
                        finalColor = resolved
                    }
                    ctx.fill(Path(rect), with: .color(finalColor))
                }
            }
        }
        .drawingGroup()
    }
}

/// Renders a pet sprite together with its equipped pixel accessory (or Pomodoro study glasses).
struct PetWithAccessoryView: View {
    let pet: PetState
    let frame: Int
    let lcdMode: LCDMode
    let size: CGFloat
    var flipX: Bool = false
    var forceGlasses: Bool = false

    var body: some View {
        let pal = SpritePalette.palette(for: pet)
        let activeAcc: PetAccessory = forceGlasses ? .pixelGlasses : pet.accessory

        ZStack {
            if activeAcc == .starHalo && pet.stage != .egg {
                Ellipse()
                    .stroke(lcdMode.isMonochromeTheme ? lcdMode.themeColors.inkPrimary : Color.yellow, lineWidth: 2)
                    .frame(width: size * 0.48, height: size * 0.14)
                    .offset(y: -size * 0.48)
            }

            PixelSpriteView(
                sprite: SpriteLibrary.petSprite(for: pet, frame: frame),
                palette: pal,
                lcdMode: lcdMode,
                flipX: flipX
            )
            .frame(width: size, height: size)

            if pet.stage != .egg {
                switch activeAcc {
                case .royalCrown:
                    PixelSpriteView(sprite: SpriteLibrary.crownAccessory, palette: pal, lcdMode: lcdMode)
                        .frame(width: size * 0.42, height: size * 0.20)
                        .offset(y: -size * 0.44)
                case .pixelGlasses:
                    PixelSpriteView(sprite: SpriteLibrary.glassesAccessory, palette: pal, lcdMode: lcdMode)
                        .frame(width: size * 0.44, height: size * 0.14)
                        .offset(y: -size * 0.12)
                case .redScarf:
                    PixelSpriteView(sprite: SpriteLibrary.scarfAccessory, palette: pal, lcdMode: lcdMode)
                        .frame(width: size * 0.44, height: size * 0.22)
                        .offset(y: size * 0.14)
                case .none, .starHalo:
                    EmptyView()
                }
            }
        }
    }
}

/// Animated retro weather particles (rain, snow, shooting stars).
struct WeatherParticlesView: View {
    let weather: WeatherKind
    let frame: Int
    let lcdMode: LCDMode

    var body: some View {
        Canvas { ctx, size in
            guard weather != .clear else { return }
            let col = lcdMode.isMonochromeTheme ? lcdMode.themeColors.inkPrimary.opacity(0.45) : Color.white.opacity(0.65)
            let phase: CGFloat = frame == 0 ? 0 : 12

            switch weather {
            case .rain:
                let dropCol = lcdMode.isMonochromeTheme ? col : Color.cyan.opacity(0.55)
                for i in 0..<10 {
                    let x = (CGFloat(i * 23) + phase * 0.5).truncatingRemainder(dividingBy: size.width)
                    let y = (CGFloat(i * 31) + phase * 2.2).truncatingRemainder(dividingBy: size.height * 0.78)
                    var p = Path()
                    p.move(to: CGPoint(x: x, y: y))
                    p.addLine(to: CGPoint(x: x - 2, y: y + 7))
                    ctx.stroke(p, with: .color(dropCol), lineWidth: 1.2)
                }
            case .snow:
                for i in 0..<10 {
                    let x = (CGFloat(i * 29) + (frame == 0 ? 0 : 4)).truncatingRemainder(dividingBy: size.width)
                    let y = (CGFloat(i * 23) + phase * 1.4).truncatingRemainder(dividingBy: size.height * 0.78)
                    ctx.fill(Path(CGRect(x: x, y: y, width: 3, height: 3)), with: .color(col))
                }
            case .meteorShower:
                let starCol = lcdMode.isMonochromeTheme ? col : Color.yellow.opacity(0.8)
                for i in 0..<4 {
                    let x = (CGFloat(i * 47) + phase * 1.8).truncatingRemainder(dividingBy: size.width)
                    let y = CGFloat(12 + i * 16)
                    var p = Path()
                    p.move(to: CGPoint(x: x, y: y))
                    p.addLine(to: CGPoint(x: x + 9, y: y + 5))
                    ctx.stroke(p, with: .color(starCol), lineWidth: 1.4)
                }
            case .clear:
                break
            }
        }
        .allowsHitTesting(false)
    }
}

/// Retro dot-matrix pixel grid & CRT scanlines overlay.
struct LCDGridOverlay: View {
    let lcdMode: LCDMode

    var body: some View {
        Canvas { ctx, size in
            let theme = lcdMode.themeColors
            if theme.hasScanlines {
                var scan = Path()
                var y: CGFloat = 0
                while y < size.height {
                    scan.move(to: CGPoint(x: 0, y: y))
                    scan.addLine(to: CGPoint(x: size.width, y: y))
                    y += 3.0
                }
                ctx.stroke(scan, with: .color(Color.black.opacity(0.28)), lineWidth: 1.0)
            }

            let step = theme.gridStep
            var path = Path()
            var x: CGFloat = 0
            while x < size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }
            var y: CGFloat = 0
            while y < size.height {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }
            ctx.stroke(path, with: .color(theme.gridColor), lineWidth: lcdMode == .dmgDotMatrix ? 0.85 : 0.55)
        }
        .allowsHitTesting(false)
    }
}
