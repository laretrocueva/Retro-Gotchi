import AppKit
import Foundation
import SwiftUI
import Combine

// MARK: - Battle, Expedition & Summary Runtime Models

struct BattleFighter {
    var name: String
    var race: PetRace
    var secondaryRace: PetRace? = nil
    var fusionId: String? = nil
    var stage: EvolutionStage
    var branch: EvolutionBranch
    var level: Int
    var maxHP: Int
    var hp: Int
    var atk: Int
    var def: Int
    var spd: Int
    var critBonus: Int = 0
    var specialMult: Double = 1.0
    var energy: Double = 30
    var isGuarding: Bool = false
    var isCharged: Bool = false
    var isBurned: Bool = false
    var isParalyzed: Bool = false
    var isPoisoned: Bool = false
    var sleepTurns: Int = 0
    var atkStage: Int = 0 // -2 .. +4
    var defStage: Int = 0 // -2 .. +4
    var towerMoves: [EquippedTowerMove] = []
    var hurtFlashTimer: Double = 0
    var lungeTimer: Double = 0
    var chargeGlowTimer: Double = 0

    var isAsleep: Bool { sleepTurns > 0 }
    var canSpecial: Bool { energy >= 100 }
    var hpRatio: Double { Double(max(0, hp)) / Double(max(1, maxHP)) }

    func hasPassive(_ r: PetRace) -> Bool {
        race == r || secondaryRace == r
    }

    var specialMoveLabel: String {
        if let f = FusionCatalog.recipe(byId: fusionId) {
            return f.specialMove
        }
        return race.specialMoveName(for: stage, branch: branch)
    }
}

struct TurnQueuedAction {
    let isP1: Bool
    let action: BattleAction
}

struct BattleProjectile: Identifiable {
    let id = UUID()
    var x: Double
    var fromP1: Bool
    var race: PetRace
    var isSpecial: Bool
    var isCounter: Bool
    var onImpactDamage: Int
    var isCrit: Bool
    var isEffective: Bool
    var speed: Double
}

struct FloatingCombatText: Identifiable {
    let id = UUID()
    var text: String
    var x: Double
    var y: Double
    var color: Color
    var age: Double = 0
    var maxAge: Double = 0.95
}

struct BattleResultSummary {
    let playerWon: Bool
    let opponentName: String
    let expGained: Int
    let bitsGained: Int
    let leveledUp: Bool
    let newLevel: Int
    let isLocal2P: Bool
    let winnerName: String
    let tournamentRoundCompleted: Int?
    let tournamentChampion: Bool
}

struct WalkResultSummary {
    let zone: WalkZone
    let duration: WalkDuration
    let expGained: Int
    let bitsGained: Int
    let bonusStatText: String
    let foundItemText: String?
}

struct FallingObject: Identifiable {
    let id = UUID()
    var x: Double
    var y: Double
    var speed: Double
    var isStar: Bool
}

// MARK: - Retro-Gotchi 3.0 Main Engine

@MainActor
final class GameEngine: ObservableObject {

    // Persistent State
    @Published var pets: [PetState] = []
    @Published var activePetIndex: Int = 0
    @Published var discoveredDex: Set<String> = []
    @Published var unlockedAchievements: Set<String> = []
    @Published var unlockedRooms: Set<String> = [RoomTheme.classicMeadow.rawValue]
    @Published var unlockedAccessories: Set<String> = [PetAccessory.none.rawValue]
    @Published var inventory: [String: Int] = [ShopItemType.hpPotion.rawValue: 1]
    @Published var foodStock: [String: Int] = [:]
    @Published var dailyQuestsDate: String = ""
    @Published var dailyQuests: [DailyQuest] = []
    @Published var dailyStreak: Int = 0
    @Published var lastCompletedStreakDate: String? = nil
    @Published var settings: AppSettings = AppSettings()

    // UI & Navigation
    @Published var screen: ScreenMode = .starterSelect
    @Published var selectedIcon: TamaIcon? = nil
    @Published var menuCursor: Int = 0
    @Published var bannerText: String = ""
    @Published var bannerTimer: Double = 0

    // Living Room, Weather, Slot Visits & Surprise Events
    @Published var animFrame: Int = 0
    @Published var petPosX: Double = 0.0
    @Published var petFacingRight: Bool = true
    @Published var visitingPetIndex: Int? = nil
    @Published var visitTimeLeft: Double = 0
    @Published var heartParticles: Int = 0
    @Published var heartTimer: Double = 0
    @Published var scoldFeedbackTimer: Double = 0
    @Published var scoldWasJustified: Bool = true
    @Published var cleanSweepProgress: Double = 0
    @Published var feedAnimProgress: Double = 0
    @Published var currentWeather: WeatherKind = .clear
    @Published var activeSurpriseEvent: SurpriseEventKind? = nil
    @Published var currentTimeText: String = ""
    @Published var currentDateText: String = ""
    @Published var customShellImage: NSImage? = nil
    @Published var charmSwingAngle: Double = 0.0

    // Pomodoro Companion (25:00)
    @Published var pomodoroRemaining: TimeInterval = 25 * 60
    @Published var pomodoroRunning: Bool = false

    // Expedition Result
    @Published var lastWalkResult: WalkResultSummary? = nil

    // Evolution animation
    @Published var evoAnimTimer: Double = 0
    @Published var evoFlashToggle: Bool = false

    // Mini-Games
    @Published var powerCursor: Double = 0.0
    @Published var powerDir: Double = 1.0
    @Published var powerRound: Int = 1
    @Published var powerScore: Int = 0
    @Published var powerLastResult: String = ""
    @Published var powerPauseTimer: Double = 0

    @Published var dodgePlayerX: Double = 0.5
    @Published var dodgeObjects: [FallingObject] = []
    @Published var dodgeTimeLeft: Double = 18.0
    @Published var dodgeScore: Int = 0
    @Published var dodgeLives: Int = 3
    @Published var dodgeSpawnTimer: Double = 0
    @Published var dodgeHitFlash: Double = 0

    @Published var guessRound: Int = 1
    @Published var guessWins: Int = 0
    @Published var guessPetFacing: Int = 0
    @Published var guessStatusText: String = "¡A=Izq  C=Der!"
    @Published var guessPauseTimer: Double = 0

    // Turn-Based 1v1 Battle & Tournament Runtime
    @Published var battleMode: BattleMode = .vsAI(difficulty: .rookie)
    @Published var p1Fighter: BattleFighter?
    @Published var p2Fighter: BattleFighter?
    @Published var turnPhase: TurnBattlePhase = .player1Select
    @Published var turnNumber: Int = 1
    @Published var battleActionCursor: Int = 0
    @Published var battleLogText: String = "¡Elige tu jugada!"
    @Published var projectiles: [BattleProjectile] = []
    @Published var combatTexts: [FloatingCombatText] = []
    @Published var screenShake: Double = 0
    @Published var battleResult: BattleResultSummary?
    @Published var p2SelectCursor: Int = 0
    private var pendingP1Action: BattleAction? = nil
    private var turnQueue: [TurnQueuedAction] = []
    private var turnStepTimer: Double = 0
    private var tournamentCarryHP: Int? = nil

    // Battle Tower (Endless Classic Handheld RPG Mode)
    @Published var towerFloor: Int = 1
    @Published var towerPlayer: BattleFighter? = nil
    @Published var towerEnemy: BattleFighter? = nil
    @Published var towerSubMenu: TowerSubMenu = .root
    @Published var towerCursor: Int = 0
    @Published var towerMessage: String = ""
    @Published var towerSessionExp: Int = 0
    @Published var towerSessionBits: Int = 0
    @Published var towerSessionFloors: Int = 0
    @Published var towerLastFloorSummary: String = ""
    @Published var towerLastHealNote: String = ""
    @Published var towerPlayerAttackAnim: Double = 0
    @Published var towerEnemyAttackAnim: Double = 0
    @Published var towerIsBeastChallenge: Bool = false
    @Published var pendingLearnMove: TowerMove? = nil
    private var towerHPBySlot: [Int: Int] = [:]
    private var towerStatusBySlot: [Int: (burned: Bool, paralyzed: Bool, poisoned: Bool)] = [:]
    private var towerPendingQueue: [(isPlayer: Bool, moveIndex: Int?, switchedName: String?)] = []
    private var towerEndOfTurnChecked: Bool = false
    private var towerStepTimer: Double = 0

    // Internal Timers
    private var dirtySecondsAccumulator: Double = 0
    private var neglectSecondsAccumulator: Double = 0
    private var weatherTimer: Double = 900
    private var surpriseEventTimer: Double = 240
    private var timer: Timer?
    private var tickAccumulator: Double = 0
    private var simAccumulator: Double = 0
    private var saveAccumulator: Double = 0
    private var moveTimer: Double = 1.8

    // AppDelegate Callbacks
    var onWindowSettingsChanged: (() -> Void)?
    var onOpenGlossaryWindow: (() -> Void)?
    var onOpenMasksWindow: (() -> Void)?
    var onRequestRenameDialog: (() -> Void)?
    var onSendNotification: ((String, String) -> Void)?

    var pet: PetState {
        get {
            guard pets.indices.contains(activePetIndex) else {
                return PetState.newEgg(race: .pyro)
            }
            return pets[activePetIndex]
        }
        set {
            guard pets.indices.contains(activePetIndex) else { return }
            pets[activePetIndex] = newValue
        }
    }

    init() {
        loadGame()
        loadCustomShellImageFromDisk()
        ChiptuneSoundEngine.shared.isEnabled = settings.soundEnabled
        updateClockStrings()
        startLoop()
    }

    // MARK: - Persistence

    private var saveURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("RetroGotchi", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("save.json")
    }

    private var customImageURL: URL {
        saveURL.deletingLastPathComponent().appendingPathComponent("custom_shell_image.png")
    }

    private func loadCustomShellImageFromDisk() {
        if settings.customShell.hasImportedImage, let img = NSImage(contentsOf: customImageURL) {
            self.customShellImage = img
        } else {
            self.customShellImage = nil
        }
    }

    func saveGame() {
        if pets.indices.contains(activePetIndex) {
            pets[activePetIndex].lastUpdatedAt = Date()
        }
        let payload = SaveFile(
            pets: pets,
            activePetIndex: activePetIndex,
            discoveredDex: Array(discoveredDex).sorted(),
            unlockedAchievements: Array(unlockedAchievements).sorted(),
            unlockedRooms: Array(unlockedRooms).sorted(),
            unlockedAccessories: Array(unlockedAccessories).sorted(),
            inventory: inventory,
            foodStock: foodStock,
            dailyQuestsDate: dailyQuestsDate,
            dailyQuests: dailyQuests,
            dailyStreak: dailyStreak,
            lastCompletedStreakDate: lastCompletedStreakDate,
            settings: settings
        )
        if let data = try? JSONEncoder().encode(payload) {
            try? data.write(to: saveURL, options: .atomic)
        }
    }

    func exportSaveData() -> Data? {
        saveGame()
        return try? Data(contentsOf: saveURL)
    }

    func importSaveData(_ data: Data) -> Bool {
        guard let decoded = try? JSONDecoder().decode(SaveFile.self, from: data), !decoded.pets.isEmpty else {
            return false
        }
        self.pets = decoded.pets
        self.activePetIndex = min(decoded.activePetIndex, decoded.pets.count - 1)
        self.discoveredDex = Set(decoded.discoveredDex)
        self.unlockedAchievements = Set(decoded.unlockedAchievements)
        self.unlockedRooms = Set(decoded.unlockedRooms).union([RoomTheme.classicMeadow.rawValue])
        self.unlockedAccessories = Set(decoded.unlockedAccessories).union([PetAccessory.none.rawValue])
        self.inventory = decoded.inventory
        self.foodStock = decoded.foodStock
        self.dailyQuestsDate = decoded.dailyQuestsDate
        self.dailyQuests = decoded.dailyQuests
        self.dailyStreak = decoded.dailyStreak
        self.lastCompletedStreakDate = decoded.lastCompletedStreakDate
        self.settings = decoded.settings
        ensureDailyQuestsForToday()
        ChiptuneSoundEngine.shared.isEnabled = settings.soundEnabled
        self.screen = .home
        saveGame()
        onWindowSettingsChanged?()
        showBanner("¡Copia restaurada (\(pets.count) mascotas)!", duration: 3.0)
        ChiptuneSoundEngine.shared.playVictory()
        return true
    }

    private func loadGame() {
        if let data = try? Data(contentsOf: saveURL),
           let decoded = try? JSONDecoder().decode(SaveFile.self, from: data),
           !decoded.pets.isEmpty {
            self.pets = decoded.pets
            self.activePetIndex = min(decoded.activePetIndex, decoded.pets.count - 1)
            self.discoveredDex = Set(decoded.discoveredDex)
            self.unlockedAchievements = Set(decoded.unlockedAchievements)
            self.unlockedRooms = Set(decoded.unlockedRooms).union([RoomTheme.classicMeadow.rawValue])
            self.unlockedAccessories = Set(decoded.unlockedAccessories).union([PetAccessory.none.rawValue])
            self.inventory = decoded.inventory
            self.foodStock = decoded.foodStock
            self.dailyQuestsDate = decoded.dailyQuestsDate
            self.dailyQuests = decoded.dailyQuests
            self.dailyStreak = decoded.dailyStreak
            self.lastCompletedStreakDate = decoded.lastCompletedStreakDate
            self.settings = decoded.settings
            ensureDailyQuestsForToday()
            applyOfflineElapsedTime()
            registerDex(for: pet)
            self.screen = .home
            checkCompletedWalkOnActivePet()
        } else {
            self.pets = []
            self.activePetIndex = 0
            self.discoveredDex = []
            self.unlockedAchievements = []
            self.unlockedRooms = [RoomTheme.classicMeadow.rawValue]
            self.unlockedAccessories = [PetAccessory.none.rawValue]
            self.inventory = [ShopItemType.hpPotion.rawValue: 1]
            self.foodStock = [:]
            self.settings = AppSettings()
            ensureDailyQuestsForToday()
            self.menuCursor = 0
            self.screen = .starterSelect
        }
    }

    // MARK: - Daily Quests, Bond & Memory Diary Helpers

    func todayDateString() -> String {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        return df.string(from: Date())
    }

    func ensureDailyQuestsForToday() {
        let today = todayDateString()
        if dailyQuestsDate != today || dailyQuests.isEmpty {
            dailyQuestsDate = today
            let picked = Array(DailyQuestKind.allCases.shuffled().prefix(3))
            dailyQuests = picked.map { DailyQuest(kind: $0, progress: 0, claimed: false) }
        }
    }

    func advanceDailyQuest(_ kind: DailyQuestKind, by amount: Int = 1) {
        ensureDailyQuestsForToday()
        var changed = false
        for i in dailyQuests.indices where dailyQuests[i].kind == kind && !dailyQuests[i].claimed {
            dailyQuests[i].progress = min(kind.targetCount, dailyQuests[i].progress + amount)
            changed = true
            if dailyQuests[i].isCompleted {
                dailyQuests[i].claimed = true
                if !pets.isEmpty {
                    var p = pet
                    p.bits += 40
                    p.bondXP = min(1000, p.bondXP + 30)
                    pet = p
                    let _ = grantExp(35, silent: true)
                    showBanner("✓ Misión: \(kind.title) (+40B +35XP)", duration: 3.0)
                    ChiptuneSoundEngine.shared.playHappy()
                }
            }
        }
        if changed {
            let allDone = !dailyQuests.isEmpty && dailyQuests.allSatisfy { $0.claimed }
            let today = todayDateString()
            if allDone && lastCompletedStreakDate != today {
                lastCompletedStreakDate = today
                dailyStreak += 1
                if !pets.isEmpty {
                    var p = pet
                    p.skillPoints += 1
                    pet = p
                    addItem(.hpPotion, count: 1)
                    recordMemory(icon: "🔥", text: "¡Completó las 3 misiones diarias! (Racha \(dailyStreak)d)")
                    showBanner("🔥 ¡RACHA \(dailyStreak) DÍAS! +1 SP +1 Poción", duration: 3.6)
                    ChiptuneSoundEngine.shared.playVictory()
                }
            }
            saveGame()
        }
    }

    func recordMemory(icon: String, text: String) {
        guard pets.indices.contains(activePetIndex) else { return }
        var p = pet
        p.memories.insert(MemoryEntry(date: Date(), icon: icon, text: text), at: 0)
        if p.memories.count > 40 {
            p.memories = Array(p.memories.prefix(40))
        }
        pet = p
    }

    func gainBond(_ amount: Int) {
        guard pets.indices.contains(activePetIndex) else { return }
        var p = pet
        let oldLvl = p.bondLevel
        p.bondXP = min(1000, p.bondXP + amount)
        pet = p
        if p.bondLevel > oldLvl {
            recordMemory(icon: "❤️", text: "¡Vínculo subió a Nivel \(p.bondLevel)!")
            showBanner("❤️ ¡Vínculo Nv.\(p.bondLevel) con \(p.displayName)!", duration: 2.8)
            ChiptuneSoundEngine.shared.playHappy()
        }
    }

    private func sendMacNotification(title: String, body: String) {
        guard settings.notificationsEnabled else { return }
        onSendNotification?(title, body)
    }

    private func registerDex(for p: PetState) {
        if p.stage != .egg {
            discoveredDex.insert(p.dexKey)
        }
    }

    func unlockAchievement(_ ach: AchievementID) {
        guard !unlockedAchievements.contains(ach.rawValue) else { return }
        unlockedAchievements.insert(ach.rawValue)
        if let mask = SpecialMask.maskUnlocked(by: ach) {
            recordMemory(icon: "🎨", text: "¡Desbloqueó la Máscara Especial: \(mask.displayName)!")
            showBanner("🎁 ¡Máscara: \(mask.displayName)!", duration: 3.8)
            sendMacNotification(
                title: "Retro-Gotchi • ¡Nueva Máscara Desbloqueada!",
                body: "Ganaste el logro '\(ach.title)' y desbloqueaste la carcasa \(mask.displayName)."
            )
        } else {
            showBanner("🏆 Logro: \(ach.title)!", duration: 3.2)
        }
        ChiptuneSoundEngine.shared.playVictory()
        onWindowSettingsChanged?()
        saveGame()
    }

    func isMaskUnlocked(_ mask: SpecialMask) -> Bool {
        guard let req = mask.requiredAchievement else { return true }
        return unlockedAchievements.contains(req.rawValue)
    }

    func selectSpecialMask(_ mask: SpecialMask?) {
        if let m = mask, !isMaskUnlocked(m) {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Bloqueada • \(m.requiredAchievement?.title ?? "")", duration: 2.2)
            return
        }
        settings.customShell.enabled = false
        settings.activeSpecialMask = mask
        ChiptuneSoundEngine.shared.playHappy()
        showBanner(mask != nil ? "Máscara: \(mask!.displayName)" : "Carcasa: \(settings.shellSkin.displayName)", duration: 2.0)
        onWindowSettingsChanged?()
        saveGame()
    }

    func isCharmUnlocked(_ charm: KeychainCharm) -> Bool {
        guard let req = charm.requiredAchievement else { return true }
        return unlockedAchievements.contains(req.rawValue)
    }

    func selectCharm(_ charm: KeychainCharm) {
        guard isCharmUnlocked(charm) else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Bloqueado • \(charm.unlockHint)", duration: 2.2)
            return
        }
        settings.activeCharm = charm
        if charm != .none { settings.showBeadedChain = true }
        ChiptuneSoundEngine.shared.playHappy()
        showBanner("Colgante: \(charm.displayName)", duration: 2.0)
        onWindowSettingsChanged?()
        saveGame()
    }

    func isPaperInsertUnlocked(_ insert: LCDPaperInsert) -> Bool {
        let totalWins = pets.reduce(0) { $0 + $1.wins }
        let totalWalks = pets.reduce(0) { $0 + $1.walksCompleted }
        let totalGames = pets.reduce(0) { $0 + $1.miniGamesPlayed }
        let maxLevel = pets.map { $0.level }.max() ?? 1
        let maxBond = pets.map { $0.bondLevel }.max() ?? 1
        let fusionsCount = FusionCatalog.allRecipes.filter { discoveredDex.contains($0.dexKey) }.count

        switch insert.rule {
        case .starter:                return true
        case .achievement(let a):     return unlockedAchievements.contains(a.rawValue)
        case .battlesWon(let n):      return totalWins >= n
        case .walksCompleted(let n):  return totalWalks >= n
        case .miniGamesPlayed(let n): return totalGames >= n
        case .maxLevelReached(let n): return maxLevel >= n
        case .dexDiscovered(let n):   return discoveredDex.count >= n
        case .dailyStreak(let n):     return dailyStreak >= n
        case .bondLevel(let n):       return maxBond >= n
        case .fusionsUnlocked(let n): return fusionsCount >= n
        case .petsOwned(let n):       return pets.count >= n
        }
    }

    func selectPaperInsert(_ id: Int) {
        let ins = LCDPaperCatalog.insert(byId: id)
        guard isPaperInsertUnlocked(ins) else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Bloqueada • \(ins.rule.hintText)", duration: 2.2)
            return
        }
        settings.activePaperInsertId = id
        settings.showRetroLCDPaper = true
        ChiptuneSoundEngine.shared.playButtonB()
        showBanner("Cartulina: \(ins.name)", duration: 2.0)
        onWindowSettingsChanged?()
        saveGame()
    }

    func applyCustomShell(_ design: CustomShellDesign) {
        var updated = design
        updated.enabled = true
        updated.hasImportedImage = (customShellImage != nil)
        settings.customShell = updated
        ChiptuneSoundEngine.shared.playVictory()
        showBanner("¡Carcasa Personalizada aplicada!", duration: 2.4)
        onWindowSettingsChanged?()
        saveGame()
    }

    func importCustomShellImage(from sourceURL: URL) -> Bool {
        guard let img = NSImage(contentsOf: sourceURL),
              let tiff = img.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let pngData = rep.representation(using: .png, properties: [:]) else {
            return false
        }
        do {
            try pngData.write(to: customImageURL, options: .atomic)
            self.customShellImage = NSImage(data: pngData)
            settings.customShell.hasImportedImage = true
            settings.customShell.enabled = true
            ChiptuneSoundEngine.shared.playVictory()
            showBanner("¡Imagen PNG aplicada a tu carcasa!", duration: 2.6)
            onWindowSettingsChanged?()
            saveGame()
            return true
        } catch {
            return false
        }
    }

    func clearCustomShellImage() {
        try? FileManager.default.removeItem(at: customImageURL)
        customShellImage = nil
        settings.customShell.hasImportedImage = false
        saveGame()
    }

    func toggleBeadedChain() {
        settings.showBeadedChain.toggle()
        onWindowSettingsChanged?()
        saveGame()
    }

    func toggleRetroLCDPaper() {
        settings.showRetroLCDPaper.toggle()
        onWindowSettingsChanged?()
        saveGame()
    }

    func openMasksMenuInLCD() {
        menuCursor = 0
        screen = .masksMenu
        selectedIcon = nil
    }

    private func applyOfflineElapsedTime() {
        let now = Date()
        for i in pets.indices {
            let realElapsedMinutes = max(0.0, now.timeIntervalSince(pets[i].lastUpdatedAt) / 60.0)
            guard realElapsedMinutes >= 1.0, pets[i].stage != .egg else {
                pets[i].lastUpdatedAt = now
                continue
            }
            // Real age advances fully offline (so 6h / 24h evolutions progress naturally across days!)
            pets[i].ageMinutes += realElapsedMinutes

            // Gentle capped needs decay while app is closed
            let cappedNeedsMin = min(240.0, realElapsedMinutes)
            if pets[i].isSleeping {
                pets[i].energy = min(100, pets[i].energy + cappedNeedsMin * 0.75)
                pets[i].hunger = max(22, pets[i].hunger - cappedNeedsMin * 0.03)
            } else if pets[i].activeWalk == nil {
                pets[i].hunger = max(20, pets[i].hunger - cappedNeedsMin * 0.08)
                pets[i].happiness = max(24, pets[i].happiness - cappedNeedsMin * 0.06)
                pets[i].energy = max(22, pets[i].energy - cappedNeedsMin * 0.05)
                if realElapsedMinutes > 60 && pets[i].poopCount < 2 {
                    pets[i].poopCount += 1
                }
            }
            pets[i].lastUpdatedAt = now
        }
    }

    // MARK: - Main 30 FPS Loop

    private func startLoop() {
        let dt = 1.0 / 30.0
        timer = Timer.scheduledTimer(withTimeInterval: dt, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick(dt: dt)
            }
        }
    }

    private func tick(dt: Double) {
        tickAccumulator += dt
        if tickAccumulator >= 0.44 {
            tickAccumulator = 0
            animFrame = (animFrame + 1) % 2
        }

        if bannerTimer > 0 {
            bannerTimer = max(0, bannerTimer - dt)
            if bannerTimer == 0 { bannerText = "" }
        }

        if heartTimer > 0 {
            heartTimer = max(0, heartTimer - dt)
            if heartTimer == 0 { heartParticles = 0 }
        }

        if scoldFeedbackTimer > 0 {
            scoldFeedbackTimer = max(0, scoldFeedbackTimer - dt)
        }

        if cleanSweepProgress > 0 {
            cleanSweepProgress += dt * 1.4
            if cleanSweepProgress >= 1.0 { cleanSweepProgress = 0 }
        }

        simAccumulator += dt
        if simAccumulator >= 1.0 {
            simAccumulator = 0
            updateClockStrings()
            ensureDailyQuestsForToday()
            if visitTimeLeft > 0 {
                visitTimeLeft = max(0, visitTimeLeft - 1.0)
                if visitTimeLeft == 0 {
                    visitingPetIndex = nil
                    showBanner("¡Tu amigo regresó a su slot!", duration: 2.0)
                }
            }
            if !pets.isEmpty {
                stepPetSimulation(seconds: 1.0)
                stepWeatherAndEvents(seconds: 1.0)
                stepPomodoro(seconds: 1.0)
                checkCompletedWalkOnActivePet()
            }
        }

        saveAccumulator += dt
        if saveAccumulator >= 20.0 {
            saveAccumulator = 0
            if !pets.isEmpty { saveGame() }
        }

        switch screen {
        case .home, .clockMode:
            updateHomeMovement(dt: dt)
        case .feedingAnimation:
            feedAnimProgress += dt * 0.85
            if feedAnimProgress >= 1.0 {
                feedAnimProgress = 0
                screen = .home
                checkEvolutionTrigger()
            }
        case .miniGamePower:
            updateMiniGamePower(dt: dt)
        case .miniGameDodge:
            updateMiniGameDodge(dt: dt)
        case .miniGameGuess:
            updateMiniGameGuess(dt: dt)
        case .battleActive:
            updateBattle(dt: dt)
        case .battleTowerActive:
            updateBattleTower(dt: dt)
        case .evolutionSequence(let fromStage, let toStage, let newBranch, let fusionId):
            updateEvolutionSequence(dt: dt, from: fromStage, to: toStage, newBranch: newBranch, fusionId: fusionId)
        default:
            break
        }
    }

    private func updateClockStrings() {
        let now = Date()
        let tf = DateFormatter()
        tf.dateFormat = "HH:mm:ss"
        currentTimeText = tf.string(from: now)

        let df = DateFormatter()
        df.locale = Locale(identifier: "es_ES")
        df.dateFormat = "EEE d MMM"
        currentDateText = df.string(from: now).uppercased()
    }

    private func updateHomeMovement(dt: Double) {
        guard !pets.isEmpty, pet.stage != .egg, !pet.isSleeping, pet.activeWalk == nil else {
            petPosX = 0
            return
        }
        moveTimer -= dt
        if moveTimer <= 0 {
            moveTimer = Double.random(in: 1.4...3.0)
            let step = Double.random(in: -0.24...0.24)
            let target = min(0.56, max(-0.56, petPosX + step))
            petFacingRight = target >= petPosX
            petPosX = target
        }
    }

    private func stepWeatherAndEvents(seconds: Double) {
        weatherTimer -= seconds
        if weatherTimer <= 0 {
            weatherTimer = Double.random(in: 720...1400)
            let hour = Calendar.current.component(.hour, from: Date())
            if hour >= 20 || hour < 6 {
                currentWeather = [.clear, .clear, .meteorShower, .rain, .snow].randomElement() ?? .clear
            } else {
                currentWeather = [.clear, .clear, .clear, .rain, .snow].randomElement() ?? .clear
            }
        }

        // Occasional delightful surprise event when awake at home
        if screen == .home && pet.stage != .egg && !pet.isSleeping && pet.activeWalk == nil && activeSurpriseEvent == nil {
            surpriseEventTimer -= seconds
            if surpriseEventTimer <= 0 {
                surpriseEventTimer = Double.random(in: 300...540)
                activeSurpriseEvent = [.bitChest, .expStar, .freeFruit, .wanderingRival].randomElement()
                showBanner("¡Evento sorpresa! Pulsa B", duration: 3.0)
                ChiptuneSoundEngine.shared.playHappy()
            }
        }
    }

    private func stepPomodoro(seconds: Double) {
        guard pomodoroRunning else { return }
        pomodoroRemaining = max(0, pomodoroRemaining - seconds)
        if pomodoroRemaining <= 0 {
            pomodoroRunning = false
            pomodoroRemaining = 25 * 60
            var p = pet
            let expGain = Int(65.0 * p.expAndBitsMultiplier)
            let bitsGain = Int(60.0 * p.expAndBitsMultiplier)
            p.bits += bitsGain
            p.discipline = min(100, p.discipline + 15)
            p.happiness = min(100, p.happiness + 18)
            pet = p
            let _ = grantExp(expGain, silent: true)
            gainBond(45)
            recordMemory(icon: "📚", text: "Estudió contigo 25 min en Pomodoro (+65XP)")
            advanceDailyQuest(.focusPomodoro)
            unlockAchievement(.pomodoroHero)
            sendMacNotification(title: "Retro-Gotchi • ¡Pomodoro Completado!", body: "\(p.displayName) ganó +\(expGain) EXP y +\(bitsGain) Bits contigo.")
            showBanner("¡Pomodoro listo! +\(expGain)XP +\(bitsGain)B", duration: 4.0)
            ChiptuneSoundEngine.shared.playVictory()
            if screen == .pomodoroMode { screen = .home }
            saveGame()
            checkEvolutionTrigger()
        }
    }

    private func stepPetSimulation(seconds: Double) {
        guard pets.indices.contains(activePetIndex) else { return }
        var p = pet

        if p.stage == .egg {
            p.eggHatchProgress += seconds * 6.0
            if p.eggHatchProgress >= 100 {
                p.stage = .baby
                p.eggHatchProgress = 100
                pet = p
                registerDex(for: p)
                recordMemory(icon: "🥚", text: "¡Nació \(p.speciesName) (\(p.race.displayName))!")
                unlockAchievement(.firstHatch)
                ChiptuneSoundEngine.shared.playEvolution()
                showBanner("¡Nació \(p.speciesName)!", duration: 3.5)
                saveGame()
            } else {
                pet = p
            }
            return
        }

        p.ageMinutes += seconds / 60.0

        // While out on a Walk Expedition or studying Pomodoro, needs pause gracefully
        if p.activeWalk != nil || pomodoroRunning {
            pet = p
            return
        }

        if p.isSleeping {
            p.energy = min(100, p.energy + 0.50 * seconds)
            p.hunger = max(0, p.hunger - 0.004 * seconds)
            if p.energy >= 100 {
                p.isSleeping = false
                showBanner("¡\(p.displayName) despertó!", duration: 2.5)
                ChiptuneSoundEngine.shared.playHappy()
            }
        } else {
            p.hunger = max(0, p.hunger - 0.013 * seconds)
            p.happiness = max(0, p.happiness - 0.010 * seconds)
            p.energy = max(0, p.energy - 0.008 * seconds)

            p.secondsUntilNextPoop -= seconds
            if p.secondsUntilNextPoop <= 0 {
                p.secondsUntilNextPoop = Double.random(in: 840...1320)
                if p.poopCount < 3 {
                    p.poopCount += 1
                    showBanner("¡Hora de limpiar!", duration: 2.4)
                }
            }

            if p.poopCount >= 3 && !p.isSick {
                dirtySecondsAccumulator += seconds
                if dirtySecondsAccumulator >= 240 {
                    dirtySecondsAccumulator = 0
                    p.isSick = true
                    p.careMistakes += 1
                    showBanner("¡Se enfermó! Cúralo", duration: 3.0)
                    ChiptuneSoundEngine.shared.playError()
                }
            } else {
                dirtySecondsAccumulator = 0
            }

            if p.hunger < 10 || p.happiness < 10 || p.isSick {
                neglectSecondsAccumulator += seconds
                if neglectSecondsAccumulator >= 360 {
                    neglectSecondsAccumulator = 0
                    p.careMistakes += 1
                }
            } else {
                neglectSecondsAccumulator = 0
            }

            if p.hunger < 25 || p.happiness < 25 || p.isSick || p.poopCount >= 2 {
                p.wantsAttention = true
            } else if Int.random(in: 0..<600) == 0 {
                p.wantsAttention = true
            }
        }

        pet = p

        // Check if age threshold just completed an evolution!
        if screen == .home && p.canEvolve(pace: settings.evolutionPace) {
            checkEvolutionTrigger()
        }
    }

    func showBanner(_ text: String, duration: Double = 2.4) {
        bannerText = text
        bannerTimer = duration
    }

    // MARK: - Subtle Home Screen Care Hint (Clear, Non-Intrusive Explanation of Alerts)

    struct SubtlePetHint {
        let message: String
        let extraCount: Int
        let targetIcon: TamaIcon?
        let isUrgent: Bool
    }

    var petNeedsScolding: Bool {
        guard !pets.isEmpty else { return false }
        let p = pet
        return p.stage != .egg && !p.isSleeping && p.wantsAttention &&
               p.hunger >= 30 && p.happiness >= 30 && !p.isSick && p.poopCount == 0
    }

    /// Returns the single clearest subtle status message explaining what the pet needs right now.
    var activeSubtleHint: SubtlePetHint? {
        guard !pets.isEmpty else { return nil }
        let p = pet

        if p.stage == .egg {
            return SubtlePetHint(message: "🥚 Pulsa B para ayudar a nacer", extraCount: 0, targetIcon: nil, isUrgent: false)
        }
        if let walk = p.activeWalk {
            if walk.isCompleted {
                return SubtlePetHint(message: "🎁 ¡Paseo listo! Pulsa B para cobrar", extraCount: 0, targetIcon: nil, isUrgent: true)
            }
            return nil
        }

        var alerts: [(msg: String, icon: TamaIcon?, urgent: Bool)] = []
        if p.isSick {
            alerts.append(("🤒 Enfermo • Revisa Botiquín (Curar)", .heal, true))
        }
        if p.poopCount > 0 {
            let plural = p.poopCount > 1 ? "\(p.poopCount) cacas" : "caca"
            alerts.append(("✨ Hay \(plural) • Pulsa Limpiar", .clean, true))
        }
        if p.hunger < 28 {
            alerts.append(("🍖 Tiene hambre • Revisa Comida", .feed, true))
        }
        if p.energy < 22 && !p.isSleeping {
            alerts.append(("😴 Cansado • Apaga la Luz (Dormir)", .light, true))
        }
        if p.happiness < 28 && !p.isSleeping {
            alerts.append(("🎮 Aburrido • Juega o acaricia (B)", .games, false))
        }
        if petNeedsScolding {
            alerts.append(("📢 ¡Travesura! Pulsa aquí para Regañar", .glossary, true))
        } else if p.wantsAttention && !p.isSleeping {
            alerts.append(("📢 Llama tu atención • Revisa sus barras", nil, false))
        }
        if activeSurpriseEvent != nil && !p.isSleeping {
            alerts.append(("⭐ Evento sorpresa • Pulsa B para abrir", nil, false))
        }
        if p.skillPoints > 0 {
            alerts.append(("⬆ \(p.skillPoints) SP libre • Revisa Estado → Skills", .status, false))
        }

        guard let first = alerts.first else { return nil }
        return SubtlePetHint(message: first.msg, extraCount: max(0, alerts.count - 1), targetIcon: first.icon, isUrgent: first.urgent)
    }

    func iconAlertReason(for icon: TamaIcon) -> String? {
        guard !pets.isEmpty else { return nil }
        let p = pet
        switch icon {
        case .feed:     return (p.stage != .egg && p.hunger < 28) ? "Tiene hambre" : nil
        case .light:    return (p.stage != .egg && p.energy < 22 && !p.isSleeping) ? "Tiene sueño / poca energía" : nil
        case .games:    return (p.stage != .egg && p.happiness < 28 && !p.isSleeping) ? "Está aburrido" : nil
        case .heal:     return p.isSick ? "¡Está enfermo! Necesita medicina" : nil
        case .clean:    return p.poopCount > 0 ? "Hay \(p.poopCount) caca\(p.poopCount > 1 ? "s" : "") por limpiar" : nil
        case .status:   return p.skillPoints > 0 ? "Tienes \(p.skillPoints) SP para mejorar habilidades" : nil
        case .glossary: return petNeedsScolding ? "¡Hace travesura! Regáñale en Disciplina" : (p.wantsAttention ? "Llama tu atención" : nil)
        default:        return nil
        }
    }

    func handleSubtleHintTap() {
        guard let hint = activeSubtleHint else { return }
        if let icon = hint.targetIcon {
            if icon == .glossary && petNeedsScolding {
                disciplineAction()
            } else if icon == .status && pet.skillPoints > 0 {
                ChiptuneSoundEngine.shared.playButtonB()
                menuCursor = 0
                screen = .skillsMenu
                selectedIcon = nil
            } else {
                ChiptuneSoundEngine.shared.playButtonB()
                activateIcon(icon)
            }
        } else {
            pressButtonB()
        }
    }

    // MARK: - Walk Expeditions (1h / 2h / 3h across 4 Biomes)

    func startWalk(zone: WalkZone, duration: WalkDuration) {
        guard pet.stage != .egg, !pet.isSleeping, !pet.isSick else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("No puede salir de paseo ahora", duration: 2.0)
            return
        }
        let now = Date()
        var p = pet
        p.activeWalk = ActiveWalk(
            zone: zone,
            duration: duration,
            startedAt: now,
            endsAt: now.addingTimeInterval(duration.seconds)
        )
        pet = p
        screen = .home
        selectedIcon = nil
        ChiptuneSoundEngine.shared.playHappy()
        showBanner("¡Paseo \(duration.title) a \(zone.title)!", duration: 3.0)
        saveGame()
    }

    func cancelOrCollectWalk() {
        guard let walk = pet.activeWalk else { return }
        if walk.isCompleted {
            completeWalk(walk, progressFraction: 1.0)
        } else if walk.progress >= 0.15 {
            completeWalk(walk, progressFraction: walk.progress)
        } else {
            var p = pet
            p.activeWalk = nil
            pet = p
            ChiptuneSoundEngine.shared.playButtonC()
            showBanner("Paseo cancelado (regresó pronto)", duration: 2.0)
            saveGame()
        }
    }

    private func checkCompletedWalkOnActivePet() {
        guard !pets.isEmpty, let walk = pet.activeWalk, walk.isCompleted else { return }
        completeWalk(walk, progressFraction: 1.0)
    }

    private func completeWalk(_ walk: ActiveWalk, progressFraction: Double) {
        var p = pet
        p.activeWalk = nil
        let mult = walk.duration.rewardMultiplier * progressFraction * p.expAndBitsMultiplier

        var expGain = max(12, Int(55.0 * mult))
        var bitsGain = max(10, Int(48.0 * mult))
        var statText = "+1 Feliz"
        var foundItem: String? = nil

        switch walk.zone {
        case .forest:
            expGain = Int(Double(expGain) * 1.15)
            p.bonusHP += max(1, Int(2.0 * progressFraction))
            statText = "+\(max(1, Int(2.0 * progressFraction))) HP"
            if progressFraction >= 0.7 {
                addItem(.hpPotion, count: 1)
                foundItem = "+1 Poción HP"
            }
        case .meadow:
            bitsGain = Int(Double(bitsGain) * 1.35)
            p.bonusSPD += max(1, Int(1.5 * progressFraction))
            p.happiness = min(100, p.happiness + 25)
            statText = "+\(max(1, Int(1.5 * progressFraction))) SPD"
            if progressFraction >= 0.7 {
                addItem(.energyCell, count: 1)
                foundItem = "+1 Batería EN"
            }
        case .mountain:
            expGain = Int(Double(expGain) * 1.35)
            p.bonusATK += max(1, Int(2.0 * progressFraction))
            p.energy = max(15, p.energy - 12)
            statText = "+\(max(1, Int(2.0 * progressFraction))) ATK"
            if walk.duration.rawValue >= 2 && progressFraction >= 0.8 {
                addItem(.hpPotion, count: 1)
                foundItem = "+1 Poción HP"
            }
        case .underground:
            expGain = Int(Double(expGain) * 1.25)
            bitsGain = Int(Double(bitsGain) * 1.20)
            p.bonusDEF += max(1, Int(2.0 * progressFraction))
            statText = "+\(max(1, Int(2.0 * progressFraction))) DEF"
            if progressFraction >= 0.85 {
                if walk.duration == .threeHours {
                    addItem(.fusionCrystal, count: 1)
                    foundItem = "+1 Cristal Fusión"
                } else {
                    addItem(.chronoCore, count: 1)
                    foundItem = "+1 Núcleo Crono"
                }
            }
        }

        if progressFraction >= 0.99 {
            p.walksCompleted += 1
        }
        p.bits += bitsGain
        pet = p
        let _ = grantExp(expGain, silent: true)
        gainBond(progressFraction >= 0.99 ? 40 : 15)

        if progressFraction >= 0.99 {
            recordMemory(icon: "🧭", text: "Paseo de \(walk.duration.title) en \(walk.zone.title) (+\(expGain)XP)")
            advanceDailyQuest(.completeWalk)
            unlockAchievement(.walker)
            sendMacNotification(
                title: "Retro-Gotchi • ¡Regresó del Paseo!",
                body: "\(pet.displayName) volvió de \(walk.zone.title) con +\(expGain) EXP y +\(bitsGain) Bits."
            )
        }

        lastWalkResult = WalkResultSummary(
            zone: walk.zone,
            duration: walk.duration,
            expGained: expGain,
            bitsGained: bitsGain,
            bonusStatText: statText,
            foundItemText: foundItem
        )
        ChiptuneSoundEngine.shared.playVictory()
        screen = .walkResult
        saveGame()
    }

    // MARK: - Skill Tree, Shop, Inventory, Fusion & Legacy Rebirth

    func itemCount(_ item: ShopItemType) -> Int {
        inventory[item.rawValue] ?? 0
    }

    func addItem(_ item: ShopItemType, count: Int) {
        inventory[item.rawValue] = (inventory[item.rawValue] ?? 0) + count
    }

    func upgradeSkill(_ node: SkillNode) {
        var p = pet
        let current = p.skillRank(node)
        guard current < node.maxRank else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("\(node.title) ya está al MÁX!", duration: 1.8)
            return
        }

        if p.skillPoints > 0 {
            p.skillPoints -= 1
            p.skills[node.rawValue] = current + 1
            pet = p
            ChiptuneSoundEngine.shared.playLevelUp()
            showBanner("¡\(node.title) Rango \(current + 1)/5!", duration: 2.0)
        } else if p.bits >= node.bitCostPerRank {
            p.bits -= node.bitCostPerRank
            p.skills[node.rawValue] = current + 1
            pet = p
            ChiptuneSoundEngine.shared.playLevelUp()
            showBanner("¡\(node.title) Rango \(current + 1)/5 (-\(node.bitCostPerRank)B)!", duration: 2.0)
        } else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Necesitas 1 SP o \(node.bitCostPerRank)B", duration: 1.8)
            return
        }

        if (current + 1) >= node.maxRank {
            unlockAchievement(.skillMaster)
        }
        saveGame()
    }

    func buyShopItem(_ item: ShopItemType) {
        var p = pet
        guard p.bits >= item.cost else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Faltan Bits (\(item.cost)B)", duration: 1.8)
            return
        }
        p.bits -= item.cost
        pet = p
        addItem(item, count: 1)
        ChiptuneSoundEngine.shared.playHappy()
        showBanner("¡Comprado \(item.title)!", duration: 2.0)
        saveGame()
    }

    func buyOrEquipAccessory(_ acc: PetAccessory) {
        if unlockedAccessories.contains(acc.rawValue) {
            var p = pet
            p.accessory = acc
            pet = p
            ChiptuneSoundEngine.shared.playButtonB()
            showBanner("Equipado: \(acc.title)", duration: 1.8)
            saveGame()
            return
        }
        var p = pet
        guard p.bits >= acc.cost else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Faltan Bits (\(acc.cost)B)", duration: 1.8)
            return
        }
        p.bits -= acc.cost
        p.accessory = acc
        pet = p
        unlockedAccessories.insert(acc.rawValue)
        ChiptuneSoundEngine.shared.playVictory()
        showBanner("¡Equipado \(acc.title)!", duration: 2.2)
        saveGame()
    }

    func buyOrEquipRoom(_ room: RoomTheme) {
        if unlockedRooms.contains(room.rawValue) {
            settings.activeRoom = room
            ChiptuneSoundEngine.shared.playButtonB()
            showBanner("Fondo: \(room.title)", duration: 1.8)
            saveGame()
            return
        }
        var p = pet
        guard p.bits >= room.cost else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Faltan Bits (\(room.cost)B)", duration: 1.8)
            return
        }
        p.bits -= room.cost
        pet = p
        unlockedRooms.insert(room.rawValue)
        settings.activeRoom = room
        ChiptuneSoundEngine.shared.playVictory()
        showBanner("¡Desbloqueado \(room.title)!", duration: 2.2)
        saveGame()
    }

    func useChronoCore() {
        guard itemCount(.chronoCore) > 0 else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Compra Núcleo Crono en Tienda", duration: 2.0)
            return
        }
        let today = todayDateString()
        if pet.lastChronoCoreDay == today {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Máximo 1 Núcleo Crono al día", duration: 2.2)
            return
        }
        addItem(.chronoCore, count: -1)
        var p = pet
        p.ageMinutes += 360 // +6 hours
        p.lastChronoCoreDay = today
        pet = p
        ChiptuneSoundEngine.shared.playLevelUp()
        showBanner("¡Núcleo Crono: +6h de edad!", duration: 2.4)
        saveGame()
        checkEvolutionTrigger()
    }

    // MARK: - Slot Friends: Visits & Friendly Sparring

    var otherSlotPets: [(index: Int, pet: PetState)] {
        pets.enumerated().compactMap { idx, item in
            guard idx != activePetIndex && item.stage != .egg else { return nil }
            return (idx, item)
        }
    }

    func startSlotVisit(partnerIndex: Int) {
        guard pets.indices.contains(partnerIndex), partnerIndex != activePetIndex else { return }
        let friend = pets[partnerIndex]
        visitingPetIndex = partnerIndex
        visitTimeLeft = 60.0
        var p = pet
        p.happiness = min(100, p.happiness + 16)
        pet = p
        pets[partnerIndex].happiness = min(100, pets[partnerIndex].happiness + 16)
        pets[partnerIndex].bondXP = min(1000, pets[partnerIndex].bondXP + 20)
        gainBond(25)
        recordMemory(icon: "🤝", text: "Recibió la visita de \(friend.displayName) en su habitación")
        heartParticles = 4
        heartTimer = 2.0
        screen = .home
        selectedIcon = nil
        ChiptuneSoundEngine.shared.playHappy()
        showBanner("¡\(friend.displayName) vino de visita!", duration: 2.8)
        saveGame()
    }

    func startBattleVSMySlot(slotIndex: Int) {
        guard pets.indices.contains(slotIndex), slotIndex != activePetIndex else { return }
        ChiptuneSoundEngine.shared.playSpecial()
        tournamentCarryHP = nil
        battleMode = .vsMySlot(slotIndex: slotIndex)
        let f1 = makeFighter(from: pet)
        let f2 = makeFighter(from: pets[slotIndex])
        setupTurnBattle(f1: f1, f2: f2)
        battleLogText = "AMISTOSO: \(f1.name) vs \(f2.name)"
    }

    var compatibleFusionPartners: [(index: Int, pet: PetState, recipe: FusionRecipe)] {
        guard !pets.isEmpty, pet.stage >= .rookie, !pet.isFused else { return [] }
        var list: [(Int, PetState, FusionRecipe)] = []
        for (i, other) in pets.enumerated() where i != activePetIndex && other.stage >= .rookie && other.race != pet.race {
            if let recipe = FusionCatalog.recipe(for: pet.race, and: other.race) {
                list.append((i, other, recipe))
            }
        }
        return list
    }

    func performFusion(partnerIndex: Int) {
        guard pets.indices.contains(partnerIndex), partnerIndex != activePetIndex else { return }
        let partner = pets[partnerIndex]
        guard let recipe = FusionCatalog.recipe(for: pet.race, and: partner.race) else { return }

        let hasCrystal = itemCount(.fusionCrystal) > 0
        let fusionCost = hasCrystal ? 0 : 100
        guard pet.bits >= fusionCost else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Necesitas 100B o 1 Cristal Fusión", duration: 2.2)
            return
        }

        if hasCrystal {
            addItem(.fusionCrystal, count: -1)
        } else {
            var p = pet
            p.bits -= fusionCost
            pet = p
        }

        // Launch dramatic Fusion Evolution sequence!
        let fromStage = pet.stage
        var p = pet
        p.secondaryFusionRace = partner.race
        pet = p
        evoAnimTimer = 0
        evoFlashToggle = false
        screen = .evolutionSequence(from: fromStage, to: .mega, newBranch: p.branch, fusionId: recipe.id)
        ChiptuneSoundEngine.shared.playEvolution()
    }

    func performLegacyRebirth(newRace: PetRace) {
        guard pet.canLegacyRebirth else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Requiere Mega Nv.15 o Trofeo Copa", duration: 2.2)
            return
        }
        let nextGen = pet.generation + 1
        let carriedBits = pet.bits + 80
        var egg = PetState.newEgg(race: newRace, generation: nextGen)
        egg.bits = carriedBits
        pets[activePetIndex] = egg
        unlockAchievement(.goldenRebirth)
        screen = .home
        selectedIcon = nil
        ChiptuneSoundEngine.shared.playEvolution()
        showBanner("¡Huevo Heredero Gen.\(nextGen) (+12% Stats)!", duration: 3.8)
        saveGame()
    }

    func renameActivePet(_ newName: String) {
        guard !pets.isEmpty else { return }
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        var p = pet
        p.customName = String(trimmed.prefix(12))
        pet = p
        showBanner("Nombre: \(p.displayName)", duration: 2.0)
        saveGame()
    }

    func togglePomodoroMode() {
        guard !pets.isEmpty, pet.stage != .egg else {
            showBanner("Eclosiona tu huevo primero", duration: 1.8)
            return
        }
        if pomodoroRunning {
            pomodoroRunning = false
            pomodoroRemaining = 25 * 60
            screen = .home
            showBanner("Pomodoro detenido", duration: 1.6)
        } else {
            pomodoroRemaining = 25 * 60
            pomodoroRunning = true
            screen = .pomodoroMode
            selectedIcon = nil
            ChiptuneSoundEngine.shared.playHappy()
            showBanner("¡Modo Foco 25 min activado!", duration: 2.4)
        }
    }

    func toggleClockMode() {
        guard !pets.isEmpty else { return }
        if screen == .clockMode {
            screen = .home
        } else {
            screen = .clockMode
            selectedIcon = nil
        }
        ChiptuneSoundEngine.shared.playButtonB()
    }

    private func collectSurpriseEvent() {
        guard let ev = activeSurpriseEvent else { return }
        activeSurpriseEvent = nil
        var p = pet
        switch ev {
        case .bitChest:
            let gain = Int(Double(Int.random(in: 30...65)) * p.expAndBitsMultiplier)
            p.bits += gain
            pet = p
            ChiptuneSoundEngine.shared.playVictory()
            showBanner("¡Cofre encontrado! +\(gain) Bits", duration: 2.8)
        case .expStar:
            let gain = Int(Double(Int.random(in: 25...50)) * p.expAndBitsMultiplier)
            let _ = grantExp(gain, silent: true)
            ChiptuneSoundEngine.shared.playLevelUp()
            showBanner("¡Estrella fugaz! +\(gain) EXP", duration: 2.8)
            checkEvolutionTrigger()
        case .freeFruit:
            addItem(.hpPotion, count: 1)
            p.happiness = min(100, p.happiness + 15)
            pet = p
            ChiptuneSoundEngine.shared.playHappy()
            showBanner("¡Regalo sorpresa! +1 Poción HP", duration: 2.8)
        case .wanderingRival:
            showBanner("¡Rival errante te reta!", duration: 2.0)
            startBattleVSAI(difficulty: p.level >= 10 ? .champion : .rookie)
        }
        saveGame()
    }

    // MARK: - Starter Adoption

    func adoptStarterRace(_ race: PetRace) {
        ChiptuneSoundEngine.shared.playEvolution()
        let egg = PetState.newEgg(race: race)
        pets.append(egg)
        activePetIndex = pets.count - 1
        if pets.count >= 4 { unlockAchievement(.collector4) }
        screen = .home
        selectedIcon = nil
        menuCursor = 0
        showBanner("¡Toca B para eclosionar!", duration: 3.5)
        saveGame()
    }

    // MARK: - Physical Shell Buttons (A, B, C) & P2 Keys

    func pressButtonA() {
        switch screen {
        case .starterSelect, .newEggMenu, .rebirthSelectMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % PetRace.allCases.count

        case .clockMode:
            toggleClockMode()

        case .pomodoroMode:
            ChiptuneSoundEngine.shared.playButtonA()
            showBanner("Pulsa C para cancelar Pomodoro", duration: 1.6)

        case .home:
            ChiptuneSoundEngine.shared.playButtonA()
            if let current = selectedIcon {
                selectedIcon = TamaIcon(rawValue: (current.rawValue + 1) % TamaIcon.allCases.count)
            } else {
                selectedIcon = .feed
            }

        case .foodMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % (FoodType.allCases.count + 1) // last option = Abrir Tienda

        case .activitiesHubMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 4 // 0=Minijuegos, 1=Paseo, 2=Pomodoro, 3=Visita Amigo

        case .gamesMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % MiniGameChoice.allCases.count

        case .walkZoneMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % WalkZone.allCases.count

        case .walkDurationMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % WalkDuration.allCases.count

        case .walkResult:
            screen = .home
            checkEvolutionTrigger()

        case .battleMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 5 // 0=Torre de Batalla, 1=VS IA, 2=Copa 5R, 3=Mis Slots, 4=2P Local

        case .battleTowerMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 4 // 0=Piso 1, 1=Checkpoint, 2=Retar a mi Bestia, 3=Empezar de nuevo

        case .battleTowerResetConfirm:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 2 // 0=Cancelar, 1=Confirmar Reset

        case .battleTowerActive:
            handleTowerButtonA()

        case .battleTowerLearnMove:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 5 // 0..3 replace slot, 4=No aprender

        case .battleTowerFloorClear:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 4 // 0=Subir piso, 1=Comprar Poción HP, 2=Tienda Remedios, 3=Salir

        case .battleTowerShop:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % (ShopItemType.towerCombatItems.count + 1) // 6 items + Volver

        case .battleSlotSparMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            let c = otherSlotPets.count
            if c > 0 { menuCursor = (menuCursor + 1) % c }

        case .slotVisitSelectMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            let c = otherSlotPets.count
            if c > 0 { menuCursor = (menuCursor + 1) % c }

        case .dailyQuestsMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            screen = .home
            selectedIcon = nil

        case .battleDifficultyMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % AIDifficulty.allCases.count

        case .battleP2Select:
            ChiptuneSoundEngine.shared.playButtonA()
            p2SelectCursor = (p2SelectCursor + 1) % PetRace.allCases.count

        case .statusMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 4 // 0=Skills, 1=Slots, 2=Fusión, 3=Renacer/Nombre

        case .skillsMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % SkillNode.allCases.count

        case .petSlotsMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            let count = min(4, pets.count + (pets.count < 4 ? 1 : 0))
            menuCursor = (menuCursor + 1) % max(1, count)

        case .fusionSelectMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            let c = compatibleFusionPartners.count
            if c > 0 { menuCursor = (menuCursor + 1) % c }

        case .shopCategoryMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 3

        case .shopItemsMenu(let cat):
            ChiptuneSoundEngine.shared.playButtonA()
            let count = cat == 0 ? ShopItemType.allCases.count : (cat == 1 ? PetAccessory.allCases.count : RoomTheme.allCases.count)
            menuCursor = (menuCursor + 1) % count

        case .glossaryHubMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 8

        case .masksMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % (SpecialMask.allCases.count + 1) // last = Carcasa Lisa

        case .glossaryPage(let idx):
            ChiptuneSoundEngine.shared.playButtonA()
            screen = .glossaryPage((idx + 1) % GlossaryLibrary.pages.count)

        case .careSettingsMenu:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor + 1) % 8

        case .miniGamePower:
            triggerPowerStrike()

        case .miniGameDodge:
            dodgePlayerX = max(0.10, dodgePlayerX - 0.14)
            ChiptuneSoundEngine.shared.playButtonA()

        case .miniGameGuess:
            submitGuess(choiceLeft: true)

        case .battleActive:
            if turnPhase == .player1Select || turnPhase == .player2Select {
                ChiptuneSoundEngine.shared.playButtonA()
                battleActionCursor = (battleActionCursor + 1) % BattleAction.allCases.count
            }

        case .battleResult:
            exitBattleToHome()

        default:
            break
        }
    }

    func pressButtonB() {
        switch screen {
        case .starterSelect, .newEggMenu:
            adoptStarterRace(PetRace.allCases[menuCursor % PetRace.allCases.count])

        case .rebirthSelectMenu:
            performLegacyRebirth(newRace: PetRace.allCases[menuCursor % PetRace.allCases.count])

        case .clockMode:
            toggleClockMode()

        case .pomodoroMode:
            showBanner("Foco activo • \(formatSeconds(pomodoroRemaining))", duration: 1.8)

        case .home:
            if let icon = selectedIcon {
                ChiptuneSoundEngine.shared.playButtonB()
                activateIcon(icon)
            } else if pet.activeWalk != nil {
                cancelOrCollectWalk()
            } else if activeSurpriseEvent != nil {
                collectSurpriseEvent()
            } else if pet.stage == .egg {
                ChiptuneSoundEngine.shared.playButtonB()
                var p = pet
                p.eggHatchProgress = min(100, p.eggHatchProgress + 34)
                pet = p
                heartParticles = 2
                heartTimer = 0.8
                if p.eggHatchProgress >= 100 {
                    var hatched = pet
                    hatched.stage = .baby
                    pet = hatched
                    registerDex(for: hatched)
                    unlockAchievement(.firstHatch)
                    ChiptuneSoundEngine.shared.playEvolution()
                    showBanner("¡Nació \(hatched.speciesName)!", duration: 3.5)
                    saveGame()
                } else {
                    showBanner("¡El huevo se mueve!", duration: 1.4)
                }
            } else {
                petAffectionAction()
            }

        case .foodMenu:
            if menuCursor == FoodType.allCases.count {
                ChiptuneSoundEngine.shared.playButtonB()
                menuCursor = 0
                screen = .shopCategoryMenu
            } else {
                feedPet(FoodType.allCases[menuCursor % FoodType.allCases.count])
            }

        case .activitiesHubMenu:
            ChiptuneSoundEngine.shared.playButtonB()
            switch menuCursor {
            case 0: menuCursor = 0; screen = .gamesMenu
            case 1: menuCursor = 0; screen = .walkZoneMenu
            case 2: togglePomodoroMode()
            default: menuCursor = 0; screen = .slotVisitSelectMenu
            }

        case .slotVisitSelectMenu:
            let friends = otherSlotPets
            if friends.indices.contains(menuCursor) {
                startSlotVisit(partnerIndex: friends[menuCursor].index)
            } else {
                ChiptuneSoundEngine.shared.playError()
                showBanner("Adopta otra mascota primero", duration: 2.0)
            }

        case .dailyQuestsMenu:
            ChiptuneSoundEngine.shared.playButtonB()
            screen = .home
            selectedIcon = nil

        case .gamesMenu:
            startMiniGame(MiniGameChoice.allCases[menuCursor % MiniGameChoice.allCases.count])

        case .walkZoneMenu:
            ChiptuneSoundEngine.shared.playButtonB()
            let zone = WalkZone.allCases[menuCursor % WalkZone.allCases.count]
            menuCursor = 0
            screen = .walkDurationMenu(zone)

        case .walkDurationMenu(let zone):
            let dur = WalkDuration.allCases[menuCursor % WalkDuration.allCases.count]
            startWalk(zone: zone, duration: dur)

        case .walkResult:
            ChiptuneSoundEngine.shared.playButtonB()
            screen = .home
            checkEvolutionTrigger()

        case .battleMenu:
            ChiptuneSoundEngine.shared.playButtonB()
            switch menuCursor {
            case 0: menuCursor = 0; screen = .battleTowerMenu
            case 1: menuCursor = 0; screen = .battleDifficultyMenu
            case 2: startTournamentCup()
            case 3: menuCursor = 0; screen = .battleSlotSparMenu
            default: p2SelectCursor = 0; screen = .battleP2Select
            }

        case .battleTowerMenu:
            ChiptuneSoundEngine.shared.playButtonB()
            switch menuCursor {
            case 0: startBattleTower(fromFloor: 1)
            case 1: startBattleTower(fromFloor: towerCheckpointFloor)
            case 2: startBattleTowerBeastChallenge()
            default:
                menuCursor = 0 // Default to Cancel for safety
                screen = .battleTowerResetConfirm
            }

        case .battleTowerResetConfirm:
            if menuCursor == 1 {
                resetBattleTowerProgress()
            } else {
                ChiptuneSoundEngine.shared.playButtonC()
                menuCursor = 0
                screen = .battleTowerMenu
            }

        case .battleTowerActive:
            handleTowerButtonB()

        case .battleTowerLearnMove:
            confirmLearnTowerMove(replaceIndex: menuCursor)

        case .battleTowerFloorClear:
            switch menuCursor {
            case 0:
                ChiptuneSoundEngine.shared.playButtonB()
                advanceToNextTowerFloor()
            case 1:
                buyTowerPostBattleItem(.hpPotion)
            case 2:
                ChiptuneSoundEngine.shared.playButtonB()
                menuCursor = 0
                screen = .battleTowerShop
            default:
                ChiptuneSoundEngine.shared.playButtonB()
                exitBattleTower(won: true)
            }

        case .battleTowerShop:
            let items = ShopItemType.towerCombatItems
            if menuCursor < items.count {
                buyTowerPostBattleItem(items[menuCursor])
            } else {
                ChiptuneSoundEngine.shared.playButtonC()
                menuCursor = 0
                screen = .battleTowerFloorClear
            }

        case .battleSlotSparMenu:
            let friends = otherSlotPets
            if friends.indices.contains(menuCursor) {
                startBattleVSMySlot(slotIndex: friends[menuCursor].index)
            } else {
                ChiptuneSoundEngine.shared.playError()
                showBanner("Necesitas 2+ mascotas en slots", duration: 2.0)
            }

        case .battleDifficultyMenu:
            startBattleVSAI(difficulty: AIDifficulty.allCases[menuCursor % AIDifficulty.allCases.count])

        case .battleP2Select:
            startBattleVSLocal2P(p2Race: PetRace.allCases[p2SelectCursor % PetRace.allCases.count])

        case .statusMenu:
            ChiptuneSoundEngine.shared.playButtonB()
            switch menuCursor {
            case 0: menuCursor = 0; screen = .skillsMenu
            case 1: menuCursor = activePetIndex; screen = .petSlotsMenu
            case 2: menuCursor = 0; screen = .fusionSelectMenu
            default:
                if pet.canLegacyRebirth {
                    menuCursor = 0
                    screen = .rebirthSelectMenu
                } else {
                    onRequestRenameDialog?()
                }
            }

        case .skillsMenu:
            upgradeSkill(SkillNode.allCases[menuCursor % SkillNode.allCases.count])

        case .petSlotsMenu:
            ChiptuneSoundEngine.shared.playButtonB()
            if menuCursor < pets.count {
                activePetIndex = menuCursor
                showBanner("Activo: \(pet.displayName)", duration: 2.0)
                screen = .home
                selectedIcon = nil
                saveGame()
                checkCompletedWalkOnActivePet()
            } else if pets.count < 4 {
                menuCursor = 0
                screen = .newEggMenu
            }

        case .fusionSelectMenu:
            let partners = compatibleFusionPartners
            if partners.indices.contains(menuCursor) {
                performFusion(partnerIndex: partners[menuCursor].index)
            } else {
                ChiptuneSoundEngine.shared.playError()
                showBanner("Requiere 2 razas Novato+", duration: 2.0)
            }

        case .shopCategoryMenu:
            ChiptuneSoundEngine.shared.playButtonB()
            let cat = menuCursor
            menuCursor = 0
            screen = .shopItemsMenu(cat)

        case .shopItemsMenu(let cat):
            if cat == 0 {
                buyShopItem(ShopItemType.allCases[menuCursor % ShopItemType.allCases.count])
            } else if cat == 1 {
                buyOrEquipAccessory(PetAccessory.allCases[menuCursor % PetAccessory.allCases.count])
            } else {
                buyOrEquipRoom(RoomTheme.allCases[menuCursor % RoomTheme.allCases.count])
            }

        case .glossaryHubMenu:
            ChiptuneSoundEngine.shared.playButtonB()
            switch menuCursor {
            case 0: disciplineAction()
            case 1: menuCursor = 0; screen = .masksMenu
            case 2: screen = .dailyQuestsMenu
            case 3: screen = .glossaryPage(0)
            case 4: onOpenGlossaryWindow?(); screen = .home; selectedIcon = nil
            case 5: menuCursor = 0; screen = .shopCategoryMenu
            case 6: menuCursor = 0; screen = .careSettingsMenu
            default: toggleClockMode()
            }

        case .masksMenu:
            if menuCursor == SpecialMask.allCases.count {
                selectSpecialMask(nil)
            } else {
                let m = SpecialMask.allCases[menuCursor % SpecialMask.allCases.count]
                selectSpecialMask(m)
            }

        case .glossaryPage(let idx):
            ChiptuneSoundEngine.shared.playButtonB()
            screen = .glossaryPage((idx + 1) % GlossaryLibrary.pages.count)

        case .careSettingsMenu:
            executeCareSettingsOption(menuCursor)

        case .miniGamePower:
            triggerPowerStrike()

        case .miniGameDodge:
            dodgePlayerX = 0.5
            ChiptuneSoundEngine.shared.playButtonB()

        case .battleActive:
            if turnPhase == .player1Select || turnPhase == .player2Select {
                selectTurnAction(BattleAction.allCases[battleActionCursor % BattleAction.allCases.count])
            }

        case .battleResult:
            exitBattleToHome()

        default:
            break
        }
    }

    func pressButtonC() {
        switch screen {
        case .starterSelect:
            ChiptuneSoundEngine.shared.playButtonA()
            menuCursor = (menuCursor - 1 + PetRace.allCases.count) % PetRace.allCases.count

        case .clockMode:
            toggleClockMode()

        case .pomodoroMode:
            togglePomodoroMode()

        case .home:
            if selectedIcon != nil {
                ChiptuneSoundEngine.shared.playButtonC()
                selectedIcon = nil
            } else if pet.stage != .egg && pet.activeWalk == nil {
                petAffectionAction()
            }

        case .glossaryPage:
            ChiptuneSoundEngine.shared.playButtonC()
            menuCursor = 0
            screen = .glossaryHubMenu

        case .shopItemsMenu:
            ChiptuneSoundEngine.shared.playButtonC()
            menuCursor = 0
            screen = .shopCategoryMenu

        case .walkDurationMenu:
            ChiptuneSoundEngine.shared.playButtonC()
            menuCursor = 0
            screen = .walkZoneMenu

        case .miniGameDodge:
            dodgePlayerX = min(0.90, dodgePlayerX + 0.14)
            ChiptuneSoundEngine.shared.playButtonA()

        case .miniGameGuess:
            submitGuess(choiceLeft: false)

        case .battleTowerActive:
            handleTowerButtonC()

        case .battleTowerLearnMove:
            confirmLearnTowerMove(replaceIndex: 4) // Skip learning

        case .battleTowerFloorClear:
            ChiptuneSoundEngine.shared.playButtonC()
            exitBattleTower(won: true)

        case .battleTowerShop:
            ChiptuneSoundEngine.shared.playButtonC()
            menuCursor = 0
            screen = .battleTowerFloorClear

        case .battleTowerResetConfirm:
            ChiptuneSoundEngine.shared.playButtonC()
            menuCursor = 0
            screen = .battleTowerMenu

        case .battleActive:
            if turnPhase == .player1Select || turnPhase == .player2Select {
                ChiptuneSoundEngine.shared.playButtonC()
                tournamentCarryHP = nil
                screen = .home
                selectedIcon = nil
                showBanner("Retirada del combate", duration: 1.8)
            }

        case .battleResult:
            exitBattleToHome()

        case .feedingAnimation, .evolutionSequence:
            break

        default:
            ChiptuneSoundEngine.shared.playButtonC()
            screen = .home
            selectedIcon = nil
            menuCursor = 0
        }
    }

    func pressP2Next() {
        if screen == .battleActive && turnPhase == .player2Select {
            ChiptuneSoundEngine.shared.playButtonA()
            battleActionCursor = (battleActionCursor + 1) % BattleAction.allCases.count
        }
    }

    func pressP2Confirm() {
        if screen == .battleActive && turnPhase == .player2Select {
            selectTurnAction(BattleAction.allCases[battleActionCursor % BattleAction.allCases.count])
        }
    }

    func pressP2Special() {
        if screen == .battleActive && turnPhase == .player2Select {
            selectTurnAction(.special)
        }
    }

    func activateIcon(_ icon: TamaIcon) {
        guard !pets.isEmpty else { return }
        selectedIcon = icon

        if pet.activeWalk != nil && icon != .status && icon != .glossary {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Está de paseo (Pulsa B para ver/volver)", duration: 2.2)
            return
        }

        if pet.stage == .egg && icon != .status && icon != .glossary {
            ChiptuneSoundEngine.shared.playError()
            showBanner("¡Primero eclosiona el huevo!", duration: 2.0)
            return
        }

        switch icon {
        case .feed:
            if pet.isSleeping { showBanner("Está durmiendo...", duration: 1.8); return }
            menuCursor = 0
            screen = .foodMenu

        case .light:
            toggleSleep()

        case .games:
            if pet.isSleeping || pet.isSick {
                ChiptuneSoundEngine.shared.playError()
                showBanner(pet.isSick ? "¡Cúralo primero!" : "Está durmiendo...", duration: 1.8)
                return
            }
            menuCursor = 0
            screen = .activitiesHubMenu

        case .battle:
            if pet.isSleeping || pet.isSick {
                ChiptuneSoundEngine.shared.playError()
                showBanner(pet.isSick ? "¡Cúralo antes de luchar!" : "Está durmiendo...", duration: 1.8)
                return
            }
            if pet.energy < 14 {
                ChiptuneSoundEngine.shared.playError()
                showBanner("Poca energía para luchar", duration: 2.0)
                return
            }
            menuCursor = 0
            screen = .battleMenu

        case .heal:
            if pet.isSick {
                healPet()
            } else if itemCount(.chronoCore) > 0 {
                useChronoCore()
                selectedIcon = nil
            } else {
                healPet()
            }

        case .clean:
            cleanPoop()

        case .status:
            menuCursor = 0
            screen = .statusMenu

        case .glossary:
            menuCursor = 0
            screen = .glossaryHubMenu
        }
    }

    // MARK: - Core Actions & Settings

    func foodStockCount(_ food: FoodType) -> Int {
        foodStock[food.rawValue] ?? 0
    }

    func addFreeFood(_ food: FoodType, count: Int = 1) {
        foodStock[food.rawValue] = (foodStock[food.rawValue] ?? 0) + count
    }

    private func feedPet(_ food: FoodType) {
        var p = pet
        let hasFreeStock = foodStockCount(food) > 0
        if hasFreeStock {
            foodStock[food.rawValue] = max(0, foodStockCount(food) - 1)
        } else {
            guard p.bits >= food.cost else {
                ChiptuneSoundEngine.shared.playError()
                showBanner("Faltan Bits (\(food.cost)B)", duration: 1.8)
                return
            }
            p.bits -= food.cost
        }
        p.hunger = min(100, p.hunger + food.hungerGain)
        p.happiness = min(100, p.happiness + food.happinessGain)
        p.energy = min(100, p.energy + food.energyGain)
        p.weight = min(99, p.weight + food.weightGain)
        p.bonusATK += food.bonusAtk
        p.bonusHP += food.bonusMaxHP
        p.wantsAttention = false

        switch food {
        case .protein:
            p.proteinEaten += 1
            p.recentSweetCount = max(0, p.recentSweetCount - 1)
        case .mysticFruit:
            p.mysticFruitEaten += 1
            p.recentSweetCount = max(0, p.recentSweetCount - 1)
        case .iceCream:
            p.recentSweetCount += 1
            if p.recentSweetCount >= 4 {
                p.isSick = true
                showBanner("¡Demasiados dulces! Se enfermó", duration: 2.6)
            }
        default:
            p.recentSweetCount = max(0, p.recentSweetCount - 1)
        }

        p.secondsUntilNextPoop = max(180, p.secondsUntilNextPoop - 90)
        pet = p
        let _ = grantExp(food.bonusExp, silent: true)
        gainBond(6)
        advanceDailyQuest(.feedMeals)

        ChiptuneSoundEngine.shared.playEat()
        feedAnimProgress = 0
        screen = .feedingAnimation(food)
        if !p.isSick { showBanner("¡Ñam! \(food.name)", duration: 2.0) }
        saveGame()
    }

    private func toggleSleep() {
        var p = pet
        p.isSleeping.toggle()
        pet = p
        selectedIcon = nil
        if p.isSleeping {
            ChiptuneSoundEngine.shared.playButtonC()
            showBanner("Luz apagada • Zzz...", duration: 2.0)
        } else {
            ChiptuneSoundEngine.shared.playHappy()
            showBanner("¡Buenos días!", duration: 2.0)
        }
        saveGame()
    }

    private func healPet() {
        var p = pet
        if p.isSick {
            p.isSick = false
            p.recentSweetCount = 0
            p.happiness = min(100, p.happiness + 15)
            p.wantsAttention = false
            pet = p
            ChiptuneSoundEngine.shared.playHappy()
            heartParticles = 3
            heartTimer = 1.4
            showBanner("¡Curado por completo!", duration: 2.2)
            saveGame()
        } else {
            ChiptuneSoundEngine.shared.playButtonB()
            showBanner("¡Está sanísimo!", duration: 1.6)
        }
        selectedIcon = nil
    }

    private func cleanPoop() {
        var p = pet
        if p.poopCount > 0 {
            p.poopCount = 0
            dirtySecondsAccumulator = 0
            p.happiness = min(100, p.happiness + 12)
            p.wantsAttention = false
            pet = p
            cleanSweepProgress = 0.01
            ChiptuneSoundEngine.shared.playClean()
            showBanner("¡Todo reluciente!", duration: 2.0)
            saveGame()
        } else {
            ChiptuneSoundEngine.shared.playButtonB()
            showBanner("¡Ya está limpio!", duration: 1.5)
        }
        selectedIcon = nil
    }

    private func petAffectionAction() {
        guard !pet.isSleeping else { showBanner("Shhh... está durmiendo", duration: 1.4); return }
        var p = pet
        p.happiness = min(100, p.happiness + 8)
        pet = p
        gainBond(10)
        advanceDailyQuest(.petOrDiscipline)
        heartParticles = 3
        heartTimer = 1.2
        ChiptuneSoundEngine.shared.playHappy()
        showBanner(pet.personality.petQuote, duration: 2.2)
    }

    func disciplineAction() {
        guard !pets.isEmpty else { return }
        guard pet.stage != .egg else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Espera a que nazca el huevo", duration: 1.8)
            return
        }
        guard !pet.isSleeping else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Shhh... está durmiendo", duration: 1.6)
            return
        }

        var p = pet
        if petNeedsScolding {
            p.discipline = min(100, p.discipline + 20)
            p.careMistakes = max(0, p.careMistakes - 1)
            p.wantsAttention = false
            pet = p
            gainBond(12)
            scoldWasJustified = true
            scoldFeedbackTimer = 1.9
            ChiptuneSoundEngine.shared.playLevelUp()
            showBanner("¡Bien regañado! Disciplina +20% (\(Int(p.discipline))%)", duration: 2.6)
        } else {
            p.discipline = min(100, p.discipline + 6)
            p.happiness = max(0, p.happiness - 6)
            pet = p
            scoldWasJustified = false
            scoldFeedbackTimer = 1.7
            ChiptuneSoundEngine.shared.playError()
            showBanner("No hacía travesura • Disc +6% / Fel -6%", duration: 2.4)
        }
        screen = .home
        selectedIcon = nil
        advanceDailyQuest(.petOrDiscipline)
        saveGame()
    }

    private func executeCareSettingsOption(_ index: Int) {
        switch index {
        case 0: disciplineAction(); screen = .home; selectedIcon = nil
        case 1: cycleEvolutionPace()
        case 2: onRequestRenameDialog?()
        case 3: toggleLCDMode()
        case 4: cycleShellForm()
        case 5: cycleShellSkin()
        case 6: cycleDisplaySize()
        case 7: toggleSound()
        default: screen = .home
        }
    }

    func cycleEvolutionPace() {
        let all = EvolutionPace.allCases
        if let idx = all.firstIndex(of: settings.evolutionPace) {
            settings.evolutionPace = all[(idx + 1) % all.count]
        }
        ChiptuneSoundEngine.shared.playButtonB()
        showBanner("Ritmo: \(settings.evolutionPace.shortName)", duration: 2.0)
        onWindowSettingsChanged?()
        saveGame()
    }

    func setEvolutionPace(_ pace: EvolutionPace) {
        settings.evolutionPace = pace
        ChiptuneSoundEngine.shared.playButtonB()
        showBanner("Ritmo: \(pace.shortName)", duration: 2.0)
        onWindowSettingsChanged?()
        saveGame()
    }

    func toggleNotifications() {
        settings.notificationsEnabled.toggle()
        onWindowSettingsChanged?()
        saveGame()
    }

    func openDailyQuests() {
        ensureDailyQuestsForToday()
        screen = .dailyQuestsMenu
        selectedIcon = nil
    }

    func toggleLCDMode() {
        let all = LCDMode.allCases
        if let idx = all.firstIndex(of: settings.lcdMode) {
            settings.lcdMode = all[(idx + 1) % all.count]
        }
        ChiptuneSoundEngine.shared.playButtonB()
        showBanner(settings.lcdMode.displayName, duration: 2.0)
        onWindowSettingsChanged?()
        saveGame()
    }

    func setLCDMode(_ mode: LCDMode) {
        settings.lcdMode = mode
        ChiptuneSoundEngine.shared.playButtonB()
        showBanner(mode.displayName, duration: 1.8)
        onWindowSettingsChanged?()
        saveGame()
    }

    func cycleShellForm() {
        let all = ShellForm.allCases
        if let idx = all.firstIndex(of: settings.shellForm) {
            settings.shellForm = all[(idx + 1) % all.count]
        }
        ChiptuneSoundEngine.shared.playButtonB()
        showBanner(settings.shellForm.displayName, duration: 1.8)
        onWindowSettingsChanged?()
        saveGame()
    }

    func setShellForm(_ form: ShellForm) {
        settings.shellForm = form
        ChiptuneSoundEngine.shared.playButtonB()
        showBanner(form.displayName, duration: 1.8)
        onWindowSettingsChanged?()
        saveGame()
    }

    func setShellSkin(_ skin: ShellSkin) {
        settings.shellSkin = skin
        settings.activeSpecialMask = nil
        settings.customShell.enabled = false
        ChiptuneSoundEngine.shared.playButtonB()
        onWindowSettingsChanged?()
        saveGame()
    }

    func cycleShellSkin() {
        let all = ShellSkin.allCases
        if let idx = all.firstIndex(of: settings.shellSkin) {
            settings.shellSkin = all[(idx + 1) % all.count]
        }
        settings.activeSpecialMask = nil
        settings.customShell.enabled = false
        ChiptuneSoundEngine.shared.playButtonB()
        showBanner(settings.shellSkin.displayName, duration: 1.8)
        onWindowSettingsChanged?()
        saveGame()
    }

    func cycleDisplaySize() {
        let all = DisplaySize.allCases
        if let idx = all.firstIndex(of: settings.displaySize) {
            settings.displaySize = all[(idx + 1) % all.count]
        }
        ChiptuneSoundEngine.shared.playButtonB()
        onWindowSettingsChanged?()
        saveGame()
    }

    func setDisplaySize(_ size: DisplaySize) {
        settings.displaySize = size
        onWindowSettingsChanged?()
        saveGame()
    }

    func setDesktopLayer(_ layer: DesktopLayer) {
        settings.desktopLayer = layer
        onWindowSettingsChanged?()
        saveGame()
    }

    func toggleSound() {
        settings.soundEnabled.toggle()
        ChiptuneSoundEngine.shared.isEnabled = settings.soundEnabled
        if settings.soundEnabled { ChiptuneSoundEngine.shared.playButtonB() }
        onWindowSettingsChanged?()
        saveGame()
    }

    func saveWindowOrigin(x: Double, y: Double) {
        settings.windowOriginX = x
        settings.windowOriginY = y
        saveGame()
    }

    func openNewEggCreator() {
        if pets.count >= 4 {
            showBanner("Máximo 4 mascotas (cambia en Estado)", duration: 2.5)
            screen = .petSlotsMenu
            menuCursor = activePetIndex
        } else {
            menuCursor = 0
            screen = .newEggMenu
        }
    }

    func openWalkSelector() {
        guard !pets.isEmpty, pet.stage != .egg else { return }
        menuCursor = 0
        screen = .walkZoneMenu
    }

    func openShopMenu() {
        guard !pets.isEmpty else { return }
        menuCursor = 0
        screen = .shopCategoryMenu
    }

    func openSkillsMenu() {
        guard !pets.isEmpty else { return }
        menuCursor = 0
        screen = .skillsMenu
    }

    func openBattleTowerMenu() {
        guard !pets.isEmpty, pet.stage != .egg else {
            showBanner("Eclosiona tu huevo primero", duration: 1.8)
            return
        }
        menuCursor = 0
        screen = .battleTowerMenu
        selectedIcon = nil
    }

    // MARK: - Pokémon-Style Battle Tower RPG Engine (Independent Level 1..1000+∞, Type Chart, 4 Learnable Moves, 80% Bits, Food every 10 Floors)

    var towerCheckpointFloor: Int {
        let best = pets.indices.contains(activePetIndex) ? pet.towerBestFloor : 0
        return max(1, (best / 10) * 10 + 1)
    }

    func startBattleTower(fromFloor: Int) {
        guard !pets.isEmpty, pet.stage != .egg else { return }
        ChiptuneSoundEngine.shared.playSpecial()
        towerIsBeastChallenge = false
        towerFloor = max(1, fromFloor)
        towerSessionExp = 0
        towerSessionBits = 0
        towerSessionFloors = 0
        pendingLearnMove = nil
        initializeTowerTeamState()
        spawnTowerFloor(towerFloor)
        screen = .battleTowerActive
    }

    /// Challenge your own strongest unstoppable Tower Beast (mirror/clone or strongest slot!)
    func startBattleTowerBeastChallenge() {
        guard !pets.isEmpty, pet.stage != .egg else { return }
        ChiptuneSoundEngine.shared.playSpecial()
        towerIsBeastChallenge = true
        towerSessionExp = 0
        towerSessionBits = 0
        towerSessionFloors = 0
        pendingLearnMove = nil
        initializeTowerTeamState()

        // Pick your highest-towerLevel pet (or mirror of active pet!) as the unstoppable Boss Beast!
        let championPet = pets.filter { $0.stage != .egg }.max(by: { $0.towerLevel < $1.towerLevel }) ?? pet
        towerFloor = max(1, championPet.towerLevel)
        towerPlayer = makeTowerFighter(from: pet, restorePP: true)

        var beast = makeTowerFighter(from: championPet, restorePP: true)
        beast.name = "BESTIA \(championPet.displayName.uppercased())"
        beast.maxHP = Int(Double(beast.maxHP) * 1.15)
        beast.hp = beast.maxHP
        towerEnemy = beast

        towerSubMenu = .root
        towerCursor = 0
        towerPendingQueue = []
        towerStepTimer = 0
        towerPlayerAttackAnim = 0
        towerEnemyAttackAnim = 0
        towerMessage = "¡Duelo vs tu \(beast.name) :N\(beast.level)!"
        screen = .battleTowerActive
    }

    private func initializeTowerTeamState() {
        towerHPBySlot = [:]
        towerStatusBySlot = [:]
        for i in pets.indices where pets[i].stage != .egg {
            if pets[i].towerMoves.isEmpty {
                pets[i].towerMoves = TowerMoveLibrary.starterMoves(for: pets[i].race)
            } else {
                // Refill PP at the start of a fresh Tower climb
                for mIdx in pets[i].towerMoves.indices {
                    pets[i].towerMoves[mIdx].currentPP = pets[i].towerMoves[mIdx].maxPP
                }
            }
            towerHPBySlot[i] = pets[i].towerRPGStats().hp
            towerStatusBySlot[i] = (false, false, false)
        }
    }

    private func makeTowerFighter(from p: PetState, restorePP: Bool = false, isEnemy: Bool = false) -> BattleFighter {
        let stats = p.towerRPGStats(usePetRealStage: isEnemy)
        let activeStage = isEnemy ? p.stage : p.towerStage
        let activeBranch = isEnemy ? p.branch : p.towerBranch
        let activeFusion = isEnemy ? p.fusionId : p.towerActiveFusionId
        let activeSecondary = activeFusion != nil ? p.secondaryFusionRace : nil
        var moves = p.effectiveTowerMoves
        if restorePP {
            for i in moves.indices { moves[i].currentPP = moves[i].maxPP }
        }
        return BattleFighter(
            name: p.displayName,
            race: p.race,
            secondaryRace: activeSecondary,
            fusionId: activeFusion,
            stage: activeStage,
            branch: activeBranch,
            level: p.towerLevel,
            maxHP: stats.hp,
            hp: stats.hp,
            atk: stats.atk,
            def: stats.def,
            spd: stats.spd,
            critBonus: p.skillRank(.swiftReflex) * 3,
            specialMult: p.specialPowerMultiplier,
            energy: 0,
            towerMoves: moves
        )
    }

    private func spawnTowerFloor(_ floor: Int) {
        var f1 = makeTowerFighter(from: pet, restorePP: false)
        if let savedHP = towerHPBySlot[activePetIndex] {
            f1.hp = max(1, min(f1.maxHP, savedHP))
        }
        if let st = towerStatusBySlot[activePetIndex] {
            f1.isBurned = st.burned
            f1.isParalyzed = st.paralyzed
            f1.isPoisoned = st.poisoned
        }
        towerPlayer = f1

        let isFoodBoss = (floor % 10 == 0)
        let isMiniBoss = (floor % 5 == 0)
        let isFloor1000 = (floor == 1000)

        let rivalRace = PetRace.allCases.randomElement() ?? .pyro
        let rivalBranch = EvolutionBranch.allCases.randomElement() ?? .warrior

        // Progressive enemy evolution curve across Tower floors (smooth transitions + varied branches & fusions!)
        let stage: EvolutionStage
        var fusionId: String? = nil

        if isFloor1000 {
            stage = .mega
            fusionId = FusionCatalog.allRecipes.randomElement()?.id
        } else if floor <= 4 {
            stage = .baby
        } else if floor == 5 {
            stage = .rookie // First mini-boss introduces Rookie evolution!
        } else if floor <= 14 {
            // Smooth Baby -> Rookie transition (40% -> 90% Rookie)
            let rookieChance = 35 + (floor - 5) * 6
            stage = (isFoodBoss || Int.random(in: 0..<100) < rookieChance) ? .rookie : .baby
        } else if floor <= 34 {
            // Smooth Rookie -> Champion transition (all 3 branches)
            let champChance = min(85, (floor - 14) * 5)
            stage = (isFoodBoss || Int.random(in: 0..<100) < champChance) ? .champion : .rookie
        } else if floor <= 79 {
            // Champion -> Mega progression (Fusions debut on 10-floor bosses from Floor 40+)
            let megaChance = floor < 48 ? 0 : min(85, (floor - 45) * 3)
            stage = ((isFoodBoss && floor >= 50) || Int.random(in: 0..<100) < megaChance) ? .mega : .champion
            if isFoodBoss && floor >= 40 {
                fusionId = FusionCatalog.allRecipes.randomElement()?.id
            }
        } else if floor <= 199 {
            // Mega dominated + Hidden Fusions on bosses and 25% of floors from Floor 100+
            stage = .mega
            if isFoodBoss || (floor >= 100 && Int.random(in: 0..<100) < 25) {
                fusionId = FusionCatalog.allRecipes.randomElement()?.id
            }
        } else {
            // High Tower (200..999..∞): Veteran Megas & Dual-Type Fusions
            stage = .mega
            if isFoodBoss || isMiniBoss || Int.random(in: 0..<100) < 42 {
                fusionId = FusionCatalog.allRecipes.randomElement()?.id
            }
        }

        // Balanced RPG enemy level scaling cleanly through Floor 1 -> 1000 -> Infinite!
        let enemyLvl = max(1, floor + (isFloor1000 ? 6 : (isFoodBoss ? 1 : 0)))
        var enemyPet = PetState.opponentFighter(race: rivalRace, stage: stage, branch: rivalBranch, level: 1, fusionId: fusionId)
        enemyPet.towerLevel = enemyLvl
        if let f = FusionCatalog.recipe(byId: fusionId) {
            enemyPet.secondaryFusionRace = (f.raceA == rivalRace) ? f.raceB : f.raceA
        }

        // Build progressive enemy moveset matching enemy Tower Level
        var enemyMoves = TowerMoveLibrary.starterMoves(for: rivalRace)
        for lvl in [3, 6, 10, 15, 22, 32, 45, 70, 100] where enemyLvl >= lvl {
            if let learned = TowerMoveLibrary.learnableMove(for: rivalRace, atTowerLevel: lvl) {
                let eq = EquippedTowerMove(moveId: learned.id, currentPP: learned.maxPP, maxPP: learned.maxPP)
                if enemyMoves.count < 4 { enemyMoves.append(eq) }
                else { enemyMoves[enemyMoves.count - 1] = eq }
            }
        }
        enemyPet.towerMoves = enemyMoves

        var f2 = makeTowerFighter(from: enemyPet, restorePP: true, isEnemy: true)
        // Smooth RPG difficulty curve: welcoming early floors, tactical & fair on bosses and high evolutions
        let normalMult = floor <= 10 ? 0.88 : (floor <= 50 ? 0.92 : 0.95)
        let fusionCompensation = (fusionId != nil) ? 0.92 : 1.0
        let bossMult = (isFloor1000 ? 1.28 : (isFoodBoss ? 1.10 : (isMiniBoss ? 1.03 : normalMult))) * fusionCompensation
        f2.maxHP = max(18, Int(Double(f2.maxHP) * bossMult))
        f2.hp = f2.maxHP
        f2.atk = max(6, Int(Double(f2.atk) * bossMult))
        f2.def = max(5, Int(Double(f2.def) * bossMult))
        if isFloor1000 { f2.name = "EMPERADOR \(f2.name.uppercased())" }
        else if isFoodBoss { f2.name = "★\(f2.name.uppercased())" }

        towerEnemy = f2
        towerSubMenu = .root
        towerCursor = 0
        towerPendingQueue = []
        towerStepTimer = 0
        towerPlayerAttackAnim = 0
        towerEnemyAttackAnim = 0
        let infTag = floor > 1000 ? " ∞" : ""
        let evoTag = (fusionId != nil) ? "Fusión" : stage.title
        towerMessage = isFoodBoss ? "¡JEFE P\(floor)\(infTag) (\(evoTag)): \(f2.name)!" : "P\(floor)\(infTag) (\(evoTag)): ¡\(f2.name)!"
    }

    private func handleTowerButtonA() {
        switch towerSubMenu {
        case .root:
            ChiptuneSoundEngine.shared.playButtonA()
            towerCursor = (towerCursor + 1) % TowerRootOption.allCases.count
        case .moves:
            ChiptuneSoundEngine.shared.playButtonA()
            let count = max(1, towerPlayer?.towerMoves.count ?? 1)
            towerCursor = (towerCursor + 1) % count
        case .items:
            ChiptuneSoundEngine.shared.playButtonA()
            towerCursor = (towerCursor + 1) % ShopItemType.towerCombatItems.count
        case .switchPet:
            ChiptuneSoundEngine.shared.playButtonA()
            let avail = availableTowerSwitchSlots
            if !avail.isEmpty { towerCursor = (towerCursor + 1) % avail.count }
        case .animating:
            break
        }
    }

    private func handleTowerButtonB() {
        switch towerSubMenu {
        case .root:
            selectTowerRootOption(TowerRootOption.allCases[towerCursor % 4])
        case .moves:
            executeTowerPlayerMove(atIndex: towerCursor)
        case .items:
            let items = ShopItemType.towerCombatItems
            useTowerItem(items[towerCursor % items.count])
        case .switchPet:
            let avail = availableTowerSwitchSlots
            if avail.indices.contains(towerCursor) {
                switchTowerActivePet(toSlot: avail[towerCursor].index)
            } else {
                ChiptuneSoundEngine.shared.playError()
                towerSubMenu = .root
                towerCursor = 0
            }
        case .animating:
            break
        }
    }

    private func handleTowerButtonC() {
        switch towerSubMenu {
        case .moves, .items, .switchPet:
            ChiptuneSoundEngine.shared.playButtonC()
            towerSubMenu = .root
            towerCursor = 0
        case .root:
            ChiptuneSoundEngine.shared.playButtonC()
            exitBattleTower(won: false)
        case .animating:
            break
        }
    }

    var availableTowerSwitchSlots: [(index: Int, pet: PetState, hp: Int, maxHP: Int)] {
        pets.enumerated().compactMap { idx, item in
            guard idx != activePetIndex, item.stage != .egg else { return nil }
            let maxH = item.towerRPGStats().hp
            let hp = towerHPBySlot[idx] ?? maxH
            guard hp > 0 else { return nil }
            return (idx, item, hp, maxH)
        }
    }

    func selectTowerRootOption(_ opt: TowerRootOption) {
        ChiptuneSoundEngine.shared.playButtonB()
        switch opt {
        case .fight:
            towerSubMenu = .moves
            towerCursor = 0
        case .petSwitch:
            if availableTowerSwitchSlots.isEmpty {
                ChiptuneSoundEngine.shared.playError()
                towerMessage = "¡Sin otros slots listos!"
            } else {
                towerSubMenu = .switchPet
                towerCursor = 0
            }
        case .items:
            towerSubMenu = .items
            towerCursor = 0
        case .escape:
            exitBattleTower(won: false)
        }
    }

    func executeTowerPlayerMove(atIndex idx: Int) {
        guard let p = towerPlayer, let e = towerEnemy, p.towerMoves.indices.contains(idx) else { return }
        let chosen = p.towerMoves[idx]
        guard chosen.currentPP > 0 else {
            ChiptuneSoundEngine.shared.playError()
            towerMessage = "¡Sin PP en \(chosen.move.name)!"
            return
        }
        ChiptuneSoundEngine.shared.playButtonB()

        // Smart RPG Enemy AI picks super-effective move when available!
        let enemyMoveIdx = chooseSmartTowerAIMove(enemy: e, player: p)
        let pMove = chosen.move
        let eMove = e.towerMoves.indices.contains(enemyMoveIdx) ? e.towerMoves[enemyMoveIdx].move : TowerMoveLibrary.allMoves[0]

        let pPriority = (pMove.effect == .priority || pMove.effect == .boostDefHeal ? 1000 : 0) + (p.isParalyzed ? p.spd / 2 : p.spd)
        let ePriority = (eMove.effect == .priority || eMove.effect == .boostDefHeal ? 1000 : 0) + (e.isParalyzed ? e.spd / 2 : e.spd)

        if pPriority >= ePriority {
            towerPendingQueue = [(true, idx, nil), (false, enemyMoveIdx, nil)]
        } else {
            towerPendingQueue = [(false, enemyMoveIdx, nil), (true, idx, nil)]
        }

        if var f1 = towerPlayer { f1.isGuarding = false; towerPlayer = f1 }
        if var f2 = towerEnemy { f2.isGuarding = false; towerEnemy = f2 }
        towerEndOfTurnChecked = false
        towerSubMenu = .animating
        towerStepTimer = 0.06
    }

    private func chooseSmartTowerAIMove(enemy: BattleFighter, player: BattleFighter) -> Int {
        guard !enemy.towerMoves.isEmpty else { return 0 }
        // Pick the move with highest expected type effectiveness * power (or heal / sleep tactically)
        if enemy.hpRatio < 0.35, let healIdx = enemy.towerMoves.firstIndex(where: { $0.move.effect == .healSelf || $0.move.effect == .boostDefHeal }) {
            if Int.random(in: 0..<100) < 45 { return healIdx }
        }
        if !player.isAsleep, let sleepIdx = enemy.towerMoves.firstIndex(where: { $0.move.effect == .sleep && $0.currentPP > 0 }) {
            if Int.random(in: 0..<100) < 30 { return sleepIdx }
        }
        var bestIdx = 0
        var bestScore = -1.0
        for (i, eq) in enemy.towerMoves.enumerated() where eq.currentPP > 0 {
            let m = eq.move
            if m.effect == .sleep && player.isAsleep { continue }
            let eff = m.element.effectiveness(against: player.race, secondary: player.secondaryRace)
            let score = (m.power > 0 ? Double(m.power) * eff : 34.0) * Double.random(in: 0.85...1.15)
            if score > bestScore {
                bestScore = score
                bestIdx = i
            }
        }
        return bestIdx
    }

    func useTowerItem(_ item: ShopItemType) {
        guard var p = towerPlayer, let e = towerEnemy else { return }
        guard itemCount(item) > 0 else {
            ChiptuneSoundEngine.shared.playError()
            towerMessage = "¡Sin \(item.title)!"
            return
        }

        switch item {
        case .hpPotion:
            guard p.hp < p.maxHP else {
                ChiptuneSoundEngine.shared.playError()
                towerMessage = "¡PS ya al máximo!"
                return
            }
            addItem(item, count: -1)
            let heal = max(14, Int(Double(p.maxHP) * 0.50))
            p.hp = min(p.maxHP, p.hp + heal)
            towerMessage = "¡Poción HP! +\(heal) PS"

        case .energyCell:
            addItem(item, count: -1)
            for i in p.towerMoves.indices {
                p.towerMoves[i].currentPP = min(p.towerMoves[i].maxPP, p.towerMoves[i].currentPP + 5)
            }
            if pets.indices.contains(activePetIndex) { pets[activePetIndex].towerMoves = p.towerMoves }
            towerMessage = "¡Batería PP! +5 PP a todos"

        case .antiParalyze:
            guard p.isParalyzed else {
                ChiptuneSoundEngine.shared.playError()
                towerMessage = "¡No está paralizado!"
                return
            }
            addItem(item, count: -1)
            p.isParalyzed = false
            towerMessage = "¡Antiparalizante! Curó PAR"

        case .burnHeal:
            guard p.isBurned else {
                ChiptuneSoundEngine.shared.playError()
                towerMessage = "¡No está quemado!"
                return
            }
            addItem(item, count: -1)
            p.isBurned = false
            towerMessage = "¡Antiquemar! Curó QUE"

        case .antidote:
            guard p.isPoisoned else {
                ChiptuneSoundEngine.shared.playError()
                towerMessage = "¡No está envenenado!"
                return
            }
            addItem(item, count: -1)
            p.isPoisoned = false
            towerMessage = "¡Antídoto! Curó VEN"

        case .awakening:
            guard p.isAsleep else {
                ChiptuneSoundEngine.shared.playError()
                towerMessage = "¡No está dormido!"
                return
            }
            addItem(item, count: -1)
            p.sleepTurns = 0
            towerMessage = "¡Despertar! ¡\(p.name) despertó!"

        default:
            return
        }

        towerPlayer = p
        towerHPBySlot[activePetIndex] = p.hp
        towerStatusBySlot[activePetIndex] = (p.isBurned, p.isParalyzed, p.isPoisoned)
        ChiptuneSoundEngine.shared.playHappy()

        let eIdx = chooseSmartTowerAIMove(enemy: e, player: p)
        towerEndOfTurnChecked = false
        towerPendingQueue = [(false, eIdx, nil)]
        towerSubMenu = .animating
        towerStepTimer = 0.78
        saveGame()
    }

    func switchTowerActivePet(toSlot idx: Int) {
        guard pets.indices.contains(idx), idx != activePetIndex else { return }
        if let cur = towerPlayer {
            towerHPBySlot[activePetIndex] = cur.hp
            towerStatusBySlot[activePetIndex] = (cur.isBurned, cur.isParalyzed, cur.isPoisoned)
            pets[activePetIndex].towerMoves = cur.towerMoves
        }
        activePetIndex = idx
        var swapped = makeTowerFighter(from: pet, restorePP: false)
        swapped.hp = max(1, min(swapped.maxHP, towerHPBySlot[idx] ?? swapped.maxHP))
        if let st = towerStatusBySlot[idx] {
            swapped.isBurned = st.burned
            swapped.isParalyzed = st.paralyzed
            swapped.isPoisoned = st.poisoned
        }
        towerPlayer = swapped
        ChiptuneSoundEngine.shared.playHappy()

        let eIdx = towerEnemy.map { chooseSmartTowerAIMove(enemy: $0, player: swapped) } ?? 0
        towerEndOfTurnChecked = false
        towerPendingQueue = [(true, nil, swapped.name), (false, eIdx, nil)]
        towerSubMenu = .animating
        towerStepTimer = 0.08
    }

    private func stageMultiplier(_ stage: Int) -> Double {
        stage >= 0 ? (1.0 + Double(stage) * 0.25) : (1.0 / (1.0 + Double(-stage) * 0.25))
    }

    private func updateBattleTower(dt: Double) {
        if towerPlayerAttackAnim > 0 { towerPlayerAttackAnim = max(0, towerPlayerAttackAnim - dt) }
        if towerEnemyAttackAnim > 0 { towerEnemyAttackAnim = max(0, towerEnemyAttackAnim - dt) }
        if var p = towerPlayer { p.hurtFlashTimer = max(0, p.hurtFlashTimer - dt); towerPlayer = p }
        if var e = towerEnemy { e.hurtFlashTimer = max(0, e.hurtFlashTimer - dt); towerEnemy = e }

        guard towerSubMenu == .animating else { return }
        towerStepTimer -= dt
        guard towerStepTimer <= 0 else { return }

        if let e = towerEnemy, e.hp <= 0 { handleTowerFloorVictory(); return }
        if let p = towerPlayer, p.hp <= 0 { handleTowerPlayerFainted(); return }

        guard !towerPendingQueue.isEmpty else {
            // End-of-turn Burn (-8%) & Poison (-10%) damage — executes ONCE per turn cleanly!
            if !towerEndOfTurnChecked {
                towerEndOfTurnChecked = true
                var statusMsgs: [String] = []

                if var e = towerEnemy, e.hp > 0 {
                    if e.isBurned {
                        let b = max(2, Int(Double(e.maxHP) * 0.08))
                        e.hp = max(0, e.hp - b)
                        statusMsgs.append("\(e.name) QUE(-\(b))")
                    }
                    if e.isPoisoned && e.hp > 0 {
                        let pDmg = max(2, Int(Double(e.maxHP) * 0.10))
                        e.hp = max(0, e.hp - pDmg)
                        statusMsgs.append("\(e.name) VEN(-\(pDmg))")
                    }
                    towerEnemy = e
                }
                if var p = towerPlayer, p.hp > 0 {
                    if p.isBurned {
                        let b = max(2, Int(Double(p.maxHP) * 0.08))
                        p.hp = max(0, p.hp - b)
                        statusMsgs.append("\(p.name) QUE(-\(b))")
                    }
                    if p.isPoisoned && p.hp > 0 {
                        let pDmg = max(2, Int(Double(p.maxHP) * 0.10))
                        p.hp = max(0, p.hp - pDmg)
                        statusMsgs.append("\(p.name) VEN(-\(pDmg))")
                    }
                    towerPlayer = p
                    towerHPBySlot[activePetIndex] = p.hp
                }

                if !statusMsgs.isEmpty {
                    ChiptuneSoundEngine.shared.playHit()
                    towerMessage = "¡Estado! " + statusMsgs.joined(separator: " • ")
                    towerStepTimer = 0.85
                    return
                }
            }
            towerSubMenu = .root
            towerCursor = 0
            towerMessage = "P\(towerFloor) • ¿Qué hará \(towerPlayer?.name ?? pet.displayName)?"
            return
        }

        let step = towerPendingQueue.removeFirst()
        if let switched = step.switchedName {
            towerMessage = "¡Adelante, \(switched)!"
            towerStepTimer = 0.75
            return
        }
        guard let moveIdx = step.moveIndex,
              var actor = step.isPlayer ? towerPlayer : towerEnemy,
              var target = step.isPlayer ? towerEnemy : towerPlayer,
              actor.towerMoves.indices.contains(moveIdx) else { return }

        // Sleep check (skips turn while sleepTurns > 0; wakes up when counter reaches 0!)
        if actor.sleepTurns > 0 {
            actor.sleepTurns -= 1
            if step.isPlayer { towerPlayer = actor } else { towerEnemy = actor }
            if actor.sleepTurns > 0 {
                ChiptuneSoundEngine.shared.playError()
                towerMessage = "¡\(actor.name) está dormido... Zzz!"
                towerStepTimer = 0.82
                return
            } else {
                towerMessage = "¡\(actor.name) despertó!"
                // Continue directly into the attack after waking up!
            }
        }

        // Paralysis check (25% chance to skip turn!)
        if actor.isParalyzed && Int.random(in: 0..<100) < 25 {
            ChiptuneSoundEngine.shared.playError()
            towerMessage = "¡\(actor.name) está paralizado!"
            towerStepTimer = 0.78
            return
        }

        // Consume 1 PP
        actor.towerMoves[moveIdx].currentPP = max(0, actor.towerMoves[moveIdx].currentPP - 1)
        let move = actor.towerMoves[moveIdx].move

        if move.power == 0 {
            switch move.effect {
            case .sleep:
                if target.isAsleep {
                    towerMessage = "¡\(target.name) ya está dormido!"
                } else if Int.random(in: 0..<100) < 78 {
                    target.sleepTurns = Int.random(in: 2...3)
                    ChiptuneSoundEngine.shared.playSpecial()
                    towerMessage = "¡\(actor.name): \(move.name)! ¡\(target.name) se durmió!"
                } else {
                    ChiptuneSoundEngine.shared.playError()
                    towerMessage = "¡\(actor.name) usó \(move.name), pero falló!"
                }
            case .boostAtk:
                actor.atkStage = min(4, actor.atkStage + 1)
                ChiptuneSoundEngine.shared.playLevelUp()
                towerMessage = "¡\(actor.name) usa \(move.name)! ¡ATK sube!"
            case .boostDefHeal:
                actor.isGuarding = true
                actor.defStage = min(4, actor.defStage + 1)
                let heal = max(4, Int(Double(actor.maxHP) * (actor.hasPassive(.aqua) ? 0.30 : 0.22)))
                actor.hp = min(actor.maxHP, actor.hp + heal)
                ChiptuneSoundEngine.shared.playPerfectBlock()
                towerMessage = "¡\(actor.name): GUARDIA +DEF +\(heal)PS!"
            case .healSelf:
                let heal = max(8, Int(Double(actor.maxHP) * 0.48))
                actor.hp = min(actor.maxHP, actor.hp + heal)
                ChiptuneSoundEngine.shared.playHappy()
                towerMessage = "¡\(actor.name) recupera +\(heal) PS!"
            default:
                towerMessage = "¡\(actor.name) se prepara!"
            }
            towerStepTimer = 0.88
        } else {
            // Classic Pokémon-style RPG Damage Formula (scales smoothly Lv.1 .. Lv.1000+!)
            let effAtk = Double(actor.atk) * stageMultiplier(actor.atkStage) * (actor.isBurned ? 0.80 : 1.0)
            let effDef = max(1.0, Double(target.def) * stageMultiplier(target.defStage))
            let stab: Double = (move.element == MoveElement.from(race: actor.race) || (actor.secondaryRace != nil && move.element == MoveElement.from(race: actor.secondaryRace!))) ? 1.25 : 1.0
            let typeEff = move.element.effectiveness(against: target.race, secondary: target.secondaryRace)
            let critChance = 10 + actor.critBonus + (move.effect == .highCrit ? 25 : 0) + (actor.hasPassive(.umbra) ? 15 : 0)
            let isCrit = Int.random(in: 0..<100) < critChance

            let lvlFactor = (2.0 * Double(actor.level) / 5.0) + 2.0
            let baseDmg = ((lvlFactor * Double(move.power) * (effAtk / effDef)) / 24.0) + 2.0
            var dmg = max(3, Int(baseDmg * stab * typeEff * (isCrit ? 1.45 : 1.0) * Double.random(in: 0.92...1.06)))
            if target.isGuarding { dmg = max(2, Int(Double(dmg) * 0.45)) }

            target.hp = max(0, target.hp - dmg)
            target.hurtFlashTimer = 0.24
            if step.isPlayer { towerPlayerAttackAnim = 0.26 } else { towerEnemyAttackAnim = 0.26 }

            if move.power >= 120 { ChiptuneSoundEngine.shared.playSpecial() }
            else { ChiptuneSoundEngine.shared.playHit() }

            var extraTag = ""
            if typeEff >= 2.0 { extraTag = " ¡SÚPER EFICAZ!" }
            else if typeEff <= 0.5 { extraTag = " Poco eficaz..." }
            else if isCrit { extraTag = " ¡CRÍTICO!" }

            // Secondary Move Effects (Burn, Paralyze, Poison, Sleep, Drain, -DEF)
            switch move.effect {
            case .burn:
                if target.hp > 0 && !target.isBurned && Int.random(in: 0..<100) < 35 {
                    target.isBurned = true; extraTag += " ¡Quemado!"
                }
            case .paralyze:
                if target.hp > 0 && !target.isParalyzed && Int.random(in: 0..<100) < 35 {
                    target.isParalyzed = true; extraTag += " ¡Paralizado!"
                }
            case .poison:
                if target.hp > 0 && !target.isPoisoned && Int.random(in: 0..<100) < 40 {
                    target.isPoisoned = true; extraTag += " ¡Envenenado!"
                }
            case .sleep:
                if target.hp > 0 && !target.isAsleep && Int.random(in: 0..<100) < 35 {
                    target.sleepTurns = Int.random(in: 2...3); extraTag += " ¡Dormido!"
                }
            case .drain:
                let heal = max(3, Int(Double(dmg) * 0.45))
                actor.hp = min(actor.maxHP, actor.hp + heal)
                extraTag += " +\(heal)PS"
            case .lowerDef:
                if target.hp > 0 && target.defStage > -2 {
                    target.defStage -= 1; extraTag += " -DEF"
                }
            default:
                break
            }

            towerMessage = "¡\(actor.name): \(move.name) (-\(dmg))!\(extraTag)"
            towerStepTimer = 0.98
        }

        if step.isPlayer {
            towerPlayer = actor
            towerEnemy = target
            towerHPBySlot[activePetIndex] = actor.hp
            towerStatusBySlot[activePetIndex] = (actor.isBurned, actor.isParalyzed, actor.isPoisoned)
            if pets.indices.contains(activePetIndex) { pets[activePetIndex].towerMoves = actor.towerMoves }
        } else {
            towerEnemy = actor
            towerPlayer = target
            towerHPBySlot[activePetIndex] = target.hp
            towerStatusBySlot[activePetIndex] = (target.isBurned, target.isParalyzed, target.isPoisoned)
        }
    }

    /// Independent Tower Leveling (DOES NOT change global pet.level!) + 80% shared Bits + Free Food every 10 floors!
    private func handleTowerFloorVictory() {
        let floor = towerFloor
        let isFoodMilestone = (!towerIsBeastChallenge && floor % 10 == 0)
        let isBoss = (!towerIsBeastChallenge && floor % 5 == 0)

        var p = pet
        if let cur = towerPlayer { p.towerMoves = cur.towerMoves }
        let prevTowerStage = p.towerStage
        let prevTowerSpecies = p.towerSpeciesName

        // Balanced RPG Tower EXP (scales sustainably Lv.1 -> Lv.1000+ with fair anti-farming on low floors!)
        let baseExp = 24.0 + Double(floor) * 11.5 + Double(floor * floor) / 28.0 + (isFoodMilestone ? 35.0 : (isBoss ? 15.0 : 0.0))
        let levelDelta = p.towerLevel - floor
        let expScale: Double
        if levelDelta > 3 {
            expScale = max(0.35, 1.0 - Double(levelDelta - 3) * 0.07)
        } else if levelDelta < -2 {
            expScale = min(1.18, 1.0 + Double(-levelDelta - 2) * 0.04)
        } else {
            expScale = 1.0
        }
        let towerExpGain = max(12, Int((baseExp * expScale).rounded()))
        p.towerExp += towerExpGain
        var learnedNewMove: TowerMove? = nil
        var towerLeveledUp = false
        while p.towerExp >= p.towerExpToNextLevel {
            p.towerExp -= p.towerExpToNextLevel
            p.towerLevel += 1
            towerLeveledUp = true
            if let candidate = TowerMoveLibrary.learnableMove(for: p.race, atTowerLevel: p.towerLevel),
               !p.effectiveTowerMoves.contains(where: { $0.moveId == candidate.id }) {
                if p.towerMoves.count < 4 {
                    p.towerMoves.append(EquippedTowerMove(moveId: candidate.id, currentPP: candidate.maxPP, maxPP: candidate.maxPP))
                } else {
                    learnedNewMove = candidate
                }
            }
        }
        let evolvedInTower = (p.towerStage > prevTowerStage)

        // Balanced RPG Bits (sublinear sqrt curve + sane cap, then REDUCED TO 80% for global economy!)
        let rawBits = (10.0 + Double(floor) * 1.4 + sqrt(Double(floor)) * 3.2 + (isFoodMilestone ? 18.0 : (isBoss ? 6.0 : 0.0))) * p.expAndBitsMultiplier
        let bitsCap: Double = isFoodMilestone ? 220.0 : 160.0
        let sharedBits = max(1, Int(Foundation.floor(min(bitsCap, rawBits) * 0.80)))
        p.bits += sharedBits

        var extraNotes: [String] = []

        if !towerIsBeastChallenge {
            p.towerTotalFloorsCleared += 1
            if floor > p.towerBestFloor { p.towerBestFloor = floor }

            // EVERY 10 FLOORS (Piso 10, 20, 30 ... 1000 ... ∞): FREE FOOD REWARD into Pantry!
            if isFoodMilestone {
                let rewardFoods: [FoodType] = [.ramen, .protein, .mysticFruit, .vitaminX]
                let wonFood = rewardFoods[((floor / 10) - 1) % rewardFoods.count]
                addFreeFood(wonFood, count: floor >= 100 ? 2 : 1)
                extraNotes.append("🎁 +\(floor >= 100 ? 2 : 1) \(wonFood.name) GRATIS!")
                recordMemory(icon: "🏰", text: "Superó Piso \(floor) de la Torre (Nv.Torre \(p.towerLevel)) y ganó \(wonFood.name)")
                // Full PP refill at every 10-floor checkpoint!
                for i in p.towerMoves.indices { p.towerMoves[i].currentPP = p.towerMoves[i].maxPP }
            }
        } else {
            extraNotes.append("¡Venciste a tu Bestia de Torre!")
        }

        pet = p
        advanceDailyQuest(.winBattles)

        towerSessionExp += towerExpGain
        towerSessionBits += sharedBits
        towerSessionFloors += 1

        // Post-victory HP rule: restore UP TO 80% ONLY if current HP is below 80%!
        // If already at 80% or higher, HP is NOT restored (kept untouched).
        let newMaxHP = p.towerRPGStats().hp
        let cap80HP = max(1, Int(Foundation.floor(Double(newMaxHP) * 0.80)))
        let prevHP = min(newMaxHP, towerPlayer?.hp ?? newMaxHP)
        if prevHP < cap80HP {
            towerHPBySlot[activePetIndex] = cap80HP
            towerLastHealNote = "PS curados al 80% (\(cap80HP)/\(newMaxHP))"
        } else {
            towerHPBySlot[activePetIndex] = prevHP
            towerLastHealNote = "PS ≥80% (\(prevHP)/\(newMaxHP) • no cura)"
        }
        for (idx, hp) in towerHPBySlot where idx != activePetIndex && pets.indices.contains(idx) && hp > 0 {
            let maxH = pets[idx].towerRPGStats().hp
            let benchCap = max(1, Int(Foundation.floor(Double(maxH) * 0.80)))
            if hp < benchCap { towerHPBySlot[idx] = benchCap }
        }

        var summary = "+\(towerExpGain) XP Torre • +\(sharedBits)B (80%)"
        if evolvedInTower {
            summary += "\n✨ ¡EVO TORRE: \(prevTowerSpecies) → \(p.towerSpeciesName) (\(p.towerStage.title))!"
            recordMemory(icon: "✨", text: "Evolucionó en Torre a \(p.towerSpeciesName) (Nv.T \(p.towerLevel), solo en Torre)")
        } else if towerLeveledUp {
            summary += "\n▲ ¡NV. TORRE \(p.towerLevel)! (Global sin cambios)"
        }
        if !extraNotes.isEmpty { summary += "\n" + extraNotes.joined(separator: " • ") }
        towerLastFloorSummary = summary

        if evolvedInTower {
            ChiptuneSoundEngine.shared.playEvolution()
        } else {
            ChiptuneSoundEngine.shared.playVictory()
        }
        saveGame()

        if let newMove = learnedNewMove {
            pendingLearnMove = newMove
            let advice = TowerMoveLibrary.evaluateMoveReplacement(
                newMove: newMove,
                currentMoves: p.effectiveTowerMoves,
                race: p.race,
                secondaryRace: p.towerActiveFusionId != nil ? p.secondaryFusionRace : nil
            )
            menuCursor = advice.recommendedSlotIndex
            screen = .battleTowerLearnMove
        } else if towerIsBeastChallenge {
            exitBattleTower(won: true)
        } else {
            menuCursor = 0
            screen = .battleTowerFloorClear
        }
    }

    func confirmLearnTowerMove(replaceIndex: Int) {
        guard let newMove = pendingLearnMove else {
            screen = towerIsBeastChallenge ? .home : .battleTowerFloorClear
            return
        }
        if replaceIndex >= 0 && replaceIndex < 4 {
            var p = pet
            if p.towerMoves.isEmpty { p.towerMoves = TowerMoveLibrary.starterMoves(for: p.race) }
            let eq = EquippedTowerMove(moveId: newMove.id, currentPP: newMove.maxPP, maxPP: newMove.maxPP)
            if replaceIndex < p.towerMoves.count {
                p.towerMoves[replaceIndex] = eq
            } else {
                p.towerMoves.append(eq)
            }
            pet = p
            ChiptuneSoundEngine.shared.playLevelUp()
            showBanner("¡Aprendió \(newMove.name)!", duration: 2.4)
            saveGame()
        } else {
            ChiptuneSoundEngine.shared.playButtonC()
            showBanner("No aprendió \(newMove.name)", duration: 1.8)
        }
        pendingLearnMove = nil
        menuCursor = 0
        screen = towerIsBeastChallenge ? .home : .battleTowerFloorClear
    }

    private func handleTowerPlayerFainted() {
        towerHPBySlot[activePetIndex] = 0
        if !availableTowerSwitchSlots.isEmpty {
            ChiptuneSoundEngine.shared.playError()
            towerMessage = "¡\(pet.displayName) cayó! Elige relevo:"
            towerSubMenu = .switchPet
            towerCursor = 0
            return
        }
        ChiptuneSoundEngine.shared.playError()
        exitBattleTower(won: false)
    }

    func towerPostBattlePrice(for item: ShopItemType) -> Int {
        switch item {
        case .hpPotion:     return 25
        case .energyCell:   return 30
        case .antiParalyze, .burnHeal, .antidote, .awakening: return 15
        default:            return item.cost
        }
    }

    func buyTowerPostBattleItem(_ item: ShopItemType) {
        guard !pets.isEmpty else { return }
        let cost = towerPostBattlePrice(for: item)
        guard pet.bits >= cost else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Faltan Bits (tienes \(pet.bits)B)", duration: 1.8)
            return
        }
        var p = pet
        p.bits -= cost
        pet = p
        inventory[item.rawValue, default: 0] += 1
        let owned = itemCount(item)
        let label = item == .energyCell ? "Batería PP" : item.title
        ChiptuneSoundEngine.shared.playHappy()
        showBanner("¡Compraste \(label)! (x\(owned))", duration: 1.8)
        saveGame()
    }

    /// Resets ALL Battle Tower progress for the active pet:
    /// Tower Level -> 1, EXP -> 0, Best Floor -> 0, Learned Moves -> starter moves only, and Money -> 0B.
    /// Does NOT touch the virtual pet's global level or evolution outside the Tower!
    func resetBattleTowerProgress() {
        guard !pets.isEmpty else { return }
        var p = pet
        p.towerLevel = 1
        p.towerExp = 0
        p.towerBestFloor = 0
        p.towerTotalFloorsCleared = 0
        p.towerMoves = TowerMoveLibrary.starterMoves(for: p.race)
        p.bits = 0
        pet = p

        towerFloor = 1
        towerSessionExp = 0
        towerSessionBits = 0
        towerSessionFloors = 0
        towerHPBySlot = [:]
        towerStatusBySlot = [:]
        pendingLearnMove = nil
        menuCursor = 0
        screen = .battleTowerMenu
        ChiptuneSoundEngine.shared.playError()
        showBanner("¡Torre reiniciada: Nv.T 1, movs. base y 0B!", duration: 2.8)
        saveGame()
    }

    private func advanceToNextTowerFloor() {
        towerFloor += 1
        spawnTowerFloor(towerFloor)
        screen = .battleTowerActive
    }

    private func exitBattleTower(won: Bool) {
        let floors = towerSessionFloors
        screen = .home
        selectedIcon = nil
        if towerIsBeastChallenge {
            showBanner(won ? "¡Venciste a tu Bestia! +\(towerSessionBits)B" : "Tu Bestia fue demasiado fuerte...", duration: 3.0)
        } else if floors > 0 {
            showBanner("Torre: \(floors) pisos • Nv.T \(pet.towerLevel) • +\(towerSessionBits)B", duration: 3.4)
        } else {
            showBanner("Saliste de la Torre de Batalla", duration: 1.8)
        }
        towerIsBeastChallenge = false
        saveGame()
    }

    // MARK: - EXP, Level Up (+1 SP) & Paced Non-Linear Evolution

    @discardableResult
    func grantExp(_ amount: Int, silent: Bool = false) -> Bool {
        guard !pets.isEmpty, pet.stage != .egg else { return false }
        var p = pet
        p.exp += amount
        var leveled = false
        while p.exp >= p.expToNextLevel {
            p.exp -= p.expToNextLevel
            p.level += 1
            p.skillPoints += 1 // Earn +1 Skill Point every level!
            leveled = true
        }
        pet = p
        if leveled && !silent {
            ChiptuneSoundEngine.shared.playLevelUp()
            showBanner("¡NIVEL \(p.level)! (+1 SP)", duration: 2.6)
        }
        return leveled
    }

    func checkEvolutionTrigger() {
        guard !pets.isEmpty, pet.canEvolve(pace: settings.evolutionPace), let next = pet.stage.next else { return }
        let current = pet.stage
        let chosenBranch = next >= .champion ? pet.projectedBranch : pet.branch
        sendMacNotification(
            title: "Retro-Gotchi • ¡Evolución Lista!",
            body: "\(pet.displayName) está evolucionando a etapa \(next.title)!"
        )
        evoAnimTimer = 0
        evoFlashToggle = false
        screen = .evolutionSequence(from: current, to: next, newBranch: chosenBranch, fusionId: nil)
        ChiptuneSoundEngine.shared.playEvolution()
    }

    private func updateEvolutionSequence(dt: Double, from: EvolutionStage, to: EvolutionStage, newBranch: EvolutionBranch, fusionId: String?) {
        evoAnimTimer += dt
        let flashSpeed = evoAnimTimer < 1.8 ? 0.14 : 0.08
        evoFlashToggle = Int(evoAnimTimer / flashSpeed) % 2 == 0

        if evoAnimTimer >= 3.2 {
            var p = pet
            p.stage = to
            if let fId = fusionId {
                p.fusionId = fId
            } else if to >= .champion {
                p.branch = newBranch
            }
            p.energy = 100
            p.happiness = 100
            pet = p
            registerDex(for: p)

            if fusionId != nil {
                recordMemory(icon: "✨", text: "¡Fusión Oculta desbloqueada: \(p.speciesName)!")
                unlockAchievement(.fusionMaster)
            } else if to == .champion {
                recordMemory(icon: "⚔️", text: "Evolucionó a \(p.speciesName) (Rama \(newBranch.title))")
                unlockAchievement(.firstChampion)
            } else if to == .mega {
                recordMemory(icon: "👑", text: "¡Alcanzó forma MEGA: \(p.speciesName) (\(newBranch.title))!")
                unlockAchievement(.firstMega)
            } else {
                recordMemory(icon: "🌟", text: "Evolucionó a Novato: \(p.speciesName)")
            }

            screen = .home
            selectedIcon = nil
            heartParticles = 5
            heartTimer = 2.0
            let suffix = fusionId != nil ? " (FUSIÓN OCULTA!)" : (to >= .champion ? " (\(newBranch.title))" : "")
            showBanner("¡Evolucionó a \(p.speciesName)\(suffix)!", duration: 4.0)
            ChiptuneSoundEngine.shared.playVictory()
            saveGame()
        }
    }

    // MARK: - Mini-Games

    private func startMiniGame(_ choice: MiniGameChoice) {
        guard pet.energy >= 10 else {
            ChiptuneSoundEngine.shared.playError()
            showBanner("Sin energía. ¡A dormir!", duration: 2.0)
            return
        }
        ChiptuneSoundEngine.shared.playButtonB()
        var p = pet
        p.energy = max(0, p.energy - 9)
        p.weight = max(5, p.weight - 1)
        p.miniGamesPlayed += 1
        pet = p
        advanceDailyQuest(.playMiniGames)

        switch choice {
        case .powerStrike:
            powerCursor = 0.05; powerDir = 1.0; powerRound = 1; powerScore = 0
            powerLastResult = "¡Pulsa B en el centro!"; powerPauseTimer = 0
            screen = .miniGamePower
        case .meteorDodge:
            dodgePlayerX = 0.5; dodgeObjects = []; dodgeTimeLeft = 18.0; dodgeScore = 0
            dodgeLives = 3; dodgeSpawnTimer = 0.4; dodgeHitFlash = 0
            screen = .miniGameDodge
        case .guessDirection:
            guessRound = 1; guessWins = 0; guessPetFacing = 0
            guessStatusText = "¿A dónde mira? A/C"; guessPauseTimer = 0
            screen = .miniGameGuess
        }
    }

    private func updateMiniGamePower(dt: Double) {
        if powerPauseTimer > 0 {
            powerPauseTimer -= dt
            if powerPauseTimer <= 0 {
                if powerRound >= 5 { finishPowerStrike() }
                else { powerRound += 1; powerLastResult = "Ronda \(powerRound)/5 • ¡Pulsa B!" }
            }
            return
        }
        let speed = 1.15 + Double(powerRound) * 0.22
        powerCursor += powerDir * speed * dt
        if powerCursor >= 1.0 { powerCursor = 1.0; powerDir = -1.0 }
        else if powerCursor <= 0.0 { powerCursor = 0.0; powerDir = 1.0 }
    }

    private func triggerPowerStrike() {
        guard powerPauseTimer <= 0 else { return }
        let dist = abs(powerCursor - 0.5)
        if dist <= 0.09 { powerScore += 30; powerLastResult = "¡¡CRÍTICO +30!!"; ChiptuneSoundEngine.shared.playPerfectBlock() }
        else if dist <= 0.22 { powerScore += 16; powerLastResult = "¡BUEN GOLPE +16!"; ChiptuneSoundEngine.shared.playHit() }
        else { powerScore += 5; powerLastResult = "ROCE +5"; ChiptuneSoundEngine.shared.playError() }
        powerPauseTimer = 0.75
    }

    private func finishPowerStrike() {
        var p = pet
        let atkGain = powerScore >= 90 ? 2 : 1
        let expGain = Int(Double(15 + powerScore / 5) * p.expAndBitsMultiplier)
        let bitsGain = Int(Double(12 + powerScore / 6) * p.expAndBitsMultiplier)
        p.bonusATK += atkGain
        p.happiness = min(100, p.happiness + 18)
        p.bits += bitsGain
        pet = p
        let _ = grantExp(expGain, silent: true)
        ChiptuneSoundEngine.shared.playVictory()
        screen = .home; selectedIcon = nil
        showBanner("¡+\(atkGain) ATK • +\(expGain) EXP • +\(bitsGain)B!", duration: 3.2)
        saveGame()
        checkEvolutionTrigger()
    }

    private func updateMiniGameDodge(dt: Double) {
        if dodgeHitFlash > 0 { dodgeHitFlash = max(0, dodgeHitFlash - dt) }
        dodgeTimeLeft -= dt
        if dodgeTimeLeft <= 0 || dodgeLives <= 0 { finishMeteorDodge(); return }

        dodgeSpawnTimer -= dt
        if dodgeSpawnTimer <= 0 {
            dodgeSpawnTimer = Double.random(in: 0.34...0.62)
            let isStar = Int.random(in: 0..<100) < 35
            dodgeObjects.append(FallingObject(
                x: Double.random(in: 0.10...0.90), y: 0.0,
                speed: isStar ? Double.random(in: 0.48...0.68) : Double.random(in: 0.55...0.85),
                isStar: isStar
            ))
        }

        var remaining: [FallingObject] = []
        for var obj in dodgeObjects {
            obj.y += obj.speed * dt
            if obj.y >= 0.78 && obj.y <= 0.94 && abs(obj.x - dodgePlayerX) < 0.13 {
                if obj.isStar { dodgeScore += 20; ChiptuneSoundEngine.shared.playHappy() }
                else { dodgeLives -= 1; dodgeHitFlash = 0.35; ChiptuneSoundEngine.shared.playHit() }
                continue
            }
            if obj.y < 1.05 { remaining.append(obj) }
            else if !obj.isStar { dodgeScore += 3 }
        }
        dodgeObjects = remaining
    }

    private func finishMeteorDodge() {
        var p = pet
        let total = dodgeScore + (dodgeLives > 0 ? 25 : 0)
        let spdGain = total >= 80 ? 2 : 1
        let expGain = Int(Double(15 + total / 5) * p.expAndBitsMultiplier)
        let bitsGain = Int(Double(12 + total / 6) * p.expAndBitsMultiplier)
        p.bonusSPD += spdGain
        p.happiness = min(100, p.happiness + 20)
        p.bits += bitsGain
        pet = p
        let _ = grantExp(expGain, silent: true)
        ChiptuneSoundEngine.shared.playVictory()
        screen = .home; selectedIcon = nil
        showBanner("¡+\(spdGain) SPD • +\(expGain) EXP • +\(bitsGain)B!", duration: 3.2)
        saveGame()
        checkEvolutionTrigger()
    }

    private func updateMiniGameGuess(dt: Double) {
        if guessPauseTimer > 0 {
            guessPauseTimer -= dt
            if guessPauseTimer <= 0 {
                if guessRound >= 5 { finishGuessDirection() }
                else { guessRound += 1; guessPetFacing = 0; guessStatusText = "Ronda \(guessRound)/5 • A=Izq C=Der" }
            }
        }
    }

    private func submitGuess(choiceLeft: Bool) {
        guard guessPauseTimer <= 0 else { return }
        let actualLeft = Bool.random()
        guessPetFacing = actualLeft ? -1 : 1
        if choiceLeft == actualLeft {
            guessWins += 1
            guessStatusText = "¡ACERTASTE! (\(guessWins)/\(guessRound))"
            ChiptuneSoundEngine.shared.playHappy()
        } else {
            guessStatusText = "¡FALLASTE!"
            ChiptuneSoundEngine.shared.playError()
        }
        guessPauseTimer = 0.85
    }

    private func finishGuessDirection() {
        var p = pet
        let defGain = guessWins >= 3 ? 2 : 1
        let expGain = Int(Double(12 + guessWins * 6) * p.expAndBitsMultiplier)
        let bitsGain = Int(Double(10 + guessWins * 6) * p.expAndBitsMultiplier)
        p.bonusDEF += defGain
        p.happiness = min(100, p.happiness + 22)
        p.bits += bitsGain
        pet = p
        let _ = grantExp(expGain, silent: true)
        ChiptuneSoundEngine.shared.playVictory()
        screen = .home; selectedIcon = nil
        showBanner("¡\(guessWins)/5! +\(defGain) DEF • +\(bitsGain)B", duration: 3.0)
        saveGame()
        checkEvolutionTrigger()
    }

    // MARK: - Turn-Based RPG Combat + Race Passives + Battle Items + 5-Round Tournament Cup

    private func startBattleVSAI(difficulty: AIDifficulty) {
        ChiptuneSoundEngine.shared.playSpecial()
        battleMode = .vsAI(difficulty: difficulty)
        tournamentCarryHP = nil

        var p = pet
        p.energy = max(0, p.energy - 12)
        pet = p

        let playerFighter = makeFighter(from: p)
        let rivalRace = PetRace.allCases.randomElement() ?? .umbra
        let rivalBranch = EvolutionBranch.allCases.randomElement() ?? .warrior

        let aiLevel: Int
        let scale: Double
        switch difficulty {
        case .rookie:   aiLevel = max(2, p.level - 1); scale = 0.86
        case .champion: aiLevel = max(6, p.level + 1); scale = 1.00
        case .mega:     aiLevel = max(11, p.level + 3); scale = 1.14
        case .boss:     aiLevel = max(14, p.level + 5); scale = 1.28
        }

        let aiPet = PetState.opponentFighter(race: rivalRace, stage: difficulty.enemyStage, branch: rivalBranch, level: aiLevel)
        var enemyFighter = makeFighter(from: aiPet)
        enemyFighter.name = difficulty == .boss
            ? "OMEGA \(rivalRace.speciesName(for: .mega, branch: rivalBranch).uppercased())"
            : rivalRace.speciesName(for: difficulty.enemyStage, branch: rivalBranch)
        enemyFighter.maxHP = Int(Double(enemyFighter.maxHP) * scale)
        enemyFighter.hp = enemyFighter.maxHP
        enemyFighter.atk = Int(Double(enemyFighter.atk) * scale)
        enemyFighter.def = Int(Double(enemyFighter.def) * scale)

        setupTurnBattle(f1: playerFighter, f2: enemyFighter)
    }

    private func startTournamentCup(round: Int = 1) {
        ChiptuneSoundEngine.shared.playSpecial()
        battleMode = .tournamentCup(round: round)

        if round == 1 {
            var p = pet
            p.energy = max(0, p.energy - 14)
            pet = p
            tournamentCarryHP = nil
        }

        var playerFighter = makeFighter(from: pet)
        if let carry = tournamentCarryHP {
            // Heal 35% maxHP between rounds
            let recovered = min(playerFighter.maxHP, carry + Int(Double(playerFighter.maxHP) * 0.35))
            playerFighter.hp = max(1, recovered)
        }

        let rivalRace = PetRace.allCases.randomElement() ?? .pyro
        let rivalBranch = EvolutionBranch.allCases.randomElement() ?? .warrior
        let stage: EvolutionStage = round <= 2 ? .rookie : (round <= 4 ? .champion : .mega)
        let scale = 0.78 + Double(round) * 0.10
        let lvl = max(2, pet.level - 2 + round)
        let fusionId: String? = (round == 5) ? FusionCatalog.allRecipes.randomElement()?.id : nil

        let aiPet = PetState.opponentFighter(race: rivalRace, stage: stage, branch: rivalBranch, level: lvl, fusionId: fusionId)
        var enemyFighter = makeFighter(from: aiPet)
        if round == 5 { enemyFighter.name = "REY \(enemyFighter.name.uppercased())" }
        enemyFighter.maxHP = Int(Double(enemyFighter.maxHP) * scale)
        enemyFighter.hp = enemyFighter.maxHP
        enemyFighter.atk = Int(Double(enemyFighter.atk) * scale)
        enemyFighter.def = Int(Double(enemyFighter.def) * scale)

        setupTurnBattle(f1: playerFighter, f2: enemyFighter)
        battleLogText = "COPA R\(round)/5 • \(playerFighter.name)"
    }

    private func startBattleVSLocal2P(p2Race: PetRace) {
        ChiptuneSoundEngine.shared.playSpecial()
        tournamentCarryHP = nil
        let p = pet
        let p2Stage = p.stage == .egg ? .rookie : p.stage
        let p2Branch = p.stage >= .champion ? p.branch : .warrior
        let p2Pet = PetState.opponentFighter(race: p2Race, stage: p2Stage, branch: p2Branch, level: p.level)
        let f2 = makeFighter(from: p2Pet)

        battleMode = .vsLocalP2(p2Race: p2Race, p2Stage: p2Stage, p2Branch: p2Branch, p2Name: f2.name)
        setupTurnBattle(f1: makeFighter(from: p), f2: f2)
    }

    private func setupTurnBattle(f1: BattleFighter, f2: BattleFighter) {
        p1Fighter = f1
        p2Fighter = f2
        turnNumber = 1
        turnPhase = .player1Select
        battleActionCursor = 0
        pendingP1Action = nil
        turnQueue = []
        turnStepTimer = 0
        projectiles = []
        combatTexts = []
        screenShake = 0
        battleResult = nil
        battleLogText = "T1 • Turno de \(f1.name)"
        screen = .battleActive
    }

    private func makeFighter(from p: PetState) -> BattleFighter {
        BattleFighter(
            name: p.displayName,
            race: p.race,
            secondaryRace: p.secondaryFusionRace,
            fusionId: p.fusionId,
            stage: p.stage,
            branch: p.branch,
            level: p.level,
            maxHP: p.maxHP,
            hp: p.maxHP,
            atk: p.attack,
            def: p.defense,
            spd: p.speed,
            critBonus: p.skillRank(.swiftReflex) * 3,
            specialMult: p.specialPowerMultiplier,
            energy: 30
        )
    }

    /// Use HP Potion or Energy Cell directly during P1's battle turn!
    func useBattleItem(_ item: ShopItemType) {
        guard screen == .battleActive, turnPhase == .player1Select, var f1 = p1Fighter else { return }
        guard itemCount(item) > 0 else {
            ChiptuneSoundEngine.shared.playError()
            battleLogText = "¡Sin \(item.title)!"
            return
        }
        addItem(item, count: -1)
        if item == .hpPotion {
            let heal = max(12, Int(Double(f1.maxHP) * 0.45))
            f1.hp = min(f1.maxHP, f1.hp + heal)
            combatTexts.append(FloatingCombatText(text: "POCIÓN +\(heal)HP", x: 0.24, y: 0.38, color: .green))
            battleLogText = "¡Usaste Poción HP (+\(heal))!"
        } else if item == .energyCell {
            f1.energy = min(100, f1.energy + 65)
            combatTexts.append(FloatingCombatText(text: "+65% ENERGÍA", x: 0.24, y: 0.38, color: .cyan))
            battleLogText = "¡Batería EN (+65%)!"
        }
        p1Fighter = f1
        ChiptuneSoundEngine.shared.playHappy()
        saveGame()
    }

    func selectTurnAction(_ action: BattleAction) {
        guard screen == .battleActive else { return }

        if turnPhase == .player1Select {
            guard let f1 = p1Fighter else { return }
            if action == .special && !f1.canSpecial {
                ChiptuneSoundEngine.shared.playError()
                battleLogText = "¡Necesitas 100% Energía!"
                return
            }
            ChiptuneSoundEngine.shared.playButtonB()
            pendingP1Action = action

            switch battleMode {
            case .vsAI(let diff):
                beginTurnResolution(p1Action: action, p2Action: chooseAIAction(smartness: diff == .rookie ? 35 : (diff == .champion ? 60 : 85)))
            case .tournamentCup(let round):
                beginTurnResolution(p1Action: action, p2Action: chooseAIAction(smartness: 30 + round * 13))
            case .vsMySlot:
                beginTurnResolution(p1Action: action, p2Action: chooseAIAction(smartness: 70))
            case .vsLocalP2:
                turnPhase = .player2Select
                battleActionCursor = 0
                battleLogText = "T\(turnNumber) • Turno J2 (\(p2Fighter?.name ?? "P2"))"
            }
        } else if turnPhase == .player2Select {
            guard let f2 = p2Fighter else { return }
            if action == .special && !f2.canSpecial {
                ChiptuneSoundEngine.shared.playError()
                battleLogText = "¡J2 necesita 100% Energía!"
                return
            }
            ChiptuneSoundEngine.shared.playButtonB()
            beginTurnResolution(p1Action: pendingP1Action ?? .attack, p2Action: action)
        }
    }

    private func chooseAIAction(smartness: Int) -> BattleAction {
        guard let ai = p2Fighter, let player = p1Fighter else { return .attack }
        if ai.canSpecial { return .special }
        if (player.isCharged || player.canSpecial) && Int.random(in: 0..<100) < smartness / 2 { return .guardStance }
        if ai.energy < 65 && !ai.isCharged && Int.random(in: 0..<100) < 28 { return .charge }
        if ai.hpRatio < 0.38 && Int.random(in: 0..<100) < 30 { return .guardStance }
        return .attack
    }

    private func beginTurnResolution(p1Action: BattleAction, p2Action: BattleAction) {
        guard var f1 = p1Fighter, var f2 = p2Fighter else { return }
        f1.isGuarding = false
        f2.isGuarding = false
        p1Fighter = f1
        p2Fighter = f2

        let p1Priority = (p1Action == .guardStance ? 1000 : 0) + f1.spd + Int.random(in: 0...2)
        let p2Priority = (p2Action == .guardStance ? 1000 : 0) + f2.spd + Int.random(in: 0...2)

        if p1Priority >= p2Priority {
            turnQueue = [TurnQueuedAction(isP1: true, action: p1Action), TurnQueuedAction(isP1: false, action: p2Action)]
        } else {
            turnQueue = [TurnQueuedAction(isP1: false, action: p2Action), TurnQueuedAction(isP1: true, action: p1Action)]
        }

        turnPhase = .executingTurn
        turnStepTimer = 0.08
    }

    private func executeNextTurnStep() {
        guard !turnQueue.isEmpty else {
            // Apply end-of-turn Pyro Burn passive!
            if var f1 = p1Fighter, f1.isBurned, f1.hp > 0 {
                let burnDmg = max(3, Int(Double(f1.maxHP) * 0.06))
                f1.hp = max(0, f1.hp - burnDmg)
                f1.isBurned = false
                p1Fighter = f1
                combatTexts.append(FloatingCombatText(text: "QUEMADURA -\(burnDmg)", x: 0.24, y: 0.36, color: .orange))
            }
            if var f2 = p2Fighter, f2.isBurned, f2.hp > 0 {
                let burnDmg = max(3, Int(Double(f2.maxHP) * 0.06))
                f2.hp = max(0, f2.hp - burnDmg)
                f2.isBurned = false
                p2Fighter = f2
                combatTexts.append(FloatingCombatText(text: "QUEMADURA -\(burnDmg)", x: 0.76, y: 0.36, color: .orange))
            }

            if (p1Fighter?.hp ?? 0) <= 0 || (p2Fighter?.hp ?? 0) <= 0 {
                concludeBattle(p1Won: (p2Fighter?.hp ?? 0) <= 0)
                return
            }

            turnNumber += 1
            if var f1 = p1Fighter { f1.isGuarding = false; p1Fighter = f1 }
            if var f2 = p2Fighter { f2.isGuarding = false; p2Fighter = f2 }
            turnPhase = .player1Select
            battleActionCursor = 0
            battleLogText = "T\(turnNumber) • Turno de \(p1Fighter?.name ?? pet.displayName)"
            return
        }

        let step = turnQueue.removeFirst()
        guard var actor = step.isP1 ? p1Fighter : p2Fighter,
              let target = step.isP1 ? p2Fighter : p1Fighter else { return }

        if actor.hp <= 0 || target.hp <= 0 { turnQueue.removeAll(); return }
        let actorX = step.isP1 ? 0.24 : 0.76

        switch step.action {
        case .attack:
            actor.lungeTimer = 0.24
            actor.energy = min(100, actor.energy + 28)
            let chargeMult = actor.isCharged ? 1.38 : 1.0
            actor.isCharged = false

            let elem = actor.race.elementalMultiplier(against: target.race)
            let raw = max(6.0, (Double(actor.atk) * 1.25 - Double(target.def) * 0.40) * elem * chargeMult)
            // Umbra Passive: +18% Crit!
            let critChance = 12 + actor.spd / 4 + actor.critBonus + (actor.hasPassive(.umbra) ? 18 : 0)
            let isCrit = Int.random(in: 0..<100) < critChance
            var dmg = max(4, Int(raw * (isCrit ? 1.40 : 1.0) * Double.random(in: 0.94...1.06)))

            // Volt Passive: 25% Double Spark bonus (+35% damage)
            if actor.hasPassive(.volt) && Int.random(in: 0..<100) < 25 {
                dmg = Int(Double(dmg) * 1.35)
                combatTexts.append(FloatingCombatText(text: "⚡CHISPA x2!", x: actorX, y: 0.36, color: .yellow))
            }

            battleLogText = "¡\(actor.name) ataca!"
            ChiptuneSoundEngine.shared.playButtonA()

            projectiles.append(BattleProjectile(
                x: actorX, fromP1: step.isP1, race: actor.race,
                isSpecial: false, isCounter: false,
                onImpactDamage: dmg, isCrit: isCrit, isEffective: elem > 1.05, speed: 1.55
            ))
            turnStepTimer = 1.05

        case .guardStance:
            actor.isGuarding = true
            // Aqua Passive: Marea Curativa heals 18% HP instead of 10%!
            let healPct = actor.hasPassive(.aqua) ? 0.18 : 0.10
            let healAmt = max(4, Int(Double(actor.maxHP) * healPct))
            actor.hp = min(actor.maxHP, actor.hp + healAmt)
            actor.energy = min(100, actor.energy + 35)
            battleLogText = actor.hasPassive(.aqua) ? "¡\(actor.name): Marea Guard!" : "¡\(actor.name) sube GUARDIA!"
            ChiptuneSoundEngine.shared.playPerfectBlock()

            combatTexts.append(FloatingCombatText(text: "GUARD +\(healAmt)HP", x: actorX, y: 0.42, color: .cyan))
            turnStepTimer = 0.85

        case .charge:
            actor.isCharged = true
            actor.chargeGlowTimer = 0.45
            actor.energy = min(100, actor.energy + 55)
            battleLogText = "¡\(actor.name) CARGA poder!"
            ChiptuneSoundEngine.shared.playLevelUp()

            combatTexts.append(FloatingCombatText(text: "¡CARGADO! +EN", x: actorX, y: 0.42, color: .yellow))
            turnStepTimer = 0.85

        case .special:
            actor.energy = 0
            actor.lungeTimer = 0.30
            let chargeMult = actor.isCharged ? 1.32 : 1.0
            actor.isCharged = false

            let elem = actor.race.elementalMultiplier(against: target.race)
            let raw = max(14.0, (Double(actor.atk) * 2.45 - Double(target.def) * 0.25) * elem * chargeMult * actor.specialMult)
            let dmg = max(14, Int(raw * Double.random(in: 0.96...1.08)))

            battleLogText = "★ \(actor.name): \(actor.specialMoveLabel)!"
            screenShake = 0.26
            ChiptuneSoundEngine.shared.playSpecial()

            projectiles.append(BattleProjectile(
                x: actorX, fromP1: step.isP1, race: actor.race,
                isSpecial: true, isCounter: false,
                onImpactDamage: dmg, isCrit: false, isEffective: elem > 1.05, speed: 1.75
            ))
            turnStepTimer = 1.22
        }

        if step.isP1 { p1Fighter = actor } else { p2Fighter = actor }
    }

    private func updateBattle(dt: Double) {
        guard var f1 = p1Fighter, var f2 = p2Fighter else { return }

        f1.hurtFlashTimer = max(0, f1.hurtFlashTimer - dt)
        f1.lungeTimer = max(0, f1.lungeTimer - dt)
        f1.chargeGlowTimer = max(0, f1.chargeGlowTimer - dt)
        f2.hurtFlashTimer = max(0, f2.hurtFlashTimer - dt)
        f2.lungeTimer = max(0, f2.lungeTimer - dt)
        f2.chargeGlowTimer = max(0, f2.chargeGlowTimer - dt)
        if screenShake > 0 { screenShake = max(0, screenShake - dt) }

        var surviving: [BattleProjectile] = []
        for var proj in projectiles {
            proj.x += (proj.fromP1 ? proj.speed : -proj.speed) * dt
            if proj.fromP1 && proj.x >= 0.76 {
                applyTurnImpact(proj: proj, target: &f2, attacker: &f1, targetIsP1: false)
            } else if !proj.fromP1 && proj.x <= 0.24 {
                applyTurnImpact(proj: proj, target: &f1, attacker: &f2, targetIsP1: true)
            } else if proj.x > 0.0 && proj.x < 1.0 {
                surviving.append(proj)
            }
        }
        projectiles = surviving

        combatTexts = combatTexts.compactMap { txt in
            var copy = txt
            copy.age += dt
            copy.y -= dt * 0.19
            return copy.age < copy.maxAge ? copy : nil
        }

        p1Fighter = f1
        p2Fighter = f2

        if (f1.hp <= 0 || f2.hp <= 0) && projectiles.isEmpty {
            turnQueue.removeAll()
            concludeBattle(p1Won: f2.hp <= 0)
            return
        }

        if turnPhase == .executingTurn && projectiles.isEmpty {
            turnStepTimer -= dt
            if turnStepTimer <= 0 { executeNextTurnStep() }
        }
    }

    private func applyTurnImpact(proj: BattleProjectile, target: inout BattleFighter, attacker: inout BattleFighter, targetIsP1: Bool) {
        let hitX = targetIsP1 ? 0.24 : 0.76
        let atkX = targetIsP1 ? 0.76 : 0.24

        if target.isGuarding && !proj.isCounter {
            let reduced = max(2, Int(Double(proj.onImpactDamage) * 0.40))
            target.hp = max(0, target.hp - reduced)
            target.hurtFlashTimer = 0.18
            ChiptuneSoundEngine.shared.playPerfectBlock()

            combatTexts.append(FloatingCombatText(text: "BLOQ -\(reduced)", x: hitX, y: 0.44, color: .cyan))

            if target.hp > 0 {
                let counterDmg = max(5, Int(Double(target.atk) * 0.65))
                battleLogText = "¡\(target.name) CONTRAATACA!"
                projectiles.append(BattleProjectile(
                    x: hitX, fromP1: targetIsP1, race: target.race,
                    isSpecial: false, isCounter: true,
                    onImpactDamage: counterDmg, isCrit: false, isEffective: false, speed: 2.0
                ))
                turnStepTimer = max(turnStepTimer, 0.85)
            }
        } else {
            let dealt = proj.onImpactDamage
            target.hp = max(0, target.hp - dealt)
            target.hurtFlashTimer = 0.24
            if proj.isSpecial || proj.isCrit { screenShake = 0.24 }
            ChiptuneSoundEngine.shared.playHit()

            var tag = "-\(dealt)"
            if proj.isCounter { tag = "CONTRA -\(dealt)" }
            else if proj.isCrit { tag = "¡CRIT -\(dealt)!" }
            else if proj.isEffective { tag = "EFICAZ -\(dealt)" }

            combatTexts.append(FloatingCombatText(
                text: tag, x: hitX, y: 0.44,
                color: proj.isSpecial ? .orange : (proj.isCrit ? .yellow : .red)
            ))

            // RACE PASSIVES ON HIT!
            if !proj.isCounter {
                // Pyro Passive: Burn target!
                if attacker.hasPassive(.pyro) && target.hp > 0 && Int.random(in: 0..<100) < 45 {
                    target.isBurned = true
                }
                // Flora Passive: Lifesteal 20%!
                if attacker.hasPassive(.flora) && attacker.hp > 0 {
                    let drain = max(2, Int(Double(dealt) * 0.20))
                    attacker.hp = min(attacker.maxHP, attacker.hp + drain)
                    combatTexts.append(FloatingCombatText(text: "+\(drain)HP", x: atkX, y: 0.34, color: .green))
                }
                // Terra Passive: Reflect 25% damage back!
                if target.hasPassive(.terra) && target.hp > 0 && attacker.hp > 0 {
                    let refl = max(2, Int(Double(dealt) * 0.25))
                    attacker.hp = max(1, attacker.hp - refl)
                    combatTexts.append(FloatingCombatText(text: "REFLEJO -\(refl)", x: atkX, y: 0.50, color: .teal))
                }
            }
        }
    }

    private func concludeBattle(p1Won: Bool) {
        let oppName = p2Fighter?.name ?? "Rival"
        var expGain = 0
        var bitsGain = 0
        var is2P = false
        var cupRoundDone: Int? = nil
        var wonWholeCup = false

        let mult = pet.expAndBitsMultiplier

        switch battleMode {
        case .vsAI(let diff):
            expGain = Int(Double(p1Won ? diff.rewardExp : max(12, diff.rewardExp / 3)) * mult)
            bitsGain = Int(Double(p1Won ? diff.rewardBits : max(6, diff.rewardBits / 4)) * mult)
        case .tournamentCup(let round):
            if p1Won {
                cupRoundDone = round
                tournamentCarryHP = p1Fighter?.hp
                if round >= 5 {
                    wonWholeCup = true
                    expGain = Int(220.0 * mult)
                    bitsGain = Int(180.0 * mult)
                } else {
                    expGain = Int(Double(45 + round * 15) * mult)
                    bitsGain = Int(Double(30 + round * 12) * mult)
                }
            } else {
                tournamentCarryHP = nil
                expGain = Int(25.0 * mult)
                bitsGain = Int(15.0 * mult)
            }
        case .vsMySlot(let slotIdx):
            expGain = Int(Double(p1Won ? 42 : 24) * mult)
            bitsGain = Int(Double(p1Won ? 24 : 14) * mult)
            if pets.indices.contains(slotIdx) {
                pets[slotIdx].bondXP = min(1000, pets[slotIdx].bondXP + 15)
            }
        case .vsLocalP2:
            is2P = true
            expGain = Int(Double(p1Won ? 48 : 22) * mult)
            bitsGain = Int(Double(p1Won ? 28 : 12) * mult)
        }

        var p = pet
        if p1Won {
            p.wins += 1
            p.happiness = min(100, p.happiness + 18)
            if wonWholeCup { p.cupTrophies += 1 }
        } else {
            p.losses += 1
            p.happiness = max(10, p.happiness - 5)
        }
        p.bits += bitsGain
        pet = p

        let leveled = grantExp(expGain, silent: true)
        if p1Won {
            gainBond(14)
            advanceDailyQuest(.winBattles)
        }
        if wonWholeCup {
            recordMemory(icon: "🏆", text: "¡Ganó la Copa Retro-Gotchi (5 rondas)!")
            unlockAchievement(.cupWinner)
        }
        if p1Won { ChiptuneSoundEngine.shared.playVictory() } else { ChiptuneSoundEngine.shared.playError() }

        let winnerName = p1Won ? (p1Fighter?.name ?? pet.displayName) : oppName
        battleResult = BattleResultSummary(
            playerWon: p1Won,
            opponentName: oppName,
            expGained: expGain,
            bitsGained: bitsGain,
            leveledUp: leveled,
            newLevel: pet.level,
            isLocal2P: is2P,
            winnerName: winnerName,
            tournamentRoundCompleted: cupRoundDone,
            tournamentChampion: wonWholeCup
        )

        screen = .battleResult
        saveGame()
    }

    private func exitBattleToHome() {
        ChiptuneSoundEngine.shared.playButtonB()
        if let res = battleResult, let roundDone = res.tournamentRoundCompleted, roundDone < 5 {
            startTournamentCup(round: roundDone + 1)
            return
        }
        tournamentCarryHP = nil
        screen = .home
        selectedIcon = nil
        checkEvolutionTrigger()
    }

    func formatSeconds(_ total: TimeInterval) -> String {
        let s = max(0, Int(total))
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        if h > 0 {
            return String(format: "%02d:%02d:%02d", h, m, sec)
        }
        return String(format: "%02d:%02d", m, sec)
    }
}
