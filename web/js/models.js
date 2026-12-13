// 1:1 Port of PetModels.swift + TowerRPGModels.swift + CustomizationCatalog.swift

export const RACES = [
  {
    id: 'pyro', displayName: 'Pyrodraco', shortTag: 'FUEGO', accentColor: '#ff612b',
    lore: 'Dragón ígneo de ataque explosivo.',
    passiveName: 'Llama Interna', passiveDesc: '45% de quemar al rival en cada impacto.',
    base: { hp: 112, atk: 27, def: 15, spd: 20 },
    species: {
      egg: 'Huevo Pyro', baby: 'Ignibit', rookie: 'Pyrokid',
      champion: { warrior: 'Blazefang', mystic: 'Solarion', wild: 'Cinderjaw' },
      mega: { warrior: 'Emperdraco', mystic: 'Phoenixrex', wild: 'Magmalord' }
    },
    specialMoves: {
      baby: 'Chispa', rookie: 'Colmillo Ígneo',
      champion: { warrior: 'Llama Imperial', mystic: 'Corona Solar', wild: 'Erupción Caos' },
      mega: { warrior: 'Nova Dracónica', mystic: 'Renacer Fénix', wild: 'Apocalipsis Magma' }
    }
  },
  {
    id: 'aqua', displayName: 'Aquafin', shortTag: 'AGUA', accentColor: '#29a8ff',
    lore: 'Guardián marino ágil y resistente.',
    passiveName: 'Marea Curativa', passiveDesc: 'Guardia cura 30% PS en lugar de 22%.',
    base: { hp: 120, atk: 21, def: 21, spd: 19 },
    species: {
      egg: 'Huevo Aqua', baby: 'Bubblix', rookie: 'Aquafin',
      champion: { warrior: 'Tideblade', mystic: 'Nereida', wild: 'Abyssjaw' },
      mega: { warrior: 'Leviaking', mystic: 'Oceanis', wild: 'Krakenoid' }
    },
    specialMoves: {
      baby: 'Burbuja', rookie: 'Chorro Marino',
      champion: { warrior: 'Filo Abisal', mystic: 'Marea Lunar', wild: 'Fauces Profundas' },
      mega: { warrior: 'Tsunami Real', mystic: 'Diluvio Astral', wild: 'Vorágine Kraken' }
    }
  },
  {
    id: 'flora', displayName: 'Florakin', shortTag: 'FLORA', accentColor: '#3ec958',
    lore: 'Espíritu botánico con drenaje natural.',
    passiveName: 'Raíz Vital', passiveDesc: 'Drena 20% del daño infligido como PS.',
    base: { hp: 118, atk: 20, def: 20, spd: 21 },
    species: {
      egg: 'Huevo Flora', baby: 'Sproutix', rookie: 'Florakin',
      champion: { warrior: 'Thornknight', mystic: 'Sylphbloom', wild: 'Venomvine' },
      mega: { warrior: 'Verdantlord', mystic: 'Gaiaqueen', wild: 'Dreadflora' }
    },
    specialMoves: {
      baby: 'Semilla', rookie: 'Látigo Hoja',
      champion: { warrior: 'Lanza Espina', mystic: 'Polen Sagrado', wild: 'Zarza Tóxica' },
      mega: { warrior: 'Bosque Ancestral', mystic: 'Bendición Gaia', wild: 'Plaga Salvaje' }
    }
  },
  {
    id: 'umbra', displayName: 'Umbrakit', shortTag: 'UMBRA', accentColor: '#9955f2',
    lore: 'Sombra veloz especialista en críticos.',
    passiveName: 'Ojo Sombrío', passiveDesc: '+15% probabilidad de golpe crítico.',
    base: { hp: 102, atk: 26, def: 15, spd: 26 },
    species: {
      egg: 'Huevo Umbra', baby: 'Shadot', rookie: 'Umbrakit',
      champion: { warrior: 'Nightblade', mystic: 'Lunawisp', wild: 'Voidfang' },
      mega: { warrior: 'Eclipseking', mystic: 'Astralnyx', wild: 'Nullbeast' }
    },
    specialMoves: {
      baby: 'Sombra', rookie: 'Garra Nocturna',
      champion: { warrior: 'Tajo Eclipse', mystic: 'Luz Lunar', wild: 'Mordida Vacío' },
      mega: { warrior: 'Juicio Eclipse', mystic: 'Nebulosa Nyx', wild: 'Devora Almas' }
    }
  },
  {
    id: 'volt', displayName: 'Voltpup', shortTag: 'RAYO', accentColor: '#ffd426',
    lore: 'Cachorro eléctrico ultrarrápido.',
    passiveName: 'Sobrecarga', passiveDesc: 'Empieza con +15% Energía y altísima velocidad.',
    base: { hp: 104, atk: 24, def: 15, spd: 28 },
    species: {
      egg: 'Huevo Volt', baby: 'Sparky', rookie: 'Voltpup',
      champion: { warrior: 'Boltstriker', mystic: 'Aetherion', wild: 'Stormclaw' },
      mega: { warrior: 'Raijulord', mystic: 'Thundergod', wild: 'Gigavolt' }
    },
    specialMoves: {
      baby: 'Chispita', rookie: 'Chispazo',
      champion: { warrior: 'Impacto Volt', mystic: 'Aura Plasma', wild: 'Furia Relámpago' },
      mega: { warrior: 'Trueno Raiju', mystic: 'Juicio Celestial', wild: 'Gigadescarga' }
    }
  },
  {
    id: 'terra', displayName: 'Terracub', shortTag: 'CRIST', accentColor: '#40d6bd',
    lore: 'Coloso de cristal con armadura reflectante.',
    passiveName: 'Escudo Prisma', passiveDesc: 'Refleja 25% del daño recibido en combate.',
    base: { hp: 132, atk: 22, def: 27, spd: 13 },
    species: {
      egg: 'Huevo Terra', baby: 'Pebblit', rookie: 'Terracub',
      champion: { warrior: 'Crystalguard', mystic: 'Quartzwing', wild: 'Cragbeast' },
      mega: { warrior: 'Titanprism', mystic: 'Diamondseraph', wild: 'Quakebehemoth' }
    },
    specialMoves: {
      baby: 'Guijarro', rookie: 'Lanzaroca',
      champion: { warrior: 'Muro Prisma', mystic: 'Destello Cuarzo', wild: 'Alud Salvaje' },
      mega: { warrior: 'Coloso Prisma', mystic: 'Luz Diamante', wild: 'Cataclismo' }
    }
  }
];

export const RACE_MAP = Object.fromEntries(RACES.map(r => [r.id, r]));

export const STAGES = ['egg', 'baby', 'rookie', 'champion', 'mega'];
export const STAGE_META = {
  egg:      { idx: 0, title: 'Huevo',   mult: 0.60 },
  baby:     { idx: 1, title: 'Cría',    mult: 0.85 },
  rookie:   { idx: 2, title: 'Novato',  mult: 1.05 },
  champion: { idx: 3, title: 'Campeón', mult: 1.38 },
  mega:     { idx: 4, title: 'Mega',    mult: 1.78 }
};

export const BRANCHES = {
  warrior: { id: 'warrior', title: 'Guerrero', symbol: '⚔', mult: { hp: 1.10, atk: 1.18, def: 1.04, spd: 1.02 } },
  mystic:  { id: 'mystic',  title: 'Místico',  symbol: '✦', mult: { hp: 1.06, atk: 1.04, def: 1.16, spd: 1.16 } },
  wild:    { id: 'wild',    title: 'Salvaje',  symbol: '⚡', mult: { hp: 0.98, atk: 1.24, def: 0.92, spd: 1.12 } }
};

export const FUSION_RECIPES = [
  { id: 'pyro_aqua',   raceA: 'pyro',  raceB: 'aqua',  name: 'Steamdraco',  specialMove: 'Géiser Imperial',  title: 'Dragón de Vapor',      spriteStyle: 1, hint: 'Fuego + Agua' },
  { id: 'pyro_flora',  raceA: 'pyro',  raceB: 'flora', name: 'Solarbloom',  specialMove: 'Flor Solar',       title: 'Fénix Botánico',       spriteStyle: 0, hint: 'Fuego + Flora' },
  { id: 'pyro_umbra',  raceA: 'pyro',  raceB: 'umbra', name: 'Hellshadow',  specialMove: 'Llama Abisal',     title: 'Demonio Eclipse',      spriteStyle: 2, hint: 'Fuego + Umbra' },
  { id: 'pyro_volt',   raceA: 'pyro',  raceB: 'volt',  name: 'Plasmarex',   specialMove: 'Tormenta Plasma',  title: 'Rex de Plasma',        spriteStyle: 1, hint: 'Fuego + Rayo' },
  { id: 'pyro_terra',  raceA: 'pyro',  raceB: 'terra', name: 'Magmagolem',  specialMove: 'Núcleo Volcánico', title: 'Coloso de Magma',      spriteStyle: 1, hint: 'Fuego + Cristal' },
  { id: 'aqua_flora',  raceA: 'aqua',  raceB: 'flora', name: 'Coralnymph',  specialMove: 'Jardín Marino',    title: 'Ninfa de Coral',       spriteStyle: 0, hint: 'Agua + Flora' },
  { id: 'aqua_umbra',  raceA: 'aqua',  raceB: 'umbra', name: 'Abyssghost',  specialMove: 'Marea Espectral',  title: 'Espectro Abisal',      spriteStyle: 2, hint: 'Agua + Umbra' },
  { id: 'aqua_volt',   raceA: 'aqua',  raceB: 'volt',  name: 'Stormlevi',   specialMove: 'Tormenta Oceánica',title: 'Leviatán Eléctrico',   spriteStyle: 1, hint: 'Agua + Rayo' },
  { id: 'aqua_terra',  raceA: 'aqua',  raceB: 'terra', name: 'Glaciaron',   specialMove: 'Cero Absoluto',    title: 'Titán Glacial',        spriteStyle: 1, hint: 'Agua + Cristal' },
  { id: 'flora_umbra', raceA: 'flora', raceB: 'umbra', name: 'Nightthorn',  specialMove: 'Espina Lunar',     title: 'Caballero Nocturno',   spriteStyle: 2, hint: 'Flora + Umbra' },
  { id: 'flora_volt',  raceA: 'flora', raceB: 'volt',  name: 'Voltvine',    specialMove: 'Látigo Fotónico',  title: 'Serafín Eléctrico',    spriteStyle: 0, hint: 'Flora + Rayo' },
  { id: 'flora_terra', raceA: 'flora', raceB: 'terra', name: 'Jadetitan',   specialMove: 'Jardín Esmeralda', title: 'Emperador Jade',       spriteStyle: 1, hint: 'Flora + Cristal' },
  { id: 'umbra_volt',  raceA: 'umbra', raceB: 'volt',  name: 'Phantomvolt', specialMove: 'Destello Sombrío', title: 'Lobo de Neón',         spriteStyle: 2, hint: 'Umbra + Rayo' },
  { id: 'umbra_terra', raceA: 'umbra', raceB: 'terra', name: 'Obsidion',    specialMove: 'Agujero Negro',    title: 'Dragón Obsidiana',     spriteStyle: 1, hint: 'Umbra + Cristal' },
  { id: 'volt_terra',  raceA: 'volt',  raceB: 'terra', name: 'Prismavolt',  specialMove: 'Láser Prismático', title: 'Deidad de Cristal',    spriteStyle: 0, hint: 'Rayo + Cristal' }
];
export const FUSION_MAP = Object.fromEntries(FUSION_RECIPES.map(f => [f.id, f]));
export function findFusionRecipe(r1, r2) {
  if (!r1 || !r2 || r1 === r2) return null;
  return FUSION_RECIPES.find(f => (f.raceA === r1 && f.raceB === r2) || (f.raceA === r2 && f.raceB === r1)) || null;
}

export const EVOLUTION_PACES = {
  classicVPets:  { id: 'classicVPets',  shortName: 'Clásico V-Pet',    req: { baby: { lvl: 3, min: 120 }, rookie: { lvl: 7, min: 1440 }, champion: { lvl: 13, min: 4320 } } },
  realisticWeek: { id: 'realisticWeek', shortName: 'Realista Semanal', req: { baby: { lvl: 4, min: 360 }, rookie: { lvl: 9, min: 2880 }, champion: { lvl: 16, min: 7200 } } },
  agile:         { id: 'agile',         shortName: 'Ágil',             req: { baby: { lvl: 2, min: 30  }, rookie: { lvl: 5, min: 360  }, champion: { lvl: 10, min: 1440 } } }
};

export const FOODS = [
  { id: 'meat',        name: 'Carne',        subtitle: '+35 Hambre • Gratis',          cost: 0,  hunger: 35, happy: 5,  energy: 5,  weight: 1, atk: 0, hp: 0, exp: 5 },
  { id: 'ramen',       name: 'Ramen',        subtitle: '+55 Hambre +12 Fel • 12B',     cost: 12, hunger: 55, happy: 12, energy: 10, weight: 2, atk: 0, hp: 0, exp: 5 },
  { id: 'iceCream',    name: 'Helado',       subtitle: '+35 Felicidad (¡cuidado!) 10B',cost: 10, hunger: 12, happy: 35, energy: 8,  weight: 3, atk: 0, hp: 0, exp: 5 },
  { id: 'protein',     name: 'Proteína',     subtitle: '+2 ATK • Rama Guerrero 22B',   cost: 22, hunger: 25, happy: 5,  energy: 12, weight: 1, atk: 2, hp: 0, exp: 5 },
  { id: 'mysticFruit', name: 'Fruta Mística',subtitle: '+5 HP Máx • Rama Místico 24B', cost: 24, hunger: 25, happy: 18, energy: 15, weight: 0, atk: 0, hp: 5, exp: 5 },
  { id: 'vitaminX',    name: 'Vitamina X',   subtitle: '+28 EXP +30 Energía • 35B',    cost: 35, hunger: 15, happy: 15, energy: 30, weight: 0, atk: 0, hp: 0, exp: 28 }
];

export const SHOP_ITEMS = [
  { id: 'hpPotion',      title: 'Poción HP',       short: 'POCIÓN HP',  subtitle: 'Cura 50% PS en combate',         cost: 35, towerCost: 25 },
  { id: 'energyCell',    title: 'Batería PP',      short: 'BATERÍA PP', subtitle: '+5 PP (Torre) / +65% EN',        cost: 40, towerCost: 30 },
  { id: 'antiParalyze',  title: 'Antiparalizante', short: 'ANTIPARAL.', subtitle: 'Cura Parálisis (PAR)',           cost: 20, towerCost: 15 },
  { id: 'burnHeal',      title: 'Antiquemar',      short: 'ANTIQUEMAR', subtitle: 'Cura Quemadura (QUE)',           cost: 20, towerCost: 15 },
  { id: 'antidote',      title: 'Antídoto',        short: 'ANTÍDOTO',   subtitle: 'Cura Veneno (VEN)',              cost: 20, towerCost: 15 },
  { id: 'awakening',     title: 'Despertar',       short: 'DESPERTAR',  subtitle: 'Cura Sueño (DOR)',               cost: 20, towerCost: 15 },
  { id: 'fusionCrystal', title: 'Cristal Fusión',  short: 'CRISTAL F.', subtitle: 'Gratis al fusionar razas',       cost: 110, towerCost: 110 },
  { id: 'chronoCore',    title: 'Núcleo Crono',    short: 'NÚCLEO CR.', subtitle: '+6h edad evolutiva',             cost: 130, towerCost: 130 }
];
export const TOWER_COMBAT_ITEM_IDS = ['hpPotion', 'energyCell', 'antiParalyze', 'burnHeal', 'antidote', 'awakening'];
export const SHOP_ITEM_MAP = Object.fromEntries(SHOP_ITEMS.map(x => [x.id, x]));

export const ACCESSORIES = [
  { id: 'none',         title: 'Sin Accesorio', cost: 0 },
  { id: 'pixelGlasses', title: 'Gafas Pixel',   cost: 75 },
  { id: 'royalCrown',   title: 'Corona Real',   cost: 150 },
  { id: 'redScarf',     title: 'Pañuelo Héroe', cost: 95 },
  { id: 'starHalo',     title: 'Halo Estelar',  cost: 180 }
];

export const ROOMS = [
  { id: 'classicMeadow', title: 'Pradera Clásica', cost: 0,   floor: '#3dad4d' },
  { id: 'retroDojo',     title: 'Dojo Retro',      cost: 90,  floor: '#9e6b38' },
  { id: 'sunnyBeach',    title: 'Playa Tropical',  cost: 110, floor: '#ebcc70' },
  { id: 'cyberDeck',     title: 'Nave Ciber',      cost: 140, floor: '#243857' },
  { id: 'magmaPeak',     title: 'Volcán Carmesí',  cost: 160, floor: '#572929' }
];

export const SKILL_NODES = [
  { id: 'vitality',    title: 'Vitalidad',       maxRank: 5, shortEffect: '+16 HP Máx / rango' },
  { id: 'bruteForce',  title: 'Fuerza Bruta',    maxRank: 5, shortEffect: '+4 ATK / rango' },
  { id: 'ironShell',   title: 'Coraza Férrea',   maxRank: 5, shortEffect: '+4 DEF / rango' },
  { id: 'swiftReflex', title: 'Reflejo Veloz',   maxRank: 5, shortEffect: '+3 SPD y +3% Crít' },
  { id: 'spiritSurge', title: 'Pulso Especial',  maxRank: 5, shortEffect: '+10% Daño Especial' },
  { id: 'fortunePaw',  title: 'Garra Fortuna',   maxRank: 5, shortEffect: '+10% EXP y Bits' }
];

export const WALK_ZONES = [
  { id: 'forest',      title: 'Bosque Antiguo',  sky: '#1d4d2c', ground: '#1f5729', baseExp: 42, baseBits: 32 },
  { id: 'meadow',      title: 'Pradera Dorada',  sky: '#57b8f0', ground: '#5cbd42', baseExp: 36, baseBits: 38 },
  { id: 'mountain',    title: 'Cumbre Volcán',   sky: '#7a382e', ground: '#5c3d33', baseExp: 54, baseBits: 44 },
  { id: 'underground', title: 'Subsuelo Cristal',sky: '#1f1a3d', ground: '#332952', baseExp: 60, baseBits: 54 }
];
export const WALK_DURATIONS = [
  { hours: 1, title: '1 Hora',  sec: 3600,  mult: 1.0 },
  { hours: 2, title: '2 Horas', sec: 7200,  mult: 2.2 },
  { hours: 3, title: '3 Horas', sec: 10800, mult: 3.6 }
];

export const AI_DIFFICULTIES = [
  { id: 'novice',   title: 'Liga Bronce',  mult: 0.86, exp: 42,  bits: 24 },
  { id: 'rival',    title: 'Liga Plata',   mult: 1.04, exp: 68,  bits: 42 },
  { id: 'champion', title: 'Liga Oro',     mult: 1.22, exp: 105, bits: 68 },
  { id: 'legend',   title: 'Liga Leyenda', mult: 1.40, exp: 160, bits: 110 }
];

export const ACHIEVEMENTS = [
  { id: 'firstHatch',   title: 'Primer Nacimiento', desc: 'Incuba tu primer Retro-Gotchi.' },
  { id: 'firstEvo',     title: 'Primera Evolución', desc: 'Evoluciona una mascota por primera vez.' },
  { id: 'megaMaster',   title: 'Maestro Mega',      desc: 'Alcanza la fase final Mega.' },
  { id: 'fusionAlch',   title: 'Alquimista Fusión', desc: 'Desbloquea una Fusión Oculta.' },
  { id: 'cupWinner',    title: 'Campeón de Copa',   desc: 'Gana las 5 rondas de la Copa Torneo.' },
  { id: 'explorer',     title: 'Explorador',        desc: 'Completa un Paseo de expedición.' },
  { id: 'pomodoroHero', title: 'Mente Enfocada',    desc: 'Completa una sesión Pomodoro de 25 min.' },
  { id: 'towerLegend',  title: 'Leyenda Torre',     desc: 'Supera el Piso 20 de la Torre RPG.' },
  { id: 'legacyReborn', title: 'Legado Dorado',     desc: 'Realiza un Renacimiento Heredero.' },
  { id: 'collector',    title: 'Coleccionista',     desc: 'Descubre 10 formas en tu Retro-Dex.' }
];

export const DAILY_QUEST_KINDS = [
  { id: 'feedPet',         title: 'Alimenta a tu mascota (3)',   target: 3 },
  { id: 'playMiniGame',    title: 'Juega minijuegos (2)',        target: 2 },
  { id: 'winBattles',      title: 'Gana combates o pisos (2)',   target: 2 },
  { id: 'petOrDiscipline', title: 'Acaricia o disciplina (2)',   target: 2 },
  { id: 'completeWalk',    title: 'Completa un Paseo (1)',       target: 1 },
  { id: 'focusPomodoro',   title: 'Completa 1 Pomodoro (1)',     target: 1 }
];

// MARK: - LCD Modes (Exact 7 Visual Themes)
export const LCD_MODES = [
  {
    id: 'color', name: 'Color', mono: false,
    bgTop: '#3d9ef0', bgBottom: '#75ccf5', panelBg: '#161b2e', barBg: 'rgba(10,14,24,0.68)', floorBg: '#3dad4d',
    inkPrimary: '#ffffff', inkSecondary: 'rgba(255,255,255,0.74)', highlightBg: '#ffe040', highlightFg: '#111522',
    gridColor: 'rgba(0,0,0,0.08)', gridStep: 4, dropShadow: false, scanlines: false,
    shades: ['#111522', '#3a4a6e', '#7e9ac7', '#eaf4ff']
  },
  {
    id: 'dmgDotMatrix', name: 'DMG Dot-Matrix', mono: true,
    bgTop: '#9bbc0f', bgBottom: '#8bac0f', panelBg: '#9bbc0f', barBg: '#8bac0f', floorBg: '#7a9b0c',
    inkPrimary: '#0f380f', inkSecondary: '#306230', highlightBg: '#0f380f', highlightFg: '#9bbc0f',
    gridColor: 'rgba(15,56,15,0.16)', gridStep: 3.5, dropShadow: true, scanlines: false,
    shades: ['#0f380f', '#306230', '#638f1e', '#b4d12c']
  },
  {
    id: 'gbPocket', name: 'GB Pocket', mono: true,
    bgTop: '#c4cfa1', bgBottom: '#b0bd8c', panelBg: '#bfc99b', barBg: '#a6b385', floorBg: '#9ea97d',
    inkPrimary: '#1f1f1f', inkSecondary: '#4d533c', highlightBg: '#1f1f1f', highlightFg: '#c4cfa1',
    gridColor: 'rgba(25,25,25,0.12)', gridStep: 3.5, dropShadow: true, scanlines: false,
    shades: ['#1b1b1b', '#4d533c', '#8b956d', '#d3ddb2']
  },
  {
    id: 'classic97', name: 'Clásico 97', mono: true,
    bgTop: '#a8bd8a', bgBottom: '#94ab78', panelBg: '#9eb580', barBg: '#859c69', floorBg: '#829966',
    inkPrimary: '#1f2e1f', inkSecondary: '#42573d', highlightBg: '#1f2e1f', highlightFg: '#a8bd8a',
    gridColor: 'rgba(25,41,25,0.10)', gridStep: 4, dropShadow: true, scanlines: false,
    shades: ['#1c2b1c', '#3d5238', '#6e855c', '#b8cc99']
  },
  {
    id: 'gbLight', name: 'GB Light', mono: true,
    bgTop: '#3de6d6', bgBottom: '#1ac7c2', panelBg: '#29d6cc', barBg: '#12a8a8', floorBg: '#14adad',
    inkPrimary: '#052e3d', inkSecondary: '#0d576b', highlightBg: '#052e3d', highlightFg: '#47f0e0',
    gridColor: 'rgba(5,51,64,0.11)', gridStep: 3.5, dropShadow: true, scanlines: false,
    shades: ['#052e3d', '#0f6175', '#1f9ea3', '#6bfaeb']
  },
  {
    id: 'amberCRT', name: 'Ámbar CRT', mono: true,
    bgTop: '#1f1205', bgBottom: '#120a03', panelBg: '#1a0f05', barBg: '#2e1c08', floorBg: '#2e1c08',
    inkPrimary: '#ffb81f', inkSecondary: '#d18514', highlightBg: '#ffb81f', highlightFg: '#1a0d03',
    gridColor: 'rgba(255,173,26,0.07)', gridStep: 4, dropShadow: false, scanlines: true,
    shades: ['#ffdb6b', '#ffad1a', '#ad660d', '#422608']
  },
  {
    id: 'cyberNeon', name: 'Ciber Neón', mono: true,
    bgTop: '#08171f', bgBottom: '#050d14', panelBg: '#08141a', barBg: '#0d292e', floorBg: '#0d2b29',
    inkPrimary: '#2effa3', inkSecondary: '#1ac7e6', highlightBg: '#2effa3', highlightFg: '#051414',
    gridColor: 'rgba(38,255,179,0.08)', gridStep: 4, dropShadow: false, scanlines: true,
    shades: ['#73ffd9', '#24eb8f', '#148aa8', '#0d3847']
  }
];
export const LCD_MODE_MAP = Object.fromEntries(LCD_MODES.map(m => [m.id, m]));

// MARK: - Shell Forms, Skins, 11 Special Masks, 8 Charms, 50 Paper Inserts
export const SHELL_FORMS = [
  { id: 'classicOval', name: 'Huevo Clásico 97' },
  { id: 'cyberDigger', name: 'Ciber-Link Octagonal' },
  { id: 'pocketBrick', name: 'Pocket Retro Rect.' },
  { id: 'crystalStar', name: 'Prisma Estelar' }
];

export const SHELL_SKINS = [
  { id: 'atomicPurple', name: 'Púrpura Atómico', top: '#7842e6', bottom: '#4c21a8', bezel: '#26e6d9', btn: '#ffffff', logo: '#ffffff' },
  { id: 'sakuraPink',   name: 'Rosa Sakura',     top: '#ff7db8', bottom: '#d9458c', bezel: '#ffe666', btn: '#ffffff', logo: '#ffffff' },
  { id: 'oceanBlue',    name: 'Azul Océano',     top: '#2494fa', bottom: '#124cb3', bezel: '#ffcf33', btn: '#ffffff', logo: '#ffffff' },
  { id: 'crimsonFire',  name: 'Rojo Carmesí',    top: '#f03838', bottom: '#9e1721', bezel: '#ffcf33', btn: '#ffffff', logo: '#ffffff' },
  { id: 'cyberLime',    name: 'Lima Ciber',      top: '#78e629', bottom: '#2b9921', bezel: '#1f2436', btn: '#ffffff', logo: '#141f14' },
  { id: 'sunsetGold',   name: 'Oro Solar',       top: '#ffc929', bottom: '#db7a14', bezel: '#2e1d52', btn: '#ffffff', logo: '#29170a' },
  { id: 'obsidianPro',  name: 'Obsidiana Pro',   top: '#323645', bottom: '#171921', bezel: '#2ef5a8', btn: '#d9e0f0', logo: '#2ef5a8' },
  { id: 'pearlWhite',   name: 'Blanco Perla',    top: '#f5f7fc', bottom: '#d6dceb', bezel: '#ff527d', btn: '#ff527d', logo: '#293045' },
  { id: 'mintCandy',    name: 'Menta Pastel',    top: '#52f0c4', bottom: '#24b394', bezel: '#ff82ba', btn: '#ffffff', logo: '#12362e' },
  { id: 'midnightIndigo',name:'Índigo Noche',    top: '#2e3885', bottom: '#171c47', bezel: '#ffcf40', btn: '#ffcf40', logo: '#ffcf40' }
];
export const SHELL_SKIN_MAP = Object.fromEntries(SHELL_SKINS.map(s => [s.id, s]));

export const SPECIAL_MASKS = [
  { id: 'cosmicGalaxy',  name: 'Galaxia Cósmica',   starter: true,  hint: 'Desbloqueada al inicio',     top: '#6e34d9', bottom: '#2d1466', bezel: '#1ed6e6', pattern: 'galaxy' },
  { id: 'sakuraFestival',name: 'Festival Sakura',   starter: false, hint: 'Incuba 1 huevo',             top: '#ff96c8', bottom: '#c94383', bezel: '#fff08a', pattern: 'sakura' },
  { id: 'cyberCircuit',  name: 'Circuito Neón',     starter: false, hint: 'Gana 3 combates',            top: '#122138', bottom: '#070e1c', bezel: '#29ffad', pattern: 'circuit' },
  { id: 'dragonEmber',   name: 'Escamas Dragón',    starter: false, hint: 'Alcanza Nivel 5',            top: '#db381c', bottom: '#6e100d', bezel: '#ffcf38', pattern: 'scales' },
  { id: 'abyssalCoral',  name: 'Arrecife Abisal',   starter: false, hint: 'Completa 1 Paseo',           top: '#1787d1', bottom: '#0a3366', bezel: '#45f5de', pattern: 'waves' },
  { id: 'candyPop',      name: 'Caramelo 90s',      starter: false, hint: 'Juega 3 minijuegos',         top: '#ff70a6', bottom: '#ffb74d', bezel: '#70e4ff', pattern: 'confetti' },
  { id: 'arcadeMatrix',  name: 'Arcade Retrowave',  starter: false, hint: 'Supera Piso 5 Torre',        top: '#3b126b', bottom: '#120829', bezel: '#ff2e93', pattern: 'grid' },
  { id: 'goldenPharaoh', name: 'Reliquia Dorada',   starter: false, hint: 'Gana la Copa Torneo',        top: '#f2c138', bottom: '#8c570d', bezel: '#26d6c9', pattern: 'diamonds' },
  { id: 'crystalAurora', name: 'Aurora Boreal',     starter: false, hint: 'Alcanza fase Campeón',       top: '#1fa6b8', bottom: '#4d2694', bezel: '#94ffdb', pattern: 'aurora' },
  { id: 'phantomEclipse',name: 'Eclipse Sombrío',   starter: false, hint: 'Desbloquea 1 Fusión',        top: '#241442', bottom: '#0c081a', bezel: '#e0367a', pattern: 'eclipse' },
  { id: 'royalPrism',    name: 'Prisma Legendario', starter: false, hint: 'Alcanza fase Mega o Piso 20',top: '#ff59b8', bottom: '#385eff', bezel: '#ffe859', pattern: 'prism' }
];

export const KEYCHAIN_CHARMS = [
  { id: 'none',       name: 'Sin Colgante',     emoji: '○',  starter: true,  hint: 'Inicial' },
  { id: 'pixelStar',  name: 'Estrella Pixel',   emoji: '⭐', starter: true,  hint: 'Inicial' },
  { id: 'miniEgg',    name: 'Mini Huevo',       emoji: '🥚', starter: true,  hint: 'Inicial' },
  { id: 'flameOrb',   name: 'Orbe Llama',       emoji: '🔥', starter: false, hint: 'Gana 3 combates' },
  { id: 'lightning',  name: 'Rayo Dorado',      emoji: '⚡', starter: false, hint: 'Supera Piso 5 Torre' },
  { id: 'royalCrown', name: 'Corona Real',      emoji: '👑', starter: false, hint: 'Gana la Copa o Piso 15' },
  { id: 'lunarGem',   name: 'Gema Lunar',       emoji: '🌙', starter: false, hint: 'Completa 2 Paseos' },
  { id: 'prismHeart', name: 'Corazón Prisma',   emoji: '💖', starter: false, hint: 'Vínculo Nv.4+' }
];

// 50 Collectible LCD Printed Paper Inserts (5 Starter + 45 Unlockables!)
const PAPER_STYLES = ['swirl', 'stars', 'grid', 'waves', 'sakura', 'clouds', 'diamonds', 'stripes', 'hex', 'burst'];
const PAPER_NAMES = [
  'Onda Clásica 97', 'Cielo Estrellado', 'Cuadrícula Retro', 'Olas del Pacífico', 'Brisa Sakura',
  'Nubes Pastel', 'Rombos Pop', 'Rayas Arcade', 'Panal Cyber', 'Destello Solar',
  'Bosque Esmeralda', 'Atardecer Vapor', 'Galaxia Violeta', 'Menta Fresca', 'Fuego Volcánico',
  'Hielo Ártico', 'Jardín Zen', 'Neón Tokio', 'Oro Imperial', 'Noche Espectral',
  'Pradera Alegre', 'Corales Marinos', 'Cristal Cuarzo', 'Tormenta Volt', 'Arena Dorada',
  'Lluvia Estelar', 'Confeti Fiesta', 'Burbujas Soda', 'Laberinto 8-Bit', 'Hoja de Otoño',
  'Ciber Matriz', 'Prisma Arcoíris', 'Luna Creciente', 'Magma Profundo', 'Bruma Mística',
  'Pixel Corazones', 'Rayos Láser', 'Nieve Invernal', 'Selva Tropical', 'Templo Antiguo',
  'Cometa Halley', 'Espejo Diamante', 'Eclipse Total', 'Faro Costero', 'Cima Nevada',
  'Pulso Cuántico', 'Corona Celestial', 'Vórtice Infinito', 'Leyenda Dorada', 'Universo Retro'
];
const PAPER_PALETTES = [
  ['#e8f59d', '#7cc9b8'], ['#1d2659', '#5a4bb5'], ['#d4f0c2', '#82c48c'], ['#78d2f7', '#3585d6'], ['#ffd1e8', '#f28bb8'],
  ['#bce6ff', '#ffffff'], ['#ffe89e', '#f5a65b'], ['#f7b7d8', '#99b8ff'], ['#15283d', '#2ef0b0'], ['#fff2a6', '#ff8c42']
];
export const LCD_PAPERS = PAPER_NAMES.map((name, i) => ({
  id: i + 1,
  name,
  style: PAPER_STYLES[i % PAPER_STYLES.length],
  c1: PAPER_PALETTES[i % PAPER_PALETTES.length][0],
  c2: PAPER_PALETTES[i % PAPER_PALETTES.length][1],
  starter: i < 5,
  reqFloors: i < 5 ? 0 : Math.floor((i - 4) * 1.2),
  hint: i < 5 ? 'Inicial' : `Juega, combate o sube pisos (Meta #${i + 1})`
}));

// MARK: - Battle Tower RPG Elements, Type Chart & +35 Learnable Skills
export const MOVE_ELEMENTS = {
  normal: { id: 'normal', label: 'NORM',  color: '#8f8f8f' },
  pyro:   { id: 'pyro',   label: 'FUEGO', color: '#ff612b' },
  aqua:   { id: 'aqua',   label: 'AGUA',  color: '#29a8ff' },
  flora:  { id: 'flora',  label: 'FLORA', color: '#3ec958' },
  umbra:  { id: 'umbra',  label: 'UMBRA', color: '#9955f2' },
  volt:   { id: 'volt',   label: 'RAYO',  color: '#ffd426' },
  terra:  { id: 'terra',  label: 'CRIST', color: '#40d6bd' }
};

function singleEffectiveness(elem, defRace) {
  if (elem === 'normal') return defRace === 'terra' ? 0.5 : 1.0;
  if (elem === 'pyro') {
    if (defRace === 'flora' || defRace === 'terra') return 2.0;
    if (defRace === 'aqua' || defRace === 'pyro') return 0.5;
  } else if (elem === 'aqua') {
    if (defRace === 'pyro' || defRace === 'terra') return 2.0;
    if (defRace === 'flora' || defRace === 'aqua') return 0.5;
  } else if (elem === 'flora') {
    if (defRace === 'aqua' || defRace === 'terra') return 2.0;
    if (defRace === 'pyro' || defRace === 'flora') return 0.5;
  } else if (elem === 'volt') {
    if (defRace === 'aqua' || defRace === 'umbra') return 2.0;
    if (defRace === 'terra' || defRace === 'flora' || defRace === 'volt') return 0.5;
  } else if (elem === 'terra') {
    if (defRace === 'volt' || defRace === 'pyro') return 2.0;
    if (defRace === 'aqua' || defRace === 'flora') return 0.5;
  } else if (elem === 'umbra') {
    if (defRace === 'umbra' || defRace === 'flora') return 2.0;
    if (defRace === 'volt' || defRace === 'terra') return 0.5;
  }
  return 1.0;
}

export function typeEffectiveness(elem, primaryRace, secondaryRace = null) {
  const m1 = singleEffectiveness(elem, primaryRace);
  return secondaryRace ? m1 * singleEffectiveness(elem, secondaryRace) : m1;
}

export const TOWER_MOVES = [
  { id: 'tackle',      name: 'PLACAJE',     element: 'normal', power: 42,  maxPP: 25, effect: 'none',         desc: 'Golpe físico fiable.' },
  { id: 'quick',       name: 'ATQ.RÁPIDO',  element: 'normal', power: 48,  maxPP: 20, effect: 'priority',     desc: 'Siempre golpea primero.' },
  { id: 'hyperfang',   name: 'HIPERCOLM.',  element: 'normal', power: 82,  maxPP: 12, effect: 'highCrit',     desc: 'Mordida feroz con alto crítico.' },
  { id: 'warDance',    name: 'DANZA FURIA', element: 'normal', power: 0,   maxPP: 10, effect: 'boostAtk',     desc: 'Sube tu ATK +25% en combate.' },
  { id: 'ironGuard',   name: 'GUARDIA',     element: 'normal', power: 0,   maxPP: 12, effect: 'boostDefHeal', desc: 'Bloquea, sube DEF y cura 22% PS.' },
  { id: 'recover',     name: 'RECUPERAR',   element: 'normal', power: 0,   maxPP: 8,  effect: 'healSelf',     desc: 'Recupera 48% de tus PS.' },
  { id: 'lullaby',     name: 'CANTO DULCE', element: 'normal', power: 0,   maxPP: 12, effect: 'sleep',        desc: 'Nana hipnótica que duerme al rival.' },

  { id: 'ember',       name: 'ASCUAS',      element: 'pyro',   power: 50,  maxPP: 20, effect: 'burn',         desc: 'Chispas que pueden quemar.' },
  { id: 'flameFang',   name: 'COLM.FUEGO',  element: 'pyro',   power: 72,  maxPP: 15, effect: 'burn',         desc: 'Colmillo ardiente (cobertura).' },
  { id: 'flamethrow',  name: 'LANZALLAM.',  element: 'pyro',   power: 94,  maxPP: 12, effect: 'burn',         desc: 'Ráfaga intensa de fuego.' },
  { id: 'supernova',   name: 'SUPERNOVA',   element: 'pyro',   power: 132, maxPP: 6,  effect: 'burn',         desc: 'Explosión solar devastadora.' },

  { id: 'waterGun',    name: 'CHORRO',      element: 'aqua',   power: 50,  maxPP: 20, effect: 'none',         desc: 'Disparo de agua a presión.' },
  { id: 'toxicMist',   name: 'NIEBLA TOX.', element: 'aqua',   power: 66,  maxPP: 15, effect: 'poison',       desc: 'Bruma tóxica que envenena.' },
  { id: 'aquaJet',     name: 'ACUA JET',    element: 'aqua',   power: 68,  maxPP: 16, effect: 'priority',     desc: 'Embestida marina prioritaria.' },
  { id: 'hydroPump',   name: 'HIDROBOMBA',  element: 'aqua',   power: 96,  maxPP: 12, effect: 'lowerDef',     desc: 'Cañón abisal que rompe DEF.' },
  { id: 'tsunami',     name: 'TSUNAMI X',   element: 'aqua',   power: 132, maxPP: 6,  effect: 'lowerDef',     desc: 'Marejada orbital arrolladora.' },

  { id: 'vineWhip',    name: 'LÁTIGO HOJA', element: 'flora',  power: 50,  maxPP: 20, effect: 'none',         desc: 'Azote ágil de lianas.' },
  { id: 'sleepPowder', name: 'SOMNÍFERO',   element: 'flora',  power: 0,   maxPP: 12, effect: 'sleep',        desc: 'Polen mágico que duerme al rival.' },
  { id: 'toxicSpore',  name: 'ESPORA TOX.', element: 'flora',  power: 68,  maxPP: 15, effect: 'poison',       desc: 'Esporas venenosas persistentes.' },
  { id: 'gigaDrain',   name: 'GIGADRENAD',  element: 'flora',  power: 76,  maxPP: 14, effect: 'drain',        desc: 'Absorbe el 45% del daño como PS.' },
  { id: 'leafBlade',   name: 'HOJA AGUDA',  element: 'flora',  power: 94,  maxPP: 12, effect: 'highCrit',     desc: 'Corte esmeralda muy crítico.' },
  { id: 'gaiaStorm',   name: 'TORM.GAIA',   element: 'flora',  power: 130, maxPP: 6,  effect: 'drain',        desc: 'Tempestad botánica absorbente.' },

  { id: 'spark',       name: 'CHISPAZO',    element: 'volt',   power: 50,  maxPP: 20, effect: 'paralyze',     desc: 'Descarga que puede paralizar.' },
  { id: 'voltFang',    name: 'COLM.RAYO',   element: 'volt',   power: 72,  maxPP: 15, effect: 'paralyze',     desc: 'Mordisco eléctrico (cobertura).' },
  { id: 'thunderBolt', name: 'RAYO PLASMA', element: 'volt',   power: 94,  maxPP: 12, effect: 'paralyze',     desc: 'Rayo de alto voltaje.' },
  { id: 'voltJudge',   name: 'JUICIO RAYO', element: 'volt',   power: 132, maxPP: 6,  effect: 'paralyze',     desc: 'Tormenta eléctrica definitiva.' },

  { id: 'rockThrow',   name: 'LANZAROCA',   element: 'terra',  power: 52,  maxPP: 20, effect: 'none',         desc: 'Impacto de cristal sólido.' },
  { id: 'prismEdge',   name: 'FILO PRISMA', element: 'terra',  power: 78,  maxPP: 14, effect: 'lowerDef',     desc: 'Astillas que agrietan DEF.' },
  { id: 'quakeCore',   name: 'TERREMOTO',   element: 'terra',  power: 98,  maxPP: 10, effect: 'lowerDef',     desc: 'Temblor sísmico colosal.' },
  { id: 'titanPrism',  name: 'PRISMA REY',  element: 'terra',  power: 134, maxPP: 6,  effect: 'highCrit',     desc: 'Haz prismático pulverizador.' },

  { id: 'bite',        name: 'MORDISCO',    element: 'umbra',  power: 50,  maxPP: 20, effect: 'highCrit',     desc: 'Ataque sombrío mordaz.' },
  { id: 'hypnosis',    name: 'HIPNOSIS',    element: 'umbra',  power: 0,   maxPP: 12, effect: 'sleep',        desc: 'Mirada oscura que duerme al rival.' },
  { id: 'venomFang',   name: 'COLM.VENEN.', element: 'umbra',  power: 74,  maxPP: 15, effect: 'poison',       desc: 'Colmillo ponzoñoso que envenena.' },
  { id: 'shadowClaw',  name: 'GARRA UMBRA', element: 'umbra',  power: 78,  maxPP: 15, effect: 'highCrit',     desc: 'Zarpazo nocturno de alto crítico.' },
  { id: 'nightSlash',  name: 'CORTE ABISAL',element: 'umbra',  power: 96,  maxPP: 12, effect: 'lowerDef',     desc: 'Tajo dimensional sombrío.' },
  { id: 'eclipse',     name: 'ECLIPSE X',   element: 'umbra',  power: 134, maxPP: 6,  effect: 'highCrit',     desc: 'Oscuridad total imparable.' }
];
export const TOWER_MOVE_MAP = Object.fromEntries(TOWER_MOVES.map(m => [m.id, m]));

export function getTowerMove(id) {
  return TOWER_MOVE_MAP[id] || TOWER_MOVES[0];
}

export function starterMovesForRace(race) {
  const elemStarter = { pyro: 'ember', aqua: 'waterGun', flora: 'vineWhip', volt: 'spark', terra: 'rockThrow', umbra: 'bite' }[race] || 'ember';
  return ['tackle', elemStarter, 'ironGuard'].map(id => {
    const m = getTowerMove(id);
    return { moveId: m.id, currentPP: m.maxPP, maxPP: m.maxPP };
  });
}

const LEARNSET_TABLES = {
  pyro:  { 3: 'quick', 6: 'flameFang', 10: 'warDance', 15: 'flamethrow', 22: 'venomFang', 32: 'prismEdge', 45: 'supernova', 70: 'quakeCore', 100: 'recover' },
  aqua:  { 3: 'aquaJet', 6: 'toxicMist', 10: 'recover', 15: 'hydroPump', 22: 'lullaby', 32: 'gigaDrain', 45: 'tsunami', 70: 'nightSlash', 100: 'titanPrism' },
  flora: { 3: 'sleepPowder', 6: 'toxicSpore', 10: 'gigaDrain', 15: 'leafBlade', 22: 'recover', 32: 'aquaJet', 45: 'gaiaStorm', 70: 'quakeCore', 100: 'supernova' },
  volt:  { 3: 'quick', 6: 'voltFang', 10: 'warDance', 15: 'thunderBolt', 22: 'aquaJet', 32: 'flameFang', 45: 'voltJudge', 70: 'nightSlash', 100: 'recover' },
  terra: { 3: 'warDance', 6: 'prismEdge', 10: 'flameFang', 15: 'quakeCore', 22: 'recover', 32: 'toxicSpore', 45: 'titanPrism', 70: 'supernova', 100: 'gaiaStorm' },
  umbra: { 3: 'hypnosis', 6: 'venomFang', 10: 'shadowClaw', 15: 'nightSlash', 22: 'warDance', 32: 'gigaDrain', 45: 'eclipse', 70: 'flamethrow', 100: 'recover' }
};

export function learnableMoveAtLevel(race, level) {
  const id = LEARNSET_TABLES[race]?.[level];
  return id ? getTowerMove(id) : null;
}

export function rpgScoreForMove(move, race, secondaryRace = null) {
  const isSTAB = move.element === race || (secondaryRace && move.element === secondaryRace);
  if (move.power === 0) {
    const map = { healSelf: 95, sleep: 90, boostAtk: 88, boostDefHeal: 80 };
    return { score: map[move.effect] ?? 60, hasSTAB: move.effect === 'sleep' && isSTAB };
  }
  const effBonus = { priority: 14, drain: 16, paralyze: 13, poison: 14, sleep: 16, burn: 12, highCrit: 11, lowerDef: 11 }[move.effect] || 0;
  const ppBonus = Math.min(8, move.maxPP * 0.35);
  return { score: move.power * (isSTAB ? 1.25 : 1.0) + effBonus + ppBonus, hasSTAB: isSTAB };
}

export function evaluateMoveReplacement(newMove, currentMoves, race, secondaryRace = null) {
  const newEval = rpgScoreForMove(newMove, race, secondaryRace);
  const currentScores = currentMoves.map(eq => rpgScoreForMove(getTowerMove(eq.moveId), race, secondaryRace).score);
  const slotRatings = currentScores.map(s => Math.round(s));
  const newRating = Math.round(newEval.score);

  if (!currentMoves.length) {
    return { verdict: 'better', badgeText: '▲ MEJOR', reasonText: 'Añadir al repertorio', recommendedSlotIndex: 0, newMoveRating: newRating, slotRatings, newMoveHasSTAB: newEval.hasSTAB };
  }

  // Same element upgrade check
  const sameElem = currentMoves.map((eq, i) => ({ i, m: getTowerMove(eq.moveId) })).filter(x => newMove.power > 0 && x.m.power > 0 && x.m.element === newMove.element);
  if (sameElem.length) {
    sameElem.sort((a, b) => currentScores[a.i] - currentScores[b.i]);
    const w = sameElem[0];
    if (newEval.score > currentScores[w.i] + 2) {
      const pct = Math.max(5, Math.round(((newEval.score - currentScores[w.i]) / Math.max(1, currentScores[w.i])) * 100));
      return { verdict: 'better', badgeText: `▲ MEJOR (+${pct}%)`, reasonText: `Mejora directa de ${w.m.name}`, recommendedSlotIndex: w.i, newMoveRating: newRating, slotRatings, newMoveHasSTAB: newEval.hasSTAB };
    }
  }

  let bestReplaceIdx = 0;
  let lowestAdj = Infinity;
  const stabCount = currentMoves.filter(eq => { const m = getTowerMove(eq.moveId); return m.power > 0 && (m.element === race || (secondaryRace && m.element === secondaryRace)); }).length;
  const supportCount = currentMoves.filter(eq => getTowerMove(eq.moveId).power === 0).length;

  currentMoves.forEach((eq, idx) => {
    const cm = getTowerMove(eq.moveId);
    let adj = currentScores[idx];
    const isCurSTAB = cm.power > 0 && (cm.element === race || (secondaryRace && cm.element === secondaryRace));
    if (isCurSTAB && stabCount === 1 && !newEval.hasSTAB) adj += 25;
    if (newMove.power === 0 && cm.power === 0) adj -= 18;
    else if (newMove.power > 0 && cm.power === 0 && supportCount === 1) adj += 10;
    if (adj < lowestAdj) { lowestAdj = adj; bestReplaceIdx = idx; }
  });

  const targetScore = currentScores[bestReplaceIdx];
  const targetName = getTowerMove(currentMoves[bestReplaceIdx].moveId).name;
  const diff = newEval.score - targetScore;
  const hasElem = currentMoves.some(eq => { const m = getTowerMove(eq.moveId); return m.power > 0 && m.element === newMove.element; });
  const isNewCov = newMove.power > 0 && newMove.element !== 'normal' && !hasElem;

  if (diff >= 8) {
    const pct = Math.max(5, Math.round((diff / Math.max(1, targetScore)) * 100));
    return { verdict: 'better', badgeText: `▲ MEJOR (+${pct}%)`, reasonText: `Cambiar por ${targetName}`, recommendedSlotIndex: bestReplaceIdx, newMoveRating: newRating, slotRatings, newMoveHasSTAB: newEval.hasSTAB };
  }
  if (diff >= -6 || (isNewCov && diff >= -14)) {
    return { verdict: 'tactical', badgeText: isNewCov ? '≈ COBERTURA' : '≈ SIMILAR', reasonText: `Opcional por ${targetName}`, recommendedSlotIndex: bestReplaceIdx, newMoveRating: newRating, slotRatings, newMoveHasSTAB: newEval.hasSTAB };
  }
  return { verdict: 'weaker', badgeText: '▼ INFERIOR', reasonText: 'Recomendado: No aprender', recommendedSlotIndex: 4, newMoveRating: newRating, slotRatings, newMoveHasSTAB: newEval.hasSTAB };
}

// MARK: - Pet State Factory & Helpers (1:1 Compatible with macOS SaveFile!)
export function createNewEgg(raceId, generation = 1, bits = 120) {
  const now = new Date().toISOString();
  return {
    id: (crypto.randomUUID ? crypto.randomUUID() : String(Date.now() + Math.random())),
    customName: '',
    race: raceId,
    secondaryFusionRace: null,
    fusionId: null,
    stage: 'egg',
    branch: 'mystic',
    generation,
    eggHatchProgress: 0,
    level: 1,
    exp: 0,
    skillPoints: 1,
    skills: {},
    hunger: 88,
    happiness: 88,
    energy: 100,
    discipline: 55,
    weight: 10,
    poopCount: 0,
    secondsUntilNextPoop: 960,
    recentSweetCount: 0,
    isSick: false,
    isSleeping: false,
    wantsAttention: false,
    careMistakes: 0,
    miniGamesPlayed: 0,
    proteinEaten: 0,
    mysticFruitEaten: 0,
    walksCompleted: 0,
    activeWalk: null,
    accessory: 'none',
    bondXP: 0,
    memories: [],
    lastChronoCoreDay: null,
    bonusHP: 0, bonusATK: 0, bonusDEF: 0, bonusSPD: 0,
    wins: 0, losses: 0, cupTrophies: 0,
    towerBestFloor: 0, towerTotalFloorsCleared: 0,
    towerLevel: 1, towerExp: 0,
    towerMoves: starterMovesForRace(raceId),
    bits,
    ageMinutes: 0,
    bornAt: now,
    lastUpdatedAt: now
  };
}

export function petSpeciesName(pet, stageOverride = null, branchOverride = null, fusionOverride = undefined) {
  const fId = fusionOverride === undefined ? pet.fusionId : fusionOverride;
  if (fId && FUSION_MAP[fId]) return FUSION_MAP[fId].name;
  const r = RACE_MAP[pet.race] || RACES[0];
  const st = stageOverride || pet.stage;
  const br = branchOverride || pet.branch;
  if (st === 'egg') return r.species.egg;
  if (st === 'baby') return r.species.baby;
  if (st === 'rookie') return r.species.rookie;
  if (st === 'champion') return r.species.champion[br] || r.species.champion.warrior;
  return r.species.mega[br] || r.species.mega.warrior;
}

export function petDisplayName(pet) {
  return (pet.customName && pet.customName.trim()) ? pet.customName.trim() : petSpeciesName(pet);
}

export function petProjectedBranch(pet) {
  if (pet.careMistakes >= 3 || pet.discipline < 32 || pet.recentSweetCount >= 4) return 'wild';
  const wScore = pet.wins * 3 + pet.proteinEaten * 2 + (pet.discipline >= 65 ? 3 : 0) + Math.floor(pet.bonusATK / 2);
  const mScore = pet.miniGamesPlayed * 2 + pet.mysticFruitEaten * 3 + (pet.careMistakes === 0 ? 4 : 0) + (pet.happiness >= 75 ? 2 : 0);
  return wScore >= mScore ? 'warrior' : 'mystic';
}

export function petTowerStage(pet) {
  const lvl = pet.towerLevel || 1;
  if (lvl >= 45) return 'mega';
  if (lvl >= 20) return 'champion';
  if (lvl >= 7) return 'rookie';
  return 'baby';
}

export function petTowerBranch(pet) {
  return STAGE_META[pet.stage].idx >= 3 ? pet.branch : petProjectedBranch(pet);
}

export function petTowerActiveFusionId(pet) {
  return petTowerStage(pet) === 'mega' ? pet.fusionId : null;
}

export function petTowerSpeciesName(pet) {
  return petSpeciesName(pet, petTowerStage(pet), petTowerBranch(pet), petTowerActiveFusionId(pet));
}

export function petTowerExpToNext(pet) {
  const l = pet.towerLevel || 1;
  return 60 + l * 24 + Math.floor((l * l) / 12);
}

export function petTowerExpRatio(pet) {
  return Math.min(1, Math.max(0, (pet.towerExp || 0) / Math.max(1, petTowerExpToNext(pet))));
}

export function petTowerEvoProgress(pet) {
  const lp = (pet.towerLevel || 1) + petTowerExpRatio(pet);
  const ts = petTowerStage(pet);
  if (ts === 'baby') return { ratio: Math.min(1, Math.max(0, (lp - 1) / 6)), targetLabel: 'N7', hint: 'Próx. evo Torre: Novato (Nv.T 7)' };
  if (ts === 'rookie') return { ratio: Math.min(1, Math.max(0, (lp - 7) / 13)), targetLabel: 'N20', hint: 'Próx. evo Torre: Campeón (Nv.T 20)' };
  if (ts === 'champion') return { ratio: Math.min(1, Math.max(0, (lp - 20) / 25)), targetLabel: 'N45', hint: 'Próx. evo Torre: Mega (Nv.T 45)' };
  return { ratio: 1, targetLabel: 'MAX', hint: 'Forma Máxima en Torre (Nv.T 45+)' };
}

export function petTowerRankTitle(pet) {
  const b = pet.towerBestFloor || 0;
  if (b >= 1000) return `Dios ∞ (P${b})`;
  if (b >= 500) return `Mítico (P${b})`;
  if (b >= 100) return `Leyenda (P${b})`;
  if (b >= 50) return `Maestro (P${b})`;
  if (b >= 20) return `Oro (P${b})`;
  if (b >= 10) return `Plata (P${b})`;
  if (b >= 5) return `Bronce (P${b})`;
  return `Aspirante (P${b})`;
}

export function petSkillRank(pet, nodeId) {
  return (pet.skills && pet.skills[nodeId]) || 0;
}

export function petBondLevel(pet) {
  return Math.min(10, 1 + Math.floor((pet.bondXP || 0) / 100));
}

export function petExpToNext(pet) {
  return 55 + (pet.level || 1) * 35;
}

export function petTowerRPGStats(pet, useRealStage = false) {
  const w = (RACE_MAP[pet.race] || RACES[0]).base;
  const st = useRealStage ? pet.stage : petTowerStage(pet);
  const fId = useRealStage ? pet.fusionId : petTowerActiveFusionId(pet);
  const stageBonus = 0.85 + STAGE_META[st].mult * 0.14;
  const fMult = fId ? 1.24 : 1.0;
  const lvl = Math.max(1, pet.towerLevel || 1);
  return {
    hp:  Math.max(20, Math.floor((w.hp  * 0.55 + lvl * 5.2) * stageBonus * fMult) + petSkillRank(pet, 'vitality') * 8),
    atk: Math.max(8,  Math.floor((w.atk * 0.70 + lvl * 2.4) * stageBonus * fMult) + petSkillRank(pet, 'bruteForce') * 2),
    def: Math.max(6,  Math.floor((w.def * 0.70 + lvl * 2.1) * stageBonus * fMult) + petSkillRank(pet, 'ironShell') * 2),
    spd: Math.max(6,  Math.floor((w.spd * 0.70 + lvl * 2.0) * stageBonus * fMult) + petSkillRank(pet, 'swiftReflex') * 2)
  };
}

export function petGlobalStats(pet) {
  const w = (RACE_MAP[pet.race] || RACES[0]).base;
  const stM = STAGE_META[pet.stage].mult;
  const brM = STAGE_META[pet.stage].idx >= 3 ? BRANCHES[pet.branch].mult : { hp: 1, atk: 1, def: 1, spd: 1 };
  const careM = pet.careMistakes === 0 ? 1.12 : (pet.careMistakes <= 2 ? 1.05 : (pet.careMistakes <= 4 ? 1.0 : 0.96));
  const genM = 1 + ((pet.generation || 1) - 1) * 0.12;
  const fusM = pet.fusionId ? 1.28 : 1.0;
  const bondM = 1 + (petBondLevel(pet) - 1) * 0.012;
  const towM = 1 + Math.min(0.20, Math.floor((pet.towerBestFloor || 0) / 5) * 0.02);
  const totalM = careM * genM * fusM * bondM * towM;
  const l = Math.max(0, (pet.level || 1) - 1);
  return {
    hp:  Math.floor((w.hp  * stM * brM.hp  + l * 7.5) * totalM) + (pet.bonusHP || 0) + petSkillRank(pet, 'vitality') * 16,
    atk: Math.floor((w.atk * stM * brM.atk + l * 2.6) * totalM) + (pet.bonusATK || 0) + petSkillRank(pet, 'bruteForce') * 4,
    def: Math.floor((w.def * stM * brM.def + l * 2.2) * totalM) + (pet.bonusDEF || 0) + petSkillRank(pet, 'ironShell') * 4,
    spd: Math.floor((w.spd * stM * brM.spd + l * 2.0) * totalM) + (pet.bonusSPD || 0) + petSkillRank(pet, 'swiftReflex') * 3
  };
}

export function petPersonality(pet) {
  if (pet.careMistakes >= 3 || pet.discipline < 35) return { title: 'Rebelde', quote: '¡Hmph! ¡Vamos a pelear!' };
  if (pet.wins >= 5 && pet.wins >= pet.miniGamesPlayed) return { title: 'Valiente', quote: '¡Nadie podrá detenernos!' };
  if (pet.walksCompleted >= 2) return { title: 'Curioso', quote: '¿Qué habrá en la montaña?' };
  if (pet.weight >= 26 || pet.recentSweetCount >= 2) return { title: 'Glotón', quote: '¡Ramen... por favor!' };
  if (petBondLevel(pet) >= 4 || pet.happiness >= 88) return { title: 'Cariñoso', quote: '¡Me encanta estar contigo!' };
  return { title: 'Sereno', quote: 'Qué buen día para entrenar.' };
}

export function petCanEvolve(pet, paceId) {
  if (pet.stage === 'egg' || pet.stage === 'mega' || pet.fusionId) return false;
  const pace = EVOLUTION_PACES[paceId] || EVOLUTION_PACES.classicVPets;
  const r = pace.req[pet.stage];
  return r ? (pet.level >= r.lvl && pet.ageMinutes >= r.min) : false;
}

export function petNextEvoText(pet, paceId) {
  if (pet.stage === 'egg') return 'Pulsa B para incubar';
  if (pet.stage === 'mega' || pet.fusionId) return '¡Forma Máxima alcanzada!';
  const pace = EVOLUTION_PACES[paceId] || EVOLUTION_PACES.classicVPets;
  const r = pace.req[pet.stage];
  const hrs = r.min >= 60 ? `${Math.round(r.min / 60)}h` : `${r.min}m`;
  return `Nv.${r.lvl} + ${hrs} reales`;
}

export const GLOSSARY_PAGES = [
  { title: '1. Crianza y Disciplina', body: 'Alimenta, limpia cacas y apaga la luz para dormir.\nSi hace travesura (💢!), pulsa Regañar para subir Disciplina +20%.' },
  { title: '2. Evolución No Lineal', body: '3 ramas: Guerrero (combates + proteína), Místico (minijuegos + fruta + 0 descuidos) y Salvaje (3+ descuidos o dulces).' },
  { title: '3. Torre de Batalla RPG', body: '1000 pisos + modo ∞. Nivel y evolución propios (Nv.7/20/45), tabla de tipos x2/x4, 4 estados y remedios.' },
  { title: '4. Fusiones Ocultas (15)', body: 'Adopta 2 mascotas de distinta raza (Novato+) en Mis Slots y fusiónalas en Estado → Fusión para lograr doble pasiva.' },
  { title: '5. Paseos y Pomodoro', body: 'Envía a tu mascota 1h–3h a 4 biomas para ganar Bits y EXP, o estudia 25 min juntos en Pomodoro.' },
  { title: '6. Estudio y Skins', body: 'Desbloquea 11 Máscaras, 50 Cartulinas LCD, 8 Colgantes o importa tu propia imagen PNG en el Taller.' }
];
