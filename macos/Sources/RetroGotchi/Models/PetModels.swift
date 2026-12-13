import Foundation
import SwiftUI

// MARK: - 6 Base Races + 15 Hidden Dual-Type Fusions

enum PetRace: String, Codable, CaseIterable, Identifiable {
    case pyro = "pyro"
    case aqua = "aqua"
    case flora = "flora"
    case umbra = "umbra"
    case volt = "volt"
    case terra = "terra"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .pyro:  return "Dracónido Ígneo"
        case .aqua:  return "Ciber-Acuático"
        case .flora: return "Espíritu Floral"
        case .umbra: return "Bestia Sombría"
        case .volt:  return "Chispa Eléctrica"
        case .terra: return "Coloso Cristal"
        }
    }

    var shortTag: String {
        switch self {
        case .pyro:  return "FUEGO"
        case .aqua:  return "AGUA"
        case .flora: return "FLORA"
        case .umbra: return "UMBRA"
        case .volt:  return "RAYO"
        case .terra: return "CRISTAL"
        }
    }

    var passiveName: String {
        switch self {
        case .pyro:  return "Brasa Ardiente"
        case .aqua:  return "Marea Curativa"
        case .flora: return "Fotosíntesis"
        case .umbra: return "Emboscada Letal"
        case .volt:  return "Chispa Doble"
        case .terra: return "Coraza Prisma"
        }
    }

    var passiveDescription: String {
        switch self {
        case .pyro:  return "Sus ataques queman al rival infligiendo daño extra."
        case .aqua:  return "Al usar Guardia recupera 18% HP en vez de 10%."
        case .flora: return "Drena un 20% del daño infligido como curación HP."
        case .umbra: return "+18% extra de probabilidad de Golpe Crítico."
        case .volt:  return "25% de probabilidad de lanzar una chispa extra (+35% daño)."
        case .terra: return "Refleja un 25% del daño recibido de vuelta al rival."
        }
    }

    var raceBlurb: String {
        switch self {
        case .pyro:  return "Dragón apasionado. Alto ATK y quemadura."
        case .aqua:  return "Bio-mecha marino. Gran HP y Guardia curativa."
        case .flora: return "Guardián del bosque. Drena HP al atacar."
        case .umbra: return "Lobo sombrío. Críticos letales y máxima SPD."
        case .volt:  return "Felino plasma. Doble golpe y velocidad extrema."
        case .terra: return "Titán de gemas. Refleja daño con coraza."
        }
    }

    var accentColor: Color {
        switch self {
        case .pyro:  return Color(red: 1.00, green: 0.36, blue: 0.16)
        case .aqua:  return Color(red: 0.14, green: 0.68, blue: 1.00)
        case .flora: return Color(red: 0.22, green: 0.82, blue: 0.38)
        case .umbra: return Color(red: 0.70, green: 0.34, blue: 0.98)
        case .volt:  return Color(red: 1.00, green: 0.82, blue: 0.14)
        case .terra: return Color(red: 0.28, green: 0.88, blue: 0.82)
        }
    }

    var baseStatWeights: (hp: Int, atk: Int, def: Int, spd: Int) {
        switch self {
        case .pyro:  return (hp: 46, atk: 16, def: 10, spd: 13)
        case .aqua:  return (hp: 54, atk: 12, def: 16, spd: 11)
        case .flora: return (hp: 49, atk: 13, def: 13, spd: 14)
        case .umbra: return (hp: 43, atk: 15, def: 9,  spd: 17)
        case .volt:  return (hp: 44, atk: 15, def: 10, spd: 18)
        case .terra: return (hp: 58, atk: 14, def: 18, spd: 8)
        }
    }

    func elementalMultiplier(against defender: PetRace) -> Double {
        switch (self, defender) {
        case (.pyro, .flora), (.flora, .aqua), (.aqua, .pyro),
             (.volt, .aqua), (.terra, .volt), (.flora, .terra),
             (.pyro, .terra), (.umbra, .umbra):
            return 1.20
        case (.flora, .pyro), (.aqua, .flora), (.pyro, .aqua),
             (.aqua, .volt), (.volt, .terra), (.terra, .flora):
            return 0.86
        default:
            return 1.0
        }
    }

    func speciesName(for stage: EvolutionStage, branch: EvolutionBranch) -> String {
        switch stage {
        case .egg:
            switch self {
            case .pyro:  return "Huevo Volcánico"
            case .aqua:  return "Huevo Abisal"
            case .flora: return "Huevo Brote"
            case .umbra: return "Huevo Eclipse"
            case .volt:  return "Huevo Chispa"
            case .terra: return "Huevo Geoda"
            }
        case .baby:
            switch self {
            case .pyro:  return "Chispín"
            case .aqua:  return "Gotabit"
            case .flora: return "Brotín"
            case .umbra: return "Sombrín"
            case .volt:  return "Voltín"
            case .terra: return "Roquín"
            }
        case .rookie:
            switch self {
            case .pyro:  return "Ignikid"
            case .aqua:  return "Nautibot"
            case .flora: return "Floris"
            case .umbra: return "Lunafang"
            case .volt:  return "Sparkit"
            case .terra: return "Geokid"
            }
        case .champion:
            switch (self, branch) {
            case (.pyro, .warrior):  return "Pyrodrake"
            case (.pyro, .mystic):   return "Fenixia"
            case (.pyro, .wild):     return "Brambrasa"
            case (.aqua, .warrior):  return "Cryomech"
            case (.aqua, .mystic):   return "Sirelux"
            case (.aqua, .wild):     return "Krakenbit"
            case (.flora, .warrior): return "Thornknight"
            case (.flora, .mystic):  return "Sylphara"
            case (.flora, .wild):    return "Esporax"
            case (.umbra, .warrior): return "Umbraclaw"
            case (.umbra, .mystic):  return "Noctisowl"
            case (.umbra, .wild):    return "Gloomfang"
            case (.volt, .warrior):  return "Raijolt"
            case (.volt, .mystic):   return "Aetherzap"
            case (.volt, .wild):     return "Zapperok"
            case (.terra, .warrior): return "Golemkor"
            case (.terra, .mystic):  return "Crystallis"
            case (.terra, .wild):    return "Cragbeast"
            }
        case .mega:
            switch (self, branch) {
            case (.pyro, .warrior):  return "Solarex"
            case (.pyro, .mystic):   return "Aurelion"
            case (.pyro, .wild):     return "Infernog"
            case (.aqua, .warrior):  return "Leviatron"
            case (.aqua, .mystic):   return "Oceanis"
            case (.aqua, .wild):     return "Abyssor"
            case (.flora, .warrior): return "Verdantis"
            case (.flora, .mystic):  return "Gaialord"
            case (.flora, .wild):    return "Venomaw"
            case (.umbra, .warrior): return "Nyxferal"
            case (.umbra, .mystic):  return "Astralyx"
            case (.umbra, .wild):    return "Reaperx"
            case (.volt, .warrior):  return "Thorion"
            case (.volt, .mystic):   return "Celestivolt"
            case (.volt, .wild):     return "Overload"
            case (.terra, .warrior): return "Titanium"
            case (.terra, .mystic):  return "Prismara"
            case (.terra, .wild):    return "Magmadon"
            }
        }
    }

    func specialMoveName(for stage: EvolutionStage, branch: EvolutionBranch) -> String {
        switch (self, stage, branch) {
        case (.pyro, .mega, .warrior):  return "Supernova Real"
        case (.pyro, .mega, .mystic):   return "Alas del Fénix"
        case (.pyro, .mega, .wild):     return "Cataclismo Magma"
        case (.pyro, _, _):             return stage >= .champion ? "Aliento Dragón" : "Bola Ígnea"
        case (.aqua, .mega, .warrior):  return "Tsunami Orbital"
        case (.aqua, .mega, .mystic):   return "Marea Astral"
        case (.aqua, .mega, .wild):     return "Vórtice Abisal"
        case (.aqua, _, _):             return stage >= .champion ? "Cañón Criogénico" : "Hidro Láser"
        case (.flora, .mega, .warrior): return "Lanza Esmeralda"
        case (.flora, .mega, .mystic):  return "Tormenta Gaia"
        case (.flora, .mega, .wild):    return "Fauces Tóxicas"
        case (.flora, _, _):            return stage >= .champion ? "Rayo Floral" : "Látigo Hoja"
        case (.umbra, .mega, .warrior): return "Eclipse Total"
        case (.umbra, .mega, .mystic):  return "Juicio Estelar"
        case (.umbra, .mega, .wild):    return "Guadaña Abisal"
        case (.umbra, _, _):            return stage >= .champion ? "Corte Sombrío" : "Garra Nocturna"
        case (.volt, .mega, .warrior):  return "Martillo Plasma"
        case (.volt, .mega, .mystic):   return "Aurora Celeste"
        case (.volt, .mega, .wild):     return "Sobrecarga X"
        case (.volt, _, _):             return stage >= .champion ? "Impacto Trueno" : "Chispa Relámpago"
        case (.terra, .mega, .warrior): return "Puño Titánico"
        case (.terra, .mega, .mystic):  return "Prisma Infinito"
        case (.terra, .mega, .wild):    return "Terremoto Alfa"
        case (.terra, _, _):            return stage >= .champion ? "Lanza Cristal" : "Roca Estelar"
        }
    }
}

// MARK: - 15 Hidden Dual-Type Fusion Species

struct FusionRecipe: Identifiable, Hashable {
    let id: String
    let raceA: PetRace
    let raceB: PetRace
    let name: String
    let specialMove: String
    let title: String
    let spriteStyle: Int // 0 = Celestial Winged Fusion, 1 = Armored Mecha-Dragon Fusion, 2 = Primordial Beast Fusion
    let hint: String

    var dexKey: String { "fusion_\(id)" }
}

enum FusionCatalog {
    static let allRecipes: [FusionRecipe] = [
        FusionRecipe(id: "pyro_aqua", raceA: .pyro, raceB: .aqua, name: "Vaporion", specialMove: "Géiser Nebular", title: "Dragón de Vapor", spriteStyle: 1, hint: "Fuego + Agua"),
        FusionRecipe(id: "pyro_flora", raceA: .pyro, raceB: .flora, name: "Solarbloom", specialMove: "Flor de Sol", title: "Fénix Botánico", spriteStyle: 0, hint: "Fuego + Flora"),
        FusionRecipe(id: "pyro_umbra", raceA: .pyro, raceB: .umbra, name: "Eclipsor", specialMove: "Llama del Eclipse", title: "Soberano Oscuro", spriteStyle: 2, hint: "Fuego + Umbra"),
        FusionRecipe(id: "pyro_volt", raceA: .pyro, raceB: .volt, name: "Plasmadrake", specialMove: "Nova de Plasma", title: "Dragón Relámpago", spriteStyle: 1, hint: "Fuego + Rayo"),
        FusionRecipe(id: "pyro_terra", raceA: .pyro, raceB: .terra, name: "Magmacore", specialMove: "Erupción Titán", title: "Coloso Volcánico", spriteStyle: 2, hint: "Fuego + Cristal"),

        FusionRecipe(id: "aqua_flora", raceA: .aqua, raceB: .flora, name: "Coralis", specialMove: "Arrecife Sagrado", title: "Guardián Coral", spriteStyle: 0, hint: "Agua + Flora"),
        FusionRecipe(id: "aqua_umbra", raceA: .aqua, raceB: .umbra, name: "Abyssghost", specialMove: "Marea Espectral", title: "Espectro Abisal", spriteStyle: 2, hint: "Agua + Umbra"),
        FusionRecipe(id: "aqua_volt", raceA: .aqua, raceB: .volt, name: "Stormlevi", specialMove: "Tormenta Oceánica", title: "Leviatán Eléctrico", spriteStyle: 1, hint: "Agua + Rayo"),
        FusionRecipe(id: "aqua_terra", raceA: .aqua, raceB: .terra, name: "Glaciaron", specialMove: "Cero Absoluto", title: "Titán Glacial", spriteStyle: 1, hint: "Agua + Cristal"),

        FusionRecipe(id: "flora_umbra", raceA: .flora, raceB: .umbra, name: "Nightthorn", specialMove: "Espina Lunar", title: "Caballero Nocturno", spriteStyle: 2, hint: "Flora + Umbra"),
        FusionRecipe(id: "flora_volt", raceA: .flora, raceB: .volt, name: "Voltvine", specialMove: "Látigo Fotónico", title: "Serafín Eléctrico", spriteStyle: 0, hint: "Flora + Rayo"),
        FusionRecipe(id: "flora_terra", raceA: .flora, raceB: .terra, name: "Jadetitan", specialMove: "Jardín Esmeralda", title: "Emperador Jade", spriteStyle: 1, hint: "Flora + Cristal"),

        FusionRecipe(id: "umbra_volt", raceA: .umbra, raceB: .volt, name: "Phantomvolt", specialMove: "Destello Sombrío", title: "Lobo de Neón", spriteStyle: 2, hint: "Umbra + Rayo"),
        FusionRecipe(id: "umbra_terra", raceA: .umbra, raceB: .terra, name: "Obsidion", specialMove: "Agujero Negro", title: "Dragón Obsidiana", spriteStyle: 1, hint: "Umbra + Cristal"),

        FusionRecipe(id: "volt_terra", raceA: .volt, raceB: .terra, name: "Prismavolt", specialMove: "Láser Prismático", title: "Deidad de Cristal", spriteStyle: 0, hint: "Rayo + Cristal")
    ]

    static func recipe(for r1: PetRace, and r2: PetRace) -> FusionRecipe? {
        guard r1 != r2 else { return nil }
        return allRecipes.first {
            ($0.raceA == r1 && $0.raceB == r2) || ($0.raceA == r2 && $0.raceB == r1)
        }
    }

    static func recipe(byId id: String?) -> FusionRecipe? {
        guard let id = id else { return nil }
        return allRecipes.first { $0.id == id }
    }
}

// MARK: - Non-Linear Branching Evolution System (Balanced Pacing: Level + Real Time)

enum EvolutionBranch: String, Codable, CaseIterable, Identifiable {
    case warrior = "warrior"
    case mystic = "mystic"
    case wild = "wild"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .warrior: return "Guerrero"
        case .mystic:  return "Místico"
        case .wild:    return "Salvaje"
        }
    }

    var badgeSymbol: String {
        switch self {
        case .warrior: return "⚔"
        case .mystic:  return "✦"
        case .wild:    return "⚡"
        }
    }

    var summary: String {
        switch self {
        case .warrior: return "Combate (+18% ATK, +10% HP)"
        case .mystic:  return "Vínculo (+16% DEF, +16% SPD)"
        case .wild:    return "Truncada (+24% ATK Caos)"
        }
    }

    var statMultipliers: (hp: Double, atk: Double, def: Double, spd: Double) {
        switch self {
        case .warrior: return (1.10, 1.18, 1.04, 1.02)
        case .mystic:  return (1.06, 1.04, 1.16, 1.16)
        case .wild:    return (0.98, 1.24, 0.92, 1.12)
        }
    }
}

// MARK: - 3 Selectable Evolution Paces (Classic V-Pet default!)

enum EvolutionPace: String, Codable, CaseIterable, Identifiable {
    case classicVPets = "classicVPets"       // Default: 2h / 1 día (24h) / 3 días (72h)
    case realisticWeek = "realisticWeek"     // Hardcore 90s: 6h / 2 días (48h) / 5 días (120h)
    case agile = "agile"                     // Quick: 30m / 6h / 24h

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .classicVPets:  return "Clásico V-Pet (2h / 1d / 3d)"
        case .realisticWeek: return "Realista 1 Semana (6h / 2d / 5d)"
        case .agile:         return "Ágil (30m / 6h / 1d)"
        }
    }

    var shortName: String {
        switch self {
        case .classicVPets:  return "Clásico"
        case .realisticWeek: return "Semana"
        case .agile:         return "Ágil"
        }
    }

    func requiredLevel(for stage: EvolutionStage) -> Int {
        switch (self, stage) {
        case (_, .egg):               return 0
        case (_, .baby):              return 1
        case (.agile, .rookie):       return 4
        case (.agile, .champion):     return 9
        case (.agile, .mega):         return 15
        case (.classicVPets, .rookie):    return 5
        case (.classicVPets, .champion):  return 10
        case (.classicVPets, .mega):      return 18
        case (.realisticWeek, .rookie):   return 6
        case (.realisticWeek, .champion): return 12
        case (.realisticWeek, .mega):     return 20
        }
    }

    func requiredAgeMinutes(for stage: EvolutionStage) -> Double {
        switch (self, stage) {
        case (_, .egg), (_, .baby):       return 0
        case (.agile, .rookie):           return 30
        case (.agile, .champion):         return 360
        case (.agile, .mega):             return 1440
        case (.classicVPets, .rookie):    return 120      // 2 horas
        case (.classicVPets, .champion):  return 1440     // 1 día (24h)
        case (.classicVPets, .mega):      return 4320     // 3 días (72h)
        case (.realisticWeek, .rookie):   return 360      // 6 horas
        case (.realisticWeek, .champion): return 2880     // 2 días (48h)
        case (.realisticWeek, .mega):     return 7200     // 5 días (120h)
        }
    }
}

// MARK: - Dynamic Personality, Bond & Memory Diary

enum PetPersonality: String, Codable, CaseIterable {
    case brave = "brave"
    case affectionate = "affectionate"
    case foodie = "foodie"
    case curious = "curious"
    case serene = "serene"
    case rebel = "rebel"

    var title: String {
        switch self {
        case .brave:        return "Valiente"
        case .affectionate: return "Cariñosa"
        case .foodie:       return "Glotona"
        case .curious:      return "Curiosa"
        case .serene:       return "Tranquila"
        case .rebel:        return "Rebelde"
        }
    }

    var petQuote: String {
        switch self {
        case .brave:        return "¡Listo para el próximo combate!"
        case .affectionate: return "¡Me encanta pasar el día contigo!"
        case .foodie:       return "¿Tenemos algo rico de comer?"
        case .curious:      return "¡Vamos a explorar un nuevo sitio!"
        case .serene:       return "Qué paz estar aquí en tu escritorio."
        case .rebel:        return "¡Nadie manda sobre mi poder!"
        }
    }
}

struct MemoryEntry: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var date: Date = Date()
    var icon: String
    var text: String
}

// MARK: - Daily Quests & Streak

enum DailyQuestKind: String, Codable, CaseIterable {
    case winBattles
    case completeWalk
    case playMiniGames
    case feedMeals
    case focusPomodoro
    case petOrDiscipline

    var title: String {
        switch self {
        case .winBattles:      return "Gana 2 combates 1v1"
        case .completeWalk:    return "Haz 1 Paseo (1-3h)"
        case .playMiniGames:   return "Juega 2 minijuegos"
        case .feedMeals:       return "Alimenta 2 veces"
        case .focusPomodoro:   return "1 sesión Pomodoro"
        case .petOrDiscipline: return "Mima o disciplina 2x"
        }
    }

    var targetCount: Int {
        switch self {
        case .winBattles:      return 2
        case .completeWalk:    return 1
        case .playMiniGames:   return 2
        case .feedMeals:       return 2
        case .focusPomodoro:   return 1
        case .petOrDiscipline: return 2
        }
    }
}

struct DailyQuest: Codable, Identifiable, Equatable {
    var id: String { kind.rawValue }
    var kind: DailyQuestKind
    var progress: Int = 0
    var claimed: Bool = false

    var isCompleted: Bool { progress >= kind.targetCount }
}

enum EvolutionStage: Int, Codable, CaseIterable, Comparable {
    case egg = 0
    case baby = 1
    case rookie = 2
    case champion = 3
    case mega = 4

    static func < (lhs: EvolutionStage, rhs: EvolutionStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var title: String {
        switch self {
        case .egg:      return "Huevo"
        case .baby:     return "Bebé"
        case .rookie:   return "Novato"
        case .champion: return "Campeón"
        case .mega:     return "Mega"
        }
    }

    /// Balanced paced progression: requires BOTH level AND real time lived (counted even offline!)
    var requiredLevel: Int {
        switch self {
        case .egg:      return 0
        case .baby:     return 1
        case .rookie:   return 4
        case .champion: return 9
        case .mega:     return 15
        }
    }

    /// Minimum age in minutes required to reach this stage (passes naturally in real time / days)
    var requiredAgeMinutes: Double {
        switch self {
        case .egg:      return 0
        case .baby:     return 0
        case .rookie:   return 30      // 30 minutes (or 1 completed Expedition accelerates!)
        case .champion: return 360     // 6 hours real time
        case .mega:     return 1440    // 24 hours (1 full day) real time
        }
    }

    var statMultiplier: Double {
        switch self {
        case .egg:      return 0.5
        case .baby:     return 1.0
        case .rookie:   return 1.55
        case .champion: return 2.40
        case .mega:     return 3.65
        }
    }

    var next: EvolutionStage? {
        EvolutionStage(rawValue: rawValue + 1)
    }
}

// MARK: - Skill Tree & Attribute Upgrades (SP + Bits)

enum SkillNode: String, Codable, CaseIterable, Identifiable {
    case bruteForce = "bruteForce"       // +ATK
    case ironShell = "ironShell"         // +DEF
    case vitality = "vitality"           // +HP
    case swiftReflex = "swiftReflex"     // +SPD & Crit
    case elementalMastery = "elemental"  // +Special & Passive power
    case sageAura = "sageAura"           // +EXP & +Bits bonus

    var id: String { rawValue }

    var title: String {
        switch self {
        case .bruteForce:       return "Fuerza Bruta"
        case .ironShell:        return "Coraza Férrea"
        case .vitality:         return "Vitalidad"
        case .swiftReflex:      return "Reflejos"
        case .elementalMastery: return "Maestría Elem."
        case .sageAura:         return "Aura Sabio"
        }
    }

    var shortEffect: String {
        switch self {
        case .bruteForce:       return "+4 ATK por rango"
        case .ironShell:        return "+4 DEF por rango"
        case .vitality:         return "+16 HP por rango"
        case .swiftReflex:      return "+4 SPD +3% Crit"
        case .elementalMastery: return "+12% Daño Especial"
        case .sageAura:         return "+12% EXP y Bits"
        }
    }

    var maxRank: Int { 5 }
    var bitCostPerRank: Int { 45 }
}

// MARK: - Expedition / Walk Mode (1h, 2h, 3h across 4 biomes)

enum WalkZone: String, Codable, CaseIterable, Identifiable {
    case forest = "forest"
    case meadow = "meadow"
    case mountain = "mountain"
    case underground = "underground"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .forest:      return "Bosque Esmeralda"
        case .meadow:      return "Pradera Dorada"
        case .mountain:    return "Montaña Volcánica"
        case .underground: return "Subsuelo Abisal"
        }
    }

    var shortBonus: String {
        switch self {
        case .forest:      return "+EXP • Frutas/Pociones"
        case .meadow:      return "+Bits • +SPD • Feliz"
        case .mountain:    return "++EXP • +ATK • Rudo"
        case .underground: return "Raros • Cristales Fusión"
        }
    }

    var skyColor: Color {
        switch self {
        case .forest:      return Color(red: 0.14, green: 0.44, blue: 0.28)
        case .meadow:      return Color(red: 0.34, green: 0.72, blue: 0.94)
        case .mountain:    return Color(red: 0.48, green: 0.22, blue: 0.18)
        case .underground: return Color(red: 0.12, green: 0.10, blue: 0.24)
        }
    }

    var groundColor: Color {
        switch self {
        case .forest:      return Color(red: 0.12, green: 0.34, blue: 0.16)
        case .meadow:      return Color(red: 0.36, green: 0.74, blue: 0.26)
        case .mountain:    return Color(red: 0.36, green: 0.24, blue: 0.20)
        case .underground: return Color(red: 0.20, green: 0.16, blue: 0.32)
        }
    }
}

enum WalkDuration: Int, Codable, CaseIterable, Identifiable {
    case oneHour = 1
    case twoHours = 2
    case threeHours = 3

    var id: Int { rawValue }

    var title: String { "\(rawValue) Hora\(rawValue > 1 ? "s" : "")" }
    var seconds: TimeInterval { TimeInterval(rawValue * 3600) }
    var rewardMultiplier: Double {
        switch self {
        case .oneHour:    return 1.0
        case .twoHours:   return 2.2
        case .threeHours: return 3.6
        }
    }
}

struct ActiveWalk: Codable, Equatable {
    var zone: WalkZone
    var duration: WalkDuration
    var startedAt: Date
    var endsAt: Date

    var remainingSeconds: TimeInterval {
        max(0, endsAt.timeIntervalSinceNow)
    }

    var progress: Double {
        let total = max(1, endsAt.timeIntervalSince(startedAt))
        let elapsed = Date().timeIntervalSince(startedAt)
        return min(1.0, max(0.0, elapsed / total))
    }

    var isCompleted: Bool {
        Date() >= endsAt
    }
}

// MARK: - Shop: Room Themes, Equipable Accessories & Usable Inventory Items

enum RoomTheme: String, Codable, CaseIterable, Identifiable {
    case classicMeadow = "classicMeadow"
    case retroDojo = "retroDojo"
    case sunnyBeach = "sunnyBeach"
    case cyberDeck = "cyberDeck"
    case magmaPeak = "magmaPeak"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classicMeadow: return "Pradera Clásica"
        case .retroDojo:     return "Dojo Retro"
        case .sunnyBeach:    return "Playa Tropical"
        case .cyberDeck:     return "Nave Ciber"
        case .magmaPeak:     return "Volcán Carmesí"
        }
    }

    var cost: Int {
        switch self {
        case .classicMeadow: return 0
        case .retroDojo:     return 90
        case .sunnyBeach:    return 110
        case .cyberDeck:     return 140
        case .magmaPeak:     return 160
        }
    }

    var floorColor: Color {
        switch self {
        case .classicMeadow: return Color(red: 0.24, green: 0.68, blue: 0.30)
        case .retroDojo:     return Color(red: 0.62, green: 0.42, blue: 0.22)
        case .sunnyBeach:    return Color(red: 0.92, green: 0.80, blue: 0.44)
        case .cyberDeck:     return Color(red: 0.14, green: 0.22, blue: 0.34)
        case .magmaPeak:     return Color(red: 0.34, green: 0.16, blue: 0.16)
        }
    }
}

enum PetAccessory: String, Codable, CaseIterable, Identifiable {
    case none = "none"
    case pixelGlasses = "pixelGlasses"
    case royalCrown = "royalCrown"
    case redScarf = "redScarf"
    case starHalo = "starHalo"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:         return "Sin Accesorio"
        case .pixelGlasses: return "Gafas Pixel"
        case .royalCrown:   return "Corona Real"
        case .redScarf:     return "Pañuelo Héroe"
        case .starHalo:     return "Halo Estelar"
        }
    }

    var cost: Int {
        switch self {
        case .none:         return 0
        case .pixelGlasses: return 75
        case .royalCrown:   return 150
        case .redScarf:     return 95
        case .starHalo:     return 180
        }
    }
}

enum ShopItemType: String, Codable, CaseIterable, Identifiable {
    case hpPotion = "hpPotion"
    case energyCell = "energyCell"
    case antiParalyze = "antiParalyze"
    case burnHeal = "burnHeal"
    case antidote = "antidote"
    case awakening = "awakening"
    case fusionCrystal = "fusionCrystal"
    case chronoCore = "chronoCore"

    var id: String { rawValue }

    static let towerCombatItems: [ShopItemType] = [
        .hpPotion, .energyCell, .antiParalyze, .burnHeal, .antidote, .awakening
    ]

    var title: String {
        switch self {
        case .hpPotion:      return "Poción HP"
        case .energyCell:    return "Batería PP"
        case .antiParalyze:  return "Antiparalizante"
        case .burnHeal:      return "Antiquemar"
        case .antidote:      return "Antídoto"
        case .awakening:     return "Despertar"
        case .fusionCrystal: return "Cristal Fusión"
        case .chronoCore:    return "Núcleo Crono"
        }
    }

    var shortTowerTitle: String {
        switch self {
        case .hpPotion:      return "POCIÓN HP"
        case .energyCell:    return "BATERÍA PP"
        case .antiParalyze:  return "ANTIPARAL."
        case .burnHeal:      return "ANTIQUEMAR"
        case .antidote:      return "ANTÍDOTO"
        case .awakening:     return "DESPERTAR"
        case .fusionCrystal: return "CRISTAL F."
        case .chronoCore:    return "NÚCLEO CR."
        }
    }

    var subtitle: String {
        switch self {
        case .hpPotion:      return "Cura 50% PS en combate"
        case .energyCell:    return "+5 PP (Torre) / +65% EN"
        case .antiParalyze:  return "Cura Parálisis (PAR)"
        case .burnHeal:      return "Cura Quemadura (QUE)"
        case .antidote:      return "Cura Veneno (VEN)"
        case .awakening:     return "Cura Sueño (DOR)"
        case .fusionCrystal: return "Gratis al fusionar razas"
        case .chronoCore:    return "+6h edad evolutiva"
        }
    }

    var cost: Int {
        switch self {
        case .hpPotion:      return 35
        case .energyCell:    return 40
        case .antiParalyze:  return 20
        case .burnHeal:      return 20
        case .antidote:      return 20
        case .awakening:     return 20
        case .fusionCrystal: return 110
        case .chronoCore:    return 130
        }
    }
}

// MARK: - Weather & Real-Time Day Cycle + Surprise Events

enum WeatherKind: String, Codable, CaseIterable {
    case clear = "clear"
    case rain = "rain"
    case snow = "snow"
    case meteorShower = "meteorShower"

    var label: String {
        switch self {
        case .clear:        return "Despejado"
        case .rain:         return "Lluvia"
        case .snow:         return "Nieve"
        case .meteorShower: return "Estrellas"
        }
    }
}

enum SurpriseEventKind: String, Codable {
    case bitChest
    case expStar
    case freeFruit
    case wanderingRival
}

// MARK: - Achievements

enum AchievementID: String, Codable, CaseIterable, Identifiable {
    case firstHatch = "firstHatch"
    case firstChampion = "firstChampion"
    case firstMega = "firstMega"
    case cupWinner = "cupWinner"
    case walker = "walker"
    case fusionMaster = "fusionMaster"
    case pomodoroHero = "pomodoroHero"
    case collector4 = "collector4"
    case skillMaster = "skillMaster"
    case goldenRebirth = "goldenRebirth"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstHatch:    return "Primer Nacimiento"
        case .firstChampion: return "Despertar Campeón"
        case .firstMega:     return "Poder Mega"
        case .cupWinner:     return "Campeón Copa Retro"
        case .walker:        return "Explorador de Paseo"
        case .fusionMaster:  return "Maestro de Fusión"
        case .pomodoroHero:  return "Foco Pomodoro"
        case .collector4:    return "Escuadrón Completo"
        case .skillMaster:   return "Sabio de Habilidades"
        case .goldenRebirth: return "Linaje Dorado"
        }
    }

    var description: String {
        switch self {
        case .firstHatch:    return "Eclosiona tu primer huevo."
        case .firstChampion: return "Evoluciona una mascota a etapa Campeón."
        case .firstMega:     return "Alcanza la forma final Mega."
        case .cupWinner:     return "Gana las 5 rondas de la Copa Retro-Gotchi."
        case .walker:        return "Completa un Paseo de expedición."
        case .fusionMaster:  return "Desbloquea una Forma Oculta de Fusión."
        case .pomodoroHero:  return "Completa una sesión Pomodoro de 25 min."
        case .collector4:    return "Ten 4 mascotas activas en tus slots."
        case .skillMaster:   return "Sube una habilidad al rango máximo (5/5)."
        case .goldenRebirth: return "Renace una mascota Mega en un Huevo Heredero."
        }
    }
}

// MARK: - Food Catalog

enum FoodType: String, Codable, CaseIterable, Identifiable {
    case meat = "meat"
    case ramen = "ramen"
    case iceCream = "iceCream"
    case protein = "protein"
    case mysticFruit = "mysticFruit"
    case vitaminX = "vitaminX"

    var id: String { rawValue }

    var name: String {
        switch self {
        case .meat:        return "Carne Clásica"
        case .ramen:       return "Ramen Power"
        case .iceCream:    return "Helado Dulce"
        case .protein:     return "Batido Proteína"
        case .mysticFruit: return "Fruta Mística"
        case .vitaminX:    return "Vitamina X"
        }
    }

    var subtitle: String {
        switch self {
        case .meat:        return "+30 Hambre • Gratis"
        case .ramen:       return "+55 Hambre +12 Feliz"
        case .iceCream:    return "+32 Feliz (Cuidado abuso)"
        case .protein:     return "+2 ATK • Orient. Guerrero"
        case .mysticFruit: return "+25 Hambre +5 HP • Místico"
        case .vitaminX:    return "+28 EXP +30 Energía"
        }
    }

    var cost: Int {
        switch self {
        case .meat: return 0
        case .ramen: return 15
        case .iceCream: return 12
        case .protein: return 25
        case .mysticFruit: return 30
        case .vitaminX: return 40
        }
    }

    var hungerGain: Double {
        switch self {
        case .meat: return 30; case .ramen: return 55; case .iceCream: return 10
        case .protein: return 15; case .mysticFruit: return 25; case .vitaminX: return 10
        }
    }
    var happinessGain: Double {
        switch self {
        case .meat: return 6; case .ramen: return 12; case .iceCream: return 32
        case .protein: return 4; case .mysticFruit: return 20; case .vitaminX: return 8
        }
    }
    var energyGain: Double {
        switch self {
        case .meat: return 6; case .ramen: return 16; case .iceCream: return 8
        case .protein: return 20; case .mysticFruit: return 18; case .vitaminX: return 30
        }
    }
    var weightGain: Int {
        switch self {
        case .meat: return 1; case .ramen: return 2; case .iceCream: return 3
        case .protein: return 1; case .mysticFruit: return 0; case .vitaminX: return 0
        }
    }
    var bonusAtk: Int { self == .protein ? 2 : 0 }
    var bonusMaxHP: Int { self == .mysticFruit ? 5 : 0 }
    var bonusExp: Int { self == .vitaminX ? 28 : 5 }
}

// MARK: - Pet State (with Fusion, Skills, Expeditions, Accessories, Legacy Generation)

struct PetState: Codable, Identifiable {
    var id: UUID = UUID()
    var customName: String
    var race: PetRace
    var secondaryFusionRace: PetRace? = nil
    var fusionId: String? = nil

    var stage: EvolutionStage = .egg
    var branch: EvolutionBranch = .mystic
    var generation: Int = 1 // Increases on Legacy Rebirth (+12% permanent stats per gen!)
    var eggHatchProgress: Double = 0

    var level: Int = 1
    var exp: Int = 0
    var skillPoints: Int = 1
    var skills: [String: Int] = [:] // SkillNode.rawValue -> rank (0..5)

    // Needs (0..100)
    var hunger: Double = 88
    var happiness: Double = 88
    var energy: Double = 100
    var discipline: Double = 55
    var weight: Int = 10

    // Health & balanced poop timer
    var poopCount: Int = 0
    var secondsUntilNextPoop: Double = 960
    var recentSweetCount: Int = 0
    var isSick: Bool = false
    var isSleeping: Bool = false
    var wantsAttention: Bool = false
    var careMistakes: Int = 0

    // Branch affinities & expeditions
    var miniGamesPlayed: Int = 0
    var proteinEaten: Int = 0
    var mysticFruitEaten: Int = 0
    var walksCompleted: Int = 0
    var activeWalk: ActiveWalk? = nil

    // Customization, Bond & Diary per pet
    var accessory: PetAccessory = .none
    var bondXP: Int = 0 // 0..1000 -> Bond Level 1..10
    var memories: [MemoryEntry] = []
    var lastChronoCoreDay: String? = nil

    // Trained bonuses
    var bonusHP: Int = 0
    var bonusATK: Int = 0
    var bonusDEF: Int = 0
    var bonusSPD: Int = 0

    // Battle record, trophies, Independent Battle Tower RPG progression (Lv 1..1000+∞) & economy
    var wins: Int = 0
    var losses: Int = 0
    var cupTrophies: Int = 0
    var towerBestFloor: Int = 0
    var towerTotalFloorsCleared: Int = 0
    var towerLevel: Int = 1           // Independent from global `level`!
    var towerExp: Int = 0
    var towerMoves: [EquippedTowerMove] = []
    var bits: Int = 120
    var ageMinutes: Double = 0
    var bornAt: Date = Date()
    var lastUpdatedAt: Date = Date()

    var fusionRecipe: FusionRecipe? {
        FusionCatalog.recipe(byId: fusionId)
    }

    var isFused: Bool { fusionRecipe != nil }

    var speciesName: String {
        if let f = fusionRecipe { return f.name }
        return race.speciesName(for: stage, branch: branch)
    }

    var displayName: String {
        customName.isEmpty ? speciesName : customName
    }

    var dexKey: String {
        if let f = fusionRecipe { return f.dexKey }
        return "\(race.rawValue)_\(stage.rawValue)_\(stage >= .champion ? branch.rawValue : "base")"
    }

    func skillRank(_ node: SkillNode) -> Int {
        skills[node.rawValue] ?? 0
    }

    var expToNextLevel: Int {
        52 + (level * 36) + (level * level * 6)
    }

    var expProgress: Double {
        min(1.0, Double(exp) / Double(max(1, expToNextLevel)))
    }

    var legacyMultiplier: Double {
        1.0 + Double(max(0, generation - 1)) * 0.12
    }

    var fusionMultiplier: Double {
        isFused ? 1.18 : 1.0
    }

    var expAndBitsMultiplier: Double {
        1.0 + Double(skillRank(.sageAura)) * 0.12
    }

    var specialPowerMultiplier: Double {
        1.0 + Double(skillRank(.elementalMastery)) * 0.12
    }

    var projectedBranch: EvolutionBranch {
        if careMistakes >= 3 || discipline < 32 || recentSweetCount >= 4 {
            return .wild
        }
        let warriorScore = (wins * 3) + (proteinEaten * 2) + (discipline >= 65 ? 3 : 0) + (bonusATK / 2)
        let mysticScore = (miniGamesPlayed * 2) + (mysticFruitEaten * 3) + (careMistakes == 0 ? 4 : 0) + (happiness >= 75 ? 2 : 0)
        return warriorScore >= mysticScore ? .warrior : .mystic
    }

    var careRank: String {
        if careMistakes == 0 && discipline >= 70 { return "S • Maestro" }
        if careMistakes <= 1 && discipline >= 50 { return "A • Genial" }
        if careMistakes <= 3 { return "B • Normal" }
        return "C • Salvaje"
    }

    var careBonusMultiplier: Double {
        switch careMistakes {
        case 0: return 1.12
        case 1...2: return 1.05
        case 3...4: return 1.0
        default: return 0.96
        }
    }

    var bondLevel: Int {
        min(10, 1 + bondXP / 100)
    }

    var bondBonusMultiplier: Double {
        1.0 + Double(bondLevel - 1) * 0.012 // up to +10.8% bond stat affinity!
    }

    var personality: PetPersonality {
        if careMistakes >= 3 || discipline < 35 { return .rebel }
        if wins >= 5 && wins >= miniGamesPlayed { return .brave }
        if walksCompleted >= 2 { return .curious }
        if weight >= 26 || recentSweetCount >= 2 { return .foodie }
        if bondLevel >= 4 || happiness >= 88 { return .affectionate }
        return .serene
    }

    /// Permanent stat bonus from Battle Tower mastery (+2% every 5 floors up to +20% at Floor 50!)
    var towerMasteryMultiplier: Double {
        1.0 + min(0.20, Double(towerBestFloor / 5) * 0.02)
    }

    var towerRankTitle: String {
        switch towerBestFloor {
        case 1000...: return "Dios ∞ (P\(towerBestFloor))"
        case 500..<1000: return "Mítico (P\(towerBestFloor))"
        case 100..<500: return "Leyenda (P\(towerBestFloor))"
        case 50..<100: return "Maestro (P\(towerBestFloor))"
        case 20..<50: return "Oro (P\(towerBestFloor))"
        case 10..<20: return "Plata (P\(towerBestFloor))"
        case 5..<10: return "Bronce (P\(towerBestFloor))"
        default: return "Aspirante (P\(towerBestFloor))"
        }
    }

    var towerExpToNextLevel: Int {
        60 + (towerLevel * 24) + (towerLevel * towerLevel / 12)
    }

    var towerExpRatio: Double {
        min(1.0, max(0.0, Double(towerExp) / Double(max(1, towerExpToNextLevel))))
    }

    /// Smooth progress bar toward the next independent Battle Tower evolution (Lv.7, Lv.20, Lv.45)
    var towerEvolutionProgress: (ratio: Double, targetLabel: String) {
        let lvlProgress = Double(towerLevel) + towerExpRatio
        switch towerStage {
        case .egg, .baby:
            return (min(1.0, max(0.0, (lvlProgress - 1.0) / 6.0)), "N7")
        case .rookie:
            return (min(1.0, max(0.0, (lvlProgress - 7.0) / 13.0)), "N20")
        case .champion:
            return (min(1.0, max(0.0, (lvlProgress - 20.0) / 25.0)), "N45")
        case .mega:
            return (1.0, "MAX")
        }
    }

    /// Independent evolution stage inside the Battle Tower ONLY!
    /// Never modifies the real virtual pet's stage or evolution pace outside the Tower.
    var towerStage: EvolutionStage {
        switch towerLevel {
        case 45...:  return .mega
        case 20..<45: return .champion
        case 7..<20:  return .rookie
        default:      return .baby
        }
    }

    var towerBranch: EvolutionBranch {
        stage >= .champion ? branch : projectedBranch
    }

    /// If the pet is a Fusion, it awakens its Fusion form in the Tower at Mega tier (Tower Lv.45+).
    var towerActiveFusionId: String? {
        towerStage == .mega ? fusionId : nil
    }

    var towerSpeciesName: String {
        if let f = FusionCatalog.recipe(byId: towerActiveFusionId) {
            return f.name
        }
        return race.speciesName(for: towerStage, branch: towerBranch)
    }

    var nextTowerEvolutionHint: String {
        switch towerStage {
        case .egg, .baby: return "Próx. evo Torre: Novato (Nv.T 7)"
        case .rookie:     return "Próx. evo Torre: Campeón (Nv.T 20)"
        case .champion:   return "Próx. evo Torre: Mega (Nv.T 45)"
        case .mega:       return "Forma Máxima en Torre (Nv.T 45+)"
        }
    }

    var effectiveTowerMoves: [EquippedTowerMove] {
        towerMoves.isEmpty ? TowerMoveLibrary.starterMoves(for: race) : towerMoves
    }

    /// Independent RPG stats inside the Battle Tower (scales cleanly from Lv.1 to Lv.1000+!)
    func towerRPGStats(usePetRealStage: Bool = false) -> (hp: Int, atk: Int, def: Int, spd: Int) {
        let w = race.baseStatWeights
        let activeStage = usePetRealStage ? stage : towerStage
        let activeFusion = usePetRealStage ? fusionId : towerActiveFusionId
        let stageBonus = 0.85 + activeStage.statMultiplier * 0.14
        let fMult = (activeFusion != nil) ? 1.24 : 1.0
        let lvl = Double(max(1, towerLevel))
        let hp  = Int((Double(w.hp)  * 0.55 + lvl * 5.2) * stageBonus * fMult) + skillRank(.vitality) * 8
        let atk = Int((Double(w.atk) * 0.70 + lvl * 2.4) * stageBonus * fMult) + skillRank(.bruteForce) * 2
        let def = Int((Double(w.def) * 0.70 + lvl * 2.1) * stageBonus * fMult) + skillRank(.ironShell) * 2
        let spd = Int((Double(w.spd) * 0.70 + lvl * 2.0) * stageBonus * fMult) + skillRank(.swiftReflex) * 2
        return (max(20, hp), max(8, atk), max(6, def), max(6, spd))
    }

    var maxHP: Int {
        let base = Double(race.baseStatWeights.hp) * stage.statMultiplier * (stage >= .champion ? branch.statMultipliers.hp : 1.0)
        let lvl = Double(level - 1) * 7.5
        return Int((base + lvl) * careBonusMultiplier * legacyMultiplier * fusionMultiplier * bondBonusMultiplier * towerMasteryMultiplier) + bonusHP + skillRank(.vitality) * 16
    }

    var attack: Int {
        let base = Double(race.baseStatWeights.atk) * stage.statMultiplier * (stage >= .champion ? branch.statMultipliers.atk : 1.0)
        let lvl = Double(level - 1) * 2.6
        return Int((base + lvl) * careBonusMultiplier * legacyMultiplier * fusionMultiplier * bondBonusMultiplier * towerMasteryMultiplier) + bonusATK + skillRank(.bruteForce) * 4
    }

    var defense: Int {
        let base = Double(race.baseStatWeights.def) * stage.statMultiplier * (stage >= .champion ? branch.statMultipliers.def : 1.0)
        let lvl = Double(level - 1) * 2.2
        return Int((base + lvl) * careBonusMultiplier * legacyMultiplier * fusionMultiplier * bondBonusMultiplier * towerMasteryMultiplier) + bonusDEF + skillRank(.ironShell) * 4
    }

    var speed: Int {
        let base = Double(race.baseStatWeights.spd) * stage.statMultiplier * (stage >= .champion ? branch.statMultipliers.spd : 1.0)
        let lvl = Double(level - 1) * 2.0
        return Int((base + lvl) * careBonusMultiplier * legacyMultiplier * fusionMultiplier * bondBonusMultiplier * towerMasteryMultiplier) + bonusSPD + skillRank(.swiftReflex) * 4
    }

    func canEvolve(pace: EvolutionPace) -> Bool {
        guard stage != .egg, !isFused, let next = stage.next else { return false }
        let levelMet = level >= pace.requiredLevel(for: next)
        let timeMet = ageMinutes >= pace.requiredAgeMinutes(for: next)
        return levelMet && timeMet
    }

    func nextEvolutionRequirementText(pace: EvolutionPace) -> String {
        if isFused { return "Forma Oculta Fusión" }
        guard let next = stage.next else { return "Etapa Final Mega" }
        let reqLvl = pace.requiredLevel(for: next)
        let reqMin = pace.requiredAgeMinutes(for: next)
        let remMin = max(0, Int(ceil(reqMin - ageMinutes)))
        let timeStr: String
        if remMin == 0 {
            timeStr = "Tiempo ✓"
        } else if remMin >= 1440 {
            let days = remMin / 1440
            let hrs = (remMin % 1440) / 60
            timeStr = "\(days)d \(hrs)h"
        } else if remMin >= 60 {
            timeStr = "\(remMin / 60)h \(remMin % 60)m"
        } else {
            timeStr = "\(remMin)m"
        }
        return "Nv.\(reqLvl) + \(timeStr)"
    }

    var canLegacyRebirth: Bool {
        stage == .mega && (level >= 18 || cupTrophies >= 1)
    }

    init(
        id: UUID = UUID(),
        customName: String,
        race: PetRace,
        secondaryFusionRace: PetRace? = nil,
        fusionId: String? = nil,
        stage: EvolutionStage = .egg,
        branch: EvolutionBranch = .mystic,
        generation: Int = 1,
        eggHatchProgress: Double = 0,
        level: Int = 1,
        exp: Int = 0,
        skillPoints: Int = 1,
        skills: [String: Int] = [:],
        hunger: Double = 88,
        happiness: Double = 88,
        energy: Double = 100,
        discipline: Double = 55,
        weight: Int = 10,
        poopCount: Int = 0,
        secondsUntilNextPoop: Double = 960,
        recentSweetCount: Int = 0,
        isSick: Bool = false,
        isSleeping: Bool = false,
        wantsAttention: Bool = false,
        careMistakes: Int = 0,
        miniGamesPlayed: Int = 0,
        proteinEaten: Int = 0,
        mysticFruitEaten: Int = 0,
        walksCompleted: Int = 0,
        activeWalk: ActiveWalk? = nil,
        accessory: PetAccessory = .none,
        bondXP: Int = 0,
        memories: [MemoryEntry] = [],
        lastChronoCoreDay: String? = nil,
        bonusHP: Int = 0,
        bonusATK: Int = 0,
        bonusDEF: Int = 0,
        bonusSPD: Int = 0,
        wins: Int = 0,
        losses: Int = 0,
        cupTrophies: Int = 0,
        towerBestFloor: Int = 0,
        towerTotalFloorsCleared: Int = 0,
        towerLevel: Int = 1,
        towerExp: Int = 0,
        towerMoves: [EquippedTowerMove] = [],
        bits: Int = 120,
        ageMinutes: Double = 0,
        bornAt: Date = Date(),
        lastUpdatedAt: Date = Date()
    ) {
        self.id = id; self.customName = customName; self.race = race
        self.secondaryFusionRace = secondaryFusionRace; self.fusionId = fusionId
        self.stage = stage; self.branch = branch; self.generation = generation
        self.eggHatchProgress = eggHatchProgress; self.level = level; self.exp = exp
        self.skillPoints = skillPoints; self.skills = skills
        self.hunger = hunger; self.happiness = happiness; self.energy = energy
        self.discipline = discipline; self.weight = weight
        self.poopCount = poopCount; self.secondsUntilNextPoop = secondsUntilNextPoop
        self.recentSweetCount = recentSweetCount; self.isSick = isSick
        self.isSleeping = isSleeping; self.wantsAttention = wantsAttention
        self.careMistakes = careMistakes; self.miniGamesPlayed = miniGamesPlayed
        self.proteinEaten = proteinEaten; self.mysticFruitEaten = mysticFruitEaten
        self.walksCompleted = walksCompleted; self.activeWalk = activeWalk
        self.accessory = accessory; self.bondXP = bondXP; self.memories = memories
        self.lastChronoCoreDay = lastChronoCoreDay
        self.bonusHP = bonusHP; self.bonusATK = bonusATK; self.bonusDEF = bonusDEF; self.bonusSPD = bonusSPD
        self.wins = wins; self.losses = losses; self.cupTrophies = cupTrophies
        self.towerBestFloor = towerBestFloor; self.towerTotalFloorsCleared = towerTotalFloorsCleared
        self.towerLevel = towerLevel; self.towerExp = towerExp; self.towerMoves = towerMoves
        self.bits = bits; self.ageMinutes = ageMinutes; self.bornAt = bornAt; self.lastUpdatedAt = lastUpdatedAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        customName = try c.decodeIfPresent(String.self, forKey: .customName) ?? ""
        race = try c.decodeIfPresent(PetRace.self, forKey: .race) ?? .pyro
        secondaryFusionRace = try c.decodeIfPresent(PetRace.self, forKey: .secondaryFusionRace)
        fusionId = try c.decodeIfPresent(String.self, forKey: .fusionId)
        stage = try c.decodeIfPresent(EvolutionStage.self, forKey: .stage) ?? .egg
        branch = try c.decodeIfPresent(EvolutionBranch.self, forKey: .branch) ?? .mystic
        generation = try c.decodeIfPresent(Int.self, forKey: .generation) ?? 1
        eggHatchProgress = try c.decodeIfPresent(Double.self, forKey: .eggHatchProgress) ?? 0
        level = try c.decodeIfPresent(Int.self, forKey: .level) ?? 1
        exp = try c.decodeIfPresent(Int.self, forKey: .exp) ?? 0
        skillPoints = try c.decodeIfPresent(Int.self, forKey: .skillPoints) ?? 1
        skills = try c.decodeIfPresent([String: Int].self, forKey: .skills) ?? [:]
        hunger = try c.decodeIfPresent(Double.self, forKey: .hunger) ?? 85
        happiness = try c.decodeIfPresent(Double.self, forKey: .happiness) ?? 85
        energy = try c.decodeIfPresent(Double.self, forKey: .energy) ?? 100
        discipline = try c.decodeIfPresent(Double.self, forKey: .discipline) ?? 55
        weight = try c.decodeIfPresent(Int.self, forKey: .weight) ?? 10
        poopCount = try c.decodeIfPresent(Int.self, forKey: .poopCount) ?? 0
        secondsUntilNextPoop = try c.decodeIfPresent(Double.self, forKey: .secondsUntilNextPoop) ?? 960
        recentSweetCount = try c.decodeIfPresent(Int.self, forKey: .recentSweetCount) ?? 0
        isSick = try c.decodeIfPresent(Bool.self, forKey: .isSick) ?? false
        isSleeping = try c.decodeIfPresent(Bool.self, forKey: .isSleeping) ?? false
        wantsAttention = try c.decodeIfPresent(Bool.self, forKey: .wantsAttention) ?? false
        careMistakes = try c.decodeIfPresent(Int.self, forKey: .careMistakes) ?? 0
        miniGamesPlayed = try c.decodeIfPresent(Int.self, forKey: .miniGamesPlayed) ?? 0
        proteinEaten = try c.decodeIfPresent(Int.self, forKey: .proteinEaten) ?? 0
        mysticFruitEaten = try c.decodeIfPresent(Int.self, forKey: .mysticFruitEaten) ?? 0
        walksCompleted = try c.decodeIfPresent(Int.self, forKey: .walksCompleted) ?? 0
        activeWalk = try c.decodeIfPresent(ActiveWalk.self, forKey: .activeWalk)
        accessory = try c.decodeIfPresent(PetAccessory.self, forKey: .accessory) ?? .none
        bondXP = try c.decodeIfPresent(Int.self, forKey: .bondXP) ?? 0
        memories = try c.decodeIfPresent([MemoryEntry].self, forKey: .memories) ?? []
        lastChronoCoreDay = try c.decodeIfPresent(String.self, forKey: .lastChronoCoreDay)
        bonusHP = try c.decodeIfPresent(Int.self, forKey: .bonusHP) ?? 0
        bonusATK = try c.decodeIfPresent(Int.self, forKey: .bonusATK) ?? 0
        bonusDEF = try c.decodeIfPresent(Int.self, forKey: .bonusDEF) ?? 0
        bonusSPD = try c.decodeIfPresent(Int.self, forKey: .bonusSPD) ?? 0
        wins = try c.decodeIfPresent(Int.self, forKey: .wins) ?? 0
        losses = try c.decodeIfPresent(Int.self, forKey: .losses) ?? 0
        cupTrophies = try c.decodeIfPresent(Int.self, forKey: .cupTrophies) ?? 0
        towerBestFloor = try c.decodeIfPresent(Int.self, forKey: .towerBestFloor) ?? 0
        towerTotalFloorsCleared = try c.decodeIfPresent(Int.self, forKey: .towerTotalFloorsCleared) ?? 0
        towerLevel = try c.decodeIfPresent(Int.self, forKey: .towerLevel) ?? 1
        towerExp = try c.decodeIfPresent(Int.self, forKey: .towerExp) ?? 0
        towerMoves = try c.decodeIfPresent([EquippedTowerMove].self, forKey: .towerMoves) ?? []
        bits = try c.decodeIfPresent(Int.self, forKey: .bits) ?? 120
        ageMinutes = try c.decodeIfPresent(Double.self, forKey: .ageMinutes) ?? 0
        bornAt = try c.decodeIfPresent(Date.self, forKey: .bornAt) ?? Date()
        lastUpdatedAt = try c.decodeIfPresent(Date.self, forKey: .lastUpdatedAt) ?? Date()
    }

    static func newEgg(race: PetRace, generation: Int = 1) -> PetState {
        PetState(
            customName: "",
            race: race,
            stage: .egg,
            branch: .mystic,
            generation: generation,
            eggHatchProgress: 0,
            level: 1,
            exp: 0,
            skillPoints: generation > 1 ? 3 : 1,
            hunger: 88,
            happiness: 88,
            energy: 100,
            discipline: 55,
            weight: 8,
            secondsUntilNextPoop: Double.random(in: 840...1200),
            bits: 120
        )
    }

    static func opponentFighter(race: PetRace, stage: EvolutionStage, branch: EvolutionBranch, level: Int, fusionId: String? = nil) -> PetState {
        var p = newEgg(race: race)
        p.stage = stage
        p.branch = branch
        p.fusionId = fusionId
        p.eggHatchProgress = 100
        p.level = level
        p.weight = 14 + level
        return p
    }
}

// MARK: - Hardware Shell Formats, 10 Skins, 7 LCD Modes, Sizes & Desktop Layers

enum ShellForm: String, Codable, CaseIterable, Identifiable {
    case classicEgg = "classicEgg"
    case tacticalBrick = "tacticalBrick"
    case chronoCore = "chronoCore"
    case pocketCapsule = "pocketCapsule"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .classicEgg:    return "Huevo Clásico"
        case .tacticalBrick: return "Ladrillo Táctico 97"
        case .chronoCore:    return "Núcleo Octagonal"
        case .pocketCapsule: return "Cápsula Pocket"
        }
    }
}

enum ShellSkin: String, Codable, CaseIterable, Identifiable {
    case flameRed = "flameRed"
    case cyberBlue = "cyberBlue"
    case retroYellow = "retroYellow"
    case atomicPurple = "atomicPurple"
    case jungleClear = "jungleClear"
    case obsidianGold = "obsidianGold"
    case classicPearl = "classicPearl"
    case sakuraPink = "sakuraPink"
    case titaniumSteel = "titaniumSteel"
    case mechaOrange = "mechaOrange"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .flameRed:      return "Rojo Volcánico"
        case .cyberBlue:     return "Azul Ciber"
        case .retroYellow:   return "Amarillo Solar 97"
        case .atomicPurple:  return "Púrpura Cristal"
        case .jungleClear:   return "Verde Jungla Cristal"
        case .obsidianGold:  return "Obsidiana y Oro"
        case .classicPearl:  return "Perla Retro 89"
        case .sakuraPink:    return "Rosa Sakura"
        case .titaniumSteel: return "Titán Metálico"
        case .mechaOrange:   return "Naranja Mecha"
        }
    }

    var primaryGradient: [Color] {
        switch self {
        case .flameRed:      return [Color(red: 0.96, green: 0.24, blue: 0.19), Color(red: 0.70, green: 0.08, blue: 0.12)]
        case .cyberBlue:     return [Color(red: 0.16, green: 0.54, blue: 0.98), Color(red: 0.07, green: 0.25, blue: 0.66)]
        case .retroYellow:   return [Color(red: 1.00, green: 0.84, blue: 0.20), Color(red: 0.86, green: 0.60, blue: 0.05)]
        case .atomicPurple:  return [Color(red: 0.56, green: 0.30, blue: 0.92), Color(red: 0.30, green: 0.13, blue: 0.62)]
        case .jungleClear:   return [Color(red: 0.14, green: 0.76, blue: 0.44), Color(red: 0.05, green: 0.44, blue: 0.26)]
        case .obsidianGold:  return [Color(red: 0.22, green: 0.23, blue: 0.28), Color(red: 0.09, green: 0.09, blue: 0.12)]
        case .classicPearl:  return [Color(red: 0.86, green: 0.85, blue: 0.82), Color(red: 0.68, green: 0.67, blue: 0.64)]
        case .sakuraPink:    return [Color(red: 0.99, green: 0.56, blue: 0.74), Color(red: 0.86, green: 0.28, blue: 0.52)]
        case .titaniumSteel: return [Color(red: 0.56, green: 0.62, blue: 0.70), Color(red: 0.28, green: 0.33, blue: 0.42)]
        case .mechaOrange:   return [Color(red: 0.98, green: 0.48, blue: 0.14), Color(red: 0.78, green: 0.24, blue: 0.06)]
        }
    }

    var bezelColor: Color {
        switch self {
        case .flameRed:      return Color(red: 1.00, green: 0.84, blue: 0.22)
        case .cyberBlue:     return Color(red: 0.88, green: 0.94, blue: 1.00)
        case .retroYellow:   return Color(red: 0.16, green: 0.42, blue: 0.92)
        case .atomicPurple:  return Color(red: 0.38, green: 0.94, blue: 0.84)
        case .jungleClear:   return Color(red: 0.96, green: 0.92, blue: 0.34)
        case .obsidianGold:  return Color(red: 0.94, green: 0.78, blue: 0.30)
        case .classicPearl:  return Color(red: 0.34, green: 0.36, blue: 0.42)
        case .sakuraPink:    return Color(red: 1.00, green: 0.95, blue: 0.98)
        case .titaniumSteel: return Color(red: 0.22, green: 0.82, blue: 1.00)
        case .mechaOrange:   return Color(red: 0.18, green: 0.20, blue: 0.26)
        }
    }

    var buttonColor: Color {
        switch self {
        case .flameRed:      return Color(red: 1.00, green: 0.82, blue: 0.18)
        case .cyberBlue:     return Color(red: 1.00, green: 0.34, blue: 0.26)
        case .retroYellow:   return Color(red: 0.94, green: 0.20, blue: 0.24)
        case .atomicPurple:  return Color(red: 0.98, green: 0.40, blue: 0.76)
        case .jungleClear:   return Color(red: 1.00, green: 0.62, blue: 0.16)
        case .obsidianGold:  return Color(red: 0.92, green: 0.74, blue: 0.26)
        case .classicPearl:  return Color(red: 0.64, green: 0.12, blue: 0.32)
        case .sakuraPink:    return Color(red: 1.00, green: 0.86, blue: 0.32)
        case .titaniumSteel: return Color(red: 0.18, green: 0.78, blue: 0.98)
        case .mechaOrange:   return Color(red: 0.24, green: 0.92, blue: 0.62)
        }
    }

    var logoTextColor: Color { self == .classicPearl ? Color(red: 0.18, green: 0.20, blue: 0.38) : .white }
    var isTranslucent: Bool { self == .atomicPurple || self == .jungleClear }
}

// MARK: - 11 Illustrated Collector Special Masks (1 Starter + 10 Achievement Unlockables)

enum SpecialMask: String, Codable, CaseIterable, Identifiable {
    case cosmicGalaxy = "cosmicGalaxy"       // Unlocked from start! (Nebula, ringed planets, retro rocket)
    case dragonVolcano = "dragonVolcano"     // Unlock: firstHatch
    case coralOcean = "coralOcean"           // Unlock: walker
    case enchantedJungle = "enchantedJungle" // Unlock: firstChampion
    case vaporwave90s = "vaporwave90s"       // Unlock: pomodoroHero
    case cyberCircuit = "cyberCircuit"       // Unlock: skillMaster
    case sweetSakura = "sweetSakura"         // Unlock: collector4
    case thunderStorm = "thunderStorm"       // Unlock: firstMega
    case lunarEclipse = "lunarEclipse"       // Unlock: fusionMaster
    case retroComicPop = "retroComicPop"     // Unlock: cupWinner
    case imperialGold = "imperialGold"       // Unlock: goldenRebirth

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cosmicGalaxy:    return "Galaxia Cósmica"
        case .dragonVolcano:   return "Volcán Dragón"
        case .coralOcean:      return "Océano Coral"
        case .enchantedJungle: return "Selva Encantada"
        case .vaporwave90s:    return "Vaporwave 90s"
        case .cyberCircuit:    return "Circuito Cyber"
        case .sweetSakura:     return "Dulce Sakura"
        case .thunderStorm:    return "Tormenta Plasma"
        case .lunarEclipse:    return "Eclipse Lunar"
        case .retroComicPop:   return "Cómic Pop 90s"
        case .imperialGold:    return "Oro Imperial"
        }
    }

    var requiredAchievement: AchievementID? {
        switch self {
        case .cosmicGalaxy:    return nil // Available right from the start!
        case .dragonVolcano:   return .firstHatch
        case .coralOcean:      return .walker
        case .enchantedJungle: return .firstChampion
        case .vaporwave90s:    return .pomodoroHero
        case .cyberCircuit:    return .skillMaster
        case .sweetSakura:     return .collector4
        case .thunderStorm:    return .firstMega
        case .lunarEclipse:    return .fusionMaster
        case .retroComicPop:   return .cupWinner
        case .imperialGold:    return .goldenRebirth
        }
    }

    var unlockHint: String {
        if let ach = requiredAchievement {
            return "Logro: \(ach.title) — \(ach.description)"
        }
        return "Disponible desde el inicio"
    }

    static func maskUnlocked(by achievement: AchievementID) -> SpecialMask? {
        allCases.first { $0.requiredAchievement == achievement }
    }

    var baseGradient: [Color] {
        switch self {
        case .cosmicGalaxy:
            return [Color(red: 0.42, green: 0.22, blue: 0.78), Color(red: 0.24, green: 0.14, blue: 0.56), Color(red: 0.36, green: 0.20, blue: 0.68)]
        case .dragonVolcano:
            return [Color(red: 0.30, green: 0.06, blue: 0.08), Color(red: 0.68, green: 0.12, blue: 0.08), Color(red: 0.22, green: 0.05, blue: 0.07)]
        case .coralOcean:
            return [Color(red: 0.08, green: 0.52, blue: 0.86), Color(red: 0.06, green: 0.74, blue: 0.78), Color(red: 0.06, green: 0.36, blue: 0.68)]
        case .enchantedJungle:
            return [Color(red: 0.08, green: 0.48, blue: 0.26), Color(red: 0.18, green: 0.68, blue: 0.34), Color(red: 0.06, green: 0.34, blue: 0.20)]
        case .vaporwave90s:
            return [Color(red: 0.20, green: 0.06, blue: 0.44), Color(red: 0.64, green: 0.14, blue: 0.58), Color(red: 0.10, green: 0.16, blue: 0.42)]
        case .cyberCircuit:
            return [Color(red: 0.06, green: 0.14, blue: 0.24), Color(red: 0.08, green: 0.26, blue: 0.38), Color(red: 0.04, green: 0.10, blue: 0.18)]
        case .sweetSakura:
            return [Color(red: 0.99, green: 0.66, blue: 0.80), Color(red: 0.98, green: 0.80, blue: 0.86), Color(red: 0.94, green: 0.48, blue: 0.68)]
        case .thunderStorm:
            return [Color(red: 0.10, green: 0.12, blue: 0.22), Color(red: 0.16, green: 0.20, blue: 0.38), Color(red: 0.07, green: 0.08, blue: 0.14)]
        case .lunarEclipse:
            return [Color(red: 0.08, green: 0.08, blue: 0.22), Color(red: 0.22, green: 0.10, blue: 0.34), Color(red: 0.05, green: 0.06, blue: 0.16)]
        case .retroComicPop:
            return [Color(red: 0.12, green: 0.44, blue: 0.92), Color(red: 0.18, green: 0.58, blue: 0.98), Color(red: 0.08, green: 0.32, blue: 0.78)]
        case .imperialGold:
            return [Color(red: 0.16, green: 0.14, blue: 0.12), Color(red: 0.34, green: 0.26, blue: 0.12), Color(red: 0.12, green: 0.10, blue: 0.09)]
        }
    }

    var bezelColor: Color {
        switch self {
        case .cosmicGalaxy:    return Color(red: 0.06, green: 0.68, blue: 0.88) // Iconic bright cyan bezel!
        case .dragonVolcano:   return Color(red: 1.00, green: 0.68, blue: 0.14)
        case .coralOcean:      return Color(red: 0.96, green: 0.98, blue: 1.00)
        case .enchantedJungle: return Color(red: 0.96, green: 0.86, blue: 0.26)
        case .vaporwave90s:    return Color(red: 0.18, green: 0.96, blue: 0.92)
        case .cyberCircuit:    return Color(red: 0.16, green: 0.94, blue: 0.72)
        case .sweetSakura:     return Color(red: 1.00, green: 0.96, blue: 0.98)
        case .thunderStorm:    return Color(red: 1.00, green: 0.86, blue: 0.16)
        case .lunarEclipse:    return Color(red: 0.94, green: 0.32, blue: 0.42)
        case .retroComicPop:   return Color(red: 1.00, green: 0.86, blue: 0.14)
        case .imperialGold:    return Color(red: 0.98, green: 0.82, blue: 0.32)
        }
    }

    var buttonColor: Color {
        switch self {
        case .cosmicGalaxy:    return Color(red: 0.97, green: 0.98, blue: 1.00) // Crisp pearl-white buttons!
        case .dragonVolcano:   return Color(red: 1.00, green: 0.42, blue: 0.14)
        case .coralOcean:      return Color(red: 1.00, green: 0.56, blue: 0.48)
        case .enchantedJungle: return Color(red: 1.00, green: 0.82, blue: 0.22)
        case .vaporwave90s:    return Color(red: 1.00, green: 0.34, blue: 0.76)
        case .cyberCircuit:    return Color(red: 0.20, green: 0.92, blue: 1.00)
        case .sweetSakura:     return Color(red: 1.00, green: 0.86, blue: 0.34)
        case .thunderStorm:    return Color(red: 0.28, green: 0.86, blue: 1.00)
        case .lunarEclipse:    return Color(red: 0.98, green: 0.86, blue: 0.44)
        case .retroComicPop:   return Color(red: 0.98, green: 0.22, blue: 0.26)
        case .imperialGold:    return Color(red: 0.98, green: 0.80, blue: 0.28)
        }
    }

    var logoTextColor: Color {
        self == .sweetSakura ? Color(red: 0.42, green: 0.12, blue: 0.28) : .white
    }

    var lcdPaperAccent: Color {
        bezelColor.opacity(0.24)
    }
}

enum LCDMode: String, Codable, CaseIterable, Identifiable {
    case color = "color"
    case dmgDotMatrix = "dmgDotMatrix"
    case gbPocket = "gbPocket"
    case classic97 = "classic97"
    case gbLight = "gbLight"
    case amberCRT = "amberCRT"
    case cyberNeon = "cyberNeon"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .color:        return "LCD Color (Moderno)"
        case .dmgDotMatrix: return "DMG Dot Matrix (1989)"
        case .gbPocket:     return "Pocket Plata (Alto Contraste)"
        case .classic97:    return "Clásico LCD 1997"
        case .gbLight:      return "Luz Indiglo Turquesa"
        case .amberCRT:     return "Fósforo Ámbar Retro"
        case .cyberNeon:    return "Matriz Cyber Neón"
        }
    }
    var shortBadge: String {
        switch self {
        case .color: return "CLR"; case .dmgDotMatrix: return "DMG"; case .gbPocket: return "PKT"
        case .classic97: return "T97"; case .gbLight: return "LGT"; case .amberCRT: return "AMB"; case .cyberNeon: return "NEO"
        }
    }
    var isMonochromeTheme: Bool { self != .color }

    var themeColors: LCDThemePalette {
        switch self {
        case .color:
            return LCDThemePalette(
                bgTop: Color(red: 0.24, green: 0.62, blue: 0.94), bgBottom: Color(red: 0.45, green: 0.80, blue: 0.96),
                panelBg: Color(red: 0.09, green: 0.12, blue: 0.22), barBg: Color.black.opacity(0.36), floorBg: Color(red: 0.24, green: 0.68, blue: 0.30),
                inkPrimary: .white, inkSecondary: Color.white.opacity(0.78), highlightBg: Color.yellow, highlightFg: .black,
                gridColor: Color.black.opacity(0.05), gridStep: 5.0, hasPixelDropShadow: false, hasScanlines: false,
                shadeDarkest: Color(red: 0.06, green: 0.08, blue: 0.14), shadeDark: Color(red: 0.22, green: 0.30, blue: 0.44),
                shadeLight: Color(red: 0.56, green: 0.68, blue: 0.84), shadeLightest: Color.white
            )
        case .dmgDotMatrix:
            return LCDThemePalette(
                bgTop: Color(red: 0.61, green: 0.74, blue: 0.06), bgBottom: Color(red: 0.55, green: 0.67, blue: 0.06),
                panelBg: Color(red: 0.58, green: 0.71, blue: 0.06), barBg: Color(red: 0.48, green: 0.60, blue: 0.06), floorBg: Color(red: 0.47, green: 0.59, blue: 0.06),
                inkPrimary: Color(red: 0.06, green: 0.22, blue: 0.06), inkSecondary: Color(red: 0.19, green: 0.38, blue: 0.19),
                highlightBg: Color(red: 0.06, green: 0.22, blue: 0.06), highlightFg: Color(red: 0.61, green: 0.74, blue: 0.06),
                gridColor: Color(red: 0.06, green: 0.22, blue: 0.06).opacity(0.14), gridStep: 3.5, hasPixelDropShadow: true, hasScanlines: false,
                shadeDarkest: Color(red: 0.06, green: 0.22, blue: 0.06), shadeDark: Color(red: 0.19, green: 0.38, blue: 0.19),
                shadeLight: Color(red: 0.42, green: 0.56, blue: 0.12), shadeLightest: Color(red: 0.66, green: 0.78, blue: 0.12)
            )
        case .gbPocket:
            return LCDThemePalette(
                bgTop: Color(red: 0.79, green: 0.82, blue: 0.75), bgBottom: Color(red: 0.72, green: 0.76, blue: 0.69),
                panelBg: Color(red: 0.76, green: 0.79, blue: 0.72), barBg: Color(red: 0.65, green: 0.69, blue: 0.62), floorBg: Color(red: 0.64, green: 0.68, blue: 0.61),
                inkPrimary: Color(red: 0.10, green: 0.12, blue: 0.10), inkSecondary: Color(red: 0.28, green: 0.32, blue: 0.28),
                highlightBg: Color(red: 0.10, green: 0.12, blue: 0.10), highlightFg: Color(red: 0.80, green: 0.83, blue: 0.76),
                gridColor: Color(red: 0.10, green: 0.12, blue: 0.10).opacity(0.09), gridStep: 3.5, hasPixelDropShadow: true, hasScanlines: false,
                shadeDarkest: Color(red: 0.10, green: 0.12, blue: 0.10), shadeDark: Color(red: 0.29, green: 0.33, blue: 0.29),
                shadeLight: Color(red: 0.52, green: 0.56, blue: 0.50), shadeLightest: Color(red: 0.84, green: 0.87, blue: 0.80)
            )
        case .classic97:
            return LCDThemePalette(
                bgTop: Color(red: 0.66, green: 0.74, blue: 0.54), bgBottom: Color(red: 0.58, green: 0.67, blue: 0.47),
                panelBg: Color(red: 0.62, green: 0.71, blue: 0.50), barBg: Color(red: 0.52, green: 0.61, blue: 0.41), floorBg: Color(red: 0.51, green: 0.60, blue: 0.40),
                inkPrimary: Color(red: 0.12, green: 0.18, blue: 0.12), inkSecondary: Color(red: 0.26, green: 0.34, blue: 0.24),
                highlightBg: Color(red: 0.12, green: 0.18, blue: 0.12), highlightFg: Color(red: 0.66, green: 0.74, blue: 0.54),
                gridColor: Color(red: 0.10, green: 0.16, blue: 0.10).opacity(0.10), gridStep: 4.0, hasPixelDropShadow: true, hasScanlines: false,
                shadeDarkest: Color(red: 0.11, green: 0.17, blue: 0.11), shadeDark: Color(red: 0.24, green: 0.32, blue: 0.22),
                shadeLight: Color(red: 0.43, green: 0.52, blue: 0.36), shadeLightest: Color(red: 0.72, green: 0.80, blue: 0.60)
            )
        case .gbLight:
            return LCDThemePalette(
                bgTop: Color(red: 0.24, green: 0.90, blue: 0.84), bgBottom: Color(red: 0.10, green: 0.78, blue: 0.76),
                panelBg: Color(red: 0.16, green: 0.84, blue: 0.80), barBg: Color(red: 0.07, green: 0.66, blue: 0.66), floorBg: Color(red: 0.08, green: 0.68, blue: 0.68),
                inkPrimary: Color(red: 0.02, green: 0.18, blue: 0.24), inkSecondary: Color(red: 0.05, green: 0.34, blue: 0.42),
                highlightBg: Color(red: 0.02, green: 0.18, blue: 0.24), highlightFg: Color(red: 0.28, green: 0.94, blue: 0.88),
                gridColor: Color(red: 0.02, green: 0.20, blue: 0.25).opacity(0.11), gridStep: 3.5, hasPixelDropShadow: true, hasScanlines: false,
                shadeDarkest: Color(red: 0.02, green: 0.18, blue: 0.24), shadeDark: Color(red: 0.06, green: 0.38, blue: 0.46),
                shadeLight: Color(red: 0.12, green: 0.62, blue: 0.64), shadeLightest: Color(red: 0.42, green: 0.98, blue: 0.92)
            )
        case .amberCRT:
            return LCDThemePalette(
                bgTop: Color(red: 0.12, green: 0.07, blue: 0.02), bgBottom: Color(red: 0.07, green: 0.04, blue: 0.01),
                panelBg: Color(red: 0.10, green: 0.06, blue: 0.02), barBg: Color(red: 0.18, green: 0.11, blue: 0.03), floorBg: Color(red: 0.18, green: 0.11, blue: 0.03),
                inkPrimary: Color(red: 1.00, green: 0.72, blue: 0.12), inkSecondary: Color(red: 0.82, green: 0.52, blue: 0.08),
                highlightBg: Color(red: 1.00, green: 0.72, blue: 0.12), highlightFg: Color(red: 0.10, green: 0.05, blue: 0.01),
                gridColor: Color(red: 1.00, green: 0.68, blue: 0.10).opacity(0.07), gridStep: 4.0, hasPixelDropShadow: false, hasScanlines: true,
                shadeDarkest: Color(red: 1.00, green: 0.86, blue: 0.42), shadeDark: Color(red: 1.00, green: 0.68, blue: 0.10),
                shadeLight: Color(red: 0.68, green: 0.40, blue: 0.05), shadeLightest: Color(red: 0.26, green: 0.15, blue: 0.03)
            )
        case .cyberNeon:
            return LCDThemePalette(
                bgTop: Color(red: 0.03, green: 0.09, blue: 0.12), bgBottom: Color(red: 0.02, green: 0.05, blue: 0.08),
                panelBg: Color(red: 0.03, green: 0.08, blue: 0.10), barBg: Color(red: 0.05, green: 0.16, blue: 0.18), floorBg: Color(red: 0.05, green: 0.17, blue: 0.16),
                inkPrimary: Color(red: 0.18, green: 1.00, blue: 0.64), inkSecondary: Color(red: 0.10, green: 0.78, blue: 0.90),
                highlightBg: Color(red: 0.18, green: 1.00, blue: 0.64), highlightFg: Color(red: 0.02, green: 0.08, blue: 0.08),
                gridColor: Color(red: 0.15, green: 1.00, blue: 0.70).opacity(0.08), gridStep: 4.0, hasPixelDropShadow: false, hasScanlines: true,
                shadeDarkest: Color(red: 0.45, green: 1.00, blue: 0.85), shadeDark: Color(red: 0.14, green: 0.92, blue: 0.56),
                shadeLight: Color(red: 0.08, green: 0.54, blue: 0.66), shadeLightest: Color(red: 0.05, green: 0.22, blue: 0.28)
            )
        }
    }
}

struct LCDThemePalette {
    let bgTop: Color; let bgBottom: Color; let panelBg: Color; let barBg: Color; let floorBg: Color
    let inkPrimary: Color; let inkSecondary: Color; let highlightBg: Color; let highlightFg: Color
    let gridColor: Color; let gridStep: CGFloat; let hasPixelDropShadow: Bool; let hasScanlines: Bool
    let shadeDarkest: Color; let shadeDark: Color; let shadeLight: Color; let shadeLightest: Color
}

enum DisplaySize: String, Codable, CaseIterable, Identifiable {
    case small = "small"; case medium = "medium"; case large = "large"; case extraLarge = "extraLarge"
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .small: return "Pequeño (255px)"; case .medium: return "Mediano (335px)"
        case .large: return "Grande (425px)"; case .extraLarge: return "Extra Grande (525px)"
        }
    }
    var windowSize: CGSize {
        switch self {
        case .small: return CGSize(width: 255, height: 325); case .medium: return CGSize(width: 335, height: 426)
        case .large: return CGSize(width: 425, height: 540); case .extraLarge: return CGSize(width: 525, height: 668)
        }
    }
    var scaleFactor: CGFloat { windowSize.width / 335.0 }
}

enum DesktopLayer: String, Codable, CaseIterable, Identifiable {
    case floating = "floating"; case normal = "normal"; case desktopPinned = "desktopPinned"
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .floating: return "Flotante (Siempre encima)"
        case .normal: return "Normal (Ventana libre)"
        case .desktopPinned: return "Pegado al escritorio"
        }
    }
}

// MARK: - HUD Icons, Screens, Mini-Games, Battles & Glossary

enum TamaIcon: Int, CaseIterable, Identifiable {
    case feed = 0       // Comida + Tienda
    case light = 1      // Luz/Dormir + Reloj/Pomodoro
    case games = 2      // Minijuegos + Paseo Expedición
    case battle = 3     // Combate 1v1 + Copa Torneo
    case heal = 4       // Curar + Pociones/Núcleos
    case clean = 5      // Limpiar
    case status = 6     // Estado + Habilidades + Slots + Fusión + Renacer
    case glossary = 7   // Glosario + Tienda + Ajustes

    var id: Int { rawValue }
    var title: String {
        switch self {
        case .feed:     return "Comida / Tienda"
        case .light:    return "Luz / Reloj / Foco"
        case .games:    return "Juegos / Paseo"
        case .battle:   return "Combate / Copa"
        case .heal:     return "Curar / Objetos"
        case .clean:    return "Limpiar"
        case .status:   return "Estado / Skills / Fusión"
        case .glossary: return "Glosario / Ajustes"
        }
    }
    var sfSymbol: String {
        switch self {
        case .feed:     return "fork.knife"
        case .light:    return "lightbulb.fill"
        case .games:    return "gamecontroller.fill"
        case .battle:   return "flame.fill"
        case .heal:     return "cross.case.fill"
        case .clean:    return "sparkles"
        case .status:   return "chart.bar.fill"
        case .glossary: return "book.fill"
        }
    }
}

enum ScreenMode: Equatable {
    case starterSelect
    case home
    case clockMode
    case pomodoroMode
    case foodMenu
    case feedingAnimation(FoodType)
    case activitiesHubMenu // Minijuegos / Paseo / Pomodoro
    case gamesMenu
    case miniGamePower
    case miniGameDodge
    case miniGameGuess
    case walkZoneMenu
    case walkDurationMenu(WalkZone)
    case walkResult
    case battleMenu
    case battleDifficultyMenu
    case battleSlotSparMenu
    case battleP2Select
    case battleActive
    case battleResult
    case battleTowerMenu
    case battleTowerActive
    case battleTowerLearnMove
    case battleTowerFloorClear
    case battleTowerShop
    case battleTowerResetConfirm
    case statusMenu
    case skillsMenu
    case petSlotsMenu
    case slotVisitSelectMenu
    case fusionSelectMenu
    case rebirthSelectMenu
    case newEggMenu
    case shopCategoryMenu
    case shopItemsMenu(Int) // 0=Items, 1=Accesorios, 2=Fondos
    case dailyQuestsMenu
    case glossaryHubMenu
    case glossaryPage(Int)
    case careSettingsMenu
    case masksMenu
    case evolutionSequence(from: EvolutionStage, to: EvolutionStage, newBranch: EvolutionBranch, fusionId: String?)
}

enum MiniGameChoice: Int, CaseIterable {
    case powerStrike = 0; case meteorDodge = 1; case guessDirection = 2
    var title: String {
        switch self {
        case .powerStrike: return "Golpe de Poder"
        case .meteorDodge: return "Esquiva Meteoros"
        case .guessDirection: return "Adivina Lado"
        }
    }
    var rewardDesc: String {
        switch self {
        case .powerStrike: return "+ATK • +EXP • +Bits"
        case .meteorDodge: return "+SPD • +EXP • +Bits"
        case .guessDirection: return "+DEF • +Feliz • +Bits"
        }
    }
}

enum BattleMode: Equatable {
    case vsAI(difficulty: AIDifficulty)
    case tournamentCup(round: Int) // 1..5
    case vsMySlot(slotIndex: Int)  // Friendly spar against your own saved slot pet!
    case vsLocalP2(p2Race: PetRace, p2Stage: EvolutionStage, p2Branch: EvolutionBranch, p2Name: String)
}

enum AIDifficulty: Int, CaseIterable, Identifiable {
    case rookie = 0; case champion = 1; case mega = 2; case boss = 3
    var id: Int { rawValue }
    var title: String {
        switch self {
        case .rookie: return "Liga Novato"; case .champion: return "Liga Campeón"
        case .mega: return "Liga Mega"; case .boss: return "Jefe Supremo"
        }
    }
    var enemyStage: EvolutionStage {
        switch self {
        case .rookie: return .rookie; case .champion: return .champion
        case .mega: return .mega; case .boss: return .mega
        }
    }
    var rewardExp: Int {
        switch self { case .rookie: return 38; case .champion: return 75; case .mega: return 130; case .boss: return 200 }
    }
    var rewardBits: Int {
        switch self { case .rookie: return 25; case .champion: return 50; case .mega: return 90; case .boss: return 150 }
    }
}

enum BattleAction: Int, CaseIterable, Identifiable {
    case attack = 0; case guardStance = 1; case charge = 2; case special = 3
    var id: Int { rawValue }
    var title: String {
        switch self {
        case .attack: return "ATACAR"; case .guardStance: return "GUARDIA"
        case .charge: return "CARGAR"; case .special: return "ESPECIAL"
        }
    }
}

// MARK: - Battle Tower (Endless Classic Handheld RPG Mode)

enum TowerSubMenu: Equatable {
    case root       // LUCHA / MASC. / OBJ. / ESC.
    case moves      // 4 RPG moves
    case items      // Poción HP / Batería EN
    case switchPet  // Swap to another pet in your 4 slots!
    case animating  // Turn resolution message box
}

enum TowerRootOption: Int, CaseIterable, Identifiable {
    case fight = 0
    case petSwitch = 1
    case items = 2
    case escape = 3

    var id: Int { rawValue }
    var label: String {
        switch self {
        case .fight:     return "LUCHA"
        case .petSwitch: return "MASC."
        case .items:     return "OBJ."
        case .escape:    return "ESC."
        }
    }
}

enum TowerMoveKind: Int, CaseIterable, Identifiable {
    case quickStrike = 0   // Reliable physical hit (+30% EN, high priority)
    case elemBlast = 1     // Elemental power move (+25% EN, type advantage!)
    case focusGuard = 2    // Guard + heal 15% PS + +40% EN + counter!
    case ultimate = 3      // Signature Special (requires 100% EN, huge damage!)

    var id: Int { rawValue }

    func displayName(for fighter: BattleFighter) -> String {
        switch self {
        case .quickStrike: return "PLACAJE"
        case .elemBlast:   return fighter.race.shortTag
        case .focusGuard:  return "GUARDIA"
        case .ultimate:    return "★ESP."
        }
    }
}

enum TurnBattlePhase: Equatable {
    case player1Select
    case player2Select
    case executingTurn
}

struct GlossaryTipPage: Identifiable {
    let id: Int
    let title: String
    let lines: [String]
}

enum GlossaryLibrary {
    static let pages: [GlossaryTipPage] = [
        GlossaryTipPage(id: 0, title: "EVOLUCIÓN PAUSADA", lines: [
            "3 Ritmos en Ajustes (Clásico V-Pet por defecto):",
            "• Clásico: Novato 2h (Nv.5) • Campeón 1 día (Nv.10) • Mega 3 días (Nv.18).",
            "• Realista: 6h / 2 días / 5 días.  • Ágil: 30m / 6h / 1 día.",
            "El tiempo corre incluso cerrada. Núcleo Crono: máx. 1 al día (+6h)."
        ]),
        GlossaryTipPage(id: 1, title: "3 RAMAS NO LINEALES", lines: [
            "⚔ GUERRERO: Victorias 1v1, Disciplina >=65%, Proteínas (+ATK/+HP).",
            "✦ MÍSTICO: 0 descuidos, Minijuegos, Fruta Mística (+DEF/+SPD).",
            "⚡ SALVAJE: 3+ descuidos, Disc <32% o 4+ helados (trunca a alfa caos)."
        ]),
        GlossaryTipPage(id: 2, title: "FUSIONES OCULTAS (15)", lines: [
            "Ten 2 mascotas de razas distintas (al menos Novato) en tus slots.",
            "Ve a Estado → Fusión para forjar 1 de las 15 Formas Ocultas.",
            "Heredan doble pasiva racial y +18% stats. Mira la tabla en la Guía."
        ]),
        GlossaryTipPage(id: 3, title: "PASEOS Y HABILIDADES", lines: [
            "• En Juegos → Paseo envía 1h/2h/3h a Bosque, Pradera, Montaña o Subsuelo.",
            "• Sube habilidades con SP (al subir de nivel) o con Bits en Estado → Skills.",
            "• El Modo Pomodoro (25 min) premia tu foco con +65 EXP y +60 Bits."
        ]),
        GlossaryTipPage(id: 4, title: "PASIVAS Y TORNEO", lines: [
            "Pyro quema • Aqua cura en Guardia • Flora drena HP.",
            "Umbra +Crítico • Volt chispa doble • Terra refleja daño.",
            "Gana los 5 duelos de la Copa Retro-Gotchi para el Trofeo."
        ]),
        GlossaryTipPage(id: 5, title: "RENACIMIENTO DORADO", lines: [
            "Al llegar a Mega Nv.15 o ganar la Copa puedes Renacer en un Huevo Heredero.",
            "Cada generación suma +12% stats permanentes y 3 SP iniciales.",
            "Desbloquea los 10 Logros en la ventana completa del Glosario (⌘G)."
        ])
    ]
}

// MARK: - Persistence Container (100% backward-compatible!)

struct AppSettings: Codable {
    var shellForm: ShellForm = .classicEgg
    var shellSkin: ShellSkin = .flameRed
    var activeSpecialMask: SpecialMask? = .cosmicGalaxy // Default collector Cosmic Galaxy mask!
    var activeCharm: KeychainCharm = .star
    var activePaperInsertId: Int = 0
    var customShell: CustomShellDesign = CustomShellDesign()
    var showBeadedChain: Bool = true
    var showRetroLCDPaper: Bool = true
    var lcdMode: LCDMode = .color
    var displaySize: DisplaySize = .medium
    var desktopLayer: DesktopLayer = .floating
    var soundEnabled: Bool = true
    var notificationsEnabled: Bool = true
    var evolutionPace: EvolutionPace = .classicVPets
    var activeRoom: RoomTheme = .classicMeadow
    var windowOriginX: Double? = nil
    var windowOriginY: Double? = nil

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        shellForm = try c.decodeIfPresent(ShellForm.self, forKey: .shellForm) ?? .classicEgg
        shellSkin = try c.decodeIfPresent(ShellSkin.self, forKey: .shellSkin) ?? .flameRed
        activeSpecialMask = try c.decodeIfPresent(SpecialMask?.self, forKey: .activeSpecialMask) ?? .cosmicGalaxy
        activeCharm = try c.decodeIfPresent(KeychainCharm.self, forKey: .activeCharm) ?? .star
        activePaperInsertId = try c.decodeIfPresent(Int.self, forKey: .activePaperInsertId) ?? 0
        customShell = try c.decodeIfPresent(CustomShellDesign.self, forKey: .customShell) ?? CustomShellDesign()
        showBeadedChain = try c.decodeIfPresent(Bool.self, forKey: .showBeadedChain) ?? true
        showRetroLCDPaper = try c.decodeIfPresent(Bool.self, forKey: .showRetroLCDPaper) ?? true
        lcdMode = try c.decodeIfPresent(LCDMode.self, forKey: .lcdMode) ?? .color
        displaySize = try c.decodeIfPresent(DisplaySize.self, forKey: .displaySize) ?? .medium
        desktopLayer = try c.decodeIfPresent(DesktopLayer.self, forKey: .desktopLayer) ?? .floating
        soundEnabled = try c.decodeIfPresent(Bool.self, forKey: .soundEnabled) ?? true
        notificationsEnabled = try c.decodeIfPresent(Bool.self, forKey: .notificationsEnabled) ?? true
        evolutionPace = try c.decodeIfPresent(EvolutionPace.self, forKey: .evolutionPace) ?? .classicVPets
        activeRoom = try c.decodeIfPresent(RoomTheme.self, forKey: .activeRoom) ?? .classicMeadow
        windowOriginX = try c.decodeIfPresent(Double.self, forKey: .windowOriginX)
        windowOriginY = try c.decodeIfPresent(Double.self, forKey: .windowOriginY)
    }
}

struct SaveFile: Codable {
    var pets: [PetState]
    var activePetIndex: Int
    var discoveredDex: [String]
    var unlockedAchievements: [String]
    var unlockedRooms: [String]
    var unlockedAccessories: [String]
    var inventory: [String: Int]
    var foodStock: [String: Int]
    var dailyQuestsDate: String
    var dailyQuests: [DailyQuest]
    var dailyStreak: Int
    var lastCompletedStreakDate: String?
    var settings: AppSettings

    init(
        pets: [PetState],
        activePetIndex: Int,
        discoveredDex: [String],
        unlockedAchievements: [String] = [],
        unlockedRooms: [String] = [RoomTheme.classicMeadow.rawValue],
        unlockedAccessories: [String] = [PetAccessory.none.rawValue],
        inventory: [String: Int] = [ShopItemType.hpPotion.rawValue: 1],
        foodStock: [String: Int] = [:],
        dailyQuestsDate: String = "",
        dailyQuests: [DailyQuest] = [],
        dailyStreak: Int = 0,
        lastCompletedStreakDate: String? = nil,
        settings: AppSettings = AppSettings()
    ) {
        self.pets = pets; self.activePetIndex = activePetIndex; self.discoveredDex = discoveredDex
        self.unlockedAchievements = unlockedAchievements; self.unlockedRooms = unlockedRooms
        self.unlockedAccessories = unlockedAccessories; self.inventory = inventory; self.foodStock = foodStock
        self.dailyQuestsDate = dailyQuestsDate; self.dailyQuests = dailyQuests
        self.dailyStreak = dailyStreak; self.lastCompletedStreakDate = lastCompletedStreakDate
        self.settings = settings
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        pets = try c.decodeIfPresent([PetState].self, forKey: .pets) ?? []
        activePetIndex = try c.decodeIfPresent(Int.self, forKey: .activePetIndex) ?? 0
        discoveredDex = try c.decodeIfPresent([String].self, forKey: .discoveredDex) ?? []
        unlockedAchievements = try c.decodeIfPresent([String].self, forKey: .unlockedAchievements) ?? []
        unlockedRooms = try c.decodeIfPresent([String].self, forKey: .unlockedRooms) ?? [RoomTheme.classicMeadow.rawValue]
        unlockedAccessories = try c.decodeIfPresent([String].self, forKey: .unlockedAccessories) ?? [PetAccessory.none.rawValue]
        inventory = try c.decodeIfPresent([String: Int].self, forKey: .inventory) ?? [ShopItemType.hpPotion.rawValue: 1]
        foodStock = try c.decodeIfPresent([String: Int].self, forKey: .foodStock) ?? [:]
        dailyQuestsDate = try c.decodeIfPresent(String.self, forKey: .dailyQuestsDate) ?? ""
        dailyQuests = try c.decodeIfPresent([DailyQuest].self, forKey: .dailyQuests) ?? []
        dailyStreak = try c.decodeIfPresent(Int.self, forKey: .dailyStreak) ?? 0
        lastCompletedStreakDate = try c.decodeIfPresent(String.self, forKey: .lastCompletedStreakDate)
        settings = try c.decodeIfPresent(AppSettings.self, forKey: .settings) ?? AppSettings()
    }
}
