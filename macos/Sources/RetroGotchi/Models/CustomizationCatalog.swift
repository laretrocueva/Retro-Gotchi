import Foundation
import SwiftUI

// MARK: - 8 Collectible Keychain Charms (Dangling at the tip of the Beaded Ball-Chain)

enum KeychainCharm: String, Codable, CaseIterable, Identifiable {
    case none = "none"
    case star = "star"
    case rocket = "rocket"
    case miniEgg = "miniEgg"
    case heart = "heart"
    case sword = "sword"
    case trophy = "trophy"
    case crystal = "crystal"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .none:    return "Sin Colgante"
        case .star:    return "Estrella Cósmica"
        case .rocket:  return "Mini Cohete"
        case .miniEgg: return "Mini Huevo"
        case .heart:   return "Corazón Vínculo"
        case .sword:   return "Espada Campeón"
        case .trophy:  return "Trofeo Copa"
        case .crystal: return "Cristal Fusión"
        }
    }

    var requiredAchievement: AchievementID? {
        switch self {
        case .none, .star: return nil // Unlocked from start!
        case .miniEgg:     return .firstHatch
        case .rocket:      return .walker
        case .heart:       return .pomodoroHero
        case .sword:       return .firstChampion
        case .trophy:      return .cupWinner
        case .crystal:     return .fusionMaster
        }
    }

    var unlockHint: String {
        if let a = requiredAchievement {
            return "Logro: \(a.title)"
        }
        return "Disponible desde el inicio"
    }
}

// MARK: - 50 Collectible LCD Printed Paper Inserts (5 Starter + 45 Unlockables!)

enum PaperMotif: String, Codable, CaseIterable {
    case groovyWaves
    case softStars
    case retroChecker
    case cyberGrid
    case dreamyClouds
    case diagonalStripes
    case polkaDots
    case diamondLattice
    case concentricRings
    case zigzagBolts
    case honeycombHex
    case miniHearts
    case blossomPetals
    case pixelFlames
    case oceanRipples
    case triangleMosaic
    case radarSweep
    case starryConstellation
    case sunburstRays
    case pixelCrosses
    case mountainPeaks
    case spiralVortex
    case crystalShards
    case circuitLines
    case confettiSparkles
}

enum PaperUnlockRule: Equatable {
    case starter                                // 5 available from start!
    case achievement(AchievementID)             // Linked to specific achievements
    case battlesWon(Int)                        // Total victories across pets
    case walksCompleted(Int)                    // Total expeditions
    case miniGamesPlayed(Int)                   // Total mini-games
    case maxLevelReached(Int)                   // Highest pet level
    case dexDiscovered(Int)                     // Unique forms discovered
    case dailyStreak(Int)                       // Daily quest streak
    case bondLevel(Int)                         // Bond heart level
    case fusionsUnlocked(Int)                   // Hidden fusions unlocked
    case petsOwned(Int)                         // Pets in slots

    var hintText: String {
        switch self {
        case .starter:                  return "Inicial (Disponible)"
        case .achievement(let a):       return "Logro: \(a.title)"
        case .battlesWon(let n):        return "Gana \(n) combate\(n == 1 ? "" : "s")"
        case .walksCompleted(let n):    return "Completa \(n) paseo\(n == 1 ? "" : "s")"
        case .miniGamesPlayed(let n):   return "Juega \(n) minijuego\(n == 1 ? "" : "s")"
        case .maxLevelReached(let n):   return "Alcanza Nivel \(n)"
        case .dexDiscovered(let n):     return "Descubre \(n) formas Dex"
        case .dailyStreak(let n):       return "Racha diaria de \(n)d"
        case .bondLevel(let n):         return "Vínculo Nivel \(n)"
        case .fusionsUnlocked(let n):   return "Desbloquea \(n) fusión\(n == 1 ? "" : "es")"
        case .petsOwned(let n):         return "Ten \(n) mascotas en slots"
        }
    }
}

struct LCDPaperInsert: Identifiable {
    let id: Int // 0...49 (50 unique retro paper inserts!)
    let name: String
    let motif: PaperMotif
    let colorA: Color
    let colorB: Color
    let rule: PaperUnlockRule
}

enum LCDPaperCatalog {
    static let all: [LCDPaperInsert] = [
        // --- 5 STARTER INSERTS (Unlocked right from the beginning!) ---
        LCDPaperInsert(id: 0,  name: "Ondas Retro 97",       motif: .groovyWaves,       colorA: Color(red: 0.78, green: 0.90, blue: 0.36), colorB: Color(red: 0.24, green: 0.78, blue: 0.88), rule: .starter),
        LCDPaperInsert(id: 1,  name: "Estrellas Pastel",     motif: .softStars,         colorA: Color(red: 1.00, green: 0.88, blue: 0.34), colorB: Color(red: 0.74, green: 0.48, blue: 0.98), rule: .starter),
        LCDPaperInsert(id: 2,  name: "Ajedrez Clásico",      motif: .retroChecker,      colorA: Color(red: 0.72, green: 0.84, blue: 0.56), colorB: Color(red: 0.42, green: 0.58, blue: 0.38), rule: .starter),
        LCDPaperInsert(id: 3,  name: "Rejilla Ciber",        motif: .cyberGrid,         colorA: Color(red: 0.16, green: 0.88, blue: 0.96), colorB: Color(red: 0.28, green: 0.38, blue: 0.96), rule: .starter),
        LCDPaperInsert(id: 4,  name: "Nubes de Algodón",     motif: .dreamyClouds,      colorA: Color(red: 0.98, green: 0.76, blue: 0.88), colorB: Color(red: 0.62, green: 0.86, blue: 1.00), rule: .starter),

        // --- 45 UNLOCKABLE COLLECTOR INSERTS (Achievements, Battles, Walks, Games, Level, Dex, Streak, Bond, Fusions) ---
        LCDPaperInsert(id: 5,  name: "Rayas Caramelos",      motif: .diagonalStripes,   colorA: Color(red: 1.00, green: 0.44, blue: 0.62), colorB: Color(red: 1.00, green: 0.86, blue: 0.38), rule: .achievement(.firstHatch)),
        LCDPaperInsert(id: 6,  name: "Lunares Pop",          motif: .polkaDots,         colorA: Color(red: 0.26, green: 0.72, blue: 1.00), colorB: Color(red: 1.00, green: 0.88, blue: 0.22), rule: .battlesWon(1)),
        LCDPaperInsert(id: 7,  name: "Rombos Esmeralda",     motif: .diamondLattice,    colorA: Color(red: 0.22, green: 0.86, blue: 0.54), colorB: Color(red: 0.12, green: 0.54, blue: 0.46), rule: .miniGamesPlayed(1)),
        LCDPaperInsert(id: 8,  name: "Anillos Solares",      motif: .concentricRings,   colorA: Color(red: 1.00, green: 0.62, blue: 0.18), colorB: Color(red: 1.00, green: 0.88, blue: 0.32), rule: .maxLevelReached(3)),
        LCDPaperInsert(id: 9,  name: "Zigzag Voltio",        motif: .zigzagBolts,       colorA: Color(red: 1.00, green: 0.86, blue: 0.14), colorB: Color(red: 0.20, green: 0.76, blue: 1.00), rule: .battlesWon(2)),

        LCDPaperInsert(id: 10, name: "Panal Dorado",         motif: .honeycombHex,      colorA: Color(red: 1.00, green: 0.76, blue: 0.18), colorB: Color(red: 0.84, green: 0.48, blue: 0.10), rule: .miniGamesPlayed(3)),
        LCDPaperInsert(id: 11, name: "Corazones Dulces",     motif: .miniHearts,        colorA: Color(red: 1.00, green: 0.38, blue: 0.58), colorB: Color(red: 1.00, green: 0.74, blue: 0.84), rule: .bondLevel(2)),
        LCDPaperInsert(id: 12, name: "Brisa Sakura",         motif: .blossomPetals,     colorA: Color(red: 1.00, green: 0.68, blue: 0.82), colorB: Color(red: 1.00, green: 0.92, blue: 0.96), rule: .petsOwned(2)),
        LCDPaperInsert(id: 13, name: "Llamas Dragón",        motif: .pixelFlames,       colorA: Color(red: 1.00, green: 0.34, blue: 0.14), colorB: Color(red: 1.00, green: 0.80, blue: 0.20), rule: .battlesWon(4)),
        LCDPaperInsert(id: 14, name: "Olas del Pacífico",    motif: .oceanRipples,      colorA: Color(red: 0.14, green: 0.76, blue: 0.96), colorB: Color(red: 0.12, green: 0.46, blue: 0.88), rule: .achievement(.walker)),

        LCDPaperInsert(id: 15, name: "Mosaico 90s",          motif: .triangleMosaic,    colorA: Color(red: 0.98, green: 0.34, blue: 0.74), colorB: Color(red: 0.18, green: 0.92, blue: 0.88), rule: .miniGamesPlayed(5)),
        LCDPaperInsert(id: 16, name: "Radar Táctico",        motif: .radarSweep,        colorA: Color(red: 0.16, green: 0.96, blue: 0.56), colorB: Color(red: 0.08, green: 0.52, blue: 0.38), rule: .maxLevelReached(5)),
        LCDPaperInsert(id: 17, name: "Constelación Noct.",   motif: .starryConstellation, colorA: Color(red: 0.98, green: 0.88, blue: 0.42), colorB: Color(red: 0.38, green: 0.34, blue: 0.92), rule: .dexDiscovered(3)),
        LCDPaperInsert(id: 18, name: "Rayos Amanecer",       motif: .sunburstRays,      colorA: Color(red: 1.00, green: 0.58, blue: 0.30), colorB: Color(red: 1.00, green: 0.86, blue: 0.44), rule: .dailyStreak(1)),
        LCDPaperInsert(id: 19, name: "Cruces Pixel",         motif: .pixelCrosses,      colorA: Color(red: 0.46, green: 0.86, blue: 0.98), colorB: Color(red: 0.78, green: 0.46, blue: 0.98), rule: .achievement(.pomodoroHero)),

        LCDPaperInsert(id: 20, name: "Cumbres Alpinas",      motif: .mountainPeaks,     colorA: Color(red: 0.48, green: 0.76, blue: 0.64), colorB: Color(red: 0.24, green: 0.46, blue: 0.56), rule: .walksCompleted(2)),
        LCDPaperInsert(id: 21, name: "Vórtice Hipnótico",    motif: .spiralVortex,      colorA: Color(red: 0.88, green: 0.32, blue: 0.98), colorB: Color(red: 0.22, green: 0.84, blue: 0.98), rule: .battlesWon(6)),
        LCDPaperInsert(id: 22, name: "Fragmentos Prisma",    motif: .crystalShards,     colorA: Color(red: 0.32, green: 0.96, blue: 0.92), colorB: Color(red: 0.86, green: 0.48, blue: 1.00), rule: .maxLevelReached(7)),
        LCDPaperInsert(id: 23, name: "Placa Madre Oro",      motif: .circuitLines,      colorA: Color(red: 0.96, green: 0.80, blue: 0.24), colorB: Color(red: 0.14, green: 0.74, blue: 0.58), rule: .dexDiscovered(5)),
        LCDPaperInsert(id: 24, name: "Fiesta Confeti",       motif: .confettiSparkles,  colorA: Color(red: 1.00, green: 0.36, blue: 0.56), colorB: Color(red: 0.32, green: 0.88, blue: 0.98), rule: .bondLevel(3)),

        LCDPaperInsert(id: 25, name: "Ondas Neón Club",      motif: .groovyWaves,       colorA: Color(red: 1.00, green: 0.22, blue: 0.74), colorB: Color(red: 0.14, green: 0.94, blue: 0.96), rule: .miniGamesPlayed(8)),
        LCDPaperInsert(id: 26, name: "Cielo Estelar Oro",    motif: .softStars,         colorA: Color(red: 1.00, green: 0.82, blue: 0.22), colorB: Color(red: 0.18, green: 0.28, blue: 0.68), rule: .petsOwned(3)),
        LCDPaperInsert(id: 27, name: "Ajedrez Vapor",        motif: .retroChecker,      colorA: Color(red: 0.96, green: 0.46, blue: 0.86), colorB: Color(red: 0.28, green: 0.86, blue: 0.94), rule: .battlesWon(8)),
        LCDPaperInsert(id: 28, name: "Matriz Esmeralda",     motif: .cyberGrid,         colorA: Color(red: 0.18, green: 1.00, blue: 0.52), colorB: Color(red: 0.08, green: 0.54, blue: 0.36), rule: .achievement(.firstChampion)),
        LCDPaperInsert(id: 29, name: "Atardecer Nubes",      motif: .dreamyClouds,      colorA: Color(red: 1.00, green: 0.52, blue: 0.36), colorB: Color(red: 0.68, green: 0.36, blue: 0.86), rule: .walksCompleted(3)),

        LCDPaperInsert(id: 30, name: "Rayas Tigre Plasma",   motif: .diagonalStripes,   colorA: Color(red: 1.00, green: 0.76, blue: 0.14), colorB: Color(red: 0.28, green: 0.20, blue: 0.54), rule: .maxLevelReached(10)),
        LCDPaperInsert(id: 31, name: "Burbujas Árticas",     motif: .polkaDots,         colorA: Color(red: 0.56, green: 0.92, blue: 1.00), colorB: Color(red: 0.22, green: 0.56, blue: 0.96), rule: .bondLevel(4)),
        LCDPaperInsert(id: 32, name: "Rombos Rubí",          motif: .diamondLattice,    colorA: Color(red: 0.96, green: 0.22, blue: 0.34), colorB: Color(red: 1.00, green: 0.74, blue: 0.26), rule: .battlesWon(12)),
        LCDPaperInsert(id: 33, name: "Eco Espacial",         motif: .concentricRings,   colorA: Color(red: 0.56, green: 0.34, blue: 0.98), colorB: Color(red: 0.18, green: 0.92, blue: 0.88), rule: .dexDiscovered(8)),
        LCDPaperInsert(id: 34, name: "Trueno Carmesí",       motif: .zigzagBolts,       colorA: Color(red: 1.00, green: 0.26, blue: 0.34), colorB: Color(red: 1.00, green: 0.84, blue: 0.22), rule: .achievement(.skillMaster)),

        LCDPaperInsert(id: 35, name: "Colmena Cyber",        motif: .honeycombHex,      colorA: Color(red: 0.16, green: 0.92, blue: 0.98), colorB: Color(red: 0.12, green: 0.36, blue: 0.76), rule: .achievement(.collector4)),
        LCDPaperInsert(id: 36, name: "Corazones Cristal",    motif: .miniHearts,        colorA: Color(red: 0.42, green: 0.94, blue: 0.96), colorB: Color(red: 0.96, green: 0.52, blue: 0.92), rule: .bondLevel(6)),
        LCDPaperInsert(id: 37, name: "Jardín Nocturno",      motif: .blossomPetals,     colorA: Color(red: 0.78, green: 0.46, blue: 1.00), colorB: Color(red: 0.26, green: 0.86, blue: 0.72), rule: .walksCompleted(5)),
        LCDPaperInsert(id: 38, name: "Fuego Azul Astral",    motif: .pixelFlames,       colorA: Color(red: 0.18, green: 0.76, blue: 1.00), colorB: Color(red: 0.64, green: 0.96, blue: 1.00), rule: .maxLevelReached(12)),
        LCDPaperInsert(id: 39, name: "Marea Abisal",         motif: .oceanRipples,      colorA: Color(red: 0.24, green: 0.36, blue: 0.92), colorB: Color(red: 0.18, green: 0.96, blue: 0.78), rule: .dailyStreak(3)),

        LCDPaperInsert(id: 40, name: "Pirámide Prismática",  motif: .triangleMosaic,    colorA: Color(red: 1.00, green: 0.82, blue: 0.24), colorB: Color(red: 0.24, green: 0.88, blue: 0.66), rule: .miniGamesPlayed(15)),
        LCDPaperInsert(id: 41, name: "Sonar Galáctico",      motif: .radarSweep,        colorA: Color(red: 0.38, green: 0.82, blue: 1.00), colorB: Color(red: 0.72, green: 0.34, blue: 0.98), rule: .battlesWon(18)),
        LCDPaperInsert(id: 42, name: "Zodíaco Imperial",     motif: .starryConstellation, colorA: Color(red: 1.00, green: 0.84, blue: 0.28), colorB: Color(red: 0.96, green: 0.32, blue: 0.52), rule: .achievement(.firstMega)),
        LCDPaperInsert(id: 43, name: "Corona del Campeón",   motif: .sunburstRays,      colorA: Color(red: 1.00, green: 0.84, blue: 0.18), colorB: Color(red: 0.96, green: 0.34, blue: 0.20), rule: .achievement(.cupWinner)),
        LCDPaperInsert(id: 44, name: "Cruces Eclipse",       motif: .pixelCrosses,      colorA: Color(red: 0.96, green: 0.26, blue: 0.44), colorB: Color(red: 0.42, green: 0.22, blue: 0.82), rule: .achievement(.fusionMaster)),

        LCDPaperInsert(id: 45, name: "Cima Volcánica",       motif: .mountainPeaks,     colorA: Color(red: 0.98, green: 0.40, blue: 0.16), colorB: Color(red: 0.58, green: 0.14, blue: 0.28), rule: .walksCompleted(8)),
        LCDPaperInsert(id: 46, name: "Espiral Infinita",     motif: .spiralVortex,      colorA: Color(red: 0.20, green: 0.96, blue: 0.82), colorB: Color(red: 0.98, green: 0.78, blue: 0.24), rule: .fusionsUnlocked(3)),
        LCDPaperInsert(id: 47, name: "Diamante Puro",        motif: .crystalShards,     colorA: Color(red: 0.86, green: 0.96, blue: 1.00), colorB: Color(red: 0.46, green: 0.76, blue: 1.00), rule: .dexDiscovered(15)),
        LCDPaperInsert(id: 48, name: "Núcleo Cuántico",      motif: .circuitLines,      colorA: Color(red: 0.24, green: 1.00, blue: 0.92), colorB: Color(red: 0.96, green: 0.30, blue: 0.84), rule: .bondLevel(8)),
        LCDPaperInsert(id: 49, name: "Leyenda Dorada",       motif: .confettiSparkles,  colorA: Color(red: 1.00, green: 0.86, blue: 0.30), colorB: Color(red: 1.00, green: 0.96, blue: 0.74), rule: .achievement(.goldenRebirth))
    ]

    static func insert(byId id: Int) -> LCDPaperInsert {
        all.first { $0.id == id } ?? all[0]
    }
}

// MARK: - Custom Shell Workshop Design (+ Imported PNG / JPG Support!)

enum WorkshopPattern: String, Codable, CaseIterable, Identifiable {
    case none = "none"
    case stars = "stars"
    case bolts = "bolts"
    case bubbles = "bubbles"
    case neonGrid = "neonGrid"
    case polkaDots = "polkaDots"
    case sakura = "sakura"
    case circuits = "circuits"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .none:      return "Ninguno"
        case .stars:     return "Estrellas"
        case .bolts:     return "Rayos"
        case .bubbles:   return "Burbujas"
        case .neonGrid:  return "Rejilla Neón"
        case .polkaDots: return "Lunares Pop"
        case .sakura:    return "Flores Sakura"
        case .circuits:  return "Circuitos"
        }
    }
}

struct CustomShellDesign: Codable, Equatable {
    var enabled: Bool = false
    var topColorHex: String = "#5B2CE0"
    var bottomColorHex: String = "#1D8CF8"
    var bezelColorHex: String = "#1CE5D8"
    var buttonColorHex: String = "#FFFFFF"
    var logoColorHex: String = "#FFFFFF"
    var pattern: WorkshopPattern = .stars
    var hasImportedImage: Bool = false
    var imageScale: Double = 1.0
    var imageOffsetX: Double = 0.0
    var imageOffsetY: Double = 0.0
    var imageOpacity: Double = 0.92

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        enabled = try c.decodeIfPresent(Bool.self, forKey: .enabled) ?? false
        topColorHex = try c.decodeIfPresent(String.self, forKey: .topColorHex) ?? "#5B2CE0"
        bottomColorHex = try c.decodeIfPresent(String.self, forKey: .bottomColorHex) ?? "#1D8CF8"
        bezelColorHex = try c.decodeIfPresent(String.self, forKey: .bezelColorHex) ?? "#1CE5D8"
        buttonColorHex = try c.decodeIfPresent(String.self, forKey: .buttonColorHex) ?? "#FFFFFF"
        logoColorHex = try c.decodeIfPresent(String.self, forKey: .logoColorHex) ?? "#FFFFFF"
        pattern = try c.decodeIfPresent(WorkshopPattern.self, forKey: .pattern) ?? .stars
        hasImportedImage = try c.decodeIfPresent(Bool.self, forKey: .hasImportedImage) ?? false
        imageScale = try c.decodeIfPresent(Double.self, forKey: .imageScale) ?? 1.0
        imageOffsetX = try c.decodeIfPresent(Double.self, forKey: .imageOffsetX) ?? 0.0
        imageOffsetY = try c.decodeIfPresent(Double.self, forKey: .imageOffsetY) ?? 0.0
        imageOpacity = try c.decodeIfPresent(Double.self, forKey: .imageOpacity) ?? 0.92
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }

    func toHexString() -> String {
        let ns = NSColor(self).usingColorSpace(.sRGB) ?? NSColor.white
        let r = Int(round(ns.redComponent * 255))
        let g = Int(round(ns.greenComponent * 255))
        let b = Int(round(ns.blueComponent * 255))
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
