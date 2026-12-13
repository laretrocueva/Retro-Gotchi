import Foundation
import SwiftUI

// MARK: - RPG Move Elements & Full Type Effectiveness Chart (x2.0 / x1.0 / x0.5)

enum MoveElement: String, Codable, CaseIterable, Identifiable {
    case normal = "normal"
    case pyro = "pyro"
    case aqua = "aqua"
    case flora = "flora"
    case umbra = "umbra"
    case volt = "volt"
    case terra = "terra"

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .normal: return "NORM"
        case .pyro:   return "FUEGO"
        case .aqua:   return "AGUA"
        case .flora:  return "FLORA"
        case .umbra:  return "UMBRA"
        case .volt:   return "RAYO"
        case .terra:  return "CRIST"
        }
    }

    var badgeColor: Color {
        switch self {
        case .normal: return Color(white: 0.56)
        case .pyro:   return PetRace.pyro.accentColor
        case .aqua:   return PetRace.aqua.accentColor
        case .flora:  return PetRace.flora.accentColor
        case .umbra:  return PetRace.umbra.accentColor
        case .volt:   return PetRace.volt.accentColor
        case .terra:  return PetRace.terra.accentColor
        }
    }

    static func from(race: PetRace) -> MoveElement {
        switch race {
        case .pyro:  return .pyro
        case .aqua:  return .aqua
        case .flora: return .flora
        case .umbra: return .umbra
        case .volt:  return .volt
        case .terra: return .terra
        }
    }

    /// Classic RPG Type Chart: 2.0 (Super Effective), 0.5 (Not Very Effective), 1.0 (Neutral).
    /// Supports dual-type Fused opponents by multiplying both race matchups!
    func effectiveness(against primary: PetRace, secondary: PetRace? = nil) -> Double {
        let m1 = singleEffectiveness(against: primary)
        if let sec = secondary {
            return m1 * singleEffectiveness(against: sec)
        }
        return m1
    }

    private func singleEffectiveness(against defender: PetRace) -> Double {
        switch (self, defender) {
        case (.normal, .terra): return 0.5
        case (.normal, _):      return 1.0

        case (.pyro, .flora), (.pyro, .terra): return 2.0
        case (.pyro, .aqua),  (.pyro, .pyro):  return 0.5

        case (.aqua, .pyro),  (.aqua, .terra): return 2.0
        case (.aqua, .flora), (.aqua, .aqua):  return 0.5

        case (.flora, .aqua), (.flora, .terra): return 2.0
        case (.flora, .pyro), (.flora, .flora): return 0.5

        case (.volt, .aqua),  (.volt, .umbra): return 2.0
        case (.volt, .terra), (.volt, .flora), (.volt, .volt): return 0.5

        case (.terra, .volt), (.terra, .pyro): return 2.0
        case (.terra, .aqua), (.terra, .flora): return 0.5

        case (.umbra, .umbra), (.umbra, .flora): return 2.0
        case (.umbra, .volt),  (.umbra, .terra): return 0.5

        default: return 1.0
        }
    }
}

// MARK: - Tower RPG Move Effects & Move Catalog (30+ Balanced Skills!)

enum TowerMoveEffect: String, Codable {
    case none
    case priority       // Strikes first!
    case burn           // 35% chance to burn target
    case paralyze       // 35% chance to paralyze target (may skip turn / slows)
    case poison         // 40% chance to poison target (-10% HP/turn)
    case sleep          // Puts target to sleep (1-3 turns)
    case drain          // Restores 45% of damage dealt as HP
    case highCrit       // +25% crit chance
    case lowerDef       // Lowers target DEF stage
    case boostAtk       // Raises own ATK stage (+30%)
    case boostDefHeal   // Guard + raises own DEF + heals 25% HP
    case healSelf       // Heals 48% HP
}

struct TowerMove: Identifiable, Hashable {
    let id: String
    let name: String
    let element: MoveElement
    let power: Int          // 0 for pure status/heal moves
    let maxPP: Int
    let effect: TowerMoveEffect
    let description: String
}

struct EquippedTowerMove: Codable, Identifiable, Equatable {
    var id: String { moveId }
    var moveId: String
    var currentPP: Int
    var maxPP: Int

    var move: TowerMove {
        TowerMoveLibrary.move(byId: moveId)
    }
}

enum TowerMoveLibrary {
    static let allMoves: [TowerMove] = [
        // NORMAL & TACTICAL
        TowerMove(id: "tackle",     name: "PLACAJE",     element: .normal, power: 42,  maxPP: 25, effect: .none,         description: "Golpe físico fiable."),
        TowerMove(id: "quick",      name: "ATQ.RÁPIDO",  element: .normal, power: 48,  maxPP: 20, effect: .priority,     description: "Siempre golpea primero."),
        TowerMove(id: "hyperfang",  name: "HIPERCOLM.",  element: .normal, power: 82,  maxPP: 12, effect: .highCrit,     description: "Mordida feroz con alto crítico."),
        TowerMove(id: "warDance",   name: "DANZA FURIA", element: .normal, power: 0,   maxPP: 10, effect: .boostAtk,     description: "Sube tu ATK +30% en combate."),
        TowerMove(id: "ironGuard",  name: "GUARDIA",     element: .normal, power: 0,   maxPP: 12, effect: .boostDefHeal, description: "Bloquea, sube DEF y cura 25% PS."),
        TowerMove(id: "recover",    name: "RECUPERAR",   element: .normal, power: 0,   maxPP: 8,  effect: .healSelf,     description: "Recupera 48% de tus PS."),
        TowerMove(id: "lullaby",    name: "CANTO DULCE", element: .normal, power: 0,   maxPP: 12, effect: .sleep,        description: "Nana hipnótica que duerme al rival."),

        // PYRO (FUEGO)
        TowerMove(id: "ember",      name: "ASCUAS",      element: .pyro,   power: 50,  maxPP: 20, effect: .burn,         description: "Chispas que pueden quemar."),
        TowerMove(id: "flameFang",  name: "COLM.FUEGO",  element: .pyro,   power: 72,  maxPP: 15, effect: .burn,         description: "Colmillo ardiente (cobertura)."),
        TowerMove(id: "flamethrow", name: "LANZALLAM.",  element: .pyro,   power: 94,  maxPP: 12, effect: .burn,         description: "Ráfaga intensa de fuego."),
        TowerMove(id: "supernova",  name: "SUPERNOVA",   element: .pyro,   power: 132, maxPP: 6,  effect: .burn,         description: "Explosión solar devastadora."),

        // AQUA (AGUA)
        TowerMove(id: "waterGun",   name: "CHORRO",      element: .aqua,   power: 50,  maxPP: 20, effect: .none,         description: "Disparo de agua a presión."),
        TowerMove(id: "toxicMist",  name: "NIEBLA TOX.", element: .aqua,   power: 66,  maxPP: 15, effect: .poison,       description: "Bruma tóxica que puede envenenar."),
        TowerMove(id: "aquaJet",    name: "ACUA JET",    element: .aqua,   power: 68,  maxPP: 16, effect: .priority,     description: "Embestida marina prioritaria."),
        TowerMove(id: "hydroPump",  name: "HIDROBOMBA",  element: .aqua,   power: 96,  maxPP: 12, effect: .lowerDef,     description: "Cañón abisal que rompe DEF."),
        TowerMove(id: "tsunami",    name: "TSUNAMI X",   element: .aqua,   power: 132, maxPP: 6,  effect: .lowerDef,     description: "Marejada orbital arrolladora."),

        // FLORA
        TowerMove(id: "vineWhip",   name: "LÁTIGO HOJA", element: .flora,  power: 50,  maxPP: 20, effect: .none,         description: "Azote ágil de lianas."),
        TowerMove(id: "sleepPowder",name: "SOMNÍFERO",   element: .flora,  power: 0,   maxPP: 12, effect: .sleep,        description: "Polen mágico que duerme al rival."),
        TowerMove(id: "toxicSpore", name: "ESPORA TOX.", element: .flora,  power: 68,  maxPP: 15, effect: .poison,       description: "Esporas venenosas persistentes."),
        TowerMove(id: "gigaDrain",  name: "GIGADRENAD",  element: .flora,  power: 76,  maxPP: 14, effect: .drain,        description: "Absorbe el 45% del daño como PS."),
        TowerMove(id: "leafBlade",  name: "HOJA AGUDA",  element: .flora,  power: 94,  maxPP: 12, effect: .highCrit,     description: "Corte esmeralda muy crítico."),
        TowerMove(id: "gaiaStorm",  name: "TORM.GAIA",   element: .flora,  power: 130, maxPP: 6,  effect: .drain,        description: "Tempestad botánica absorbente."),

        // VOLT (RAYO)
        TowerMove(id: "spark",      name: "CHISPAZO",    element: .volt,   power: 50,  maxPP: 20, effect: .paralyze,     description: "Descarga que puede paralizar."),
        TowerMove(id: "voltFang",   name: "COLM.RAYO",   element: .volt,   power: 72,  maxPP: 15, effect: .paralyze,     description: "Mordisco eléctrico (cobertura)."),
        TowerMove(id: "thunderBolt",name: "RAYO PLASMA", element: .volt,   power: 94,  maxPP: 12, effect: .paralyze,     description: "Rayo de alto voltaje."),
        TowerMove(id: "voltJudge",  name: "JUICIO RAYO", element: .volt,   power: 132, maxPP: 6,  effect: .paralyze,     description: "Tormenta eléctrica definitiva."),

        // TERRA (CRISTAL)
        TowerMove(id: "rockThrow",  name: "LANZAROCA",   element: .terra,  power: 52,  maxPP: 20, effect: .none,         description: "Impacto de cristal sólido."),
        TowerMove(id: "prismEdge",  name: "FILO PRISMA", element: .terra,  power: 78,  maxPP: 14, effect: .lowerDef,     description: "Astillas que agrietan DEF."),
        TowerMove(id: "quakeCore",  name: "TERREMOTO",   element: .terra,  power: 98,  maxPP: 10, effect: .lowerDef,     description: "Temblor sísmico colosal."),
        TowerMove(id: "titanPrism", name: "PRISMA REY",  element: .terra,  power: 134, maxPP: 6,  effect: .highCrit,     description: "Haz prismático pulverizador."),

        // UMBRA
        TowerMove(id: "bite",       name: "MORDISCO",    element: .umbra,  power: 50,  maxPP: 20, effect: .highCrit,     description: "Ataque sombrío mordaz."),
        TowerMove(id: "hypnosis",   name: "HIPNOSIS",    element: .umbra,  power: 0,   maxPP: 12, effect: .sleep,        description: "Mirada oscura que duerme al rival."),
        TowerMove(id: "venomFang",  name: "COLM.VENEN.", element: .umbra,  power: 74,  maxPP: 15, effect: .poison,       description: "Colmillo ponzoñoso que envenena."),
        TowerMove(id: "shadowClaw", name: "GARRA UMBRA", element: .umbra,  power: 78,  maxPP: 15, effect: .highCrit,     description: "Zarpazo nocturno de alto crítico."),
        TowerMove(id: "nightSlash", name: "CORTE ABISAL",element: .umbra,  power: 96,  maxPP: 12, effect: .lowerDef,     description: "Tajo dimensional sombrío."),
        TowerMove(id: "eclipse",    name: "ECLIPSE X",   element: .umbra,  power: 134, maxPP: 6,  effect: .highCrit,     description: "Oscuridad total imparable.")
    ]

    static func move(byId id: String) -> TowerMove {
        allMoves.first { $0.id == id } ?? allMoves[0]
    }

    static func starterMoves(for race: PetRace) -> [EquippedTowerMove] {
        let elemStarter: String
        switch race {
        case .pyro:  elemStarter = "ember"
        case .aqua:  elemStarter = "waterGun"
        case .flora: elemStarter = "vineWhip"
        case .volt:  elemStarter = "spark"
        case .terra: elemStarter = "rockThrow"
        case .umbra: elemStarter = "bite"
        }
        return ["tackle", elemStarter, "ironGuard"].map { id in
            let m = move(byId: id)
            return EquippedTowerMove(moveId: m.id, currentPP: m.maxPP, maxPP: m.maxPP)
        }
    }

    /// Rich progressive learnset by Tower Level (includes cross-type coverage moves so you build a tactical beast!).
    static func learnableMove(for race: PetRace, atTowerLevel level: Int) -> TowerMove? {
        let table: [Int: String]
        switch race {
        case .pyro:
            table = [3: "quick", 6: "flameFang", 10: "warDance", 15: "flamethrow", 22: "venomFang", 32: "prismEdge", 45: "supernova", 70: "quakeCore", 100: "recover"]
        case .aqua:
            table = [3: "aquaJet", 6: "toxicMist", 10: "recover", 15: "hydroPump", 22: "lullaby", 32: "gigaDrain", 45: "tsunami", 70: "nightSlash", 100: "titanPrism"]
        case .flora:
            table = [3: "sleepPowder", 6: "toxicSpore", 10: "gigaDrain", 15: "leafBlade", 22: "recover", 32: "aquaJet", 45: "gaiaStorm", 70: "quakeCore", 100: "supernova"]
        case .volt:
            table = [3: "quick", 6: "voltFang", 10: "warDance", 15: "thunderBolt", 22: "aquaJet", 32: "flameFang", 45: "voltJudge", 70: "nightSlash", 100: "recover"]
        case .terra:
            table = [3: "warDance", 6: "prismEdge", 10: "flameFang", 15: "quakeCore", 22: "recover", 32: "toxicSpore", 45: "titanPrism", 70: "supernova", 100: "gaiaStorm"]
        case .umbra:
            table = [3: "hypnosis", 6: "venomFang", 10: "shadowClaw", 15: "nightSlash", 22: "warDance", 32: "gigaDrain", 45: "eclipse", 70: "flamethrow", 100: "recover"]
        }
        guard let moveId = table[level] else { return nil }
        return move(byId: moveId)
    }

    // MARK: - Smart RPG Move Replacement Advisor

    enum MoveVerdict {
        case better
        case tactical
        case weaker
    }

    struct MoveAdvice {
        let verdict: MoveVerdict
        let badgeText: String
        let reasonText: String
        let recommendedSlotIndex: Int // 0..3 = replace that slot, 4 = keep current moves (skip)
        let newMoveRating: Int
        let slotRatings: [Int]
        let newMoveHasSTAB: Bool
    }

    static func rpgScore(for move: TowerMove, race: PetRace, secondaryRace: PetRace?) -> (score: Double, hasSTAB: Bool) {
        let isSTAB = (move.element == MoveElement.from(race: race)) ||
                     (secondaryRace != nil && move.element == MoveElement.from(race: secondaryRace!))
        if move.power == 0 {
            switch move.effect {
            case .healSelf:     return (95.0, false)
            case .sleep:        return (90.0, isSTAB)
            case .boostAtk:     return (88.0, false)
            case .boostDefHeal: return (80.0, false)
            default:            return (60.0, false)
            }
        }
        let stabMult = isSTAB ? 1.25 : 1.0
        let effectBonus: Double
        switch move.effect {
        case .priority:     effectBonus = 14.0
        case .drain:        effectBonus = 16.0
        case .paralyze:     effectBonus = 13.0
        case .poison:       effectBonus = 14.0
        case .sleep:        effectBonus = 16.0
        case .burn:         effectBonus = 12.0
        case .highCrit:     effectBonus = 11.0
        case .lowerDef:     effectBonus = 11.0
        default:            effectBonus = 0.0
        }
        let ppBonus = min(8.0, Double(move.maxPP) * 0.35)
        return (Double(move.power) * stabMult + effectBonus + ppBonus, isSTAB)
    }

    static func evaluateMoveReplacement(
        newMove: TowerMove,
        currentMoves: [EquippedTowerMove],
        race: PetRace,
        secondaryRace: PetRace?
    ) -> MoveAdvice {
        let newEval = rpgScore(for: newMove, race: race, secondaryRace: secondaryRace)
        let currentScores = currentMoves.map { rpgScore(for: $0.move, race: race, secondaryRace: secondaryRace).score }
        let slotRatings = currentScores.map { Int($0.rounded()) }
        let newRating = Int(newEval.score.rounded())

        guard !currentMoves.isEmpty else {
            return MoveAdvice(
                verdict: .better,
                badgeText: "▲ MEJOR",
                reasonText: "Añadir al repertorio",
                recommendedSlotIndex: 0,
                newMoveRating: newRating,
                slotRatings: slotRatings,
                newMoveHasSTAB: newEval.hasSTAB
            )
        }

        // 1. Check if we already have an attack of the EXACT SAME element (direct upgrade!)
        let sameElementIndices = currentMoves.indices.filter { idx in
            let cm = currentMoves[idx].move
            return newMove.power > 0 && cm.power > 0 && cm.element == newMove.element
        }
        if let weakestSameIdx = sameElementIndices.min(by: { currentScores[$0] < currentScores[$1] }) {
            let oldScore = currentScores[weakestSameIdx]
            let oldName = currentMoves[weakestSameIdx].move.name
            if newEval.score > oldScore + 2 {
                let pct = max(5, Int(((newEval.score - oldScore) / max(1, oldScore)) * 100.0))
                return MoveAdvice(
                    verdict: .better,
                    badgeText: "▲ MEJOR (+\(pct)%)",
                    reasonText: "Mejora directa de \(oldName)",
                    recommendedSlotIndex: weakestSameIdx,
                    newMoveRating: newRating,
                    slotRatings: slotRatings,
                    newMoveHasSTAB: newEval.hasSTAB
                )
            }
        }

        // 2. Otherwise compare against the weakest current move (preferring keeping at least 1 STAB & 1 heal/buff if close)
        var bestReplaceIdx = 0
        var lowestAdjusted = Double.greatestFiniteMagnitude
        let stabCount = currentMoves.filter {
            $0.move.power > 0 && ($0.move.element == MoveElement.from(race: race) || (secondaryRace != nil && $0.move.element == MoveElement.from(race: secondaryRace!)))
        }.count
        let supportCount = currentMoves.filter { $0.move.power == 0 }.count

        for idx in currentMoves.indices {
            let cm = currentMoves[idx].move
            var adj = currentScores[idx]
            // Protect your sole STAB attack unless the new move is also STAB
            let isCurSTAB = cm.power > 0 && (cm.element == MoveElement.from(race: race) || (secondaryRace != nil && cm.element == MoveElement.from(race: secondaryRace!)))
            if isCurSTAB && stabCount == 1 && !newEval.hasSTAB {
                adj += 25.0
            }
            // If we already have a second status move and the new move is status, prefer replacing the weaker status move
            if newMove.power == 0 && cm.power == 0 {
                adj -= 18.0
            } else if newMove.power > 0 && cm.power == 0 && supportCount == 1 {
                adj += 10.0
            }
            if adj < lowestAdjusted {
                lowestAdjusted = adj
                bestReplaceIdx = idx
            }
        }

        let targetScore = currentScores[bestReplaceIdx]
        let targetName = currentMoves[bestReplaceIdx].move.name
        let diff = newEval.score - targetScore

        // Check if this move adds brand-new type coverage we didn't have!
        let hasElementAlready = currentMoves.contains { $0.move.power > 0 && $0.move.element == newMove.element }
        let isNewCoverage = (newMove.power > 0 && newMove.element != .normal && !hasElementAlready)

        if diff >= 8.0 {
            let pct = max(5, Int((diff / max(1, targetScore)) * 100.0))
            return MoveAdvice(
                verdict: .better,
                badgeText: "▲ MEJOR (+\(pct)%)",
                reasonText: "Cambiar por \(targetName)",
                recommendedSlotIndex: bestReplaceIdx,
                newMoveRating: newRating,
                slotRatings: slotRatings,
                newMoveHasSTAB: newEval.hasSTAB
            )
        } else if diff >= -6.0 || (isNewCoverage && diff >= -14.0) {
            return MoveAdvice(
                verdict: .tactical,
                badgeText: isNewCoverage ? "≈ COBERTURA" : "≈ SIMILAR",
                reasonText: "Opcional por \(targetName)",
                recommendedSlotIndex: bestReplaceIdx,
                newMoveRating: newRating,
                slotRatings: slotRatings,
                newMoveHasSTAB: newEval.hasSTAB
            )
        } else {
            return MoveAdvice(
                verdict: .weaker,
                badgeText: "▼ INFERIOR",
                reasonText: "Recomendado: No aprender",
                recommendedSlotIndex: 4, // Skip!
                newMoveRating: newRating,
                slotRatings: slotRatings,
                newMoveHasSTAB: newEval.hasSTAB
            )
        }
    }
}
