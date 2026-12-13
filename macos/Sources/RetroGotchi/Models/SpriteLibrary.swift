import SwiftUI

/// Strictly-audited 16x16 (and small icon) pixel-art sprite matrices.
/// Tokens:
/// '.' = transparent
/// 'K' = dark outline
/// 'W' = pure white / eye shine
/// '1' = primary body
/// '2' = secondary / shade / armor
/// '3' = vibrant accent / flame / visor / crystal
/// '4' = bright highlight / gold / aura
/// 'R' = red / blush / magma
/// 'G' = emerald green
/// 'B' = electric blue
/// 'Y' = solar yellow
/// 'P' = sakura pink / magenta
struct PixelSprite {
    let rows: [String]
    let width: Int
    let height: Int

    init(_ rows: [String]) {
        self.rows = rows
        self.height = rows.count
        self.width = rows.first?.count ?? 16
    }
}

struct SpritePalette {
    let primary: Color
    let secondary: Color
    let accent: Color
    let highlight: Color
    let outline: Color

    static func palette(for race: PetRace, branch: EvolutionBranch = .mystic, stage: EvolutionStage = .rookie) -> SpritePalette {
        // Branch tints enrich Champion & Mega evolutions so every branch feels visually distinct!
        let wildShift = (stage >= .champion && branch == .wild)
        let mysticShift = (stage >= .champion && branch == .mystic)

        switch race {
        case .pyro:
            if mysticShift {
                return SpritePalette(
                    primary: Color(red: 1.00, green: 0.48, blue: 0.14),
                    secondary: Color(red: 0.85, green: 0.22, blue: 0.14),
                    accent: Color(red: 1.00, green: 0.90, blue: 0.34),
                    highlight: Color(red: 1.00, green: 0.98, blue: 0.84),
                    outline: Color(red: 0.20, green: 0.06, blue: 0.04)
                )
            } else if wildShift {
                return SpritePalette(
                    primary: Color(red: 0.78, green: 0.16, blue: 0.14),
                    secondary: Color(red: 0.32, green: 0.10, blue: 0.12),
                    accent: Color(red: 1.00, green: 0.56, blue: 0.10),
                    highlight: Color(red: 1.00, green: 0.88, blue: 0.45),
                    outline: Color(red: 0.12, green: 0.04, blue: 0.05)
                )
            }
            return SpritePalette(
                primary: Color(red: 0.96, green: 0.34, blue: 0.16),
                secondary: Color(red: 0.72, green: 0.14, blue: 0.08),
                accent: Color(red: 1.00, green: 0.82, blue: 0.20),
                highlight: Color(red: 1.00, green: 0.95, blue: 0.72),
                outline: Color(red: 0.18, green: 0.05, blue: 0.04)
            )

        case .aqua:
            if mysticShift {
                return SpritePalette(
                    primary: Color(red: 0.22, green: 0.76, blue: 0.96),
                    secondary: Color(red: 0.12, green: 0.46, blue: 0.78),
                    accent: Color(red: 0.84, green: 0.96, blue: 1.00),
                    highlight: Color(red: 0.98, green: 0.84, blue: 0.96),
                    outline: Color(red: 0.06, green: 0.14, blue: 0.26)
                )
            } else if wildShift {
                return SpritePalette(
                    primary: Color(red: 0.16, green: 0.38, blue: 0.68),
                    secondary: Color(red: 0.10, green: 0.18, blue: 0.38),
                    accent: Color(red: 0.22, green: 0.98, blue: 0.74),
                    highlight: Color(red: 0.76, green: 1.00, blue: 0.92),
                    outline: Color(red: 0.04, green: 0.08, blue: 0.18)
                )
            }
            return SpritePalette(
                primary: Color(red: 0.18, green: 0.64, blue: 0.98),
                secondary: Color(red: 0.09, green: 0.36, blue: 0.72),
                accent: Color(red: 0.36, green: 0.96, blue: 0.94),
                highlight: Color(red: 0.86, green: 0.97, blue: 1.00),
                outline: Color(red: 0.05, green: 0.12, blue: 0.24)
            )

        case .flora:
            if wildShift {
                return SpritePalette(
                    primary: Color(red: 0.32, green: 0.68, blue: 0.20),
                    secondary: Color(red: 0.34, green: 0.16, blue: 0.46),
                    accent: Color(red: 0.96, green: 0.28, blue: 0.68),
                    highlight: Color(red: 0.86, green: 1.00, blue: 0.46),
                    outline: Color(red: 0.08, green: 0.16, blue: 0.08)
                )
            }
            return SpritePalette(
                primary: Color(red: 0.24, green: 0.78, blue: 0.34),
                secondary: Color(red: 0.11, green: 0.50, blue: 0.22),
                accent: Color(red: 0.98, green: 0.84, blue: 0.26),
                highlight: Color(red: 0.88, green: 1.00, blue: 0.76),
                outline: Color(red: 0.06, green: 0.18, blue: 0.08)
            )

        case .umbra:
            if mysticShift {
                return SpritePalette(
                    primary: Color(red: 0.32, green: 0.28, blue: 0.78),
                    secondary: Color(red: 0.16, green: 0.14, blue: 0.44),
                    accent: Color(red: 0.46, green: 0.92, blue: 1.00),
                    highlight: Color(red: 1.00, green: 0.94, blue: 0.68),
                    outline: Color(red: 0.06, green: 0.05, blue: 0.18)
                )
            }
            return SpritePalette(
                primary: Color(red: 0.46, green: 0.24, blue: 0.78),
                secondary: Color(red: 0.24, green: 0.11, blue: 0.46),
                accent: Color(red: 0.98, green: 0.28, blue: 0.56),
                highlight: Color(red: 0.90, green: 0.80, blue: 1.00),
                outline: Color(red: 0.10, green: 0.04, blue: 0.18)
            )

        case .volt:
            if wildShift {
                return SpritePalette(
                    primary: Color(red: 0.98, green: 0.76, blue: 0.10),
                    secondary: Color(red: 0.26, green: 0.22, blue: 0.36),
                    accent: Color(red: 0.20, green: 0.96, blue: 1.00),
                    highlight: Color(red: 1.00, green: 0.98, blue: 0.76),
                    outline: Color(red: 0.12, green: 0.10, blue: 0.16)
                )
            }
            return SpritePalette(
                primary: Color(red: 1.00, green: 0.82, blue: 0.14),
                secondary: Color(red: 0.86, green: 0.54, blue: 0.06),
                accent: Color(red: 0.24, green: 0.86, blue: 1.00),
                highlight: Color(red: 1.00, green: 0.98, blue: 0.78),
                outline: Color(red: 0.18, green: 0.12, blue: 0.04)
            )

        case .terra:
            if mysticShift {
                return SpritePalette(
                    primary: Color(red: 0.34, green: 0.86, blue: 0.88),
                    secondary: Color(red: 0.18, green: 0.52, blue: 0.68),
                    accent: Color(red: 0.96, green: 0.56, blue: 0.96),
                    highlight: Color(red: 0.92, green: 1.00, blue: 1.00),
                    outline: Color(red: 0.08, green: 0.18, blue: 0.24)
                )
            } else if wildShift {
                return SpritePalette(
                    primary: Color(red: 0.44, green: 0.38, blue: 0.36),
                    secondary: Color(red: 0.22, green: 0.18, blue: 0.20),
                    accent: Color(red: 1.00, green: 0.42, blue: 0.14),
                    highlight: Color(red: 1.00, green: 0.82, blue: 0.42),
                    outline: Color(red: 0.10, green: 0.08, blue: 0.09)
                )
            }
            return SpritePalette(
                primary: Color(red: 0.56, green: 0.48, blue: 0.40),
                secondary: Color(red: 0.34, green: 0.28, blue: 0.24),
                accent: Color(red: 0.24, green: 0.92, blue: 0.80),
                highlight: Color(red: 0.84, green: 1.00, blue: 0.96),
                outline: Color(red: 0.14, green: 0.11, blue: 0.10)
            )
        }
    }

    static func fusionPalette(for recipe: FusionRecipe) -> SpritePalette {
        let pA = palette(for: recipe.raceA, branch: .warrior, stage: .mega)
        let pB = palette(for: recipe.raceB, branch: .mystic, stage: .mega)
        return SpritePalette(
            primary: pA.primary,
            secondary: pB.primary,
            accent: pB.accent,
            highlight: Color(red: 1.0, green: 0.98, blue: 0.86),
            outline: pA.outline
        )
    }

    static func palette(for pet: PetState) -> SpritePalette {
        if let f = pet.fusionRecipe {
            return fusionPalette(for: f)
        }
        return palette(for: pet.race, branch: pet.branch, stage: pet.stage)
    }

    func resolve(_ ch: Character, lcdMode: LCDMode) -> Color? {
        if ch == "." || ch == " " { return nil }

        if lcdMode.isMonochromeTheme {
            let t = lcdMode.themeColors
            switch ch {
            case "K", "2", "R":
                return t.shadeDarkest
            case "1", "P", "B", "G":
                return t.shadeDark
            case "3", "Y":
                return t.shadeLight
            case "W", "4":
                return t.shadeLightest
            default:
                return t.shadeDarkest
            }
        }

        switch ch {
        case "K": return outline
        case "W": return .white
        case "1": return primary
        case "2": return secondary
        case "3": return accent
        case "4": return highlight
        case "R": return Color(red: 0.96, green: 0.20, blue: 0.24)
        case "G": return Color(red: 0.22, green: 0.82, blue: 0.36)
        case "B": return Color(red: 0.20, green: 0.58, blue: 0.98)
        case "Y": return Color(red: 1.00, green: 0.86, blue: 0.20)
        case "P": return Color(red: 0.95, green: 0.44, blue: 0.82)
        default:  return primary
        }
    }
}

enum SpriteLibrary {

    /// Returns a strictly 16x16 pixel-perfect sprite for any pet (including Hidden Dual-Type Fusions!).
    static func petSprite(for pet: PetState, frame: Int) -> PixelSprite {
        if let fusion = pet.fusionRecipe {
            return fusionSprite(style: fusion.spriteStyle, frame: frame)
        }
        return petSprite(race: pet.race, stage: pet.stage, branch: pet.branch, frame: frame)
    }

    static func fusionSprite(style: Int, frame: Int) -> PixelSprite {
        let f = frame % 2
        switch style % 3 {
        case 0: return f == 0 ? fusionCelestial0 : fusionCelestial1
        case 1: return f == 0 ? fusionMechaDragon0 : fusionMechaDragon1
        default: return f == 0 ? fusionPrimordial0 : fusionPrimordial1
        }
    }

    /// Returns a strictly 16x16 pixel-perfect sprite for any race, stage, branch, and animation frame.
    static func petSprite(race: PetRace, stage: EvolutionStage, branch: EvolutionBranch, frame: Int) -> PixelSprite {
        let f = frame % 2
        if stage == .egg {
            return f == 0 ? egg0 : egg1
        }

        if stage == .baby {
            switch race {
            case .pyro:  return f == 0 ? pyroBaby0 : pyroBaby1
            case .aqua:  return f == 0 ? aquaBaby0 : aquaBaby1
            case .flora: return f == 0 ? floraBaby0 : floraBaby1
            case .umbra: return f == 0 ? umbraBaby0 : umbraBaby1
            case .volt:  return f == 0 ? voltBaby0 : voltBaby1
            case .terra: return f == 0 ? terraBaby0 : terraBaby1
            }
        }

        if stage == .rookie {
            switch race {
            case .pyro:  return f == 0 ? pyroRookie0 : pyroRookie1
            case .aqua:  return f == 0 ? aquaRookie0 : aquaRookie1
            case .flora: return f == 0 ? floraRookie0 : floraRookie1
            case .umbra: return f == 0 ? umbraRookie0 : umbraRookie1
            case .volt:  return f == 0 ? voltRookie0 : voltRookie1
            case .terra: return f == 0 ? terraRookie0 : terraRookie1
            }
        }

        if stage == .champion {
            switch branch {
            case .warrior:
                switch race {
                case .pyro:  return f == 0 ? pyroChampW0 : pyroChampW1
                case .aqua:  return f == 0 ? aquaChampW0 : aquaChampW1
                case .flora: return f == 0 ? floraChampW0 : floraChampW1
                case .umbra: return f == 0 ? umbraChampW0 : umbraChampW1
                case .volt:  return f == 0 ? voltChampW0 : voltChampW1
                case .terra: return f == 0 ? terraChampW0 : terraChampW1
                }
            case .mystic:
                return f == 0 ? mysticChamp0 : mysticChamp1
            case .wild:
                return f == 0 ? wildChamp0 : wildChamp1
            }
        }

        // MEGA FINAL FORMS — imposing, winged, armored, crowned, or colossal beasts!
        switch branch {
        case .warrior:
            switch race {
            case .pyro:  return f == 0 ? pyroMegaW0 : pyroMegaW1
            case .aqua:  return f == 0 ? aquaMegaW0 : aquaMegaW1
            case .flora: return f == 0 ? floraMegaW0 : floraMegaW1
            case .umbra: return f == 0 ? umbraMegaW0 : umbraMegaW1
            case .volt:  return f == 0 ? voltMegaW0 : voltMegaW1
            case .terra: return f == 0 ? terraMegaW0 : terraMegaW1
            }
        case .mystic:
            return f == 0 ? mysticMega0 : mysticMega1
        case .wild:
            return f == 0 ? wildMega0 : wildMega1
        }
    }

    // MARK: - EGG (16x16 exact)

    private static let egg0 = PixelSprite([
        "......KKKK......",
        "....KK1111KK....",
        "...K11441111K...",
        "..K114W113311K..",
        "..K1111133311K..",
        ".K113311131121K.",
        ".K133311111121K.",
        ".K113111111221K.",
        ".K111111331221K.",
        ".K111113331221K.",
        ".K211111311222K.",
        "..K2111111222K..",
        "..K2211112222K..",
        "...KK222222KK...",
        ".....KKKKKK.....",
        "................"
    ])

    private static let egg1 = PixelSprite([
        "................",
        "......KKKK......",
        "....KK1111KK....",
        "...K11441111K...",
        "..K114W113311K..",
        ".K111111333111K.",
        ".K113311131121K.",
        ".K133311111121K.",
        ".K113111111221K.",
        ".K111111331221K.",
        ".K211113331222K.",
        "..K2111131222K..",
        "..K2211112222K..",
        "...KK222222KK...",
        ".....KKKKKK.....",
        "................"
    ])

    // MARK: - 1. PYRO (Chispín -> Ignikid -> Pyrodrake -> Solarex)

    private static let pyroBaby0 = PixelSprite([
        ".......KK.......",
        "......K33K......",
        ".....K3RR3K.....",
        "....KK1111KK....",
        "...K11441111K...",
        "..K1111111111K..",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K1R111111R1K..",
        "..K1113333112K..",
        "...K13333332K...",
        "...K21111112K...",
        "....KK2KK2KK....",
        ".....KK..KK.....",
        "................",
        "................"
    ])

    private static let pyroBaby1 = PixelSprite([
        "......KK........",
        ".....K33K.......",
        "......KRRK......",
        "................",
        "....KK1111KK....",
        "...K11441111K...",
        "..K1111111111K..",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K1R11KK11R1K..",
        "..K1113333112K..",
        "...K13333332K...",
        "...K22111122K...",
        "....KK....KK....",
        "................",
        "................"
    ])

    private static let pyroRookie0 = PixelSprite([
        "....KK....KK....",
        "...K3K....K3K...",
        "...K1KKKKKK1K...",
        "..K1111111111K..",
        "..K1KW1111KW1K..",
        "..K1KK1111KK1K..",
        "..K1111111111K..",
        "...K11WWWW11K.K.",
        "..K111333311KK3K",
        ".K11K133331K1R3K",
        ".K2K.K1331K.K3K.",
        ".....K1111K.KK..",
        "....K12KK21K....",
        "...K22K..K22K...",
        "...KKK....KKK...",
        "................"
    ])

    private static let pyroRookie1 = PixelSprite([
        "................",
        "....KK....KK....",
        "...K3K....K3K...",
        "...K1KKKKKK1K...",
        "..K1111111111K..",
        "..K1KW1111KW1K..",
        "..K1KK1111KK1K..",
        "..K1111RR1111KK.",
        "...K11WWWW11KR3K",
        ".KK111333311K33K",
        "K21K.K1331K..KK.",
        ".KK..K1111K.....",
        "....K12KK21K....",
        "....K2K..K2K....",
        "....KK....KK....",
        "................"
    ])

    private static let pyroChampW0 = PixelSprite([
        ".KK..K3..3K..KK.",
        "K21KK1KKKK1KK12K",
        "K22111111111122K",
        ".K2K1KW11KW1K2K.",
        "..KK1KK11KK1KK..",
        "..K1111111111K..",
        ".K111W3333W111K.",
        "K11K11333311K11K",
        "K2K.K133331K.K2K",
        ".K..K213312K.K3K",
        "...K21111112KR3K",
        "...K21K..K12K3K.",
        "..K22K....K22K..",
        "..K3WK....KW3K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let pyroChampW1 = PixelSprite([
        "KK...K3..3K...KK",
        "K12KK1KKKK1KK21K",
        ".K211111111112K.",
        "..KK1KW11KW1KK..",
        "..K11KK11KK11K..",
        "..K1111RR1111K..",
        ".K111W3333W111K.",
        "K11K11333311K11K",
        ".KK.K133331K.KK.",
        "....K213312KK3K.",
        "...K21111112K33K",
        "...K2K....K2KK..",
        "..K22K....K22K..",
        "..K3WK....KW3K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let pyroMegaW0 = PixelSprite([
        "K3K.K3K..K3K.K3K",
        "K31KK3KKKK3KK13K",
        "K31111344311113K",
        "K211K1KWKW1K112K",
        ".K21K1KKKK1K12K.",
        ".K2KK113311KK2K.",
        "K31K11344311K13K",
        "K31K133WW331K13K",
        ".KK.K134431K.KK.",
        "...K21333312K...",
        "..K211K33K112K..",
        "..K21K.KK.K12K..",
        ".K322K....K223K.",
        ".K3WWK....KWW3K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let pyroMegaW1 = PixelSprite([
        ".K3K.K3..3K.K3K.",
        "K331KK3KK3KK133K",
        "K31111344311113K",
        ".K21K1KWKW1K12K.",
        "..KKK1KKKK1KKK..",
        ".K31K113311K13K.",
        "K311K134431K113K",
        ".K2K133WW331K2K.",
        "..K.K134431K.K..",
        "...K21333312K...",
        "..K211K33K112K..",
        "..K2K..KK..K2K..",
        ".K322K....K223K.",
        ".K3WWK....KWW3K.",
        ".KKKK......KKKK.",
        "................"
    ])

    // MARK: - 2. AQUA (Gotabit -> Nautibot -> Cryomech -> Leviatron)

    private static let aquaBaby0 = PixelSprite([
        ".......KK.......",
        "......K33K......",
        ".....K1111K.....",
        "....K114411K....",
        "...K114W1111K...",
        "..K1111111111K..",
        "..K11K3333K11K..",
        "..K11K3WW3K11K..",
        "..K11KKKKKK11K..",
        "..K2111111112K..",
        "...K21133112K...",
        "....KK2222KK....",
        ".....KK..KK.....",
        "................",
        "................",
        "................"
    ])

    private static let aquaBaby1 = PixelSprite([
        "................",
        ".......KK.......",
        "......K33K......",
        ".....K1111K.....",
        "....K114411K....",
        "...K114W1111K...",
        "..K1111111111K..",
        "..K11K3333K11K..",
        "..K11K3WW3K11K..",
        "..K11KKKKKK11K..",
        "..K2111331112K..",
        "...K22111122K...",
        "....KK....KK....",
        "................",
        "................",
        "................"
    ])

    private static let aquaRookie0 = PixelSprite([
        "......KKKK......",
        ".....K3443K.....",
        "...KK111111KK...",
        "..K1111111111K..",
        "..K1KKKKKKKK1K..",
        "..K1K33WW33K1K..",
        "..K1K333333K1K..",
        "..K1KKKKKKKK1K..",
        ".KK2113333112KK.",
        "K31K11344311K13K",
        "K22K11333311K22K",
        ".KK.K211112K.KK.",
        "....K21KK12K....",
        "...K22K..K22K...",
        "...KKK....KKK...",
        "................"
    ])

    private static let aquaRookie1 = PixelSprite([
        ".......KK.......",
        ".....K3WW3K.....",
        "...KK111111KK...",
        "..K1111111111K..",
        "..K1KKKKKKKK1K..",
        "..K1K33WW33K1K..",
        "..K1K333333K1K..",
        "..K1KKKKKKKK1K..",
        "KK221133331122KK",
        "K31K11344311K13K",
        ".KK.K133331K.KK.",
        "....K211112K....",
        "....K21KK12K....",
        "....K2K..K2K....",
        "....KK....KK....",
        "................"
    ])

    private static let aquaChampW0 = PixelSprite([
        "..KK..KKKK..KK..",
        ".K31KK1441KK13K.",
        ".K211111111112K.",
        "..K1KKKKKKKK1K..",
        "..K1K3W33W3K1K..",
        "..K1KKKKKKKK1K..",
        "KK211134431112KK",
        "K33K113WW311K33K",
        "K21K11344311K12K",
        "K22K21111112K22K",
        ".KK.K213312K.KK.",
        "...K211KK112K...",
        "..K221K..K122K..",
        "..K332K..K233K..",
        "..KKKK....KKKK..",
        "................"
    ])

    private static let aquaChampW1 = PixelSprite([
        ".KK...KKKK...KK.",
        "K331KK1441KK133K",
        ".K211111111112K.",
        "..K1KKKKKKKK1K..",
        "..K1K3W33W3K1K..",
        "..K1KKKKKKKK1K..",
        "KK211134431112KK",
        "K43K113WW311K34K",
        "K21K11344311K12K",
        ".KK.K211112K.KK.",
        "...K21133112K...",
        "...K21K..K12K...",
        "..K221K..K122K..",
        "..K332K..K233K..",
        "..KKKK....KKKK..",
        "................"
    ])

    private static let aquaMegaW0 = PixelSprite([
        "K3K.KK4444KK.K3K",
        "K31K11144111K13K",
        "K2111KKKKKK1112K",
        "K211K3W33W3K112K",
        ".K21KKKKKKKK12K.",
        "K33K11344311K33K",
        "K34K134WW431K43K",
        "K21K11344311K12K",
        "K22K21133112K22K",
        ".KK.K213312K.KK.",
        "..K2211KK1122K..",
        "..K21K.KK.K12K..",
        ".K322K....K223K.",
        ".K433K....K334K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let aquaMegaW1 = PixelSprite([
        ".K3KKK4WW4KKK3K.",
        "K33111144111133K",
        "K2111KKKKKK1112K",
        ".K21K3W33W3K12K.",
        ".K21KKKKKKKK12K.",
        "K43K11344311K34K",
        "K34K134WW431K43K",
        ".K2K11344311K2K.",
        "..KK21133112KK..",
        "...K21133112K...",
        "..K2211KK1122K..",
        "..K2K..KK..K2K..",
        ".K322K....K223K.",
        ".K433K....K334K.",
        ".KKKK......KKKK.",
        "................"
    ])

    // MARK: - 3. FLORA (Brotín -> Floris -> Thornknight -> Verdantis)

    private static let floraBaby0 = PixelSprite([
        "....KK....KK....",
        "...K11K..K11K...",
        "....K11KK11K....",
        ".....KK22KK.....",
        "....K111111K....",
        "...K11411111K...",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K1P111111P1K..",
        "..K1111331112K..",
        "...K11111112K...",
        "....K211112K....",
        ".....KK..KK.....",
        "................",
        "................",
        "................"
    ])

    private static let floraBaby1 = PixelSprite([
        "...KK......KK...",
        "..K11K....K11K..",
        "...K11KKKK11K...",
        ".....KK22KK.....",
        "................",
        "....K111111K....",
        "...K11411111K...",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K1P113311P1K..",
        "..K1111111112K..",
        "...K22111122K...",
        "....KK....KK....",
        "................",
        "................",
        "................"
    ])

    private static let floraRookie0 = PixelSprite([
        "..KK..K33K..KK..",
        ".K11KK3PP3KK11K.",
        "..K111KKKK111K..",
        "...K11111111K...",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K1P111111P1K..",
        "...K11444411K...",
        "..K2114334112K..",
        ".K11K114411K11K.",
        ".K2K.K1111K.K2K.",
        ".....K2112K.....",
        "....K21KK12K....",
        "...K22K..K22K...",
        "...KKK....KKK...",
        "................"
    ])

    private static let floraRookie1 = PixelSprite([
        ".KK...K33K...KK.",
        "K111KK3PP3KK111K",
        "..K111KKKK111K..",
        "...K11111111K...",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K1P11KK11P1K..",
        "...K11444411K...",
        ".KK2114334112KK.",
        "K11K.K1441K.K11K",
        ".KK..K1111K..KK.",
        ".....K2112K.....",
        "....K21KK12K....",
        "....K2K..K2K....",
        "....KK....KK....",
        "................"
    ])

    private static let floraChampW0 = PixelSprite([
        ".K3K.KK..KK.K3K.",
        "K3P3K11KK11K3P3K",
        ".KK1111331111KK.",
        "..K1111111111K..",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        ".K211143341112K.",
        "K11K114WW411K11K",
        "K12K11433411K21K",
        ".KK.K211112K.KK.",
        "...K21133112K...",
        "..K211K..K112K..",
        "..K22K....K22K..",
        "..K33K....K33K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let floraChampW1 = PixelSprite([
        "K3P3.KK..KK.3P3K",
        ".K3KK11KK11KK3K.",
        ".KK1111331111KK.",
        "..K1111111111K..",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "K22111433411122K",
        "K11K114WW411K11K",
        ".KK.K143341K.KK.",
        "...K21111112K...",
        "...K21133112K...",
        "..K21K....K12K..",
        "..K22K....K22K..",
        "..K33K....K33K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let floraMegaW0 = PixelSprite([
        "K3K.K3P33P3K.K3K",
        "K31KK133331KK13K",
        "K11111144111111K",
        ".K11K1KWKW1K11K.",
        ".K21K1KKKK1K12K.",
        "K31K11433411K13K",
        "K3PK143WW341KP3K",
        "K11K11433411K11K",
        ".KK.K214412K.KK.",
        "..K2111331112K..",
        "..K211K33K112K..",
        "..K21K.KK.K12K..",
        ".K322K....K223K.",
        ".K344K....K443K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let floraMegaW1 = PixelSprite([
        ".K3KK3PWWP3KK3K.",
        "K311K133331K113K",
        "K11111144111111K",
        ".K11K1KWKW1K11K.",
        "..KKK1KKKK1KKK..",
        "K3PK11433411KP3K",
        "K31K143WW341K13K",
        ".K1K11433411K1K.",
        "..K.K214412K.K..",
        "..K2111331112K..",
        "..K211K33K112K..",
        "..K2K..KK..K2K..",
        ".K322K....K223K.",
        ".K344K....K443K.",
        ".KKKK......KKKK.",
        "................"
    ])

    // MARK: - 4. UMBRA (Sombrín -> Lunafang -> Umbraclaw -> Nyxferal)

    private static let umbraBaby0 = PixelSprite([
        "...KK......KK...",
        "..K11K....K11K..",
        "..K131KKKK131K..",
        "..K1111111111K..",
        "..K1111111111K..",
        "..K11K3113K11K..",
        "..K11KW11WK11K..",
        "..K1111111111K..",
        "..K211W11W112K..",
        "...K21111112K...",
        "...K22111122K...",
        "....KK2222KK....",
        ".....KK..KK.....",
        "................",
        "................",
        "................"
    ])

    private static let umbraBaby1 = PixelSprite([
        "................",
        "..KK........KK..",
        ".K11K......K11K.",
        "..K131KKKK131K..",
        "..K1111111111K..",
        "..K11K3113K11K..",
        "..K11KW11WK11K..",
        "..K1111111111K..",
        "..K211WWWW112K..",
        "...K21111112K...",
        "...K22111122K...",
        "....KK....KK....",
        "................",
        "................",
        "................",
        "................"
    ])

    private static let umbraRookie0 = PixelSprite([
        "..KK........KK..",
        ".K13K......K31K.",
        ".K111KKKKKK111K.",
        "..K1111111111K..",
        "..K1K3W11W3K1K..",
        "..K1KKK11KKK1K..",
        "..K1111111111K..",
        "...K1W1KK1W1K...",
        "..K2114444112K..",
        ".K11K143341K11K.",
        ".K3K.K1441K.K3K.",
        ".....K2112K.....",
        "....K21KK12K....",
        "...K32K..K23K...",
        "...KKK....KKK...",
        "................"
    ])

    private static let umbraRookie1 = PixelSprite([
        ".KK..........KK.",
        "K13K........K31K",
        ".K111KKKKKK111K.",
        "..K1111111111K..",
        "..K1K3W11W3K1K..",
        "..K1KKK11KKK1K..",
        "..K1111331111K..",
        "...K1W1KK1W1K...",
        ".KK2114444112KK.",
        "K31K.K4334K.K13K",
        ".KK..K1441K..KK.",
        ".....K2112K.....",
        "....K21KK12K....",
        "....K3K..K3K....",
        "....KK....KK....",
        "................"
    ])

    private static let umbraChampW0 = PixelSprite([
        "KK..K3....3K..KK",
        "K21K11KKKK11K12K",
        "K22111111111122K",
        ".K2K1K3WW3K1K2K.",
        "..KK1KK11KK1KK..",
        "..K111W11W111K..",
        ".K111443344111K.",
        "K31K11433411K13K",
        "K3WK11444411KW3K",
        ".KK.K213312K.KK.",
        "...K21111112K...",
        "..K211K..K112K..",
        "..K22K....K22K..",
        "..K3WK....KW3K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let umbraChampW1 = PixelSprite([
        ".KK.K3....3K.KK.",
        "K22111KKKK11122K",
        "K21111111111112K",
        "..KK1K3WW3K1KK..",
        "..K11KK11KK11K..",
        "..K111WWWW111K..",
        ".K111443344111K.",
        "K3WK11433411KW3K",
        ".KK.K144441K.KK.",
        "...K21133112K...",
        "...K21111112K...",
        "..K21K....K12K..",
        "..K22K....K22K..",
        "..K3WK....KW3K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let umbraMegaW0 = PixelSprite([
        "K3K.KK....KK.K3K",
        "K23KK3KKKK3KK32K",
        "K21111344311112K",
        "K221K1K33K1K122K",
        ".K21K1KWWK1K12K.",
        "K32KK113311KK23K",
        "K3WK14333341KW3K",
        "K21K143WW341K12K",
        ".KK.K213312K.KK.",
        "..K2114334112K..",
        "..K211K44K112K..",
        "..K21K.KK.K12K..",
        ".K322K....K223K.",
        ".K3WWK....KWW3K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let umbraMegaW1 = PixelSprite([
        ".K3KKK....KKK3K.",
        "K231K3KKKK3K132K",
        "K211113WW311112K",
        ".K21K1K33K1K12K.",
        ".K21K1KWWK1K12K.",
        "K3WK11133111KW3K",
        "K32K14333341K23K",
        ".K2K143WW341K2K.",
        "..K.K213312K.K..",
        "..K2114334112K..",
        "..K211K44K112K..",
        "..K2K..KK..K2K..",
        ".K322K....K223K.",
        ".K3WWK....KWW3K.",
        ".KKKK......KKKK.",
        "................"
    ])

    // MARK: - 5. VOLT (Voltín -> Sparkit -> Raijolt -> Thorion)

    private static let voltBaby0 = PixelSprite([
        "..KK........KK..",
        ".K21K......K12K.",
        "..K11KKKKKK11K..",
        "..K1114444111K..",
        "..K1111111111K..",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K1R111111R1K..",
        "..K1113333111K..",
        "...K11111111K...",
        "...K21111112K...",
        "....KK2KK2KK....",
        ".....KK..KK.....",
        "................",
        "................",
        "................"
    ])

    private static let voltBaby1 = PixelSprite([
        "................",
        ".KK..........KK.",
        "K21K........K12K",
        "..K11KKKKKK11K..",
        "..K1114444111K..",
        "..K1111111111K..",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K1R11KK11R1K..",
        "..K1113333111K..",
        "...K21111112K...",
        "...K22111122K...",
        "....KK....KK....",
        "................",
        "................",
        "................"
    ])

    private static let voltRookie0 = PixelSprite([
        ".KK..........KK.",
        "K23K........K32K",
        ".K11KKKKKKKK11K.",
        "..K1114444111K..",
        "..K1KW1111KW1K..",
        "..K1KK1111KK1K..",
        "..K1R111111R1K..",
        "...K11333311KK3K",
        "..K111444411K3K.",
        ".K11K114411KK3K.",
        ".K2K.K1111K.KK..",
        ".....K2112K.....",
        "....K21KK12K....",
        "...K22K..K22K...",
        "...KKK....KKK...",
        "................"
    ])

    private static let voltRookie1 = PixelSprite([
        "KK............KK",
        "K32K........K23K",
        ".K11KKKKKKKK11K.",
        "..K1114444111K..",
        "..K1KW1111KW1K..",
        "..K1KK1111KK1K..",
        "..K1R11KK11R1KK.",
        "...K11333311K33K",
        ".KK111444411K3K.",
        "K21K.K1441K..KK.",
        ".KK..K1111K.....",
        ".....K2112K.....",
        "....K21KK12K....",
        "....K2K..K2K....",
        "....KK....KK....",
        "................"
    ])

    private static let voltChampW0 = PixelSprite([
        "K3K.KK.KK.KK.K3K",
        "K13K11K33K11K31K",
        ".K111114411111K.",
        ".K311KW11KW113K.",
        "..K11KK11KK11K..",
        "..K311WWWW113K..",
        ".K311134431113K.",
        "K11K113WW311K11K",
        "K2K.K134431K.K2K",
        ".K..K211112K..K.",
        "...K21133112K...",
        "..K211K..K112K..",
        "..K22K....K22K..",
        "..K33K....K33K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let voltChampW1 = PixelSprite([
        ".K3KKK.KK.KKK3K.",
        "K31111K44K11113K",
        ".K111114411111K.",
        ".K311KW11KW113K.",
        "..K11KK11KK11K..",
        "..K311WWWW113K..",
        "K33111344311133K",
        "K11K113WW311K11K",
        ".KK.K134431K.KK.",
        "....K211112K....",
        "...K21133112K...",
        "..K21K....K12K..",
        "..K22K....K22K..",
        "..K33K....K33K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let voltMegaW0 = PixelSprite([
        "K3K.K3K44K3K.K3K",
        "K34KK1KWWK1KK43K",
        "K31111344311113K",
        "K211K1KWKW1K112K",
        ".K31K1KKKK1K13K.",
        "K34KK134431KK43K",
        "K31K134WW431K13K",
        "K21K11344311K12K",
        ".KK.K213312K.KK.",
        "..K2113443112K..",
        "..K211K33K112K..",
        "..K21K.KK.K12K..",
        ".K322K....K223K.",
        ".K3WWK....KWW3K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let voltMegaW1 = PixelSprite([
        ".K3KK3KWWK3KK3K.",
        "K341K1K44K1K143K",
        "K31111344311113K",
        ".K21K1KWKW1K12K.",
        ".K31K1KKKK1K13K.",
        "K31KK134431KK13K",
        "K34K134WW431K43K",
        ".K2K11344311K2K.",
        "..K.K213312K.K..",
        "..K2113443112K..",
        "..K211K33K112K..",
        "..K2K..KK..K2K..",
        ".K322K....K223K.",
        ".K3WWK....KWW3K.",
        ".KKKK......KKKK.",
        "................"
    ])

    // MARK: - 6. TERRA (Roquín -> Geokid -> Golemkor -> Titanium)

    private static let terraBaby0 = PixelSprite([
        ".....KKKKKK.....",
        "....K344333K....",
        "...K31111113K...",
        "..K1111111111K..",
        "..K1141111111K..",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K2111111112K..",
        "..K2113333112K..",
        "..K2211111122K..",
        "...KK222222KK...",
        "....KK....KK....",
        "................",
        "................",
        "................",
        "................"
    ])

    private static let terraBaby1 = PixelSprite([
        "................",
        ".....KKKKKK.....",
        "....K344333K....",
        "...K31111113K...",
        "..K1111111111K..",
        "..K1141111111K..",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "..K2113333112K..",
        "..K2211111122K..",
        "...KK222222KK...",
        "...KK......KK...",
        "................",
        "................",
        "................",
        "................"
    ])

    private static let terraRookie0 = PixelSprite([
        "....KK3333KK....",
        "...K34333343K...",
        "..K111KKKK111K..",
        "..K1111111111K..",
        "..K1KW1111KW1K..",
        "..K1KK1111KK1K..",
        ".KK2111111112KK.",
        "K31K11344311K13K",
        "K21K11333311K12K",
        "K22K21111112K22K",
        ".KK.K221122K.KK.",
        "....K21KK12K....",
        "...K22K..K22K...",
        "...KKK....KKK...",
        "................",
        "................"
    ])

    private static let terraRookie1 = PixelSprite([
        ".....K3443K.....",
        "...KK333333KK...",
        "..K111KKKK111K..",
        "..K1111111111K..",
        "..K1KW1111KW1K..",
        "..K1KK1111KK1K..",
        "KK221111111122KK",
        "K31K11344311K13K",
        ".KK.K133331K.KK.",
        "....K211112K....",
        "....K221122K....",
        "....K21KK12K....",
        "....K2K..K2K....",
        "....KK....KK....",
        "................",
        "................"
    ])

    private static let terraChampW0 = PixelSprite([
        "..K3K.KKKK.K3K..",
        ".K343K1111K343K.",
        ".K211111111112K.",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "KK211134431112KK",
        "K31K113WW311K13K",
        "K21K11344311K12K",
        "K22K21111112K22K",
        "K33K21333312K33K",
        ".KK.K22KK22K.KK.",
        "...K22K..K22K...",
        "..K222K..K222K..",
        "..K332K..K233K..",
        "..KKKK....KKKK..",
        "................"
    ])

    private static let terraChampW1 = PixelSprite([
        ".K343.KKKK.343K.",
        ".K33KK1111KK33K.",
        ".K211111111112K.",
        "..K11KW11KW11K..",
        "..K11KK11KK11K..",
        "KK211134431112KK",
        "K43K113WW311K34K",
        "K21K11344311K12K",
        "K22K21111112K22K",
        ".KK.K233332K.KK.",
        "...K221KK122K...",
        "...K22K..K22K...",
        "..K222K..K222K..",
        "..K332K..K233K..",
        "..KKKK....KKKK..",
        "................"
    ])

    private static let terraMegaW0 = PixelSprite([
        "K3K.K344443K.K3K",
        "K34KK13WW31KK43K",
        "K21111144111112K",
        "K211K1KWKW1K112K",
        ".K21K1KKKK1K12K.",
        "K33K11344311K33K",
        "K34K134WW431K43K",
        "K21K11344311K12K",
        "K22K21133112K22K",
        "K33K21344312K33K",
        ".KK.K21KK12K.KK.",
        "..K221K..K122K..",
        ".K3222K..K2223K.",
        ".K4332K..K2334K.",
        ".KKKKK....KKKKK.",
        "................"
    ])

    private static let terraMegaW1 = PixelSprite([
        ".K3KK34WW43KK3K.",
        "K341K134431K143K",
        "K21111144111112K",
        ".K21K1KWKW1K12K.",
        ".K21K1KKKK1K12K.",
        "K43K11344311K34K",
        "K34K134WW431K43K",
        "K21K11344311K12K",
        ".KK.K213312K.KK.",
        "..K2213443122K..",
        "..K221K..K122K..",
        "..K22K....K22K..",
        ".K3222K..K2223K.",
        ".K4332K..K2334K.",
        ".KKKKK....KKKKK.",
        "................"
    ])

    // MARK: - MYSTIC BRANCH SILHOUETTES (Celestial Winged Guardians & Seraph Dragons)

    private static let mysticChamp0 = PixelSprite([
        "....KK4444KK....",
        "KK..K4WWWW4K..KK",
        "K41KK1KKKK1KK14K",
        "K43111111111134K",
        ".K4K1KW11KW1K4K.",
        "..KK1KK11KK1KK..",
        ".K411134431114K.",
        "K34K113WW311K43K",
        ".KK.K134431K.KK.",
        "...K21144112K...",
        "..K211K33K112K..",
        "...K21K..K12K...",
        "...K32K..K23K...",
        "...KKK....KKK...",
        "................",
        "................"
    ])

    private static let mysticChamp1 = PixelSprite([
        ".....K4WW4K.....",
        ".KK.K444444K.KK.",
        "K431K1KKKK1K134K",
        "K41111111111114K",
        "..KK1KW11KW1KK..",
        "..K11KK11KK11K..",
        "K44111344311144K",
        "K34K113WW311K43K",
        ".KK.K134431K.KK.",
        "...K21144112K...",
        "...K21K33K12K...",
        "...K21K..K12K...",
        "...K32K..K23K...",
        "...KKK....KKK...",
        "................",
        "................"
    ])

    private static let mysticMega0 = PixelSprite([
        "K4K.KK4WW4KK.K4K",
        "K43KK444444KK34K",
        "K41111344311114K",
        "K311K1KWKW1K113K",
        ".K41K1KKKK1K14K.",
        "K43KK134431KK34K",
        "K4WK134WW431KW4K",
        "K31K11344311K13K",
        ".KK.K214412K.KK.",
        "..K2113443112K..",
        "..K211KWWK112K..",
        "..K31K.KK.K13K..",
        ".K432K....K234K.",
        ".K4WWK....KWW4K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let mysticMega1 = PixelSprite([
        ".K4KKK4444KKK4K.",
        "K431K4WWWW4K134K",
        "K41111344311114K",
        ".K31K1KWKW1K13K.",
        ".K41K1KKKK1K14K.",
        "K4WKK134431KKW4K",
        "K43K134WW431K34K",
        ".K3K11344311K3K.",
        "..K.K214412K.K..",
        "..K2113443112K..",
        "..K211KWWK112K..",
        "..K3K..KK..K3K..",
        ".K432K....K234K.",
        ".K4WWK....KWW4K.",
        ".KKKK......KKKK.",
        "................"
    ])

    // MARK: - WILD / TRUNCATED BRANCH SILHOUETTES (Fierce Berserker Alpha Beasts)

    private static let wildChamp0 = PixelSprite([
        "K3K..........K3K",
        "K23K.K3..3K.K32K",
        ".K21KK1KK1KK12K.",
        "..K1111111111K..",
        "..K1K3W11W3K1K..",
        "..K1KKK11KKK1K..",
        ".K211WWWWWW112K.",
        "K31K11333311K13K",
        "K2WK11344311KW2K",
        ".KK.K213312K.KK.",
        "...K21111112K...",
        "..K211K..K112K..",
        "..K22K....K22K..",
        "..K3WK....KW3K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let wildChamp1 = PixelSprite([
        ".K3K........K3K.",
        "K23K.K3..3K.K32K",
        ".K21KK1KK1KK12K.",
        "..K1111111111K..",
        "..K1K3W11W3K1K..",
        "..K1KKK11KKK1K..",
        "K2211W3333W1122K",
        "K3WK11344311KW3K",
        ".KK.K133331K.KK.",
        "...K21111112K...",
        "...K21133112K...",
        "..K21K....K12K..",
        "..K22K....K22K..",
        "..K3WK....KW3K..",
        "..KKK......KKK..",
        "................"
    ])

    private static let wildMega0 = PixelSprite([
        "K3K.K3K..K3K.K3K",
        "K23KK23KK32KK32K",
        "K22111344311122K",
        "K311K1K33K1K113K",
        ".K21K1KWWK1K12K.",
        "K32KK1WWWW1KK23K",
        "K3WK13344331KW3K",
        "K21K134WW431K12K",
        "K22K21333312K22K",
        ".KK.K214412K.KK.",
        "..K221K33K122K..",
        "..K21K.KK.K12K..",
        ".K322K....K223K.",
        ".K3WWK....KWW3K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let wildMega1 = PixelSprite([
        ".K3KK3K..K3KK3K.",
        "K231K23KK32K132K",
        "K221113WW311122K",
        ".K31K1K33K1K13K.",
        ".K21K1KWWK1K12K.",
        "K3WKK1WWWW1KKW3K",
        "K32K13344331K23K",
        ".K2K134WW431K2K.",
        "..KK21333312KK..",
        "...K21144112K...",
        "..K221K33K122K..",
        "..K2K..KK..K2K..",
        ".K322K....K223K.",
        ".K3WWK....KWW3K.",
        ".KKKK......KKKK.",
        "................"
    ])

    // MARK: - 15 HIDDEN FUSION SILHOUETTES (Dual-Element Sovereign Forms, 16x16 exact)

    private static let fusionCelestial0 = PixelSprite([
        "K4K.K43WW34K.K4K",
        "K43KK144441KK34K",
        "K41211344311214K",
        "K312K1KWKW1K213K",
        ".K42K1KKKK1K24K.",
        "K43KK124421KK34K",
        "K4WK134WW431KW4K",
        "K32K11344311K23K",
        ".KK.K214412K.KK.",
        "..K2113WW3112K..",
        "..K311K44K113K..",
        "..K21K.KK.K12K..",
        ".K432K....K234K.",
        ".K4WWK....KWW4K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let fusionCelestial1 = PixelSprite([
        ".K4KK434434KK4K.",
        "K431K14WW41K134K",
        "K41211344311214K",
        ".K32K1KWKW1K23K.",
        ".K42K1KKKK1K24K.",
        "K4WKK124421KKW4K",
        "K43K134WW431K34K",
        ".K2K11344311K2K.",
        "..K.K214412K.K..",
        "..K2113WW3112K..",
        "..K311K44K113K..",
        "..K2K..KK..K2K..",
        ".K432K....K234K.",
        ".K4WWK....KWW4K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let fusionMechaDragon0 = PixelSprite([
        "K3K.KK4WW4KK.K3K",
        "K32KK134431KK23K",
        "K21111KKKK11112K",
        "K212K3W33W3K212K",
        ".K21KKKKKKKK12K.",
        "K34K11244211K43K",
        "K3WK134WW431KW3K",
        "K21K11244211K12K",
        "K22K21133112K22K",
        ".KK.K234432K.KK.",
        "..K221KWWK122K..",
        "..K21K.KK.K12K..",
        ".K322K....K223K.",
        ".K433K....K334K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let fusionMechaDragon1 = PixelSprite([
        ".K3KKK4444KKK3K.",
        "K321K13WW31K123K",
        "K21111KKKK11112K",
        ".K22K3W33W3K22K.",
        ".K21KKKKKKKK12K.",
        "K43K11244211K34K",
        "K3WK134WW431KW3K",
        ".K2K11244211K2K.",
        "..KK21133112KK..",
        "...K21344312K...",
        "..K221KWWK122K..",
        "..K2K..KK..K2K..",
        ".K322K....K223K.",
        ".K433K....K334K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let fusionPrimordial0 = PixelSprite([
        "K3K.K4K..K4K.K3K",
        "K23KK34KK43KK32K",
        "K211113WW311112K",
        "K321K1K44K1K123K",
        ".K21K1KWWK1K12K.",
        "K34KK123321KK43K",
        "K3WK134WW431KW3K",
        "K22K13444431K22K",
        "K21K21333312K12K",
        ".KK.K214412K.KK.",
        "..K221KWWK122K..",
        "..K21K.KK.K12K..",
        ".K322K....K223K.",
        ".K4WWK....KWW4K.",
        ".KKKK......KKKK.",
        "................"
    ])

    private static let fusionPrimordial1 = PixelSprite([
        ".K3KK4K..K4KK3K.",
        "K231K34KK43K132K",
        "K211113WW311112K",
        ".K31K1K44K1K13K.",
        ".K21K1KWWK1K12K.",
        "K3WKK123321KKW3K",
        "K34K134WW431K43K",
        ".K2K13444431K2K.",
        "..KK21333312KK..",
        "...K21144112K...",
        "..K221KWWK122K..",
        "..K2K..KK..K2K..",
        ".K322K....K223K.",
        ".K4WWK....KWW4K.",
        ".KKKK......KKKK.",
        "................"
    ])

    // MARK: - Equipable Accessories & World Event Sprites

    static let crownAccessory = PixelSprite([
        "..K...KK...K..",
        ".KYK.KYYK.KYK.",
        ".KYYKKYYKKYYK.",
        ".KYYYYRYYYYYK.",
        ".KYYYYYYYYYYK.",
        "..KKKKKKKKKK.."
    ])

    static let glassesAccessory = PixelSprite([
        ".KKKKK..KKKKK.",
        "KBBWWBK.KBBWWK",
        "KBBBBBK.KBBBBK",
        ".KKKKK..KKKKK."
    ])

    static let scarfAccessory = PixelSprite([
        ".KKKKKKKKKKKK.",
        "KRRRRRRRRRRRRK",
        ".KKKKKRRKKKKK.",
        "......KRRK....",
        ".......KRRK...",
        "........KK...."
    ])

    static let chestSprite = PixelSprite([
        "..KKKKKKKKKK..",
        ".K2222YY2222K.",
        "K2222YYYY2222K",
        "KKKKKKKKKKKKKK",
        "K1111KYYK1111K",
        "K1111KKKK1111K",
        "K111111111111K",
        ".KKKKKKKKKKKK."
    ])

    static let studyBookSprite = PixelSprite([
        ".KKKKK..KKKKK.",
        "KWWWWWK.KWWWWK",
        "KWKKWWK.KWKKWK",
        "KWWWWWK.KWWWWK",
        "KBBBBBK.KBBBBK",
        ".KKKKKKKKKKKK."
    ])

    // MARK: - World, Items, Poop, Food & Mini-Game Sprites (strictly audited widths)

    static let poop0 = PixelSprite([
        "......KK........",
        ".....K22K.......",
        "....K2112K......",
        "...KK2222KK.....",
        "..K21122112K....",
        "..K22222222K....",
        ".KK21122112KK...",
        ".K2222222222K...",
        "..KKKKKKKKKK....",
        "................"
    ])

    static let poop1 = PixelSprite([
        "........KK......",
        ".......K22K.....",
        "....K2112K......",
        "...KK2222KK.....",
        "..K21122112K....",
        "..K22222222K....",
        ".KK21122112KK...",
        ".K2222222222K...",
        "..KKKKKKKKKK....",
        "................"
    ])

    static let heartSprite = PixelSprite([
        "..KKK..KKK..",
        ".KRRRKRRRK..",
        "KRRWRRRRRRK.",
        "KRRRRRRRRRK.",
        ".KRRRRRRRK..",
        "..KRRRRRK...",
        "...KRRRK....",
        "....KRK.....",
        ".....K......"
    ])

    static let skullSprite = PixelSprite([
        "...KKKKKK...",
        "..KWWWWWWK..",
        ".KWWKWWKWWK.",
        ".KWWKWWKWWK.",
        "..KWWWWWWK..",
        "...KWKWKW...",
        "...KKKKKK..."
    ])

    static let meteorSprite = PixelSprite([
        "....KKKK....",
        "..KKRYYKK...",
        ".KRYYWWYRK..",
        "KRYYWWWWYRK.",
        "KRRYYYYYRRK.",
        ".KRRRRRRRK..",
        "..KKRRRKK...",
        "....KKK....."
    ])

    static let starSprite = PixelSprite([
        "....KK....",
        "...KYYK...",
        "KKKYYYYKKK",
        "KYYWWWWYYK",
        ".KKYYYYKK.",
        "..KYKKYK..",
        ".KYY..YYK.",
        ".KK....KK."
    ])

    static func foodSprite(for food: FoodType) -> PixelSprite {
        switch food {
        case .meat:
            return PixelSprite([
                "....KKKKKK....",
                "..KKRRRRRRKK..",
                ".KRRRRWWRRRRK.",
                "KRRRRRRRRRRWKK",
                "KRRRRRRRRRWWWK",
                ".KRRRRRRRRRWKK",
                "..KKRRRRRRKK..",
                "....KKKKKK...."
            ])
        case .ramen:
            return PixelSprite([
                "..K.K..K.K....",
                ".KYYYKKYYYK...",
                "KYYYYYYYYYYK..",
                "KRRRRRRRRRRK..",
                ".KRRWWRRWRK...",
                "..KRRRRRRK....",
                "...KKKKKK.....",
                ".............."
            ])
        case .iceCream:
            return PixelSprite([
                "....KKKK....",
                "...KPPPPK...",
                "..KPPWPPPK..",
                "..KPPPPPPK..",
                "...KYYYYK...",
                "....KYYK....",
                "....KYYK....",
                ".....KK....."
            ])
        case .protein:
            return PixelSprite([
                "...KKKKKK...",
                "..KBBBBBBK..",
                "..KWWWWWWK..",
                "..KBBYYBBK..",
                "..KBBYYBBK..",
                "..KBBBBBBK..",
                "..KBBBBBBK..",
                "...KKKKKK..."
            ])
        case .mysticFruit:
            return PixelSprite([
                ".....KGGK...",
                "....KGGGGK..",
                "...KKPPPPKK.",
                "..KPPWPPPPPK",
                "..KPPPYPPPPK",
                "..KPPPPPPPPK",
                "...KKPPPPKK.",
                ".....KKKK..."
            ])
        case .vitaminX:
            return PixelSprite([
                "...KKKKKK...",
                "..KYYYYYYK..",
                ".KYYWWWWYYK.",
                ".KYYWRRWYYK.",
                ".KYYWRRWYYK.",
                ".KYYWWWWYYK.",
                "..KYYYYYYK..",
                "...KKKKKK..."
            ])
        }
    }
}
