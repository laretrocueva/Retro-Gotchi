import SwiftUI

@MainActor
final class GlossaryViewModel: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var selectedRace: PetRace = .pyro
}

/// Complete 5-Tab Desktop Glossary, Evolution Tree, 15-Fusion Table, Achievements & Pet Profile.
struct GlossaryWindowView: View {
    @ObservedObject var engine: GameEngine
    @ObservedObject var vm: GlossaryViewModel
    var onRename: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("GLOSARIO Y ENCICLOPEDIA RETRO-GOTCHI")
                        .font(.system(size: 15.5, weight: .black, design: .rounded))
                    Text("6 Razas • 3 Ramas • 15 Fusiones Ocultas • Dex: \(engine.discoveredDex.count)/63 • Logros: \(engine.unlockedAchievements.count)/10")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                }
                Spacer()
                HStack(spacing: 5) {
                    tabButton("Trucos", idx: 0)
                    tabButton("6 Razas", idx: 1)
                    tabButton("Tabla Fusiones", idx: 2)
                    tabButton("Logros/Pasivas", idx: 3)
                    tabButton("Mi Mascota", idx: 4)
                }
            }
            .padding(14)
            .background(Color(NSColor.windowBackgroundColor))

            Divider()

            ScrollView {
                switch vm.selectedTab {
                case 0: tipsTabView
                case 1: racesTreeTabView
                case 2: fusionTableTabView
                case 3: achievementsAndPassivesTabView
                default: myPetProgressTabView
                }
            }
            .padding(16)
        }
        .frame(minWidth: 720, minHeight: 540)
    }

    private func tabButton(_ title: String, idx: Int) -> some View {
        let active = vm.selectedTab == idx
        return Button(action: { vm.selectedTab = idx }) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .padding(.horizontal, 9)
                .padding(.vertical, 5.5)
                .foregroundColor(active ? .white : .primary)
                .background(RoundedRectangle(cornerRadius: 7).fill(active ? Color.accentColor : Color.secondary.opacity(0.15)))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Tab 0: Tips & Pacing Rules

    private var tipsTabView: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(GlossaryLibrary.pages) { page in
                VStack(alignment: .leading, spacing: 5) {
                    Text(page.title)
                        .font(.system(size: 13.5, weight: .black, design: .monospaced))
                        .foregroundColor(.accentColor)
                    ForEach(page.lines, id: \.self) { line in
                        Text("• \(line)")
                            .font(.system(size: 12.5))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.08)))
            }
        }
    }

    // MARK: - Tab 1: 6 Races & Branching Evolution Tree

    private var racesTreeTabView: some View {
        let race = vm.selectedRace
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                ForEach(PetRace.allCases) { r in
                    let active = vm.selectedRace == r
                    Button(action: { vm.selectedRace = r }) {
                        Text(r.shortTag)
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                            .padding(.horizontal, 9).padding(.vertical, 5)
                            .foregroundColor(active ? .white : .primary)
                            .background(RoundedRectangle(cornerRadius: 6).fill(active ? r.accentColor : Color.secondary.opacity(0.14)))
                    }.buttonStyle(.plain)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("\(race.displayName)  •  Pasiva: \(race.passiveName)")
                    .font(.system(size: 15, weight: .black))
                    .foregroundColor(race.accentColor)
                Text(race.passiveDescription)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 12) {
                evolutionCard(race: race, stage: .egg, branch: .mystic, note: "Inicio")
                Image(systemName: "arrow.right").foregroundColor(.secondary)
                evolutionCard(race: race, stage: .baby, branch: .mystic, note: "Nv. 1")
                Image(systemName: "arrow.right").foregroundColor(.secondary)
                evolutionCard(race: race, stage: .rookie, branch: .mystic, note: "Nv.4 + 30m")
            }

            Divider()

            Text("RAMAS NO LINEALES (Nv.9 + 6h Campeón → Nv.15 + 24h Mega)")
                .font(.system(size: 11.5, weight: .black, design: .monospaced))
                .foregroundColor(.secondary)

            VStack(spacing: 10) {
                ForEach(EvolutionBranch.allCases) { branch in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(branch.badgeSymbol) \(branch.title.uppercased())")
                                .font(.system(size: 12, weight: .black, design: .monospaced))
                                .foregroundColor(branch == .wild ? .orange : (branch == .warrior ? .red : .cyan))
                            Text(branch.summary).font(.system(size: 10.5)).foregroundColor(.secondary)
                        }.frame(width: 155, alignment: .leading)

                        evolutionCard(race: race, stage: .champion, branch: branch, note: "Nv.9 + 6h")
                        Image(systemName: "arrow.right").foregroundColor(.secondary)
                        evolutionCard(race: race, stage: .mega, branch: branch, note: "Nv.15 + 24h")
                        Spacer()
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.08)))
                }
            }
        }
    }

    private func evolutionCard(race: PetRace, stage: EvolutionStage, branch: EvolutionBranch, note: String) -> some View {
        let key = "\(race.rawValue)_\(stage.rawValue)_\(stage >= .champion ? branch.rawValue : "base")"
        let unlocked = (stage == .egg) || engine.discoveredDex.contains(key)
        return VStack(spacing: 4) {
            PixelSpriteView(
                sprite: SpriteLibrary.petSprite(race: race, stage: stage, branch: branch, frame: engine.animFrame),
                palette: SpritePalette.palette(for: race, branch: branch, stage: stage),
                lcdMode: .color
            )
            .frame(width: 48, height: 48)
            .padding(4)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(0.18)))
            Text(race.speciesName(for: stage, branch: branch)).font(.system(size: 11, weight: .bold)).lineLimit(1)
            Text(unlocked ? "✓ \(note)" : note).font(.system(size: 9.5)).foregroundColor(unlocked ? .green : .secondary).lineLimit(1)
        }.frame(width: 132)
    }

    // MARK: - Tab 2: 15 Hidden Dual-Type Fusion Table!

    private var fusionTableTabView: some View {
        let unlockedCount = FusionCatalog.allRecipes.filter { engine.discoveredDex.contains($0.dexKey) }.count
        return VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("TABLA DE FUSIONES OCULTAS (\(unlockedCount)/15 DESBLOQUEADAS)")
                    .font(.system(size: 14, weight: .black, design: .monospaced))
                    .foregroundColor(.accentColor)
                Text("Combina 2 mascotas de razas distintas (al menos etapa Novato) desde Estado → Laboratorio de Fusión. Cada fusión hereda +18% stats y DOBLE pasiva racial.")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }

            let cols = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
            LazyVGrid(columns: cols, spacing: 10) {
                ForEach(FusionCatalog.allRecipes) { recipe in
                    let unlocked = engine.discoveredDex.contains(recipe.dexKey)
                    VStack(spacing: 6) {
                        HStack(spacing: 4) {
                            Text(recipe.raceA.shortTag)
                                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                                .padding(.horizontal, 5).padding(.vertical, 2)
                                .background(Capsule().fill(recipe.raceA.accentColor.opacity(0.25)))
                            Text("+").font(.system(size: 10, weight: .black))
                            Text(recipe.raceB.shortTag)
                                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                                .padding(.horizontal, 5).padding(.vertical, 2)
                                .background(Capsule().fill(recipe.raceB.accentColor.opacity(0.25)))
                        }

                        PixelSpriteView(
                            sprite: SpriteLibrary.fusionSprite(style: recipe.spriteStyle, frame: engine.animFrame),
                            palette: SpritePalette.fusionPalette(for: recipe),
                            lcdMode: .color,
                            silhouetteOnly: !unlocked
                        )
                        .frame(width: 52, height: 52)
                        .padding(5)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(unlocked ? 0.24 : 0.45)))

                        Text(unlocked ? recipe.name : "??? (Oculta)")
                            .font(.system(size: 12, weight: .black))
                            .foregroundColor(unlocked ? .primary : .secondary)
                        Text(unlocked ? recipe.title : "Receta: \(recipe.hint)")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                        Text(unlocked ? "★ \(recipe.specialMove)" : "Doble Pasiva")
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundColor(unlocked ? .orange : .secondary)
                            .lineLimit(1)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(unlocked ? 0.12 : 0.06)))
                }
            }
        }
    }

    // MARK: - Tab 3: Achievements & Race Passives

    private var achievementsAndPassivesTabView: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("LOGROS DESBLOQUEADOS (\(engine.unlockedAchievements.count)/\(AchievementID.allCases.count))")
                .font(.system(size: 13.5, weight: .black, design: .monospaced))
                .foregroundColor(.accentColor)

            let cols = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
            LazyVGrid(columns: cols, spacing: 8) {
                ForEach(AchievementID.allCases) { ach in
                    let done = engine.unlockedAchievements.contains(ach.rawValue)
                    HStack(spacing: 10) {
                        Text(done ? "🏆" : "🔒").font(.system(size: 18))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ach.title).font(.system(size: 12, weight: .bold)).foregroundColor(done ? .primary : .secondary)
                            Text(ach.description).font(.system(size: 10.5)).foregroundColor(.secondary).lineLimit(2)
                        }
                        Spacer()
                    }
                    .padding(9)
                    .background(RoundedRectangle(cornerRadius: 9).fill(done ? Color.yellow.opacity(0.14) : Color.secondary.opacity(0.07)))
                }
            }

            Divider()

            Text("PASIVAS RACIALES EN COMBATE")
                .font(.system(size: 13.5, weight: .black, design: .monospaced))
                .foregroundColor(.accentColor)

            VStack(spacing: 6) {
                ForEach(PetRace.allCases) { r in
                    HStack {
                        Text(r.shortTag)
                            .font(.system(size: 10.5, weight: .black, design: .monospaced))
                            .frame(width: 68)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(r.accentColor.opacity(0.25)))
                        Text(r.passiveName).font(.system(size: 12, weight: .bold)).frame(width: 130, alignment: .leading)
                        Text(r.passiveDescription).font(.system(size: 11.5)).foregroundColor(.secondary)
                        Spacer()
                    }
                    .padding(7)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color.secondary.opacity(0.07)))
                }
            }

            Divider()

            Text("TABLA DE TIPOS RPG — TORRE DE BATALLA (x2.0 / x0.5 • STAB x1.25)")
                .font(.system(size: 13.5, weight: .black, design: .monospaced))
                .foregroundColor(.accentColor)

            Text("Los ataques del mismo elemento que tu mascota hacen +25% STAB. Contra fusiones de doble tipo se multiplican ambos (¡hasta x4.0!).")
                .font(.system(size: 11.5))
                .foregroundColor(.secondary)

            VStack(spacing: 6) {
                ForEach(PetRace.allCases) { r in
                    let elem = MoveElement.from(race: r)
                    let strong = PetRace.allCases.filter { elem.effectiveness(against: $0) >= 1.5 }.map { $0.shortTag }.joined(separator: ", ")
                    let weak = PetRace.allCases.filter { elem.effectiveness(against: $0) <= 0.6 }.map { $0.shortTag }.joined(separator: ", ")
                    HStack(spacing: 10) {
                        Text(elem.shortLabel)
                            .font(.system(size: 10.5, weight: .black, design: .monospaced))
                            .frame(width: 64)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(elem.badgeColor.opacity(0.26)))
                        Text("×2.0: \(strong)")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(.green)
                            .frame(width: 190, alignment: .leading)
                        Text("×0.5: \(weak)")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(.red)
                        Spacer()
                    }
                    .padding(7)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color.secondary.opacity(0.07)))
                }
            }
        }
    }

    // MARK: - Tab 4: My Active Pet Profile & Quick Rename

    private var myPetProgressTabView: some View {
        VStack(alignment: .leading, spacing: 14) {
            if engine.pets.isEmpty {
                Text("Aún no has adoptado tu primer huevo. ¡Elige tu raza en Retro-Gotchi!").font(.system(size: 13))
            } else {
                let p = engine.pet
                let proj = p.projectedBranch
                HStack(spacing: 16) {
                    PetWithAccessoryView(pet: p, frame: engine.animFrame, lcdMode: .color, size: 80)
                        .padding(8)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.22)))

                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text("\(p.displayName)  (\(p.speciesName))").font(.system(size: 16, weight: .black))
                            Button("Renombrar") { onRename() }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                        }
                    Text("Nivel \(p.level) • \(p.stage.title) • Gen.\(p.generation) • ❤️ Vínculo Nv.\(p.bondLevel)/10")
                        .font(.system(size: 12)).foregroundColor(.secondary)
                    Text("Personalidad: \(p.personality.title) — \"\(p.personality.petQuote)\"")
                        .font(.system(size: 11.5, weight: .medium)).italic()
                    Text("Próxima evolución (\(engine.settings.evolutionPace.shortName)): \(p.nextEvolutionRequirementText(pace: engine.settings.evolutionPace))  (Edad real: \(Int(p.ageMinutes)) min)")
                        .font(.system(size: 12, weight: .semibold))
                    Text("Tendencia: \(proj.badgeSymbol) \(proj.title.uppercased()) • SP: \(p.skillPoints) • Torre: 🏰 Nv.T \(p.towerLevel) (\(p.towerRankTitle), Récord P\(p.towerBestFloor))")
                        .font(.system(size: 12.2, weight: .bold))
                        .foregroundColor(proj == .wild ? .orange : (proj == .warrior ? .red : .cyan))
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.08)))

                // Battle Tower RPG Moveset & Independent Level/Evolution
                VStack(alignment: .leading, spacing: 6) {
                    Text("TORRE DE BATALLA RPG  •  NV. TORRE \(p.towerLevel)  •  FORMA: \(p.towerSpeciesName.uppercased()) (\(p.towerStage.title))")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(.accentColor)
                    Text("Evolución independiente en Torre: Cría (Nv.1) → Novato (Nv.7) → Campeón (Nv.20) → Mega/Fusión (Nv.45)  •  \(p.nextTowerEvolutionHint)")
                        .font(.system(size: 10.8, weight: .semibold))
                        .foregroundColor(.secondary)
                    let cols = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]
                    LazyVGrid(columns: cols, spacing: 6) {
                        ForEach(p.effectiveTowerMoves) { eq in
                            let mv = eq.move
                            HStack {
                                Text(mv.element.shortLabel)
                                    .font(.system(size: 9.5, weight: .black, design: .monospaced))
                                    .padding(.horizontal, 5).padding(.vertical, 2)
                                    .background(Capsule().fill(mv.element.badgeColor.opacity(0.24)))
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(mv.name).font(.system(size: 11.5, weight: .bold))
                                    Text("Pot: \(mv.power) • PP: \(eq.currentPP)/\(eq.maxPP)").font(.system(size: 10)).foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding(6)
                            .background(RoundedRectangle(cornerRadius: 7).fill(Color.secondary.opacity(0.09)))
                        }
                    }
                    Text("Bits compartidos al 80% • Comida gratis cada 10 pisos (hasta 1000 y modo ∞) • ¡Reta a tu propia Bestia en la Torre!")
                        .font(.system(size: 10.5)).foregroundColor(.secondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.08)))

                // Today's Daily Quests & Streak
                VStack(alignment: .leading, spacing: 6) {
                    Text("MISIONES DIARIAS DE HOY  •  RACHA: 🔥 \(engine.dailyStreak) DÍAS")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(.accentColor)
                    ForEach(engine.dailyQuests) { q in
                        HStack {
                            Text(q.claimed ? "✅" : "⬜")
                            Text(q.kind.title).font(.system(size: 12, weight: .semibold))
                            Spacer()
                            Text("\(q.progress)/\(q.kind.targetCount)")
                                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                                .foregroundColor(q.claimed ? .green : .secondary)
                        }
                    }
                    Text("Recompensa por misión: +40 Bits, +35 EXP y +Vínculo. Las 3 juntas: +1 SP y +1 Poción HP.")
                        .font(.system(size: 10.5)).foregroundColor(.secondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.08)))

                // Memory Diary
                VStack(alignment: .leading, spacing: 6) {
                    Text("DIARIO DE RECUERDOS DE \(p.displayName.uppercased())")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(.accentColor)
                    if p.memories.isEmpty {
                        Text("¡Aún no hay recuerdos! Cuida, pasea y combate con tu mascota para llenar su diario.")
                            .font(.system(size: 11.5)).foregroundColor(.secondary)
                    } else {
                        ForEach(p.memories.prefix(12)) { mem in
                            HStack(alignment: .top, spacing: 8) {
                                Text(mem.icon)
                                Text(formatMemoryDate(mem.date))
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .foregroundColor(.secondary)
                                    .frame(width: 96, alignment: .leading)
                                Text(mem.text)
                                    .font(.system(size: 12))
                                Spacer()
                            }
                        }
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.08)))

                VStack(alignment: .leading, spacing: 6) {
                    Text("FACTORES EVOLUTIVOS Y HABILIDADES")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                    Text("• Victorias: \(p.wins)  |  Minijuegos: \(p.miniGamesPlayed)  |  Paseos completados: \(p.walksCompleted)")
                    Text("• Proteínas (Guerrero): \(p.proteinEaten)  |  Fruta Mística (Místico): \(p.mysticFruitEaten)")
                    Text("• Disciplina: \(Int(p.discipline))%  |  Descuidos: \(p.careMistakes)  |  Dulces seguidos: \(p.recentSweetCount)/4")
                    Divider()
                    ForEach(SkillNode.allCases) { node in
                        let r = p.skillRank(node)
                        Text("• \(node.title): Rango \(r)/\(node.maxRank)  (\(node.shortEffect))")
                    }
                }
                .font(.system(size: 12))
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.08)))
            }
        }
    }

    private func formatMemoryDate(_ d: Date) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "es_ES")
        df.dateFormat = "d MMM HH:mm"
        return df.string(from: d)
    }
}
