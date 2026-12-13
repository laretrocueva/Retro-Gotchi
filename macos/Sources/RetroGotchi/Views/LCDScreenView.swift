import SwiftUI

struct LCDScreenView: View {
    @ObservedObject var engine: GameEngine

    private var theme: LCDThemePalette { engine.settings.lcdMode.themeColors }
    private var isMono: Bool { engine.settings.lcdMode.isMonochromeTheme }
    private var inkPrimary: Color { theme.inkPrimary }
    private var inkSecondary: Color { theme.inkSecondary }
    private var panelBackground: Color { theme.panelBg }

    /// Real-time Mac clock day/sunset/night sky gradient for Color mode!
    private var realTimeSkyGradient: LinearGradient {
        if isMono {
            return LinearGradient(colors: [theme.bgTop, theme.bgBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
        if !engine.pets.isEmpty, let walk = engine.pet.activeWalk, engine.screen == .home {
            return LinearGradient(colors: [walk.zone.skyColor, walk.zone.skyColor.opacity(0.75)], startPoint: .top, endPoint: .bottom)
        }
        if !engine.pets.isEmpty && engine.pet.isSleeping && engine.screen == .home {
            return LinearGradient(colors: [Color(red: 0.05, green: 0.07, blue: 0.18), Color(red: 0.10, green: 0.13, blue: 0.28)], startPoint: .top, endPoint: .bottom)
        }
        if engine.screen == .battleActive || engine.screen == .battleResult {
            return LinearGradient(colors: [Color(red: 0.16, green: 0.09, blue: 0.28), Color(red: 0.08, green: 0.14, blue: 0.32)], startPoint: .top, endPoint: .bottom)
        }
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<9:   // Dawn
            return LinearGradient(colors: [Color(red: 0.94, green: 0.54, blue: 0.42), Color(red: 0.98, green: 0.78, blue: 0.56)], startPoint: .top, endPoint: .bottom)
        case 9..<17:  // Day
            return LinearGradient(colors: [Color(red: 0.24, green: 0.62, blue: 0.94), Color(red: 0.46, green: 0.80, blue: 0.96)], startPoint: .top, endPoint: .bottom)
        case 17..<20: // Sunset
            return LinearGradient(colors: [Color(red: 0.42, green: 0.22, blue: 0.54), Color(red: 0.95, green: 0.48, blue: 0.28)], startPoint: .top, endPoint: .bottom)
        default:      // Night
            return LinearGradient(colors: [Color(red: 0.07, green: 0.10, blue: 0.24), Color(red: 0.14, green: 0.18, blue: 0.38)], startPoint: .top, endPoint: .bottom)
        }
    }

    var body: some View {
        ZStack {
            realTimeSkyGradient

            // 50 Collectible LCD Printed Paper Inserts behind LCD pixels!
            if engine.settings.showRetroLCDPaper && (engine.screen == .home || engine.screen == .clockMode) {
                let insert = LCDPaperCatalog.insert(byId: engine.settings.activePaperInsertId)
                LCDPaperInsertCanvasView(insert: insert, isMono: isMono, previewFullStrength: false)
            }

            VStack(spacing: 0) {
                let hideIconBars = (engine.screen == .starterSelect || engine.screen == .clockMode || engine.screen == .pomodoroMode || engine.screen == .battleTowerActive || engine.screen == .battleTowerLearnMove || engine.screen == .battleTowerFloorClear || engine.screen == .battleTowerShop || engine.screen == .battleTowerResetConfirm)
                if !hideIconBars {
                    iconBar(icons: [.feed, .light, .games, .battle])
                }

                ZStack {
                    mainViewport
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()

                if !hideIconBars {
                    iconBar(icons: [.heal, .clean, .status, .glossary])
                }
            }

            if !engine.bannerText.isEmpty {
                VStack {
                    Spacer().frame(height: (engine.screen == .starterSelect || engine.screen == .clockMode) ? 6 : 22)
                    Text(engine.bannerText)
                        .font(.system(size: 8.8, weight: .black, design: .monospaced))
                        .foregroundColor(isMono ? theme.highlightFg : .white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(RoundedRectangle(cornerRadius: 4).fill(isMono ? theme.highlightBg : Color.black.opacity(0.82)))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer()
                }
                .allowsHitTesting(false)
            }

            LCDGridOverlay(lcdMode: engine.settings.lcdMode)
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.black.opacity(0.35), lineWidth: 2)
                .allowsHitTesting(false)
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Top & Bottom Icon Bars

    private func iconBar(icons: [TamaIcon]) -> some View {
        HStack(spacing: 0) {
            ForEach(icons) { icon in
                let isSelected = engine.selectedIcon == icon
                let alertReason = engine.iconAlertReason(for: icon)
                let alertBadge = (alertReason != nil)
                Button(action: {
                    ChiptuneSoundEngine.shared.playButtonA()
                    engine.activateIcon(icon)
                }) {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: icon.sfSymbol)
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundColor(iconForeground(selected: isSelected))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(RoundedRectangle(cornerRadius: 4).fill(isSelected ? iconHighlightBg : Color.clear).padding(2))
                        if alertBadge {
                            Circle().fill(isMono ? theme.inkPrimary : Color.red).frame(width: 5, height: 5).padding(3)
                        }
                    }
                }
                .buttonStyle(.plain)
                .help(alertReason != nil ? "\(icon.title) — \(alertReason!)" : icon.title)
            }
        }
        .frame(height: 20)
        .background(theme.barBg)
    }

    private func iconForeground(selected: Bool) -> Color {
        isMono ? (selected ? theme.highlightFg : theme.inkPrimary.opacity(0.42)) : (selected ? .yellow : .white.opacity(0.58))
    }

    private var iconHighlightBg: Color {
        isMono ? theme.highlightBg : Color.white.opacity(0.22)
    }

    private func shouldShowAlert(for icon: TamaIcon) -> Bool {
        guard !engine.pets.isEmpty else { return false }
        let p = engine.pet
        switch icon {
        case .feed:     return p.stage != .egg && p.hunger < 28
        case .heal:     return p.isSick
        case .clean:    return p.poopCount > 0
        case .status:   return p.skillPoints > 0
        case .glossary: return p.wantsAttention
        default:        return false
        }
    }

    // MARK: - Main Screen Switcher

    @ViewBuilder
    private var mainViewport: some View {
        switch engine.screen {
        case .starterSelect:            raceSelectionView(modeTitle: "★ ELIGE TU RAZA ★", canExit: false, isRebirth: false)
        case .newEggMenu:               raceSelectionView(modeTitle: "NUEVO HUEVO", canExit: true, isRebirth: false)
        case .rebirthSelectMenu:        raceSelectionView(modeTitle: "★ HUEVO HEREDERO ★", canExit: true, isRebirth: true)
        case .home:                     homeViewport
        case .clockMode:                clockModeView
        case .pomodoroMode:             pomodoroModeView
        case .foodMenu:                 foodMenuView
        case .feedingAnimation(let f):  feedingAnimationView(food: f)
        case .activitiesHubMenu:        activitiesHubView
        case .gamesMenu:                gamesMenuView
        case .miniGamePower:            miniGamePowerView
        case .miniGameDodge:            miniGameDodgeView
        case .miniGameGuess:            miniGameGuessView
        case .walkZoneMenu:             walkZoneMenuView
        case .walkDurationMenu(let z):  walkDurationMenuView(zone: z)
        case .walkResult:               walkResultView
        case .battleMenu:               battleMenuView
        case .battleDifficultyMenu:     battleDifficultyView
        case .battleSlotSparMenu:       slotFriendPickerView(title: "DUELO MIS SLOTS", footer: "A:Sig  B:¡Luchar!  C:Salir")
        case .battleP2Select:           battleP2SelectView
        case .battleActive:             battleArenaView
        case .battleResult:             battleResultView
        case .battleTowerMenu:          battleTowerMenuView
        case .battleTowerActive:        battleTowerRPGView
        case .battleTowerLearnMove:     battleTowerLearnMoveView
        case .battleTowerFloorClear:    battleTowerFloorClearView
        case .battleTowerShop:          battleTowerShopView
        case .battleTowerResetConfirm:  battleTowerResetConfirmView
        case .statusMenu:               statusMenuView
        case .skillsMenu:               skillsMenuView
        case .petSlotsMenu:             petSlotsView
        case .slotVisitSelectMenu:      slotFriendPickerView(title: "INVITAR AMIGO", footer: "A:Sig  B:Visitar  C:Salir")
        case .fusionSelectMenu:         fusionSelectView
        case .shopCategoryMenu:         shopCategoryView
        case .shopItemsMenu(let c):     shopItemsView(category: c)
        case .dailyQuestsMenu:          dailyQuestsView
        case .glossaryHubMenu:          glossaryHubView
        case .glossaryPage(let idx):    glossaryPageView(index: idx)
        case .masksMenu:                masksMenuView
        case .careSettingsMenu:         careSettingsView
        case .evolutionSequence(let f, let t, let b, let fId):
            evolutionSequenceView(from: f, to: t, newBranch: b, fusionId: fId)
        }
    }

    // MARK: - 0. Race Selection (Initial / New Egg / Golden Rebirth)

    private func raceSelectionView(modeTitle: String, canExit: Bool, isRebirth: Bool) -> some View {
        let races = PetRace.allCases
        let idx = engine.menuCursor % races.count
        let race = races[idx]
        let stats = race.baseStatWeights

        return VStack(spacing: 3.5) {
            Text("\(modeTitle) (\(idx + 1)/\(races.count))")
                .font(.system(size: 8.6, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .yellow)

            HStack(spacing: 8) {
                Button(action: {
                    ChiptuneSoundEngine.shared.playButtonA()
                    engine.menuCursor = (engine.menuCursor - 1 + races.count) % races.count
                }) { Text("◄").font(.system(size: 13, weight: .black)).foregroundColor(inkPrimary) }.buttonStyle(.plain)

                PixelSpriteView(
                    sprite: SpriteLibrary.petSprite(race: race, stage: .rookie, branch: .warrior, frame: engine.animFrame),
                    palette: SpritePalette.palette(for: race, branch: .warrior, stage: .rookie),
                    lcdMode: engine.settings.lcdMode
                )
                .frame(width: 48, height: 48)

                Button(action: { engine.pressButtonA() }) {
                    Text("►").font(.system(size: 13, weight: .black)).foregroundColor(inkPrimary)
                }.buttonStyle(.plain)
            }

            Text(race.displayName.uppercased())
                .font(.system(size: 8.8, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : race.accentColor)
                .lineLimit(1)

            Text("Pasiva: \(race.passiveName)")
                .font(.system(size: 7.0, weight: .bold, design: .monospaced))
                .foregroundColor(inkPrimary)
                .lineLimit(1)

            Text("HP:\(stats.hp) ATK:\(stats.atk) DEF:\(stats.def) SPD:\(stats.spd)")
                .font(.system(size: 6.8, weight: .bold, design: .monospaced))
                .foregroundColor(inkSecondary)

            Text(race.raceBlurb)
                .font(.system(size: 6.6, weight: .medium, design: .monospaced))
                .foregroundColor(inkSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .padding(.horizontal, 5)

            HStack(spacing: 6) {
                Button(action: {
                    if isRebirth { engine.performLegacyRebirth(newRace: race) }
                    else { engine.adoptStarterRace(race) }
                }) {
                    Text(isRebirth ? "▸ RENACER (B)" : "▸ ADOPTAR (B)")
                        .font(.system(size: 7.8, weight: .black, design: .monospaced))
                        .foregroundColor(selectedRowFg)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(selectedRowBg))
                }
                .buttonStyle(.plain)

                if !canExit {
                    Button(action: { engine.onOpenMasksWindow?() }) {
                        Text("🎨 Máscaras")
                            .font(.system(size: 7.4, weight: .black, design: .monospaced))
                            .foregroundColor(inkPrimary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(inkPrimary.opacity(0.18)))
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer(minLength: 0)
            menuFooter(canExit ? "A:Otra  B:Confirmar  C:Salir" : "A:Otra Raza   B:Adoptar")
        }
        .padding(5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(panelBackground)
    }

    // MARK: - 1. Home Living Room (Real-Time Sky, Rooms, Weather, Walks & Surprise Events)

    private var homeViewport: some View {
        GeometryReader { geo in
            let p = engine.pet
            let pal = SpritePalette.palette(for: p)
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                // Weather Particles
                if p.activeWalk == nil && !p.isSleeping {
                    WeatherParticlesView(weather: engine.currentWeather, frame: engine.animFrame, lcdMode: engine.settings.lcdMode)
                }

                // Floor (Biome ground if walking, else equipped RoomTheme!)
                VStack {
                    Spacer()
                    let floorCol: Color = isMono
                        ? theme.floorBg
                        : (p.activeWalk?.zone.groundColor ?? (p.isSleeping ? Color(red: 0.12, green: 0.18, blue: 0.26) : engine.settings.activeRoom.floorColor))
                    Rectangle()
                        .fill(floorCol)
                        .frame(height: h * 0.26)
                        .overlay(Rectangle().fill(isMono ? theme.inkPrimary.opacity(0.35) : Color.white.opacity(0.18)).frame(height: 1.5), alignment: .top)
                }

                // Night moon / stars or Day clouds
                if !isMono && p.activeWalk == nil {
                    let hour = Calendar.current.component(.hour, from: Date())
                    if p.isSleeping || hour >= 20 || hour < 6 {
                        HStack(spacing: 28) {
                            Text("✦").font(.system(size: 8)).foregroundColor(.yellow.opacity(0.8))
                            Text("☾").font(.system(size: 13)).foregroundColor(.yellow)
                            Text("✦").font(.system(size: 7)).foregroundColor(.white.opacity(0.75))
                        }
                        .position(x: w * 0.5, y: h * 0.22)
                    } else {
                        HStack(spacing: 45) {
                            Capsule().fill(Color.white.opacity(0.42)).frame(width: 28, height: 8)
                            Capsule().fill(Color.white.opacity(0.32)).frame(width: 22, height: 7)
                        }
                        .position(x: w * 0.5, y: h * 0.22)
                    }
                }

                // Top HUD Strip
                VStack(spacing: 2) {
                    HStack(spacing: 4) {
                        Text(p.displayName)
                            .font(.system(size: 8.2, weight: .black, design: .monospaced))
                            .foregroundColor(inkPrimary)
                            .lineLimit(1)
                        if p.stage != .egg {
                            Text("Nv\(p.level)\(p.generation > 1 ? " G\(p.generation)" : "")")
                                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                .foregroundColor(isMono ? inkPrimary : .yellow)
                        }
                        Spacer()
                        Text("\(p.bits)B")
                            .font(.system(size: 7.8, weight: .bold, design: .monospaced))
                            .foregroundColor(isMono ? inkPrimary : Color(red: 1.0, green: 0.88, blue: 0.35))
                    }
                    .padding(.horizontal, 6)
                    .padding(.top, 3)

                    if let walk = p.activeWalk {
                        // Active Expedition Bar
                        VStack(spacing: 2) {
                            HStack {
                                Text("PASEO: \(walk.zone.title)")
                                    .font(.system(size: 7.0, weight: .black, design: .monospaced))
                                    .foregroundColor(isMono ? inkPrimary : .yellow)
                                    .lineLimit(1)
                                Spacer()
                                Text(engine.formatSeconds(walk.remainingSeconds))
                                    .font(.system(size: 7.2, weight: .black, design: .monospaced))
                                    .foregroundColor(inkPrimary)
                            }
                            GeometryReader { g in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 2).fill(inkPrimary.opacity(0.22))
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(isMono ? inkPrimary : .green)
                                        .frame(width: g.size.width * CGFloat(walk.progress))
                                }
                            }
                            .frame(height: 5)
                        }
                        .padding(.horizontal, 6)
                    } else if p.stage != .egg {
                        HStack(spacing: 5) {
                            miniStatPill(label: "H", value: p.hunger / 100.0, color: .orange)
                            miniStatPill(label: "F", value: p.happiness / 100.0, color: .pink)
                            miniStatPill(label: "E", value: p.energy / 100.0, color: .cyan)
                            miniStatPill(label: "XP", value: p.expProgress, color: .yellow)
                        }
                        .padding(.horizontal, 6)
                    } else {
                        HStack(spacing: 4) {
                            Text("ECLOSIÓN")
                                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                .foregroundColor(inkPrimary)
                            GeometryReader { g in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 2).fill(inkPrimary.opacity(0.2))
                                    RoundedRectangle(cornerRadius: 2).fill(isMono ? inkPrimary : .yellow)
                                        .frame(width: g.size.width * CGFloat(p.eggHatchProgress / 100.0))
                                }
                            }
                            .frame(height: 5)
                        }
                        .padding(.horizontal, 8)
                    }
                    Spacer()
                }

                // Surprise Event Chest / Star on screen!
                if engine.activeSurpriseEvent != nil && p.activeWalk == nil {
                    Button(action: { engine.pressButtonB() }) {
                        VStack(spacing: 1) {
                            PixelSpriteView(sprite: SpriteLibrary.chestSprite, palette: pal, lcdMode: engine.settings.lcdMode)
                                .frame(width: 20, height: 14)
                            Text("¡EVENTO!")
                                .font(.system(size: 6.2, weight: .black, design: .monospaced))
                                .foregroundColor(isMono ? inkPrimary : .yellow)
                        }
                    }
                    .buttonStyle(.plain)
                    .position(x: w * 0.18, y: h * 0.74)
                }

                // Poop icons
                if p.poopCount > 0 && p.activeWalk == nil {
                    HStack(spacing: 4) {
                        ForEach(0..<p.poopCount, id: \.self) { _ in
                            PixelSpriteView(
                                sprite: engine.animFrame == 0 ? SpriteLibrary.poop0 : SpriteLibrary.poop1,
                                palette: SpritePalette(primary: Color(red: 0.56, green: 0.34, blue: 0.16), secondary: Color(red: 0.36, green: 0.20, blue: 0.08), accent: .yellow, highlight: .white, outline: Color(red: 0.16, green: 0.08, blue: 0.04)),
                                lcdMode: engine.settings.lcdMode
                            )
                            .frame(width: 16, height: 12)
                        }
                    }
                    .position(x: w * 0.80, y: h * 0.78)
                }

                // Visiting friend pet from another slot!
                if let visitIdx = engine.visitingPetIndex,
                   engine.pets.indices.contains(visitIdx),
                   p.activeWalk == nil {
                    let friend = engine.pets[visitIdx]
                    ZStack {
                        Ellipse()
                            .fill(Color.black.opacity(isMono ? 0.12 : 0.20))
                            .frame(width: 28, height: 5)
                            .offset(y: 22)
                        PetWithAccessoryView(
                            pet: friend,
                            frame: (engine.animFrame + 1) % 2,
                            lcdMode: engine.settings.lcdMode,
                            size: 48,
                            flipX: true
                        )
                        .offset(y: engine.animFrame == 0 ? -2 : 0)
                    }
                    .position(x: w * 0.78, y: h * 0.65)
                }

                // Main Pet Sprite + Equipped Accessory!
                let spriteSize: CGFloat = (p.stage == .mega || p.isFused) ? 80 : 64
                let offsetX = p.activeWalk != nil ? CGFloat(engine.animFrame == 0 ? -6 : 6) : CGFloat(engine.petPosX) * (w * 0.30)
                let bounceY: CGFloat = p.isSleeping ? 4 : (engine.animFrame == 0 ? 0 : -3)

                ZStack {
                    Ellipse()
                        .fill(Color.black.opacity(isMono ? 0.14 : 0.24))
                        .frame(width: spriteSize * 0.56, height: 7)
                        .offset(y: spriteSize * 0.44)

                    if (p.stage == .mega || p.isFused) && !isMono {
                        Circle()
                            .fill(p.race.accentColor.opacity(engine.animFrame == 0 ? 0.24 : 0.12))
                            .frame(width: spriteSize * 1.05, height: spriteSize * 1.05)
                            .blur(radius: 7)
                    }

                    PetWithAccessoryView(
                        pet: p,
                        frame: engine.animFrame,
                        lcdMode: engine.settings.lcdMode,
                        size: spriteSize,
                        flipX: p.activeWalk != nil ? false : !engine.petFacingRight
                    )
                    .offset(y: bounceY)
                    .animation(.easeInOut(duration: 0.24), value: engine.petPosX)

                    if p.isSleeping {
                        Text(engine.animFrame == 0 ? "Zzz" : "zZZ")
                            .font(.system(size: 10, weight: .black, design: .monospaced))
                            .foregroundColor(inkPrimary)
                            .offset(x: 24, y: -26)
                    }

                    if p.isSick {
                        PixelSpriteView(sprite: SpriteLibrary.skullSprite, palette: pal, lcdMode: engine.settings.lcdMode)
                            .frame(width: 18, height: 14)
                            .offset(x: 26, y: -20)
                    }

                    if engine.scoldFeedbackTimer > 0 {
                        Text(engine.scoldWasJustified ? "✓ 😇" : "💢 💧")
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                            .foregroundColor(isMono ? inkPrimary : (engine.scoldWasJustified ? .green : .orange))
                            .padding(.horizontal, 4).padding(.vertical, 1)
                            .background(Capsule().fill(isMono ? theme.barBg : Color.black.opacity(0.65)))
                            .offset(y: -38)
                    } else if engine.petNeedsScolding {
                        Text(engine.animFrame == 0 ? "💢 !" : "! 💢")
                            .font(.system(size: 9.5, weight: .black, design: .monospaced))
                            .foregroundColor(isMono ? theme.highlightFg : .white)
                            .padding(.horizontal, 4.5).padding(.vertical, 1.5)
                            .background(Capsule().fill(isMono ? theme.highlightBg : Color.red.opacity(0.86)))
                            .offset(x: 24, y: -28)
                    } else if engine.heartParticles > 0 {
                        HStack(spacing: 4) {
                            ForEach(0..<min(3, engine.heartParticles), id: \.self) { i in
                                PixelSpriteView(sprite: SpriteLibrary.heartSprite, palette: pal, lcdMode: engine.settings.lcdMode)
                                    .frame(width: 14, height: 12)
                                    .offset(y: CGFloat(i % 2 == 0 ? -4 : 0))
                            }
                        }
                        .offset(y: -38)
                    }
                }
                .position(x: w * 0.5 + offsetX, y: h * 0.62)

                if engine.cleanSweepProgress > 0 {
                    Rectangle()
                        .fill(isMono ? inkPrimary.opacity(0.35) : Color.cyan.opacity(0.45))
                        .frame(width: 18, height: h)
                        .position(x: w * CGFloat(engine.cleanSweepProgress), y: h * 0.5)
                }

                // Bottom hint: selected icon, walking status, OR subtle non-intrusive care status pill!
                if let icon = engine.selectedIcon {
                    VStack {
                        Spacer()
                        Text("▸ \(icon.title.uppercased()) (B)")
                            .font(.system(size: 8.0, weight: .black, design: .monospaced))
                            .foregroundColor(theme.highlightFg)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(theme.highlightBg))
                            .padding(.bottom, 3)
                    }
                } else if p.activeWalk != nil {
                    VStack {
                        Spacer()
                        Text(p.activeWalk?.isCompleted == true ? "🎁 ¡Paseo listo! Pulsa B" : "B: Volver / Cobrar Botín")
                            .font(.system(size: 7.0, weight: .black, design: .monospaced))
                            .foregroundColor(theme.highlightFg)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(theme.highlightBg))
                            .padding(.bottom, 3)
                    }
                } else if let hint = engine.activeSubtleHint {
                    VStack {
                        Spacer()
                        Button(action: { engine.handleSubtleHintTap() }) {
                            HStack(spacing: 3) {
                                Text(hint.message)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                                if hint.extraCount > 0 {
                                    Text("+\(hint.extraCount)")
                                        .font(.system(size: 5.8, weight: .black, design: .monospaced))
                                        .padding(.horizontal, 3)
                                        .padding(.vertical, 0.5)
                                        .background(Capsule().fill(isMono ? theme.inkPrimary.opacity(0.22) : Color.white.opacity(0.22)))
                                }
                            }
                            .font(.system(size: 6.4, weight: .bold, design: .monospaced))
                            .foregroundColor(isMono ? theme.inkPrimary : .white.opacity(0.94))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(isMono ? theme.barBg.opacity(0.86) : Color.black.opacity(hint.isUrgent ? 0.54 : 0.40))
                            )
                            .overlay(
                                Capsule()
                                    .stroke(isMono ? theme.inkPrimary.opacity(0.35) : (hint.isUrgent ? Color.orange.opacity(0.55) : Color.white.opacity(0.22)), lineWidth: 0.7)
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 4)
                        .padding(.bottom, 2.5)
                    }
                }
            }
        }
    }

    // MARK: - 1B. Retro Digital Clock Mode & Pomodoro Focus Mode

    private var clockModeView: some View {
        let p = engine.pet
        return VStack(spacing: 4) {
            Spacer()
            Text(engine.currentDateText)
                .font(.system(size: 9.0, weight: .bold, design: .monospaced))
                .foregroundColor(inkSecondary)
            Text(engine.currentTimeText)
                .font(.system(size: 24, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .yellow)
                .shadow(color: isMono ? .clear : .black.opacity(0.5), radius: 2)

            PetWithAccessoryView(
                pet: p,
                frame: engine.animFrame,
                lcdMode: engine.settings.lcdMode,
                size: 56,
                flipX: !engine.petFacingRight
            )
            .offset(x: CGFloat(engine.petPosX) * 45)
            .animation(.easeInOut(duration: 0.25), value: engine.petPosX)

            Text("\(p.displayName) • \(engine.currentWeather.label)")
                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                .foregroundColor(inkSecondary)
            Spacer()
            menuFooter("Pulsa A, B o C para volver")
        }
        .padding(6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(panelBackground)
    }

    private var pomodoroModeView: some View {
        let p = engine.pet
        let pal = SpritePalette.palette(for: p)
        return VStack(spacing: 5) {
            menuHeader("MODO FOCO • POMODORO")
            Text(engine.formatSeconds(engine.pomodoroRemaining))
                .font(.system(size: 26, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .cyan)

            HStack(spacing: 10) {
                PetWithAccessoryView(
                    pet: p,
                    frame: engine.animFrame,
                    lcdMode: engine.settings.lcdMode,
                    size: 56,
                    forceGlasses: true
                )
                PixelSpriteView(sprite: SpriteLibrary.studyBookSprite, palette: pal, lcdMode: engine.settings.lcdMode)
                    .frame(width: 24, height: 14)
                    .offset(y: 14)
            }

            Text("¡Estudiando contigo!")
                .font(.system(size: 8.2, weight: .bold, design: .monospaced))
                .foregroundColor(inkPrimary)
            Text("Premio: +65XP • +60B • +15% Disc")
                .font(.system(size: 7.0, weight: .bold, design: .monospaced))
                .foregroundColor(inkSecondary)
            Spacer(minLength: 0)
            menuFooter("C: Cancelar sesión")
        }
        .padding(6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(panelBackground)
    }

    private func miniStatPill(label: String, value: Double, color: Color) -> some View {
        HStack(spacing: 2) {
            Text(label).font(.system(size: 6.5, weight: .black, design: .monospaced)).foregroundColor(inkPrimary)
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 1.5).fill(inkPrimary.opacity(0.22))
                    RoundedRectangle(cornerRadius: 1.5).fill(isMono ? inkPrimary : color)
                        .frame(width: g.size.width * CGFloat(max(0, min(1, value))))
                }
            }
            .frame(height: 4.5)
        }
    }

    // MARK: - 2. Food Menu & Feeding Animation

    private var foodMenuView: some View {
        VStack(alignment: .leading, spacing: 3) {
            menuHeader("COMIDA • \(engine.pet.bits)B")
            let foods = FoodType.allCases
            let totalCount = foods.count + 1
            let visibleStart = max(0, min(engine.menuCursor - 1, totalCount - 4))
            let endIdx = min(totalCount, visibleStart + 4)

            ForEach(visibleStart..<endIdx, id: \.self) { realIdx in
                let selected = realIdx == engine.menuCursor
                if realIdx < foods.count {
                    let food = foods[realIdx]
                    Button(action: { engine.menuCursor = realIdx; engine.pressButtonB() }) {
                        HStack(spacing: 5) {
                            PixelSpriteView(sprite: SpriteLibrary.foodSprite(for: food), palette: SpritePalette.palette(for: engine.pet), lcdMode: engine.settings.lcdMode)
                                .frame(width: 16, height: 12)
                            VStack(alignment: .leading, spacing: 0) {
                                HStack {
                                    Text(food.name).font(.system(size: 8.2, weight: .black, design: .monospaced))
                                    Spacer()
                                    let stock = engine.foodStockCount(food)
                                    if stock > 0 {
                                        Text("GRATIS x\(stock)")
                                            .font(.system(size: 7.4, weight: .black, design: .monospaced))
                                            .foregroundColor(selected ? selectedRowFg : (isMono ? inkPrimary : .green))
                                    } else {
                                        Text(food.cost == 0 ? "FREE" : "\(food.cost)B").font(.system(size: 7.8, weight: .bold, design: .monospaced))
                                    }
                                }
                                Text(food.subtitle).font(.system(size: 6.4, weight: .medium, design: .monospaced)).opacity(0.85).lineLimit(1)
                            }
                        }
                        .padding(.horizontal, 5).padding(.vertical, 3)
                        .foregroundColor(selected ? selectedRowFg : inkPrimary)
                        .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
                    }.buttonStyle(.plain)
                } else {
                    Button(action: { engine.menuCursor = realIdx; engine.pressButtonB() }) {
                        Text((selected ? "▸ " : "  ") + "★ IR A LA TIENDA (Objetos/Skins)")
                            .font(.system(size: 8.2, weight: .black, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 5).padding(.vertical, 4)
                            .foregroundColor(selected ? selectedRowFg : (isMono ? inkPrimary : .yellow))
                            .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
                    }.buttonStyle(.plain)
                }
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Elegir  C:Salir")
        }
        .padding(5)
        .background(panelBackground)
    }

    private func feedingAnimationView(food: FoodType) -> some View {
        let p = engine.pet
        let pal = SpritePalette.palette(for: p)
        return VStack(spacing: 6) {
            Spacer()
            HStack(spacing: 12) {
                PetWithAccessoryView(pet: p, frame: engine.animFrame, lcdMode: engine.settings.lcdMode, size: 64)
                if engine.feedAnimProgress < 0.72 {
                    PixelSpriteView(sprite: SpriteLibrary.foodSprite(for: food), palette: pal, lcdMode: engine.settings.lcdMode)
                        .frame(width: 28, height: 20).scaleEffect(1.0 - CGFloat(engine.feedAnimProgress) * 0.45)
                } else {
                    PixelSpriteView(sprite: SpriteLibrary.heartSprite, palette: pal, lcdMode: engine.settings.lcdMode)
                        .frame(width: 22, height: 18)
                }
            }
            Text("¡ÑAM ÑAM!").font(.system(size: 10, weight: .black, design: .monospaced)).foregroundColor(inkPrimary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(panelBackground)
    }

    // MARK: - 3. Activities Hub (Mini-Games, Walk Expeditions, Pomodoro)

    private var activitiesHubView: some View {
        let items: [(String, String)] = [
            ("Minijuegos (3)", "+ATK / +SPD / +DEF"),
            ("Modo Paseo (1-3h)", "4 escenarios • Botín"),
            ("Foco Pomodoro (25m)", "+65XP • +60B • Vínculo"),
            ("Visita de Amigo", "Invita a otro slot")
        ]
        return VStack(alignment: .leading, spacing: 3) {
            menuHeader("ACTIVIDADES")
            ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                let selected = engine.menuCursor == idx
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    VStack(alignment: .leading, spacing: 0.5) {
                        Text((selected ? "▸ " : "  ") + item.0).font(.system(size: 8.4, weight: .black, design: .monospaced))
                        Text("  " + item.1).font(.system(size: 6.4, weight: .medium, design: .monospaced)).opacity(0.85)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 5).padding(.vertical, 3)
                    .foregroundColor(selected ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Entrar  C:Salir")
        }
        .padding(5)
        .background(panelBackground)
    }

    private func slotFriendPickerView(title: String, footer: String) -> some View {
        let friends = engine.otherSlotPets
        return VStack(alignment: .leading, spacing: 3.5) {
            menuHeader(title)
            if friends.isEmpty {
                Spacer()
                Text("Adopta una 2ª mascota en Estado → Mascotas para visitas y duelos amistosos.")
                    .font(.system(size: 7.6, weight: .bold, design: .monospaced))
                    .foregroundColor(inkPrimary)
                    .multilineTextAlignment(.center)
                Spacer()
            } else {
                ForEach(Array(friends.enumerated()), id: \.element.index) { idx, entry in
                    let sel = engine.menuCursor == idx
                    Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                        HStack(spacing: 5) {
                            PixelSpriteView(sprite: SpriteLibrary.petSprite(for: entry.pet, frame: 0), palette: SpritePalette.palette(for: entry.pet), lcdMode: engine.settings.lcdMode)
                                .frame(width: 16, height: 16)
                            Text((sel ? "▸ " : "  ") + entry.pet.displayName)
                                .font(.system(size: 8.2, weight: .black, design: .monospaced)).lineLimit(1)
                            Spacer()
                            Text("Nv\(entry.pet.level)").font(.system(size: 7.4, weight: .bold, design: .monospaced))
                        }
                        .padding(.horizontal, 5).padding(.vertical, 4)
                        .foregroundColor(sel ? selectedRowFg : inkPrimary)
                        .background(RoundedRectangle(cornerRadius: 4).fill(sel ? selectedRowBg : Color.clear))
                    }.buttonStyle(.plain)
                }
                Spacer(minLength: 0)
            }
            menuFooter(footer)
        }
        .padding(5)
        .background(panelBackground)
    }

    private var dailyQuestsView: some View {
        VStack(alignment: .leading, spacing: 4) {
            menuHeader("MISIONES HOY • 🔥\(engine.dailyStreak)d")
            ForEach(engine.dailyQuests) { q in
                HStack(spacing: 4) {
                    Text(q.claimed ? "✓" : "○")
                        .font(.system(size: 8.5, weight: .black, design: .monospaced))
                        .foregroundColor(q.claimed ? (isMono ? inkPrimary : .green) : inkSecondary)
                    Text(q.kind.title)
                        .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        .foregroundColor(inkPrimary)
                        .lineLimit(1)
                    Spacer()
                    Text("\(q.progress)/\(q.kind.targetCount)")
                        .font(.system(size: 7.5, weight: .black, design: .monospaced))
                        .foregroundColor(isMono ? inkPrimary : .yellow)
                }
                .padding(.horizontal, 5).padding(.vertical, 3.5)
                .background(RoundedRectangle(cornerRadius: 4).fill(inkPrimary.opacity(q.claimed ? 0.14 : 0.06)))
            }
            Text("Las 3 completas = +1 SP +1 Poción")
                .font(.system(size: 6.6, weight: .bold, design: .monospaced))
                .foregroundColor(inkSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
            Spacer(minLength: 0)
            menuFooter("Pulsa B o C para volver")
        }
        .padding(5)
        .background(panelBackground)
    }

    private var walkZoneMenuView: some View {
        VStack(alignment: .leading, spacing: 3) {
            menuHeader("PASEO • ELIGE ESCENARIO")
            ForEach(Array(WalkZone.allCases.enumerated()), id: \.element.id) { idx, zone in
                let selected = engine.menuCursor == idx
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text((selected ? "▸ " : "  ") + zone.title).font(.system(size: 8.6, weight: .black, design: .monospaced))
                        Text("  " + zone.shortBonus).font(.system(size: 6.6, weight: .medium, design: .monospaced)).opacity(0.85)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 5).padding(.vertical, 3)
                    .foregroundColor(selected ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Duración  C:Salir")
        }
        .padding(5)
        .background(panelBackground)
    }

    private func walkDurationMenuView(zone: WalkZone) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            menuHeader(zone.title.uppercased())
            ForEach(Array(WalkDuration.allCases.enumerated()), id: \.element.id) { idx, dur in
                let selected = engine.menuCursor == idx
                let multText = String(format: "x%.1f botín", dur.rewardMultiplier)
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    HStack {
                        Text((selected ? "▸ " : "  ") + dur.title).font(.system(size: 9.2, weight: .black, design: .monospaced))
                        Spacer()
                        Text(multText).font(.system(size: 7.5, weight: .bold, design: .monospaced))
                    }
                    .padding(.horizontal, 6).padding(.vertical, 5)
                    .foregroundColor(selected ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Text("Corre en tiempo real aunque cierres la app.")
                .font(.system(size: 6.6, weight: .medium, design: .monospaced))
                .foregroundColor(inkSecondary)
                .padding(.top, 2)
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:¡Salir!  C:Atrás")
        }
        .padding(6)
        .background(panelBackground)
    }

    private var walkResultView: some View {
        VStack(spacing: 5) {
            Spacer()
            Text("★ ¡PASEO COMPLETADO! ★")
                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .yellow)
            if let r = engine.lastWalkResult {
                Text("\(r.zone.title) (\(r.duration.title))")
                    .font(.system(size: 8.0, weight: .bold, design: .monospaced))
                    .foregroundColor(inkPrimary)
                Text("+\(r.expGained) EXP  •  +\(r.bitsGained) Bits")
                    .font(.system(size: 8.8, weight: .black, design: .monospaced))
                    .foregroundColor(isMono ? inkPrimary : .cyan)
                Text("Mejora: \(r.bonusStatText)")
                    .font(.system(size: 8.0, weight: .bold, design: .monospaced))
                    .foregroundColor(inkPrimary)
                if let item = r.foundItemText {
                    Text("¡TESORO: \(item)!")
                        .font(.system(size: 8.2, weight: .black, design: .monospaced))
                        .foregroundColor(isMono ? inkPrimary : .green)
                }
            }
            Spacer()
            menuFooter("Pulsa B para continuar")
        }
        .padding(6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(panelBackground)
    }

    // MARK: - Mini-Games Views

    private var gamesMenuView: some View {
        VStack(alignment: .leading, spacing: 4) {
            menuHeader("MINIJUEGOS / ENTRENO")
            ForEach(Array(MiniGameChoice.allCases.enumerated()), id: \.offset) { idx, game in
                let selected = idx == engine.menuCursor
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text((selected ? "▸ " : "  ") + game.title).font(.system(size: 9.5, weight: .black, design: .monospaced))
                        Text("   " + game.rewardDesc).font(.system(size: 7.0, weight: .medium, design: .monospaced)).opacity(0.85)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 5).padding(.vertical, 4)
                    .foregroundColor(selected ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Jugar  C:Salir")
        }
        .padding(5)
        .background(panelBackground)
    }

    private var miniGamePowerView: some View {
        VStack(spacing: 6) {
            HStack {
                Text("GOLPE PODER").font(.system(size: 8.5, weight: .black, design: .monospaced))
                Spacer()
                Text("R\(engine.powerRound)/5 • \(engine.powerScore)pt").font(.system(size: 8.5, weight: .bold, design: .monospaced))
            }.foregroundColor(inkPrimary)

            PetWithAccessoryView(pet: engine.pet, frame: engine.animFrame, lcdMode: engine.settings.lcdMode, size: 48)
                .scaleEffect(engine.powerPauseTimer > 0 ? 1.15 : 1.0)

            GeometryReader { g in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4).fill(inkPrimary.opacity(0.18))
                    RoundedRectangle(cornerRadius: 2).fill(isMono ? inkPrimary.opacity(0.3) : Color.orange.opacity(0.45))
                        .frame(width: g.size.width * 0.44).offset(x: g.size.width * 0.28)
                    RoundedRectangle(cornerRadius: 2).fill(isMono ? inkPrimary.opacity(0.65) : Color.yellow)
                        .frame(width: g.size.width * 0.18).offset(x: g.size.width * 0.41)
                    RoundedRectangle(cornerRadius: 2).fill(isMono ? theme.inkPrimary : Color.white)
                        .frame(width: 5, height: g.size.height + 4)
                        .offset(x: max(0, min(g.size.width - 5, g.size.width * CGFloat(engine.powerCursor) - 2.5)))
                }
            }.frame(height: 14).padding(.horizontal, 6)

            Text(engine.powerLastResult).font(.system(size: 8.5, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .yellow).lineLimit(1)
            menuFooter("Pulsa B en el centro")
        }
        .padding(6).background(panelBackground)
    }

    private var miniGameDodgeView: some View {
        let pal = SpritePalette.palette(for: engine.pet)
        return GeometryReader { geo in
            let w = geo.size.width; let h = geo.size.height
            ZStack {
                panelBackground
                VStack {
                    HStack {
                        Text("♥".repeated(engine.dodgeLives)).font(.system(size: 9, weight: .bold)).foregroundColor(isMono ? inkPrimary : .red)
                        Spacer()
                        Text("\(Int(ceil(engine.dodgeTimeLeft)))s").font(.system(size: 8.5, weight: .black, design: .monospaced)).foregroundColor(inkPrimary)
                        Spacer()
                        Text("\(engine.dodgeScore)pt").font(.system(size: 8.5, weight: .black, design: .monospaced)).foregroundColor(isMono ? inkPrimary : .yellow)
                    }.padding(.horizontal, 6).padding(.top, 3)
                    Spacer()
                }
                ForEach(engine.dodgeObjects) { obj in
                    PixelSpriteView(sprite: obj.isStar ? SpriteLibrary.starSprite : SpriteLibrary.meteorSprite, palette: pal, lcdMode: engine.settings.lcdMode)
                        .frame(width: 16, height: 16).position(x: w * CGFloat(obj.x), y: h * CGFloat(obj.y))
                }
                PixelSpriteView(sprite: SpriteLibrary.petSprite(for: engine.pet, frame: engine.animFrame), palette: pal, lcdMode: engine.settings.lcdMode, flashWhite: engine.dodgeHitFlash > 0)
                    .frame(width: 32, height: 32).position(x: w * CGFloat(engine.dodgePlayerX), y: h * 0.82)
                VStack { Spacer(); Text("A:◄   B:Centro   C:►").font(.system(size: 7.2, weight: .bold, design: .monospaced)).foregroundColor(inkSecondary).padding(.bottom, 2) }
            }
        }
    }

    private var miniGameGuessView: some View {
        VStack(spacing: 6) {
            HStack {
                Text("ADIVINA LADO").font(.system(size: 8.5, weight: .black, design: .monospaced))
                Spacer()
                Text("R\(engine.guessRound)/5 • ✓\(engine.guessWins)").font(.system(size: 8.5, weight: .bold, design: .monospaced))
            }.foregroundColor(inkPrimary)
            Spacer()
            HStack(spacing: 14) {
                Text("◄").font(.system(size: 16, weight: .black)).foregroundColor(engine.guessPetFacing == -1 ? (isMono ? inkPrimary : .yellow) : inkPrimary.opacity(0.25))
                PetWithAccessoryView(pet: engine.pet, frame: engine.animFrame, lcdMode: engine.settings.lcdMode, size: 64, flipX: engine.guessPetFacing == -1)
                Text("►").font(.system(size: 16, weight: .black)).foregroundColor(engine.guessPetFacing == 1 ? (isMono ? inkPrimary : .yellow) : inkPrimary.opacity(0.25))
            }
            Text(engine.guessStatusText).font(.system(size: 8.5, weight: .black, design: .monospaced)).foregroundColor(isMono ? inkPrimary : .yellow).lineLimit(1)
            Spacer()
            menuFooter("A:Izquierda   C:Derecha")
        }.padding(6).background(panelBackground)
    }

    // MARK: - 4. Battle Menu, Tournament Cup & Turn-Based Arena with Items

    private var battleMenuView: some View {
        let items: [(String, String)] = [
            ("🏰 TORRE DE BATALLA", "Infinita • Récord P\(engine.pet.towerBestFloor)"),
            ("COMBATE VS IA", "4 Ligas • EXP y Bits"),
            ("🏆 COPA TORNEO (5R)", "5 rondas • Trofeo"),
            ("DUELO MIS SLOTS", "Entreno vs tu otra mascota"),
            ("DUELO 2P LOCAL", "Turnos alternos J1 y J2")
        ]
        let start = max(0, min(engine.menuCursor - 1, items.count - 4))
        let end = min(items.count, start + 4)

        return VStack(alignment: .leading, spacing: 2.5) {
            menuHeader("ARENA POR TURNOS")
            ForEach(start..<end, id: \.self) { idx in
                battleChoiceRow(idx: idx, title: items[idx].0, sub: items[idx].1)
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Entrar  C:Salir")
        }.padding(5).background(panelBackground)
    }

    // MARK: - 4B. Endless Battle Tower (Classic Handheld Diagonal Pokémon-Style RPG!)

    private var battleTowerMenuView: some View {
        let p = engine.pet
        let chk = engine.towerCheckpointFloor
        let bestBeast = engine.pets.filter { $0.stage != .egg }.max(by: { $0.towerLevel < $1.towerLevel }) ?? p
        let options: [(String, String)] = [
            ("EMPEZAR DESDE PISO 1", "Tabla de tipos x2/x½ • Aprende habilidades"),
            ("CHECKPOINT PISO \(chk)", chk > 1 ? "Salta al último múltiplo de 10" : "Supera Piso 10 para desbloquear"),
            ("⚔️ RETAR A MI BESTIA", "Vs \(bestBeast.displayName) (Nv.T \(bestBeast.towerLevel))"),
            ("↺ EMPEZAR DE NUEVO", "Reinicia Nv.T, habilidades y dinero (0B)")
        ]
        let start = max(0, min(engine.menuCursor - 1, options.count - 3))
        let end = min(options.count, start + 3)

        return VStack(alignment: .leading, spacing: 2.5) {
            menuHeader("🏰 TORRE RPG • Nv.T \(p.towerLevel)")
            Text("Forma Torre: \(p.towerSpeciesName) (\(p.towerStage.title)) • P\(p.towerBestFloor)/1000+∞")
                .font(.system(size: 6.7, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .cyan)
                .lineLimit(1)
            Text("\(p.nextTowerEvolutionHint) • 💰\(p.bits)B")
                .font(.system(size: 6.0, weight: .bold, design: .monospaced))
                .foregroundColor(inkSecondary)
                .lineLimit(1)

            ForEach(start..<end, id: \.self) { idx in
                battleChoiceRow(idx: idx, title: options[idx].0, sub: options[idx].1)
            }

            Spacer(minLength: 0)
            menuFooter("A:Sig (\(engine.menuCursor + 1)/4)  B:Entrar  C:Salir")
        }
        .padding(5)
        .background(panelBackground)
    }

    private var battleTowerResetConfirmView: some View {
        let p = engine.pet
        return VStack(alignment: .leading, spacing: 3.5) {
            Text("⚠ EMPEZAR TORRE DE NUEVO")
                .font(.system(size: 8.4, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .orange)
                .frame(maxWidth: .infinity, alignment: .center)

            VStack(alignment: .leading, spacing: 2) {
                Text("Se restablecerá para \(p.displayName):")
                    .font(.system(size: 6.8, weight: .black, design: .monospaced))
                    .foregroundColor(inkPrimary)
                Text("• Nv. Torre \(p.towerLevel) y Récord P\(p.towerBestFloor) → Nv.1 / P0")
                Text("• Habilidades aprendidas → Solo iniciales")
                Text("• Dinero obtenido (\(p.bits)B) → 0B")
                Text("(Tu mascota fuera de la Torre no cambia)")
                    .foregroundColor(isMono ? inkSecondary : .cyan)
            }
            .font(.system(size: 6.4, weight: .bold, design: .monospaced))
            .foregroundColor(inkSecondary)
            .padding(5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 4).fill(inkPrimary.opacity(0.08)))

            VStack(spacing: 2.5) {
                compactTowerOptionRow(idx: 0, title: "CANCELAR (Mantener todo)", right: "C")
                compactTowerOptionRow(idx: 1, title: "⚠ SÍ, RESTABLECER TODO", right: "Nv.1 • 0B")
            }

            Spacer(minLength: 0)
            menuFooter("A:Elegir  B:Confirmar  C:Cancelar")
        }
        .padding(6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(panelBackground)
    }

    private func statusBadgesRow(for f: BattleFighter, ink: Color) -> some View {
        HStack(spacing: 2) {
            Text("[\(MoveElement.from(race: f.race).shortLabel)]")
                .font(.system(size: 5.4, weight: .bold, design: .monospaced))
                .foregroundColor(isMono ? ink : MoveElement.from(race: f.race).badgeColor)
            if let sec = f.secondaryRace {
                Text("[\(MoveElement.from(race: sec).shortLabel)]")
                    .font(.system(size: 5.4, weight: .bold, design: .monospaced))
                    .foregroundColor(isMono ? ink : MoveElement.from(race: sec).badgeColor)
            }
            if f.isBurned {
                statusPill("QUE", color: Color(red: 0.90, green: 0.30, blue: 0.14), ink: ink)
            }
            if f.isParalyzed {
                statusPill("PAR", color: Color(red: 0.85, green: 0.65, blue: 0.05), ink: ink)
            }
            if f.isPoisoned {
                statusPill("VEN", color: Color(red: 0.62, green: 0.22, blue: 0.78), ink: ink)
            }
            if f.isAsleep {
                statusPill("DOR", color: Color(red: 0.20, green: 0.56, blue: 0.86), ink: ink)
            }
            if f.atkStage > 0 {
                Text("A+\(f.atkStage)")
                    .font(.system(size: 5.2, weight: .black, design: .monospaced))
                    .foregroundColor(ink)
            }
            if f.defStage > 0 {
                Text("D+\(f.defStage)")
                    .font(.system(size: 5.2, weight: .black, design: .monospaced))
                    .foregroundColor(ink)
            }
        }
        .lineLimit(1)
    }

    private func statusPill(_ code: String, color: Color, ink: Color) -> some View {
        Text(code)
            .font(.system(size: 4.9, weight: .black, design: .monospaced))
            .foregroundColor(isMono ? theme.highlightFg : .white)
            .padding(.horizontal, 2.5)
            .padding(.vertical, 0.5)
            .background(RoundedRectangle(cornerRadius: 1.5).fill(isMono ? ink : color))
    }

    private func slimProgressBar(ratio: Double, fill: Color, ink: Color) -> some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.0).fill(ink.opacity(0.14))
                RoundedRectangle(cornerRadius: 1.0).fill(fill)
                    .frame(width: max(0, g.size.width * CGFloat(max(0, min(1, ratio)))))
                RoundedRectangle(cornerRadius: 1.0).stroke(ink.opacity(0.65), lineWidth: 0.65)
            }
        }
        .frame(height: 2.8)
    }

    private var battleTowerRPGView: some View {
        let bgCol: Color = isMono ? theme.bgTop : Color(red: 0.97, green: 0.98, blue: 0.94)
        let inkCol: Color = isMono ? theme.inkPrimary : Color(red: 0.08, green: 0.09, blue: 0.10)

        return VStack(spacing: 0) {
            // UPPER DIAGONAL CLASSIC RPG BATTLEFIELD
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack {
                    bgCol

                    if let enemy = engine.towerEnemy, let player = engine.towerPlayer {
                        // TOP-LEFT: ENEMY NAME, :NvX, TYPE/STATUS PILLS, CLASSIC L-BRACKET PS BAR
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 2) {
                                Text(enemy.name.uppercased())
                                    .font(.system(size: 7.1, weight: .black, design: .monospaced))
                                    .lineLimit(1)
                                Spacer(minLength: 2)
                                Text(":N\(enemy.level)")
                                    .font(.system(size: 6.8, weight: .black, design: .monospaced))
                            }
                            statusBadgesRow(for: enemy, ink: inkCol)
                            HStack(spacing: 2) {
                                Text("PS:")
                                    .font(.system(size: 6.3, weight: .black, design: .monospaced))
                                classicHPBar(ratio: enemy.hpRatio, ink: inkCol)
                            }
                            HStack(spacing: 0) {
                                Rectangle().fill(inkCol).frame(height: 1.6)
                                Text("▸").font(.system(size: 7, weight: .black)).offset(x: -1)
                            }
                        }
                        .foregroundColor(inkCol)
                        .padding(.leading, 4)
                        .overlay(Rectangle().fill(inkCol).frame(width: 1.6), alignment: .leading)
                        .frame(width: w * 0.59)
                        .position(x: w * 0.31, y: h * 0.22)

                        // TOP-RIGHT: ENEMY SPRITE (facing left)
                        let eLunge: CGFloat = engine.towerEnemyAttackAnim > 0 ? -10 : 0
                        towerFighterSprite(fighter: enemy, flipX: true)
                            .frame(width: 46, height: 46)
                            .position(x: w * 0.80 + eLunge, y: h * 0.28)

                        // BOTTOM-LEFT: PLAYER SPRITE (facing right)
                        let pLunge: CGFloat = engine.towerPlayerAttackAnim > 0 ? 10 : 0
                        towerFighterSprite(fighter: player, flipX: false)
                            .frame(width: 50, height: 50)
                            .position(x: w * 0.20 + pLunge, y: h * 0.72)

                        // BOTTOM-RIGHT: PLAYER NAME, :NvX, PS BAR, STATUS, CLEAN EXP & EVO BARS + L-BRACKET
                        let expRatio = engine.pet.towerExpRatio
                        let evoProg = engine.pet.towerEvolutionProgress
                        VStack(alignment: .trailing, spacing: 1) {
                            HStack(spacing: 2) {
                                Text(player.name.uppercased())
                                    .font(.system(size: 7.1, weight: .black, design: .monospaced))
                                    .lineLimit(1)
                                Spacer(minLength: 2)
                                Text(":N\(player.level)")
                                    .font(.system(size: 6.8, weight: .black, design: .monospaced))
                            }
                            HStack(spacing: 2) {
                                Text("PS:")
                                    .font(.system(size: 6.3, weight: .black, design: .monospaced))
                                classicHPBar(ratio: player.hpRatio, ink: inkCol)
                            }
                            HStack(spacing: 2) {
                                statusBadgesRow(for: player, ink: inkCol)
                                Spacer(minLength: 2)
                                Text("\(player.hp)/\(player.maxHP)")
                                    .font(.system(size: 6.8, weight: .black, design: .monospaced))
                            }
                            // Slim RPG EXP bar (next Tower Level)
                            HStack(spacing: 2) {
                                Text("XP")
                                    .font(.system(size: 5.0, weight: .black, design: .monospaced))
                                    .opacity(0.85)
                                    .frame(width: 10, alignment: .leading)
                                slimProgressBar(
                                    ratio: expRatio,
                                    fill: isMono ? inkCol : Color(red: 0.14, green: 0.62, blue: 0.96),
                                    ink: inkCol
                                )
                            }
                            // Slim RPG Evolution bar (next Tower Evolution stage)
                            HStack(spacing: 2) {
                                Text("EV")
                                    .font(.system(size: 5.0, weight: .black, design: .monospaced))
                                    .opacity(0.85)
                                    .frame(width: 10, alignment: .leading)
                                slimProgressBar(
                                    ratio: evoProg.ratio,
                                    fill: isMono ? inkCol.opacity(0.75) : Color(red: 0.92, green: 0.62, blue: 0.10),
                                    ink: inkCol
                                )
                                Text(evoProg.targetLabel)
                                    .font(.system(size: 4.9, weight: .black, design: .monospaced))
                                    .opacity(0.82)
                            }
                            HStack(spacing: 0) {
                                Text("◂").font(.system(size: 7, weight: .black)).offset(x: 1)
                                Rectangle().fill(inkCol).frame(height: 1.6)
                            }
                        }
                        .foregroundColor(inkCol)
                        .padding(.trailing, 4)
                        .overlay(Rectangle().fill(inkCol).frame(width: 1.6), alignment: .trailing)
                        .frame(width: w * 0.62)
                        .position(x: w * 0.67, y: h * 0.72)
                    }
                }
            }

            // LOWER CLASSIC HANDHELD DOUBLE-BORDERED COMMAND / MESSAGE BOX
            towerBottomCommandBox(bg: bgCol, ink: inkCol)
                .frame(height: 60)
                .background(bgCol)
        }
    }

    private func classicHPBar(ratio: Double, ink: Color) -> some View {
        let barCol: Color = isMono
            ? ink
            : (ratio > 0.50 ? Color(red: 0.14, green: 0.80, blue: 0.24) : (ratio > 0.22 ? Color.orange : Color.red))
        return GeometryReader { g in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 1.5).fill(ink.opacity(0.15))
                RoundedRectangle(cornerRadius: 1.5).fill(barCol)
                    .frame(width: max(0, g.size.width * CGFloat(max(0, min(1, ratio)))))
                RoundedRectangle(cornerRadius: 1.5).stroke(ink, lineWidth: 1.2)
            }
        }
        .frame(height: 5.5)
    }

    private func towerFighterSprite(fighter: BattleFighter, flipX: Bool) -> some View {
        let sprite: PixelSprite
        let pal: SpritePalette
        if let f = FusionCatalog.recipe(byId: fighter.fusionId) {
            sprite = SpriteLibrary.fusionSprite(style: f.spriteStyle, frame: engine.animFrame)
            pal = SpritePalette.fusionPalette(for: f)
        } else {
            sprite = SpriteLibrary.petSprite(race: fighter.race, stage: fighter.stage, branch: fighter.branch, frame: engine.animFrame)
            pal = SpritePalette.palette(for: fighter.race, branch: fighter.branch, stage: fighter.stage)
        }
        return PixelSpriteView(
            sprite: sprite,
            palette: pal,
            lcdMode: engine.settings.lcdMode,
            flipX: flipX,
            flashWhite: fighter.hurtFlashTimer > 0
        )
    }

    private func effectivenessHintText(move: TowerMove, enemy: BattleFighter?) -> String {
        guard move.power > 0, let e = enemy else { return "" }
        let mult = move.element.effectiveness(against: e.race, secondary: e.secondaryRace)
        if mult >= 3.5 { return "x4" }
        if mult >= 1.5 { return "x2" }
        if mult <= 0.3 { return "x¼" }
        if mult <= 0.6 { return "x½" }
        return ""
    }

    @ViewBuilder
    private func towerBottomCommandBox(bg: Color, ink: Color) -> some View {
        switch engine.towerSubMenu {
        case .animating:
            retroPixelFrameBox(bg: bg, ink: ink) {
                Text(engine.towerMessage)
                    .font(.system(size: 7.9, weight: .black, design: .monospaced))
                    .foregroundColor(ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    .padding(.horizontal, 6)
            }
            .padding(3)

        case .root:
            HStack(spacing: 3) {
                // Left Floor & Status Box
                retroPixelFrameBox(bg: bg, ink: ink) {
                    VStack(alignment: .leading, spacing: 2) {
                        let header = engine.towerIsBeastChallenge
                            ? "⚔️ BESTIA"
                            : "P\(engine.towerFloor)\(engine.towerFloor > 1000 ? "∞" : (engine.towerFloor % 10 == 0 ? "🍖" : (engine.towerFloor % 5 == 0 ? "★" : "")))"
                        Text(header)
                            .font(.system(size: 7.4, weight: .black, design: .monospaced))
                        Text(engine.towerMessage)
                            .font(.system(size: 6.2, weight: .bold, design: .monospaced))
                            .lineLimit(2)
                    }
                    .foregroundColor(ink)
                    .padding(4)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                .frame(width: 82)

                // Right Classic 2x2 Menu: LUCHA / MASC. / OBJ. / ESC.
                retroPixelFrameBox(bg: bg, ink: ink) {
                    let cols = [GridItem(.flexible(), spacing: 2), GridItem(.flexible(), spacing: 2)]
                    LazyVGrid(columns: cols, spacing: 4) {
                        ForEach(TowerRootOption.allCases) { opt in
                            let sel = engine.towerCursor == opt.rawValue
                            Button(action: {
                                engine.towerCursor = opt.rawValue
                                engine.selectTowerRootOption(opt)
                            }) {
                                HStack(spacing: 1.5) {
                                    Text(sel ? "▸" : " ")
                                    Text(opt.label)
                                    Spacer(minLength: 0)
                                }
                                .font(.system(size: 7.8, weight: .black, design: .monospaced))
                                .foregroundColor(ink)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 5)
                }
            }
            .padding(3)

        case .moves:
            retroPixelFrameBox(bg: bg, ink: ink) {
                let moves = engine.towerPlayer?.towerMoves ?? []
                let cols = [GridItem(.flexible(), spacing: 3), GridItem(.flexible(), spacing: 3)]
                VStack(spacing: 2) {
                    LazyVGrid(columns: cols, spacing: 2.5) {
                        ForEach(Array(moves.enumerated()), id: \.offset) { idx, eq in
                            let sel = engine.towerCursor == idx
                            let mv = eq.move
                            let noPP = eq.currentPP <= 0
                            let eff = effectivenessHintText(move: mv, enemy: engine.towerEnemy)
                            Button(action: {
                                engine.towerCursor = idx
                                engine.executeTowerPlayerMove(atIndex: idx)
                            }) {
                                VStack(alignment: .leading, spacing: 0) {
                                    HStack(spacing: 1.5) {
                                        Text(sel ? "▸" : " ")
                                        Text(mv.name).lineLimit(1)
                                        Spacer(minLength: 0)
                                        if !eff.isEmpty {
                                            Text(eff)
                                                .font(.system(size: 6.2, weight: .black, design: .monospaced))
                                                .foregroundColor(isMono ? ink : (eff.hasPrefix("x2") || eff.hasPrefix("x4") ? Color(red: 0.08, green: 0.56, blue: 0.14) : Color(red: 0.76, green: 0.14, blue: 0.14)))
                                        }
                                    }
                                    .font(.system(size: 7.0, weight: .black, design: .monospaced))
                                    HStack(spacing: 3) {
                                        Text("  \(mv.element.shortLabel)")
                                            .foregroundColor(isMono ? ink.opacity(0.75) : mv.element.badgeColor)
                                        Spacer(minLength: 0)
                                        Text("PP \(eq.currentPP)/\(eq.maxPP)")
                                    }
                                    .font(.system(size: 5.7, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(noPP ? ink.opacity(0.35) : ink)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 5)
                }
            }
            .padding(3)

        case .items:
            retroPixelFrameBox(bg: bg, ink: ink) {
                let items = ShopItemType.towerCombatItems
                let cols = [GridItem(.flexible(), spacing: 2), GridItem(.flexible(), spacing: 2)]
                LazyVGrid(columns: cols, spacing: 2.5) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                        let sel = engine.towerCursor == idx
                        let qty = engine.itemCount(item)
                        let needed: Bool = {
                            guard let pl = engine.towerPlayer else { return false }
                            switch item {
                            case .antiParalyze: return pl.isParalyzed
                            case .burnHeal:     return pl.isBurned
                            case .antidote:     return pl.isPoisoned
                            case .awakening:    return pl.isAsleep
                            default:            return false
                            }
                        }()
                        Button(action: { engine.towerCursor = idx; engine.useTowerItem(item) }) {
                            HStack(spacing: 1) {
                                Text(sel ? "▸" : (needed ? "!" : " "))
                                Text(item.shortTowerTitle).lineLimit(1)
                                Spacer(minLength: 0)
                                Text("x\(qty)")
                            }
                            .font(.system(size: 6.4, weight: .black, design: .monospaced))
                            .foregroundColor(qty == 0 ? ink.opacity(0.36) : (needed && !isMono ? Color(red: 0.78, green: 0.14, blue: 0.14) : ink))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 5)
            }
            .padding(3)

        case .switchPet:
            retroPixelFrameBox(bg: bg, ink: ink) {
                let avail = engine.availableTowerSwitchSlots
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(Array(avail.prefix(3).enumerated()), id: \.element.index) { idx, entry in
                        Button(action: { engine.towerCursor = idx; engine.switchTowerActivePet(toSlot: entry.index) }) {
                            HStack {
                                Text("\(engine.towerCursor == idx ? "▸" : " ") \(entry.pet.displayName) N\(entry.pet.towerLevel)").lineLimit(1)
                                Spacer()
                                Text("\(entry.hp)/\(entry.maxHP)PS")
                            }
                            .font(.system(size: 7.0, weight: .black, design: .monospaced))
                            .foregroundColor(ink)
                        }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 6)
            }
            .padding(3)
        }
    }

    private func retroPixelFrameBox<Content: View>(bg: Color, ink: Color, @ViewBuilder content: () -> Content) -> some View {
        ZStack {
            bg
            content()
        }
        .overlay(
            RoundedRectangle(cornerRadius: 2)
                .stroke(ink, lineWidth: 1.8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 1)
                .stroke(ink.opacity(0.6), lineWidth: 0.8)
                .padding(2.5)
        )
    }

    private var battleTowerLearnMoveView: some View {
        let newMove = engine.pendingLearnMove ?? TowerMoveLibrary.allMoves[0]
        let currentMoves = engine.pet.effectiveTowerMoves
        let advice = TowerMoveLibrary.evaluateMoveReplacement(
            newMove: newMove,
            currentMoves: currentMoves,
            race: engine.pet.race,
            secondaryRace: engine.pet.towerActiveFusionId != nil ? engine.pet.secondaryFusionRace : nil
        )
        let verdictColor: Color = isMono
            ? inkPrimary
            : (advice.verdict == .better ? .green : (advice.verdict == .tactical ? .yellow : .orange))

        return VStack(alignment: .leading, spacing: 2.5) {
            HStack(spacing: 4) {
                Text("✨ NUEVA HABILIDAD")
                    .font(.system(size: 7.5, weight: .black, design: .monospaced))
                    .foregroundColor(inkPrimary)
                Spacer(minLength: 2)
                Text(advice.badgeText)
                    .font(.system(size: 6.6, weight: .black, design: .monospaced))
                    .foregroundColor(isMono ? theme.highlightFg : .black)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(RoundedRectangle(cornerRadius: 3).fill(isMono ? theme.highlightBg : verdictColor))
            }

            HStack(spacing: 3) {
                Text("★ \(newMove.name) [\(newMove.element.shortLabel)]")
                    .font(.system(size: 7.4, weight: .black, design: .monospaced))
                    .foregroundColor(isMono ? inkPrimary : .yellow)
                    .lineLimit(1)
                if advice.newMoveHasSTAB {
                    Text("STAB")
                        .font(.system(size: 5.8, weight: .black, design: .monospaced))
                        .foregroundColor(isMono ? inkPrimary : .cyan)
                }
                Spacer(minLength: 2)
                Text(newMove.power > 0 ? "P:\(newMove.power) V:\(advice.newMoveRating)" : "APOYO V:\(advice.newMoveRating)")
                    .font(.system(size: 6.4, weight: .bold, design: .monospaced))
                    .foregroundColor(inkPrimary)
            }

            Text("💡 \(advice.reasonText) • \(newMove.description)")
                .font(.system(size: 6.0, weight: .bold, design: .monospaced))
                .foregroundColor(verdictColor)
                .lineLimit(1)

            ForEach(Array(currentMoves.prefix(4).enumerated()), id: \.offset) { idx, eq in
                let sel = engine.menuCursor == idx
                let isRec = advice.recommendedSlotIndex == idx
                let mv = eq.move
                let slotVal = advice.slotRatings.indices.contains(idx) ? advice.slotRatings[idx] : mv.power
                Button(action: { engine.menuCursor = idx; engine.confirmLearnTowerMove(replaceIndex: idx) }) {
                    HStack(spacing: 2) {
                        Text("\(sel ? "▸" : " ") \(mv.name) [\(mv.element.shortLabel)]")
                            .lineLimit(1)
                        Spacer(minLength: 2)
                        if isRec {
                            Text("★REC.")
                                .font(.system(size: 6.2, weight: .black, design: .monospaced))
                                .foregroundColor(sel ? selectedRowFg : (isMono ? inkPrimary : .green))
                        }
                        Text(mv.power > 0 ? "P:\(mv.power) V:\(slotVal)" : "AP V:\(slotVal)")
                            .font(.system(size: 6.3, weight: .bold, design: .monospaced))
                    }
                    .font(.system(size: 6.9, weight: .black, design: .monospaced))
                    .padding(.horizontal, 4).padding(.vertical, 2)
                    .foregroundColor(sel ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 3).fill(sel ? selectedRowBg : (isRec ? verdictColor.opacity(0.14) : Color.clear)))
                }.buttonStyle(.plain)
            }

            let skipSel = engine.menuCursor == 4
            let skipRec = advice.recommendedSlotIndex == 4
            Button(action: { engine.menuCursor = 4; engine.confirmLearnTowerMove(replaceIndex: 4) }) {
                HStack {
                    Text("\(skipSel ? "▸" : " ") NO APRENDER (Mantener 4 actuales)")
                    Spacer(minLength: 2)
                    if skipRec {
                        Text("★REC.")
                            .font(.system(size: 6.2, weight: .black, design: .monospaced))
                            .foregroundColor(skipSel ? selectedRowFg : (isMono ? inkPrimary : .orange))
                    }
                }
                .font(.system(size: 6.8, weight: .bold, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4).padding(.vertical, 2)
                .foregroundColor(skipSel ? selectedRowFg : inkSecondary)
                .background(RoundedRectangle(cornerRadius: 3).fill(skipSel ? selectedRowBg : (skipRec ? verdictColor.opacity(0.14) : Color.clear)))
            }.buttonStyle(.plain)

            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Confirmar  C:Omitir")
        }
        .padding(5)
        .background(panelBackground)
    }

    private var battleTowerFloorClearView: some View {
        let isFloor1000 = (engine.towerFloor == 1000)
        let isFoodBoss = (engine.towerFloor % 10 == 0)
        let headline: String = engine.towerIsBeastChallenge
            ? "👑 ¡VENCISTE A TU BESTIA! 👑"
            : (isFloor1000
                ? "👑 ¡PISO 1000 • MODO ∞! 👑"
                : (isFoodBoss ? "🍖 ¡JEFE P\(engine.towerFloor) VENCIDO! 🏆" : "★ PISO \(engine.towerFloor) SUPERADO ★"))
        let hpPrice = engine.towerPostBattlePrice(for: .hpPotion)
        let hpOwned = engine.itemCount(.hpPotion)

        return VStack(spacing: 2.5) {
            Text(headline)
                .font(.system(size: 8.2, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .yellow)
                .multilineTextAlignment(.center)
                .lineLimit(1)

            Text(engine.towerLastFloorSummary)
                .font(.system(size: 6.9, weight: .bold, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .cyan)
                .multilineTextAlignment(.center)
                .lineLimit(3)

            HStack {
                Text(engine.towerLastHealNote)
                    .font(.system(size: 6.2, weight: .bold, design: .monospaced))
                    .foregroundColor(isMono ? inkPrimary : .green)
                    .lineLimit(1)
                Spacer(minLength: 2)
                Text("💰\(engine.pet.bits)B")
                    .font(.system(size: 6.8, weight: .black, design: .monospaced))
                    .foregroundColor(isMono ? inkPrimary : .yellow)
            }
            .padding(.horizontal, 3)

            VStack(spacing: 2) {
                compactTowerOptionRow(
                    idx: 0,
                    title: "SUBIR AL PISO \(engine.towerFloor + 1)\(engine.towerFloor >= 1000 ? " ∞" : "")",
                    right: "Comida P\(((engine.towerFloor / 10) + 1) * 10)"
                )
                compactTowerOptionRow(
                    idx: 1,
                    title: "🧪 POCIÓN HP (\(hpPrice)B)",
                    right: "Tienes x\(hpOwned)"
                )
                compactTowerOptionRow(
                    idx: 2,
                    title: "🛒 TIENDA REMEDIOS",
                    right: "PP/PAR/QUE/VEN/DOR"
                )
                compactTowerOptionRow(
                    idx: 3,
                    title: "COBRAR Y SALIR",
                    right: "Nv.T \(engine.pet.towerLevel)"
                )
            }

            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Elegir  C:Salir")
        }
        .padding(5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(panelBackground)
    }

    private var battleTowerShopView: some View {
        let items = ShopItemType.towerCombatItems
        let totalCount = items.count + 1 // +1 for Volver
        let visibleStart = max(0, min(engine.menuCursor - 2, totalCount - 5))
        let visibleEnd = min(totalCount, visibleStart + 5)

        return VStack(alignment: .leading, spacing: 2.5) {
            HStack {
                Text("🛒 TIENDA TORRE")
                    .font(.system(size: 8.2, weight: .black, design: .monospaced))
                    .foregroundColor(isMono ? inkPrimary : .yellow)
                Spacer()
                Text("💰\(engine.pet.bits)B")
                    .font(.system(size: 7.8, weight: .black, design: .monospaced))
                    .foregroundColor(isMono ? inkPrimary : .cyan)
            }

            Text("Compra pociones y remedios para el combate (OBJ.)")
                .font(.system(size: 6.0, weight: .bold, design: .monospaced))
                .foregroundColor(inkSecondary)
                .lineLimit(1)

            ForEach(visibleStart..<visibleEnd, id: \.self) { idx in
                if idx < items.count {
                    let item = items[idx]
                    let price = engine.towerPostBattlePrice(for: item)
                    let owned = engine.itemCount(item)
                    compactTowerOptionRow(
                        idx: idx,
                        title: "\(item.title) (\(price)B)",
                        right: "x\(owned)"
                    )
                } else {
                    compactTowerOptionRow(
                        idx: idx,
                        title: "◀ VOLVER AL PISO \(engine.towerFloor)",
                        right: "C"
                    )
                }
            }

            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Comprar  C:Volver")
        }
        .padding(5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(panelBackground)
    }

    private func compactTowerOptionRow(idx: Int, title: String, right: String) -> some View {
        let selected = engine.menuCursor == idx
        return Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
            HStack(spacing: 3) {
                Text((selected ? "▸ " : "  ") + title)
                    .font(.system(size: 7.4, weight: .black, design: .monospaced))
                    .lineLimit(1)
                Spacer(minLength: 2)
                Text(right)
                    .font(.system(size: 6.4, weight: .bold, design: .monospaced))
                    .opacity(0.88)
                    .lineLimit(1)
            }
            .padding(.horizontal, 4.5)
            .padding(.vertical, 3.2)
            .foregroundColor(selected ? selectedRowFg : inkPrimary)
            .background(RoundedRectangle(cornerRadius: 3.5).fill(selected ? selectedRowBg : Color.clear))
        }.buttonStyle(.plain)
    }

    private func battleChoiceRow(idx: Int, title: String, sub: String) -> some View {
        let selected = engine.menuCursor == idx
        return Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
            VStack(alignment: .leading, spacing: 1.5) {
                Text((selected ? "▸ " : "  ") + title).font(.system(size: 9.0, weight: .black, design: .monospaced))
                Text("  " + sub).font(.system(size: 6.8, weight: .medium, design: .monospaced)).opacity(0.85)
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(4.5)
            .foregroundColor(selected ? selectedRowFg : inkPrimary)
            .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
        }.buttonStyle(.plain)
    }

    private var battleDifficultyView: some View {
        VStack(alignment: .leading, spacing: 3) {
            menuHeader("ELIGE LIGA VS IA")
            ForEach(Array(AIDifficulty.allCases.enumerated()), id: \.element.id) { idx, diff in
                let selected = engine.menuCursor == idx
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    HStack {
                        Text((selected ? "▸ " : "  ") + diff.title).font(.system(size: 9, weight: .black, design: .monospaced))
                        Spacer()
                        Text("+\(diff.rewardExp)XP").font(.system(size: 8, weight: .bold, design: .monospaced))
                    }
                    .padding(.horizontal, 5).padding(.vertical, 4)
                    .foregroundColor(selected ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:¡Luchar!  C:Atrás")
        }.padding(5).background(panelBackground)
    }

    private var battleP2SelectView: some View {
        let races = PetRace.allCases
        let selectedRace = races[engine.p2SelectCursor % races.count]
        let previewStage = engine.pet.stage == .egg ? .rookie : engine.pet.stage
        let previewBranch = engine.pet.stage >= .champion ? engine.pet.branch : .warrior
        return VStack(spacing: 4) {
            menuHeader("RIVAL JUGADOR 2")
            PixelSpriteView(
                sprite: SpriteLibrary.petSprite(race: selectedRace, stage: previewStage, branch: previewBranch, frame: engine.animFrame),
                palette: SpritePalette.palette(for: selectedRace, branch: previewBranch, stage: previewStage),
                lcdMode: engine.settings.lcdMode, flipX: true
            ).frame(width: 48, height: 48)
            Text(selectedRace.speciesName(for: previewStage, branch: previewBranch)).font(.system(size: 9.5, weight: .black, design: .monospaced)).foregroundColor(inkPrimary)
            Text("Pasiva: \(selectedRace.passiveName)").font(.system(size: 7.2, weight: .bold, design: .monospaced)).foregroundColor(isMono ? inkSecondary : selectedRace.accentColor)
            Text("Turnos: clic o A/B (J2: J/K)").font(.system(size: 6.8, weight: .bold, design: .monospaced)).foregroundColor(inkSecondary)
            Spacer(minLength: 0)
            menuFooter("A:Cambiar  B:¡Pelear!  C:Atrás")
        }.padding(5).background(panelBackground)
    }

    private var battleArenaView: some View {
        GeometryReader { geo in
            let w = geo.size.width; let h = geo.size.height
            let shakeOffset: CGFloat = engine.screenShake > 0 ? CGFloat.random(in: -3.5...3.5) : 0

            VStack(spacing: 0) {
                ZStack {
                    VStack {
                        Spacer()
                        Rectangle()
                            .fill(isMono ? theme.floorBg : Color(red: 0.14, green: 0.16, blue: 0.28))
                            .frame(height: h * 0.16)
                            .overlay(Rectangle().fill(inkPrimary.opacity(0.25)).frame(height: 1.2), alignment: .top)
                    }

                    if let f1 = engine.p1Fighter, let f2 = engine.p2Fighter {
                        VStack(spacing: 2) {
                            HStack(spacing: 5) {
                                fighterHUD(fighter: f1, alignRight: false)
                                Text("T\(engine.turnNumber)").font(.system(size: 7.2, weight: .black, design: .monospaced)).foregroundColor(isMono ? inkPrimary : .yellow)
                                fighterHUD(fighter: f2, alignRight: true)
                            }.padding(.horizontal, 5).padding(.top, 3)
                            Spacer()
                        }

                        fighterSpriteView(fighter: f1, flipX: false)
                            .position(x: w * 0.24 + (f1.lungeTimer > 0 ? 12 : 0), y: h * 0.43)

                        fighterSpriteView(fighter: f2, flipX: true)
                            .position(x: w * 0.76 - (f2.lungeTimer > 0 ? 12 : 0), y: h * 0.43)

                        ForEach(engine.projectiles) { proj in
                            let size: CGFloat = proj.isSpecial ? 20 : (proj.isCounter ? 14 : 11)
                            ZStack {
                                Circle().fill(isMono ? inkPrimary : proj.race.accentColor).frame(width: size, height: size)
                                Circle().fill(isMono ? theme.shadeLightest : Color.white).frame(width: size * 0.45, height: size * 0.45)
                            }
                            .shadow(color: isMono ? .clear : proj.race.accentColor, radius: proj.isSpecial ? 6 : 2)
                            .position(x: w * CGFloat(proj.x), y: h * 0.42)
                        }

                        ForEach(engine.combatTexts) { txt in
                            Text(txt.text)
                                .font(.system(size: 8.0, weight: .black, design: .monospaced))
                                .foregroundColor(isMono ? inkPrimary : txt.color)
                                .shadow(color: isMono ? .clear : .black, radius: 1)
                                .position(x: w * CGFloat(txt.x), y: h * CGFloat(txt.y * 0.70))
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(x: shakeOffset, y: shakeOffset * 0.35)

                turnCommandBox
                    .frame(height: 52)
                    .background(panelBackground)
                    .overlay(Rectangle().fill(inkPrimary.opacity(0.35)).frame(height: 1.2), alignment: .top)
            }
        }
    }

    private func fighterSpriteView(fighter: BattleFighter, flipX: Bool) -> some View {
        let sprite: PixelSprite
        let pal: SpritePalette
        if let f = FusionCatalog.recipe(byId: fighter.fusionId) {
            sprite = SpriteLibrary.fusionSprite(style: f.spriteStyle, frame: engine.animFrame)
            pal = SpritePalette.fusionPalette(for: f)
        } else {
            sprite = SpriteLibrary.petSprite(race: fighter.race, stage: fighter.stage, branch: fighter.branch, frame: engine.animFrame)
            pal = SpritePalette.palette(for: fighter.race, branch: fighter.branch, stage: fighter.stage)
        }

        return ZStack {
            if fighter.isGuarding {
                Circle().stroke(isMono ? inkPrimary : Color.cyan, lineWidth: 2.2).frame(width: 50, height: 50)
            }
            if fighter.isCharged {
                Circle().stroke(isMono ? inkPrimary.opacity(0.75) : Color.yellow, style: StrokeStyle(lineWidth: 1.6, dash: [3, 2])).frame(width: 54, height: 54)
            }
            PixelSpriteView(sprite: sprite, palette: pal, lcdMode: engine.settings.lcdMode, flipX: flipX, flashWhite: fighter.hurtFlashTimer > 0)
                .frame(width: 48, height: 48)
        }
    }

    @ViewBuilder
    private var turnCommandBox: some View {
        let activeFighter = engine.turnPhase == .player2Select ? engine.p2Fighter : engine.p1Fighter
        let canUseSpecial = activeFighter?.canSpecial ?? false

        if engine.turnPhase == .executingTurn {
            VStack {
                Text(engine.battleLogText)
                    .font(.system(size: 8.5, weight: .black, design: .monospaced))
                    .foregroundColor(isMono ? inkPrimary : .yellow)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            VStack(spacing: 2) {
                HStack(spacing: 4) {
                    Text(engine.battleLogText)
                        .font(.system(size: 6.8, weight: .bold, design: .monospaced))
                        .foregroundColor(inkSecondary)
                        .lineLimit(1)
                    Spacer()
                    // Quick usable battle potions on P1 turn!
                    if engine.turnPhase == .player1Select {
                        if engine.itemCount(.hpPotion) > 0 {
                            Button(action: { engine.useBattleItem(.hpPotion) }) {
                                Text("HP(\(engine.itemCount(.hpPotion)))")
                                    .font(.system(size: 6.4, weight: .black, design: .monospaced))
                                    .padding(.horizontal, 3.5).padding(.vertical, 1)
                                    .foregroundColor(isMono ? theme.highlightFg : .black)
                                    .background(RoundedRectangle(cornerRadius: 2.5).fill(isMono ? inkPrimary : Color.green))
                            }.buttonStyle(.plain)
                        }
                        if engine.itemCount(.energyCell) > 0 {
                            Button(action: { engine.useBattleItem(.energyCell) }) {
                                Text("EN(\(engine.itemCount(.energyCell)))")
                                    .font(.system(size: 6.4, weight: .black, design: .monospaced))
                                    .padding(.horizontal, 3.5).padding(.vertical, 1)
                                    .foregroundColor(isMono ? theme.highlightFg : .black)
                                    .background(RoundedRectangle(cornerRadius: 2.5).fill(isMono ? inkPrimary : Color.cyan))
                            }.buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 5)
                .padding(.top, 2)

                let cols = [GridItem(.flexible(), spacing: 3), GridItem(.flexible(), spacing: 3)]
                LazyVGrid(columns: cols, spacing: 2.5) {
                    ForEach(BattleAction.allCases) { act in
                        let selected = engine.battleActionCursor == act.rawValue
                        let disabled = (act == .special && !canUseSpecial)
                        Button(action: {
                            engine.battleActionCursor = act.rawValue
                            engine.selectTurnAction(act)
                        }) {
                            HStack(spacing: 2) {
                                Text(selected ? "▸" : " ")
                                Text(act == .special && canUseSpecial ? "★ESP" : act.title).lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .font(.system(size: 7.6, weight: .black, design: .monospaced))
                            .padding(.horizontal, 4).padding(.vertical, 2.5)
                            .foregroundColor(selected ? selectedRowFg : (disabled ? inkSecondary.opacity(0.45) : inkPrimary))
                            .background(RoundedRectangle(cornerRadius: 3).fill(selected ? selectedRowBg : inkPrimary.opacity(0.08)))
                        }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 4)
                .padding(.bottom, 2)
            }
        }
    }

    private func fighterHUD(fighter: BattleFighter, alignRight: Bool) -> some View {
        VStack(alignment: alignRight ? .trailing : .leading, spacing: 1.5) {
            HStack(spacing: 2) {
                if !alignRight {
                    Text(fighter.name).lineLimit(1)
                    Text("\(fighter.hp)").opacity(0.9)
                    if fighter.isCharged { Text("⚡") }
                    if fighter.isBurned { Text("🔥") }
                } else {
                    if fighter.isBurned { Text("🔥") }
                    if fighter.isCharged { Text("⚡") }
                    Text("\(fighter.hp)").opacity(0.9)
                    Text(fighter.name).lineLimit(1)
                }
            }
            .font(.system(size: 6.8, weight: .black, design: .monospaced))
            .foregroundColor(inkPrimary)

            GeometryReader { g in
                ZStack(alignment: alignRight ? .trailing : .leading) {
                    RoundedRectangle(cornerRadius: 2).fill(inkPrimary.opacity(0.22))
                    RoundedRectangle(cornerRadius: 2).fill(isMono ? inkPrimary : (fighter.hpRatio > 0.3 ? Color.green : Color.red))
                        .frame(width: g.size.width * CGFloat(fighter.hpRatio))
                }
            }.frame(height: 4.5)

            GeometryReader { g in
                ZStack(alignment: alignRight ? .trailing : .leading) {
                    RoundedRectangle(cornerRadius: 1.5).fill(inkPrimary.opacity(0.18))
                    RoundedRectangle(cornerRadius: 1.5).fill(isMono ? inkPrimary : (fighter.canSpecial ? Color.yellow : Color.cyan))
                        .frame(width: g.size.width * CGFloat(fighter.energy / 100.0))
                }
            }.frame(height: 3.5)
        }
    }

    private var battleResultView: some View {
        VStack(spacing: 4) {
            Spacer()
            if let res = engine.battleResult {
                if res.tournamentChampion {
                    Text("🏆 ¡CAMPEÓN COPA! 🏆").font(.system(size: 10.5, weight: .black, design: .monospaced)).foregroundColor(isMono ? inkPrimary : .yellow)
                } else if let rDone = res.tournamentRoundCompleted {
                    Text("★ RONDA \(rDone)/5 SUPERADA ★").font(.system(size: 9.8, weight: .black, design: .monospaced)).foregroundColor(isMono ? inkPrimary : .yellow)
                } else {
                    Text(res.playerWon ? "★ ¡VICTORIA! ★" : "DERROTA...").font(.system(size: 11.5, weight: .black, design: .monospaced)).foregroundColor(isMono ? inkPrimary : (res.playerWon ? .yellow : .orange))
                }
                Text(res.isLocal2P ? "Ganador: \(res.winnerName)" : "vs \(res.opponentName)")
                    .font(.system(size: 8.0, weight: .bold, design: .monospaced)).foregroundColor(inkPrimary)
                Text("EXP: +\(res.expGained)   BITS: +\(res.bitsGained)B")
                    .font(.system(size: 8.2, weight: .black, design: .monospaced)).foregroundColor(isMono ? inkPrimary : .cyan)
                if res.leveledUp {
                    Text("▲ ¡NIVEL \(res.newLevel) (+1 SP)! ▲").font(.system(size: 8.8, weight: .black, design: .monospaced)).foregroundColor(isMono ? inkPrimary : .green)
                }
            }
            Spacer()
            menuFooter((engine.battleResult?.tournamentRoundCompleted ?? 5) < 5 ? "Pulsa B para Ronda Siguiente" : "Pulsa B para continuar")
        }.padding(6).frame(maxWidth: .infinity, maxHeight: .infinity).background(panelBackground)
    }

    // MARK: - 5. Status, Skill Tree, Pet Slots & Fusion Lab

    private var statusMenuView: some View {
        let p = engine.pet
        let proj = p.projectedBranch
        let subActions = [
            "Habilidades (\(p.skillPoints) SP)",
            "Mascotas (\(engine.pets.count)/4)",
            "Laboratorio Fusión",
            p.canLegacyRebirth ? "★ Renacer Heredero" : "Cambiar Nombre"
        ]
        return VStack(alignment: .leading, spacing: 2.5) {
            menuHeader("\(p.displayName.uppercased()) • \(p.stage.title)")

            HStack(spacing: 5) {
                PetWithAccessoryView(pet: p, frame: engine.animFrame, lcdMode: engine.settings.lcdMode, size: 36)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Nv.\(p.level) • Evo: \(p.nextEvolutionRequirementText(pace: engine.settings.evolutionPace))")
                        .font(.system(size: 6.6, weight: .black, design: .monospaced))
                        .lineLimit(1)
                    Text("HP:\(p.maxHP) ATK:\(p.attack) DEF:\(p.defense) SPD:\(p.speed)")
                        .font(.system(size: 6.5, weight: .bold, design: .monospaced))
                        .lineLimit(1)
                    Text("\(proj.badgeSymbol)\(proj.title) • ❤️\(p.bondLevel) • \(p.personality.title)")
                        .font(.system(size: 6.4, weight: .medium, design: .monospaced))
                        .lineLimit(1)
                }.foregroundColor(inkPrimary)
            }

            Divider().overlay(inkPrimary.opacity(0.22))

            let cols = [GridItem(.flexible(), spacing: 3), GridItem(.flexible(), spacing: 3)]
            LazyVGrid(columns: cols, spacing: 3) {
                ForEach(0..<subActions.count, id: \.self) { idx in
                    let sel = engine.menuCursor == idx
                    Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                        Text((sel ? "▸" : " ") + subActions[idx])
                            .font(.system(size: 7.0, weight: .black, design: .monospaced))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 4).padding(.vertical, 3.5)
                            .foregroundColor(sel ? selectedRowFg : inkPrimary)
                            .background(RoundedRectangle(cornerRadius: 3).fill(sel ? selectedRowBg : inkPrimary.opacity(0.08)))
                    }.buttonStyle(.plain)
                }
            }

            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Abrir  C:Salir")
        }.padding(5).background(panelBackground)
    }

    private var skillsMenuView: some View {
        let p = engine.pet
        let nodes = SkillNode.allCases
        let visibleStart = max(0, min(engine.menuCursor - 1, nodes.count - 4))
        let slice = Array(nodes[visibleStart..<min(nodes.count, visibleStart + 4)])

        return VStack(alignment: .leading, spacing: 3) {
            menuHeader("HABILIDADES • \(p.skillPoints)SP / \(p.bits)B")
            ForEach(Array(slice.enumerated()), id: \.element.id) { offset, node in
                let realIdx = visibleStart + offset
                let selected = realIdx == engine.menuCursor
                let rank = p.skillRank(node)
                let bars = "■".repeated(rank) + "□".repeated(node.maxRank - rank)
                Button(action: { engine.menuCursor = realIdx; engine.pressButtonB() }) {
                    VStack(alignment: .leading, spacing: 0.5) {
                        HStack {
                            Text((selected ? "▸" : " ") + node.title).font(.system(size: 8.0, weight: .black, design: .monospaced))
                            Spacer()
                            Text(bars).font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        }
                        Text("  \(node.shortEffect)").font(.system(size: 6.4, weight: .medium, design: .monospaced)).opacity(0.85)
                    }
                    .padding(.horizontal, 4).padding(.vertical, 2.5)
                    .foregroundColor(selected ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 3.5).fill(selected ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            menuFooter("B:Mejorar (1SP o 45B)  C:Salir")
        }.padding(5).background(panelBackground)
    }

    private var fusionSelectView: some View {
        let partners = engine.compatibleFusionPartners
        return VStack(alignment: .leading, spacing: 3.5) {
            menuHeader("LABORATORIO DE FUSIÓN")
            if partners.isEmpty {
                Spacer()
                Text("Necesitas 2 mascotas de razas distintas (al menos Novato) en tus slots.")
                    .font(.system(size: 7.8, weight: .bold, design: .monospaced))
                    .foregroundColor(inkPrimary)
                    .multilineTextAlignment(.center)
                Text("Coste: 100B o 1 Cristal Fusión.")
                    .font(.system(size: 7.0, weight: .medium, design: .monospaced))
                    .foregroundColor(inkSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                Spacer()
            } else {
                ForEach(Array(partners.enumerated()), id: \.element.index) { idx, entry in
                    let sel = engine.menuCursor == idx
                    let unlocked = engine.discoveredDex.contains(entry.recipe.dexKey)
                    Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                        HStack {
                            Text((sel ? "▸ " : "  ") + "\(engine.pet.race.shortTag)+\(entry.pet.race.shortTag)")
                                .font(.system(size: 8.2, weight: .black, design: .monospaced))
                            Spacer()
                            Text(unlocked ? entry.recipe.name : "??? Oculta")
                                .font(.system(size: 7.8, weight: .bold, design: .monospaced))
                        }
                        .padding(.horizontal, 5).padding(.vertical, 4)
                        .foregroundColor(sel ? selectedRowFg : inkPrimary)
                        .background(RoundedRectangle(cornerRadius: 4).fill(sel ? selectedRowBg : Color.clear))
                    }.buttonStyle(.plain)
                }
                Text("Coste: \(engine.itemCount(.fusionCrystal) > 0 ? "1 Cristal (Gratis)" : "100 Bits")")
                    .font(.system(size: 6.8, weight: .bold, design: .monospaced))
                    .foregroundColor(inkSecondary)
                Spacer(minLength: 0)
            }
            menuFooter("A:Sig  B:¡Fusionar!  C:Salir")
        }.padding(5).background(panelBackground)
    }

    private var petSlotsView: some View {
        VStack(alignment: .leading, spacing: 3) {
            menuHeader("MIS MASCOTAS (\(engine.pets.count)/4)")
            ForEach(Array(engine.pets.enumerated()), id: \.element.id) { idx, petItem in
                let selected = engine.menuCursor == idx
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    HStack(spacing: 5) {
                        PixelSpriteView(sprite: SpriteLibrary.petSprite(for: petItem, frame: 0), palette: SpritePalette.palette(for: petItem), lcdMode: engine.settings.lcdMode)
                            .frame(width: 16, height: 16)
                        Text(petItem.displayName).font(.system(size: 8.0, weight: .black, design: .monospaced)).lineLimit(1)
                        Spacer()
                        Text("Nv\(petItem.level)\(idx == engine.activePetIndex ? " ★" : "")").font(.system(size: 7.4, weight: .bold, design: .monospaced))
                    }
                    .padding(.horizontal, 5).padding(.vertical, 3)
                    .foregroundColor(selected ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            if engine.pets.count < 4 {
                let idx = engine.pets.count
                let selected = engine.menuCursor == idx
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    Text((selected ? "▸ " : "  ") + "+ ADOPTAR NUEVO HUEVO")
                        .font(.system(size: 8.2, weight: .black, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 5).padding(.vertical, 3.5)
                        .foregroundColor(selected ? selectedRowFg : (isMono ? inkPrimary : .yellow))
                        .background(RoundedRectangle(cornerRadius: 4).fill(selected ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Elegir  C:Salir")
        }.padding(5).background(panelBackground)
    }

    // MARK: - 6. Shop (Items, Accessories, Room Themes)

    private var shopCategoryView: some View {
        let cats = [
            ("Objetos Combate/Evo", "Pociones, Cristales, Crono"),
            ("Accesorios Mascota", "Gafas, Corona, Pañuelo, Halo"),
            ("Fondos Habitación", "Dojo, Playa, Nave, Volcán")
        ]
        return VStack(alignment: .leading, spacing: 4) {
            menuHeader("TIENDA • \(engine.pet.bits)B")
            ForEach(0..<cats.count, id: \.self) { idx in
                let sel = engine.menuCursor == idx
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text((sel ? "▸ " : "  ") + cats[idx].0).font(.system(size: 8.8, weight: .black, design: .monospaced))
                        Text("  " + cats[idx].1).font(.system(size: 6.8, weight: .medium, design: .monospaced)).opacity(0.85)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading).padding(4.5)
                    .foregroundColor(sel ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 4).fill(sel ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Abrir  C:Salir")
        }.padding(5).background(panelBackground)
    }

    private func shopItemsView(category: Int) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            if category == 0 {
                let allItems = ShopItemType.allCases
                let start = max(0, min(engine.menuCursor - 1, allItems.count - 4))
                let end = min(allItems.count, start + 4)
                menuHeader("OBJETOS (\(engine.menuCursor + 1)/\(allItems.count)) • \(engine.pet.bits)B")
                ForEach(start..<end, id: \.self) { idx in
                    let item = allItems[idx]
                    let sel = engine.menuCursor == idx
                    Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                        VStack(alignment: .leading, spacing: 0.5) {
                            HStack {
                                Text((sel ? "▸" : " ") + "\(item.title) (x\(engine.itemCount(item)))").font(.system(size: 7.8, weight: .black, design: .monospaced)).lineLimit(1)
                                Spacer()
                                Text("\(item.cost)B").font(.system(size: 7.4, weight: .bold, design: .monospaced))
                            }
                            Text("  " + item.subtitle).font(.system(size: 6.2, weight: .medium, design: .monospaced)).opacity(0.85).lineLimit(1)
                        }
                        .padding(.horizontal, 4).padding(.vertical, 2.5)
                        .foregroundColor(sel ? selectedRowFg : inkPrimary)
                        .background(RoundedRectangle(cornerRadius: 3.5).fill(sel ? selectedRowBg : Color.clear))
                    }.buttonStyle(.plain)
                }
            } else if category == 1 {
                menuHeader("ACCESORIOS • \(engine.pet.bits)B")
                let all = PetAccessory.allCases
                let start = max(0, min(engine.menuCursor - 1, all.count - 4))
                let slice = Array(all[start..<min(all.count, start + 4)])
                ForEach(Array(slice.enumerated()), id: \.element.id) { off, acc in
                    let realIdx = start + off
                    let sel = engine.menuCursor == realIdx
                    let owned = engine.unlockedAccessories.contains(acc.rawValue)
                    let equipped = engine.pet.accessory == acc
                    Button(action: { engine.menuCursor = realIdx; engine.pressButtonB() }) {
                        HStack {
                            Text((sel ? "▸ " : "  ") + acc.title).font(.system(size: 8.2, weight: .black, design: .monospaced))
                            Spacer()
                            Text(equipped ? "★ ON" : (owned ? "Usar" : "\(acc.cost)B")).font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        }
                        .padding(.horizontal, 5).padding(.vertical, 4)
                        .foregroundColor(sel ? selectedRowFg : inkPrimary)
                        .background(RoundedRectangle(cornerRadius: 4).fill(sel ? selectedRowBg : Color.clear))
                    }.buttonStyle(.plain)
                }
            } else {
                menuHeader("FONDOS • \(engine.pet.bits)B")
                let all = RoomTheme.allCases
                let start = max(0, min(engine.menuCursor - 1, all.count - 4))
                let slice = Array(all[start..<min(all.count, start + 4)])
                ForEach(Array(slice.enumerated()), id: \.element.id) { off, room in
                    let realIdx = start + off
                    let sel = engine.menuCursor == realIdx
                    let owned = engine.unlockedRooms.contains(room.rawValue)
                    let active = engine.settings.activeRoom == room
                    Button(action: { engine.menuCursor = realIdx; engine.pressButtonB() }) {
                        HStack {
                            Text((sel ? "▸ " : "  ") + room.title).font(.system(size: 8.2, weight: .black, design: .monospaced))
                            Spacer()
                            Text(active ? "★ ON" : (owned ? "Usar" : "\(room.cost)B")).font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        }
                        .padding(.horizontal, 5).padding(.vertical, 4)
                        .foregroundColor(sel ? selectedRowFg : inkPrimary)
                        .background(RoundedRectangle(cornerRadius: 4).fill(sel ? selectedRowBg : Color.clear))
                    }.buttonStyle(.plain)
                }
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Comprar/Usar  C:Atrás")
        }.padding(5).background(panelBackground)
    }

    // MARK: - 7. Glossary Hub, Pages, Care Settings & Evolution Sequence

    private var glossaryHubView: some View {
        let doneCount = engine.dailyQuests.filter { $0.claimed }.count
        let unlockedMasks = SpecialMask.allCases.filter { engine.isMaskUnlocked($0) }.count
        let discBadge = engine.petNeedsScolding ? "¡REGAÑAR! 💢" : "\(Int(engine.pet.discipline))%"
        let items: [(String, String)] = [
            ("📢 Regañar / Disciplina", discBadge),
            ("Máscaras Especiales", "\(unlockedMasks)/11 🎨"),
            ("Misiones Diarias", "\(doneCount)/3 🔥\(engine.dailyStreak)"),
            ("Glosario y Trucos", "6 pág."),
            ("Guía + Tabla Fusiones", "Ventana"),
            ("Tienda de Bits", "\(engine.pet.bits)B"),
            ("Ajustes / Ritmo Evo", engine.settings.evolutionPace.shortName),
            ("Vista Reloj Retro", engine.currentTimeText.prefix(5).description)
        ]
        let start = max(0, min(engine.menuCursor - 2, items.count - 4))
        let slice = Array(items.enumerated())[start..<min(items.count, start + 4)]
        return VStack(alignment: .leading, spacing: 3) {
            menuHeader("GLOSARIO Y EXTRAS")
            ForEach(slice, id: \.offset) { idx, item in
                let sel = engine.menuCursor == idx
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    HStack {
                        Text((sel ? "▸ " : "  ") + item.0).font(.system(size: 7.8, weight: .black, design: .monospaced)).lineLimit(1)
                        Spacer()
                        Text(item.1).font(.system(size: 6.8, weight: .bold, design: .monospaced)).opacity(0.85)
                    }
                    .padding(.horizontal, 5).padding(.vertical, 3.5)
                    .foregroundColor(sel ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 4).fill(sel ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Abrir  C:Salir")
        }.padding(5).background(panelBackground)
    }

    private var masksMenuView: some View {
        let all = SpecialMask.allCases
        let total = all.count + 1
        let start = max(0, min(engine.menuCursor - 1, total - 4))
        let end = min(total, start + 4)

        return VStack(alignment: .leading, spacing: 3) {
            menuHeader("MÁSCARAS ESPECIALES (11)")
            ForEach(start..<end, id: \.self) { idx in
                let sel = engine.menuCursor == idx
                if idx < all.count {
                    let mask = all[idx]
                    let unlocked = engine.isMaskUnlocked(mask)
                    let active = engine.settings.activeSpecialMask == mask
                    Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                        HStack {
                            Text((sel ? "▸ " : "  ") + (unlocked ? mask.displayName : "🔒 \(mask.displayName)"))
                                .font(.system(size: 7.8, weight: .black, design: .monospaced))
                                .lineLimit(1)
                            Spacer()
                            Text(active ? "★" : (unlocked ? "OK" : "Logro"))
                                .font(.system(size: 7.0, weight: .bold, design: .monospaced))
                        }
                        .padding(.horizontal, 5).padding(.vertical, 3.5)
                        .foregroundColor(sel ? selectedRowFg : (unlocked ? inkPrimary : inkSecondary.opacity(0.6)))
                        .background(RoundedRectangle(cornerRadius: 4).fill(sel ? selectedRowBg : Color.clear))
                    }.buttonStyle(.plain)
                } else {
                    Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                        Text((sel ? "▸ " : "  ") + "Usar Carcasa Lisa")
                            .font(.system(size: 8.0, weight: .black, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 5).padding(.vertical, 3.5)
                            .foregroundColor(sel ? selectedRowFg : inkPrimary)
                            .background(RoundedRectangle(cornerRadius: 4).fill(sel ? selectedRowBg : Color.clear))
                    }.buttonStyle(.plain)
                }
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Equipar  C:Salir")
        }.padding(5).background(panelBackground)
    }

    private func glossaryPageView(index: Int) -> some View {
        let pages = GlossaryLibrary.pages
        let page = pages[index % pages.count]
        return VStack(alignment: .leading, spacing: 4) {
            menuHeader("\(page.title) (\(index + 1)/\(pages.count))")
            ForEach(page.lines, id: \.self) { line in
                Text(line).font(.system(size: 7.1, weight: .semibold, design: .monospaced)).foregroundColor(inkPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            menuFooter("A/B:Sig Pág   C:Volver")
        }.padding(6).background(panelBackground)
    }

    private var careSettingsView: some View {
        let options: [(String, String)] = [
            ("Disciplinar", "\(Int(engine.pet.discipline))%"),
            ("Ritmo Evolución", engine.settings.evolutionPace.shortName),
            ("Renombrar", engine.pet.displayName),
            ("Pantalla LCD", engine.settings.lcdMode.shortBadge),
            ("Formato", engine.settings.shellForm.displayName),
            ("Color Skin", engine.settings.shellSkin.displayName),
            ("Tamaño", engine.settings.displaySize.displayName),
            ("Sonido", engine.settings.soundEnabled ? "ON" : "OFF")
        ]
        let start = max(0, min(engine.menuCursor - 2, options.count - 4))
        let slice = Array(options.enumerated())[start..<min(options.count, start + 4)]
        return VStack(alignment: .leading, spacing: 3) {
            menuHeader("AJUSTES RETRO-GOTCHI")
            ForEach(slice, id: \.offset) { idx, item in
                let sel = engine.menuCursor == idx
                Button(action: { engine.menuCursor = idx; engine.pressButtonB() }) {
                    HStack {
                        Text((sel ? "▸ " : "  ") + item.0).font(.system(size: 8.0, weight: .black, design: .monospaced)).lineLimit(1)
                        Spacer()
                        Text(item.1).font(.system(size: 7.0, weight: .bold, design: .monospaced)).lineLimit(1)
                    }
                    .padding(.horizontal, 4).padding(.vertical, 3.5)
                    .foregroundColor(sel ? selectedRowFg : inkPrimary)
                    .background(RoundedRectangle(cornerRadius: 3.5).fill(sel ? selectedRowBg : Color.clear))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            menuFooter("A:Sig  B:Cambiar  C:Salir")
        }.padding(5).background(panelBackground)
    }

    private func evolutionSequenceView(from: EvolutionStage, to: EvolutionStage, newBranch: EvolutionBranch, fusionId: String?) -> some View {
        let p = engine.pet
        let showNew = engine.evoFlashToggle
        let sprite: PixelSprite
        let pal: SpritePalette
        let finalName: String

        if showNew, let f = FusionCatalog.recipe(byId: fusionId) {
            sprite = SpriteLibrary.fusionSprite(style: f.spriteStyle, frame: engine.animFrame)
            pal = SpritePalette.fusionPalette(for: f)
            finalName = f.name.uppercased()
        } else {
            let st = showNew ? to : from
            let br = showNew ? newBranch : p.branch
            sprite = SpriteLibrary.petSprite(race: p.race, stage: st, branch: br, frame: engine.animFrame)
            pal = SpritePalette.palette(for: p.race, branch: br, stage: st)
            finalName = FusionCatalog.recipe(byId: fusionId)?.name.uppercased() ?? p.race.speciesName(for: to, branch: newBranch).uppercased()
        }

        return VStack(spacing: 5) {
            Spacer()
            Text(fusionId != nil ? "★ ¡FUSIÓN DE TIPO! ★" : (to >= .champion ? "★ RAMA \(newBranch.title.uppercased()) ★" : "★ ¡EVOLUCIÓN! ★"))
                .font(.system(size: 9.2, weight: .black, design: .monospaced))
                .foregroundColor(isMono ? inkPrimary : .yellow)

            ZStack {
                if !isMono {
                    Circle().fill(p.race.accentColor.opacity(engine.evoFlashToggle ? 0.45 : 0.15))
                        .frame(width: 84, height: 84).blur(radius: 6)
                }
                PixelSpriteView(sprite: sprite, palette: pal, lcdMode: engine.settings.lcdMode, silhouetteOnly: engine.evoAnimTimer > 0.6 && engine.evoAnimTimer < 2.4 && engine.evoFlashToggle)
                    .frame(width: 64, height: 64)
            }

            Text(engine.evoAnimTimer > 2.2 ? finalName : "...")
                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                .foregroundColor(inkPrimary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(panelBackground)
    }

    // MARK: - Helpers

    private var selectedRowBg: Color { theme.highlightBg }
    private var selectedRowFg: Color { theme.highlightFg }

    private func menuHeader(_ title: String) -> some View {
        Text(title).font(.system(size: 8.0, weight: .black, design: .monospaced))
            .foregroundColor(isMono ? inkPrimary : .yellow)
            .frame(maxWidth: .infinity, alignment: .center).padding(.bottom, 1)
    }

    private func menuFooter(_ text: String) -> some View {
        Text(text).font(.system(size: 6.6, weight: .bold, design: .monospaced))
            .foregroundColor(inkSecondary).frame(maxWidth: .infinity, alignment: .center)
    }
}

private extension String {
    func repeated(_ count: Int) -> String {
        guard count > 0 else { return "" }
        return String(repeating: self, count: count)
    }
}
