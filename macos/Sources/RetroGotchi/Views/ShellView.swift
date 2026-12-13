import SwiftUI

// MARK: - 4 Original Hardware Shell Silhouettes (Zero Brand Copying)

/// 1. Classic smooth Egg contour
struct ClassicEggShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.50, y: h * 0.02))
        p.addCurve(to: CGPoint(x: w * 0.96, y: h * 0.58), control1: CGPoint(x: w * 0.78, y: h * 0.02), control2: CGPoint(x: w * 0.98, y: h * 0.28))
        p.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.99), control1: CGPoint(x: w * 0.94, y: h * 0.85), control2: CGPoint(x: w * 0.76, y: h * 0.99))
        p.addCurve(to: CGPoint(x: w * 0.04, y: h * 0.58), control1: CGPoint(x: w * 0.24, y: h * 0.99), control2: CGPoint(x: w * 0.06, y: h * 0.85))
        p.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.02), control1: CGPoint(x: w * 0.02, y: h * 0.28), control2: CGPoint(x: w * 0.22, y: h * 0.02))
        p.closeSubpath()
        return p
    }
}

/// 2. Tactical 97 Battle Brick contour (beveled rugged rectangle with side grips)
struct TacticalBrickShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let cut: CGFloat = 24
        var p = Path()
        p.move(to: CGPoint(x: cut, y: h * 0.06))
        p.addLine(to: CGPoint(x: w - cut, y: h * 0.06))
        p.addLine(to: CGPoint(x: w - 6, y: h * 0.06 + cut))
        p.addLine(to: CGPoint(x: w - 6, y: h * 0.94 - cut))
        p.addLine(to: CGPoint(x: w - cut, y: h * 0.94))
        p.addLine(to: CGPoint(x: cut, y: h * 0.94))
        p.addLine(to: CGPoint(x: 6, y: h * 0.94 - cut))
        p.addLine(to: CGPoint(x: 6, y: h * 0.06 + cut))
        p.closeSubpath()
        return p
    }
}

/// 3. Chrono Core ergonomic octagonal adventurer device
struct ChronoCoreShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.30, y: h * 0.06))
        p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.06))
        p.addQuadCurve(to: CGPoint(x: w * 0.96, y: h * 0.32), control: CGPoint(x: w * 0.94, y: h * 0.12))
        p.addLine(to: CGPoint(x: w * 0.96, y: h * 0.68))
        p.addQuadCurve(to: CGPoint(x: w * 0.70, y: h * 0.96), control: CGPoint(x: w * 0.94, y: h * 0.90))
        p.addLine(to: CGPoint(x: w * 0.30, y: h * 0.96))
        p.addQuadCurve(to: CGPoint(x: w * 0.04, y: h * 0.68), control: CGPoint(x: w * 0.06, y: h * 0.90))
        p.addLine(to: CGPoint(x: w * 0.04, y: h * 0.32))
        p.addQuadCurve(to: CGPoint(x: w * 0.30, y: h * 0.06), control: CGPoint(x: w * 0.06, y: h * 0.12))
        p.closeSubpath()
        return p
    }
}

/// 4. Pocket Capsule vertical handheld with classic curved bottom-right corner
struct PocketCapsuleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: 24, y: h * 0.04))
        p.addLine(to: CGPoint(x: w - 24, y: h * 0.04))
        p.addQuadCurve(to: CGPoint(x: w - 8, y: h * 0.04 + 20), control: CGPoint(x: w - 8, y: h * 0.04))
        p.addLine(to: CGPoint(x: w - 8, y: h * 0.80))
        p.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.97), control: CGPoint(x: w - 8, y: h * 0.97))
        p.addLine(to: CGPoint(x: 26, y: h * 0.97))
        p.addQuadCurve(to: CGPoint(x: 8, y: h * 0.97 - 20), control: CGPoint(x: 8, y: h * 0.97))
        p.addLine(to: CGPoint(x: 8, y: h * 0.04 + 20))
        p.addQuadCurve(to: CGPoint(x: 24, y: h * 0.04), control: CGPoint(x: 8, y: h * 0.04))
        p.closeSubpath()
        return p
    }
}

/// Cracked burst decorative bezel plate for Classic Egg
struct CrackedBezelAccent: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX
        let cy = rect.midY
        let rx = rect.width * 0.50
        let ry = rect.height * 0.50
        let spikes = 16
        for i in 0..<(spikes * 2) {
            let angle = (Double(i) / Double(spikes * 2)) * Double.pi * 2.0
            let factor: CGFloat = i % 2 == 0 ? 1.0 : 0.87
            let x = cx + CGFloat(cos(angle)) * rx * factor
            let y = cy + CGFloat(sin(angle)) * ry * factor
            if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        p.closeSubpath()
        return p
    }
}

/// Tactile 3D button style without @State macro dependency
struct TactileShellButtonStyle: ButtonStyle {
    let color: Color
    let isSquare: Bool

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed
        ZStack {
            if isSquare {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.black.opacity(0.35))
                    .frame(width: 36, height: 28)
                    .offset(y: 1.5)
                RoundedRectangle(cornerRadius: 7)
                    .fill(LinearGradient(colors: [color, color.opacity(0.75)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 32, height: 24)
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.white.opacity(0.42), lineWidth: 1.1))
                    .offset(y: isPressed ? 1.8 : 0)
                    .scaleEffect(isPressed ? 0.94 : 1.0)
            } else {
                Circle()
                    .fill(Color.black.opacity(0.35))
                    .frame(width: 34, height: 34)
                    .offset(y: 1.5)
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [color, color.opacity(0.82), Color.black.opacity(0.32)],
                            center: .topLeading,
                            startRadius: 2,
                            endRadius: 24
                        )
                    )
                    .frame(width: 30, height: 30)
                    .overlay(Circle().stroke(Color.white.opacity(0.42), lineWidth: 1.2).padding(1))
                    .overlay(Ellipse().fill(Color.white.opacity(0.38)).frame(width: 11, height: 6).offset(x: -4, y: -6))
                    .offset(y: isPressed ? 1.8 : 0)
                    .scaleEffect(isPressed ? 0.94 : 1.0)
            }
        }
        .contentShape(Rectangle())
    }
}

struct PhysicalShellButton: View {
    let label: String
    let color: Color
    var isSquare: Bool = false
    var labelColor: Color = .white
    let action: () -> Void

    var body: some View {
        VStack(spacing: 3) {
            Button(action: action) { EmptyView() }
                .buttonStyle(TactileShellButtonStyle(color: color, isSquare: isSquare))

            Text(label)
                .font(.system(size: 8.8, weight: .black, design: .rounded))
                .foregroundColor(labelColor.opacity(0.88))
                .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
        }
    }
}

// MARK: - Main Hardware Shell View (4 Formats x 10 Skins)

struct RetroGotchiShellView: View {
    @ObservedObject var engine: GameEngine
    var onOpenGlossary: () -> Void = {}
    var onOpenMasks: () -> Void = {}
    var onRenamePet: () -> Void = {}
    var onQuit: () -> Void = {}

    private var form: ShellForm { engine.settings.shellForm }
    private var skin: ShellSkin { engine.settings.shellSkin }
    private var isCustom: Bool { engine.settings.customShell.enabled }
    private var activeMask: SpecialMask? { isCustom ? nil : engine.settings.activeSpecialMask }
    private var effectiveBezelColor: Color {
        if isCustom { return Color(hex: engine.settings.customShell.bezelColorHex) }
        return activeMask?.bezelColor ?? skin.bezelColor
    }
    private var effectiveButtonColor: Color {
        if isCustom { return Color(hex: engine.settings.customShell.buttonColorHex) }
        return activeMask?.buttonColor ?? skin.buttonColor
    }
    private var effectiveLogoColor: Color {
        if isCustom { return Color(hex: engine.settings.customShell.logoColorHex) }
        return activeMask?.logoTextColor ?? skin.logoTextColor
    }
    private var effectiveGradient: [Color] {
        if isCustom {
            return [Color(hex: engine.settings.customShell.topColorHex), Color(hex: engine.settings.customShell.bottomColorHex)]
        }
        return activeMask?.baseGradient ?? skin.primaryGradient
    }
    private var scale: CGFloat { engine.settings.displaySize.scaleFactor }

    var body: some View {
        shellCanvas
            .frame(width: 335, height: 426)
            .scaleEffect(scale)
            .frame(
                width: engine.settings.displaySize.windowSize.width,
                height: engine.settings.displaySize.windowSize.height
            )
            .contextMenu {
                contextMenuItems
            }
    }

    private var shellCanvas: some View {
        ZStack {
            // Top accessory: Keychain ring (Egg/Brick) or stubby antenna (Chrono Core)
            topHardwareAccessory

            // Main sculpted hardware body matching selected ShellForm
            ZStack {
                shellBodySurface

                // Decorative accent frame per hardware format
                shellBezelDecoration

                // Faceplate: Brand Crest + Recessed LCD + Physical Buttons
                VStack(spacing: 0) {
                    // Brand crest + Attention LED + Quick LCD style badge
                    HStack(spacing: 6) {
                        let wantsAttn = !engine.pets.isEmpty && engine.pet.wantsAttention
                        Circle()
                            .fill(wantsAttn ? Color.red : Color.green.opacity(0.8))
                            .frame(width: 6, height: 6)
                            .shadow(color: wantsAttn ? .red : .green, radius: 3)

                        Text("RETRO★GOTCHI")
                            .font(.system(size: 12.5, weight: .black, design: .rounded))
                            .tracking(1.2)
                            .foregroundColor(effectiveLogoColor)
                            .shadow(color: (activeMask == nil && skin == .classicPearl) ? .clear : .black.opacity(0.45), radius: 1, y: 1)

                        Button(action: { engine.toggleLCDMode() }) {
                            Text(engine.settings.lcdMode.shortBadge)
                                .font(.system(size: 7.4, weight: .black, design: .monospaced))
                                .foregroundColor((activeMask == nil && skin == .classicPearl) ? .white : .black)
                                .padding(.horizontal, 4.5)
                                .padding(.vertical, 1.5)
                                .background(Capsule().fill(effectiveBezelColor))
                        }
                        .buttonStyle(.plain)
                        .help("Cambiar pantalla LCD (\(engine.settings.lcdMode.displayName))")
                    }
                    .padding(.top, form == .classicEgg ? 46 : 36)
                    .padding(.bottom, 10)

                    // Recessed LCD Frame & Active Screen
                    ZStack {
                        RoundedRectangle(cornerRadius: form == .tacticalBrick ? 10 : 15)
                            .fill(
                                LinearGradient(
                                    colors: [Color(white: 0.13), Color(white: 0.24)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 206, height: 188)
                            .overlay(
                                RoundedRectangle(cornerRadius: form == .tacticalBrick ? 10 : 15)
                                    .stroke(Color.white.opacity(0.24), lineWidth: 1.2)
                            )
                            .shadow(color: .black.opacity(0.40), radius: 4, y: 2)

                        LCDScreenView(engine: engine)
                            .frame(width: 188, height: 170)
                    }

                    Spacer().frame(height: form == .pocketCapsule ? 20 : 16)

                    // Physical 3-Button Layout tailored to format
                    buttonsRow

                    // Pocket Capsule diagonal speaker grill decoration
                    if form == .pocketCapsule {
                        HStack(spacing: 4) {
                            Spacer()
                            ForEach(0..<4, id: \.self) { _ in
                                Capsule()
                                    .fill(Color.black.opacity(0.28))
                                    .frame(width: 3, height: 14)
                                    .rotationEffect(.degrees(-28))
                            }
                        }
                        .padding(.trailing, 34)
                        .padding(.top, 2)
                    }

                    Spacer()
                }
            }
            .padding(.top, form == .classicEgg || form == .chronoCore ? 22 : 16)
            .padding(.horizontal, 14)
            .padding(.bottom, 14)

            // Chrome Beaded Ball-Chain + Dangling Keychain Charm hanging cleanly off the final bead!
            if engine.settings.showBeadedChain && (form == .classicEgg || form == .tacticalBrick) {
                ZStack {
                    BeadedBallChainView()
                    KeychainCharmView(charm: engine.settings.activeCharm, swingAngle: engine.charmSwingAngle)
                        .position(x: 335 * 0.955, y: 426 * 0.495)
                }
                .frame(width: 335, height: 426)
                .allowsHitTesting(false)
            }
        }
    }

    @ViewBuilder
    private var topHardwareAccessory: some View {
        switch form {
        case .classicEgg, .tacticalBrick:
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.95), Color.gray.opacity(0.85), Color.white.opacity(0.75)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 4.5
                        )
                        .frame(width: 22, height: 22)
                        .shadow(color: .black.opacity(0.35), radius: 2, y: 2)

                    RoundedRectangle(cornerRadius: 6)
                        .fill(LinearGradient(colors: effectiveGradient, startPoint: .top, endPoint: .bottom))
                        .frame(width: 22, height: 14)
                        .offset(y: 11)
                        .overlay(Circle().fill(Color.black.opacity(0.35)).frame(width: 7, height: 7).offset(y: 9))
                }
                .padding(.top, 4)
                Spacer()
            }
        case .chronoCore:
            VStack {
                HStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 6)
                        .fill(LinearGradient(colors: effectiveGradient, startPoint: .top, endPoint: .bottom))
                        .frame(width: 18, height: 34)
                        .overlay(Circle().fill(effectiveBezelColor).frame(width: 8, height: 8).offset(y: -8))
                        .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
                        .padding(.trailing, 62)
                }
                .padding(.top, 4)
                Spacer()
            }
        case .pocketCapsule:
            EmptyView()
        }
    }

    @ViewBuilder
    private var shellBodySurface: some View {
        let baseGrad = LinearGradient(colors: effectiveGradient, startPoint: .topLeading, endPoint: .bottomTrailing)
        let glossGrad = RadialGradient(
            colors: [Color.white.opacity(0.36), Color.white.opacity(0.08), Color.clear],
            center: UnitPoint(x: 0.28, y: 0.16),
            startRadius: 6,
            endRadius: 150
        )
        let rimGrad = LinearGradient(
            colors: [Color.white.opacity(0.55), Color.black.opacity(0.34)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        let translucent = (!isCustom && activeMask == nil && skin.isTranslucent)

        switch form {
        case .classicEgg:
            ClassicEggShape()
                .fill(baseGrad)
                .opacity(translucent ? 0.90 : 1.0)
                .overlay(
                    Group {
                        if isCustom {
                            CustomShellArtworkView(design: engine.settings.customShell, importedImage: engine.customShellImage)
                        } else if let mask = activeMask {
                            SpecialMaskArtworkView(mask: mask)
                        }
                    }
                    .clipShape(ClassicEggShape())
                )
                .overlay(ClassicEggShape().fill(glossGrad))
                .overlay(ClassicEggShape().stroke(rimGrad, lineWidth: 3).padding(1.5))
                .shadow(color: Color.black.opacity(0.45), radius: 14, y: 10)

        case .tacticalBrick:
            TacticalBrickShape()
                .fill(baseGrad)
                .opacity(translucent ? 0.90 : 1.0)
                .overlay(
                    Group {
                        if isCustom {
                            CustomShellArtworkView(design: engine.settings.customShell, importedImage: engine.customShellImage)
                        } else if let mask = activeMask {
                            SpecialMaskArtworkView(mask: mask)
                        }
                    }
                    .clipShape(TacticalBrickShape())
                )
                .overlay(TacticalBrickShape().fill(glossGrad))
                .overlay(TacticalBrickShape().stroke(rimGrad, lineWidth: 3.5).padding(1.5))
                .shadow(color: Color.black.opacity(0.45), radius: 14, y: 10)

        case .chronoCore:
            ChronoCoreShape()
                .fill(baseGrad)
                .opacity(translucent ? 0.90 : 1.0)
                .overlay(
                    Group {
                        if isCustom {
                            CustomShellArtworkView(design: engine.settings.customShell, importedImage: engine.customShellImage)
                        } else if let mask = activeMask {
                            SpecialMaskArtworkView(mask: mask)
                        }
                    }
                    .clipShape(ChronoCoreShape())
                )
                .overlay(ChronoCoreShape().fill(glossGrad))
                .overlay(ChronoCoreShape().stroke(rimGrad, lineWidth: 3.5).padding(1.5))
                .shadow(color: Color.black.opacity(0.45), radius: 14, y: 10)

        case .pocketCapsule:
            PocketCapsuleShape()
                .fill(baseGrad)
                .opacity(translucent ? 0.90 : 1.0)
                .overlay(
                    Group {
                        if isCustom {
                            CustomShellArtworkView(design: engine.settings.customShell, importedImage: engine.customShellImage)
                        } else if let mask = activeMask {
                            SpecialMaskArtworkView(mask: mask)
                        }
                    }
                    .clipShape(PocketCapsuleShape())
                )
                .overlay(PocketCapsuleShape().fill(glossGrad))
                .overlay(PocketCapsuleShape().stroke(rimGrad, lineWidth: 3).padding(1.5))
                .shadow(color: Color.black.opacity(0.45), radius: 14, y: 10)
        }
    }

    @ViewBuilder
    private var shellBezelDecoration: some View {
        switch form {
        case .classicEgg:
            CrackedBezelAccent()
                .fill(effectiveBezelColor.opacity(0.92))
                .frame(width: 236, height: 214)
                .offset(y: -4)
                .shadow(color: .black.opacity(0.24), radius: 3, y: 2)

        case .tacticalBrick:
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(effectiveBezelColor.opacity(0.88))
                    .frame(width: 232, height: 210)
                    .offset(y: -14)
                HStack {
                    VStack(spacing: 8) {
                        ForEach(0..<5, id: \.self) { _ in
                            Capsule().fill(Color.black.opacity(0.28)).frame(width: 10, height: 5)
                        }
                    }
                    Spacer()
                    VStack(spacing: 8) {
                        ForEach(0..<5, id: \.self) { _ in
                            Capsule().fill(Color.black.opacity(0.28)).frame(width: 10, height: 5)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .offset(y: -14)
            }

        case .chronoCore:
            Circle()
                .stroke(effectiveBezelColor.opacity(0.90), lineWidth: 10)
                .frame(width: 238, height: 238)
                .offset(y: -14)
                .shadow(color: .black.opacity(0.22), radius: 3, y: 2)

        case .pocketCapsule:
            RoundedRectangle(cornerRadius: 16)
                .fill(effectiveBezelColor.opacity(0.90))
                .frame(width: 236, height: 216)
                .offset(y: -14)
                .shadow(color: .black.opacity(0.22), radius: 3, y: 2)
        }
    }

    private var buttonsRow: some View {
        let sq = (form == .tacticalBrick)
        let txtCol = effectiveLogoColor
        return HStack(spacing: form == .tacticalBrick ? 26 : 30) {
            PhysicalShellButton(label: "A", color: effectiveButtonColor, isSquare: sq, labelColor: txtCol) {
                engine.pressButtonA()
            }
            .offset(y: form == .classicEgg ? -5 : 0)

            PhysicalShellButton(label: "B", color: effectiveButtonColor, isSquare: sq, labelColor: txtCol) {
                engine.pressButtonB()
            }
            .offset(y: form == .classicEgg ? 6 : (form == .chronoCore ? 4 : 0))

            PhysicalShellButton(label: "C", color: effectiveButtonColor, isSquare: sq, labelColor: txtCol) {
                engine.pressButtonC()
            }
            .offset(y: form == .classicEgg ? -5 : 0)
        }
    }

    // MARK: - Right-Click Context Menu

    @ViewBuilder
    private var contextMenuItems: some View {
        Button("🎨 Estudio (Máscaras, 50 Cartulinas, Charms, PNG)") {
            onOpenMasks()
        }
        Button("Glosario, Diario y Tabla de Fusiones") {
            onOpenGlossary()
        }
        Button("Misiones Diarias (🔥\(engine.dailyStreak)d)") {
            engine.openDailyQuests()
        }

        Divider()

        Button("🏰 Torre de Batalla (Infinita)") {
            engine.openBattleTowerMenu()
        }
        Button("Modo Paseo / Expedición (1h–3h)") {
            engine.openWalkSelector()
        }
        Button(engine.pomodoroRunning ? "Detener Pomodoro (25 min)" : "Iniciar Modo Pomodoro (25 min)") {
            engine.togglePomodoroMode()
        }
        Button(engine.screen == .clockMode ? "Volver desde Reloj Retro" : "Vista Reloj Digital Retro") {
            engine.toggleClockMode()
        }
        Button("Tienda (Pociones, Accesorios, Fondos)") {
            engine.openShopMenu()
        }
        Button("Árbol de Habilidades (\(engine.pets.isEmpty ? 0 : engine.pet.skillPoints) SP)") {
            engine.openSkillsMenu()
        }
        Button("Renombrar Mascota Actual") {
            onRenamePet()
        }

        Divider()

        Menu("Ritmo de Evolución") {
            ForEach(EvolutionPace.allCases) { pace in
                Button(action: { engine.setEvolutionPace(pace) }) {
                    HStack {
                        Text(pace.displayName)
                        if engine.settings.evolutionPace == pace { Image(systemName: "checkmark") }
                    }
                }
            }
        }

        Menu("Formato de Carcasa (4 modelos)") {
            ForEach(ShellForm.allCases) { f in
                Button(action: { engine.setShellForm(f) }) {
                    HStack {
                        Text(f.displayName)
                        if engine.settings.shellForm == f { Image(systemName: "checkmark") }
                    }
                }
            }
        }

        Menu("Color / Skin (10 acabados)") {
            ForEach(ShellSkin.allCases) { s in
                Button(action: { engine.setShellSkin(s) }) {
                    HStack {
                        Text(s.displayName)
                        if engine.settings.shellSkin == s { Image(systemName: "checkmark") }
                    }
                }
            }
        }

        Menu("Pantalla LCD (7 estilos)") {
            ForEach(LCDMode.allCases) { mode in
                Button(action: { engine.setLCDMode(mode) }) {
                    HStack {
                        Text(mode.displayName)
                        if engine.settings.lcdMode == mode { Image(systemName: "checkmark") }
                    }
                }
            }
        }

        Menu("Tamaño de Visualización") {
            ForEach(DisplaySize.allCases) { size in
                Button(action: { engine.setDisplaySize(size) }) {
                    HStack {
                        Text(size.displayName)
                        if engine.settings.displaySize == size { Image(systemName: "checkmark") }
                    }
                }
            }
        }

        Menu("Posición en Escritorio") {
            ForEach(DesktopLayer.allCases) { layer in
                Button(action: { engine.setDesktopLayer(layer) }) {
                    HStack {
                        Text(layer.displayName)
                        if engine.settings.desktopLayer == layer { Image(systemName: "checkmark") }
                    }
                }
            }
        }

        Divider()

        Button("Adoptar Nueva Raza (hasta 4 slots)") {
            engine.openNewEggCreator()
        }

        Button(engine.settings.showBeadedChain ? "Ocultar Cadena de Bolitas" : "Mostrar Cadena de Bolitas") {
            engine.toggleBeadedChain()
        }

        Button(engine.settings.showRetroLCDPaper ? "Ocultar Fondo Ondas LCD" : "Mostrar Fondo Ondas LCD") {
            engine.toggleRetroLCDPaper()
        }

        Button(engine.settings.soundEnabled ? "Silenciar Sonido Retro" : "Activar Sonido Retro") {
            engine.toggleSound()
        }

        Divider()

        Button("Salir de Retro-Gotchi") {
            onQuit()
        }
    }
}
