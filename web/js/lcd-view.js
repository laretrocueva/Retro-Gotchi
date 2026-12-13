// 1:1 LCD Screen Renderer (All 30+ Screens: Home, Mini-Games, Arena, Battle Tower RPG 1000+∞)
import {
  RACES, RACE_MAP, STAGE_META, BRANCHES, FUSION_MAP, EVOLUTION_PACES, FOODS,
  SHOP_ITEMS, SHOP_ITEM_MAP, TOWER_COMBAT_ITEM_IDS, ACCESSORIES, ROOMS,
  SKILL_NODES, WALK_ZONES, WALK_DURATIONS, AI_DIFFICULTIES, SPECIAL_MASKS,
  LCD_MODE_MAP, LCD_PAPERS, MOVE_ELEMENTS, getTowerMove, typeEffectiveness,
  evaluateMoveReplacement, petSpeciesName, petDisplayName, petProjectedBranch,
  petTowerStage, petTowerBranch, petTowerActiveFusionId, petTowerSpeciesName,
  petTowerExpRatio, petTowerEvoProgress, petGlobalStats, petExpToNext,
  petSkillRank, petBondLevel, petNextEvoText, GLOSSARY_PAGES, DAILY_QUEST_KINDS
} from './models.js';
import { TAMA_ICONS, BATTLE_ACTIONS, TOWER_ROOT_OPTIONS } from './engine.js';
import { SPRITES } from './sprites-data.js';
import { drawSprite, drawPetWithAccessory, getSpritePalette, getPetPalette, getPetSpriteRows } from './sprite-renderer.js';

function esc(s) {
  return String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

export class LCDRenderer {
  constructor(engine, rootEl) {
    this.engine = engine;
    this.root = rootEl;
    this._canvasCache = null;
  }

  _skyGradient(theme) {
    if (theme.mono) return `linear-gradient(135deg, ${theme.bgTop}, ${theme.bgBottom})`;
    const p = this.engine.pet;
    if (this.engine.pets.length && p.activeWalk && this.engine.screen === 'home') {
      const z = WALK_ZONES.find(x => x.id === p.activeWalk.zone) || WALK_ZONES[0];
      return `linear-gradient(180deg, ${z.sky}, ${z.sky}cc)`;
    }
    if (this.engine.pets.length && p.isSleeping && this.engine.screen === 'home') {
      return 'linear-gradient(180deg, #0d122e, #1a2147)';
    }
    if (this.engine.screen === 'battleActive' || this.engine.screen === 'battleResult') {
      return 'linear-gradient(180deg, #291747, #142452)';
    }
    const h = new Date().getHours();
    if (h >= 6 && h < 9) return 'linear-gradient(180deg, #f08a6b, #fac78f)';
    if (h >= 9 && h < 17) return 'linear-gradient(180deg, #3d9ef0, #75ccf5)';
    if (h >= 17 && h < 20) return 'linear-gradient(180deg, #6b388a, #f27a47)';
    return 'linear-gradient(180deg, #121a3d, #242e61)';
  }

  _paperPatternStyle(theme) {
    if (!this.engine.settings.showRetroLCDPaper || !['home', 'clockMode'].includes(this.engine.screen)) return '';
    const ins = LCD_PAPERS.find(p => p.id === this.engine.settings.activePaperInsertId) || LCD_PAPERS[0];
    const op = theme.mono ? 0.14 : 0.24;
    if (ins.style === 'grid') return `background-image: linear-gradient(${ins.c2} 1px, transparent 1px), linear-gradient(90deg, ${ins.c2} 1px, transparent 1px); background-size: 14px 14px; opacity:${op};`;
    if (ins.style === 'stripes') return `background: repeating-linear-gradient(45deg, ${ins.c1}, ${ins.c1} 8px, ${ins.c2} 8px, ${ins.c2} 16px); opacity:${op};`;
    if (ins.style === 'burst') return `background: repeating-conic-gradient(${ins.c1} 0 18deg, ${ins.c2} 18deg 36deg); opacity:${op};`;
    return `background: radial-gradient(circle at 25% 25%, ${ins.c1}, transparent 55%), radial-gradient(circle at 78% 72%, ${ins.c2}, transparent 55%), repeating-linear-gradient(125deg, ${ins.c1}44 0 10px, ${ins.c2}44 10px 20px); opacity:${op};`;
  }

  render() {
    const e = this.engine;
    const theme = LCD_MODE_MAP[e.settings.lcdMode] || LCD_MODE_MAP.color;
    const hideBars = ['starterSelect', 'clockMode', 'pomodoroMode', 'battleTowerActive', 'battleTowerLearnMove', 'battleTowerFloorClear', 'battleTowerShop', 'battleTowerResetConfirm'].includes(e.screen);

    this.root.style.background = this._skyGradient(theme);
    this.root.style.setProperty('--ink', theme.inkPrimary);
    this.root.style.setProperty('--ink2', theme.inkSecondary);
    this.root.style.setProperty('--panel', theme.panelBg);
    this.root.style.setProperty('--bar', theme.barBg);
    this.root.style.setProperty('--hl-bg', theme.highlightBg);
    this.root.style.setProperty('--hl-fg', theme.highlightFg);

    const topBar = hideBars ? '' : this._renderIconBar(TAMA_ICONS.slice(0, 4), theme);
    const botBar = hideBars ? '' : this._renderIconBar(TAMA_ICONS.slice(4, 8), theme);
    const paperCSS = this._paperPatternStyle(theme);
    const banner = e.bannerText ? `<div class="lcd-banner ${hideBars ? 'top' : ''}">${esc(e.bannerText)}</div>` : '';
    const gridClass = theme.scanlines ? 'lcd-grid scanlines' : 'lcd-grid';

    const bodyHTML = this._renderViewport(theme);
    this.root.innerHTML = `
      ${paperCSS ? `<div class="lcd-paper-bg" style="${paperCSS}"></div>` : ''}
      <div class="lcd-stack">
        ${topBar}
        <div class="lcd-viewport">${bodyHTML}</div>
        ${botBar}
      </div>
      ${banner}
      <div class="${gridClass}" style="--grid-col:${theme.gridColor};--grid-step:${theme.gridStep}px"></div>
    `;

    this._bindEvents();
    this._paintCanvases(theme);
  }

  _renderIconBar(icons, theme) {
    const e = this.engine;
    return `<div class="lcd-icon-bar">${icons.map(ic => {
      const sel = e.selectedIcon === ic.id;
      const reason = e.iconAlertReason(ic.id);
      const title = reason ? `${ic.title} — ${reason}` : ic.title;
      return `<button class="lcd-icon-btn ${sel ? 'selected' : ''}" data-icon="${ic.id}" title="${esc(title)}">
        <span>${ic.emoji}</span>
        ${reason ? `<i class="lcd-alert-dot ${theme.mono ? 'mono' : ''}"></i>` : ''}
      </button>`;
    }).join('')}</div>`;
  }

  _renderViewport(theme) {
    const e = this.engine;
    switch (e.screen) {
      case 'starterSelect': return this._raceSelectHTML('★ ELIGE TU RAZA ★', false);
      case 'newEggMenu': return this._raceSelectHTML('NUEVO HUEVO', true);
      case 'rebirthSelectMenu': return this._raceSelectHTML('★ HUEVO HEREDERO ★', true);
      case 'home': return this._homeHTML(theme);
      case 'clockMode': return this._clockHTML();
      case 'pomodoroMode': return this._pomodoroHTML();
      case 'foodMenu': return this._foodMenuHTML(theme);
      case 'feedingAnimation': return `<div class="lcd-center"><canvas class="px-canvas" data-draw="feeding" width="160" height="90"></canvas></div>`;
      case 'activitiesHubMenu': return this._listMenuHTML('ACTIVIDADES', [
        ['MINIJUEGOS (3)', 'Fuerza, Esquiva, Adivina'],
        ['MODO PASEO (1h–3h)', '4 Biomas • EXP y Bits'],
        ['MODO POMODORO', 'Estudia 25 min juntos'],
        ['VISITA ENTRE SLOTS', 'Invita a tu otra mascota']
      ], 'A:Sig  B:Entrar  C:Salir');
      case 'gamesMenu': return this._listMenuHTML('MINIJUEGOS', [
        ['MEDIDOR FUERZA', 'Pulsa B en el centro (5R)'],
        ['ESQUIVA METEOROS', 'A:◄  B:Centro  C:► (18s)'],
        ['ADIVINA LADO', '¿Izq (A) o Der (C)? (5R)']
      ], 'A:Sig  B:Jugar  C:Salir');
      case 'miniGamePower': return this._miniPowerHTML(theme);
      case 'miniGameDodge': return `<div class="lcd-full"><canvas class="px-canvas" data-draw="dodge" width="220" height="156"></canvas></div>`;
      case 'miniGameGuess': return this._miniGuessHTML();
      case 'walkZoneMenu': return this._listMenuHTML('ELIGE BIOMA PASEO', WALK_ZONES.map(z => [z.title.toUpperCase(), `+${z.baseExp}XP / +${z.baseBits}B base`]), 'A:Sig  B:Elegir  C:Salir');
      case 'walkDurationMenu': return this._listMenuHTML('DURACIÓN PASEO', WALK_DURATIONS.map(d => [d.title.toUpperCase(), `Multiplicador x${d.mult.toFixed(1)}`]), 'A:Sig  B:¡Salir!  C:Atrás');
      case 'walkResult': return this._walkResultHTML();
      case 'battleMenu': return this._listMenuHTML('ARENA POR TURNOS', [
        ['🏰 TORRE DE BATALLA', `RPG 1000+∞ • Récord P${e.pet.towerBestFloor || 0}`],
        ['COMBATE VS IA', '4 Ligas • EXP y Bits'],
        ['🏆 COPA TORNEO (5R)', '5 rondas • Trofeo'],
        ['DUELO MIS SLOTS', 'Entreno vs tu otra mascota'],
        ['DUELO 2P LOCAL', 'Turnos alternos J1 y J2']
      ], 'A:Sig  B:Entrar  C:Salir', 4);
      case 'battleDifficultyMenu': return this._listMenuHTML('ELIGE LIGA VS IA', AI_DIFFICULTIES.map(d => [d.title, `+${d.exp}XP • +${d.bits}B`]), 'A:Sig  B:¡Luchar!  C:Atrás');
      case 'battleSlotSparMenu': case 'slotVisitSelectMenu': {
        const list = e.otherSlotPets;
        const t = e.screen === 'battleSlotSparMenu' ? 'DUELO MIS SLOTS' : 'INVITAR AMIGO';
        if (!list.length) return this._emptyPanelHTML(t, 'Adopta otra mascota en Estado → Mis Mascotas');
        return this._listMenuHTML(t, list.map(x => [petDisplayName(x.pet), `Nv.${x.pet.level} • ${RACE_MAP[x.pet.race].shortTag}`]), 'A:Sig  B:Elegir  C:Salir');
      }
      case 'battleP2Select': return this._p2SelectHTML();
      case 'battleActive': return this._arenaHTML(theme);
      case 'battleResult': return this._battleResultHTML();
      case 'battleTowerMenu': return this._towerMenuHTML(theme);
      case 'battleTowerResetConfirm': return this._towerResetConfirmHTML(theme);
      case 'battleTowerActive': return this._towerBattleHTML(theme);
      case 'battleTowerLearnMove': return this._towerLearnMoveHTML(theme);
      case 'battleTowerFloorClear': return this._towerFloorClearHTML(theme);
      case 'battleTowerShop': return this._towerShopHTML(theme);
      case 'statusMenu': return this._statusMenuHTML();
      case 'skillsMenu': return this._skillsMenuHTML();
      case 'petSlotsMenu': return this._petSlotsHTML();
      case 'fusionSelectMenu': return this._fusionSelectHTML();
      case 'shopCategoryMenu': return this._listMenuHTML(`TIENDA • ${e.pet.bits}B`, [
        ['Objetos Combate/Evo', 'Pociones, Remedios, Crono'],
        ['Accesorios Mascota', 'Gafas, Corona, Pañuelo, Halo'],
        ['Fondos Habitación', 'Dojo, Playa, Nave, Volcán']
      ], 'A:Sig  B:Abrir  C:Salir');
      case 'shopItemsMenu': return this._shopItemsHTML();
      case 'dailyQuestsMenu': return this._dailyQuestsHTML();
      case 'glossaryHubMenu': return this._glossaryHubHTML();
      case 'masksMenu': return this._masksMenuHTML();
      case 'glossaryPage': return this._glossaryPageHTML();
      case 'careSettingsMenu': return this._careSettingsHTML();
      case 'evolutionSequence': return `<div class="lcd-panel lcd-center"><div class="lcd-title hl">✨ ¡EVOLUCIÓN! ✨</div><canvas class="px-canvas" data-draw="evo" width="84" height="84"></canvas><div class="lcd-sub">${esc(petSpeciesName(e.pet))}</div></div>`;
      default: return this._homeHTML(theme);
    }
  }

  _raceSelectHTML(title, canExit) {
    const e = this.engine;
    const idx = e.menuCursor % RACES.length;
    const r = RACES[idx];
    return `<div class="lcd-panel">
      <div class="lcd-title hl">${esc(title)} (${idx + 1}/${RACES.length})</div>
      <div class="lcd-row-center">
        <button class="lcd-arrow" data-action="prevRace">◄</button>
        <canvas class="px-canvas" data-draw="racePreview" data-race="${r.id}" width="56" height="56"></canvas>
        <button class="lcd-arrow" data-action="btnA">►</button>
      </div>
      <div class="lcd-name">${esc(r.displayName.toUpperCase())} <span class="tag">${r.shortTag}</span></div>
      <div class="lcd-tiny">${esc(r.lore)}</div>
      <div class="lcd-tiny accent">Pasiva: ${esc(r.passiveName)}</div>
      <div class="lcd-footer">A:Sig  B:Elegir${canExit ? '  C:Salir' : ''}</div>
    </div>`;
  }

  _homeHTML(theme) {
    const e = this.engine;
    const p = e.pet;
    const expRatio = Math.min(1, p.exp / Math.max(1, petExpToNext(p)));
    const hint = e.activeSubtleHint;
    let bottomChip = '';
    if (e.selectedIcon) {
      const ic = TAMA_ICONS.find(x => x.id === e.selectedIcon);
      bottomChip = `<div class="lcd-bottom-chip solid">▸ ${esc(ic.title.toUpperCase())} (B)</div>`;
    } else if (p.activeWalk) {
      const rem = Math.max(0, (Date.parse(p.activeWalk.endsAt) - Date.now()) / 1000);
      bottomChip = `<button class="lcd-bottom-chip solid" data-action="btnB">${rem <= 0 ? '🎁 ¡Paseo listo! Pulsa B' : `🧭 Paseo ${e.formatSeconds(rem)} • B`}</button>`;
    } else if (hint) {
      bottomChip = `<button class="lcd-bottom-chip subtle ${hint.isUrgent ? 'urgent' : ''}" data-action="hintTap">
        <span>${esc(hint.message)}</span>${hint.extraCount > 0 ? `<em class="extra-cnt">+${hint.extraCount}</em>` : ''}
      </button>`;
    }

    return `<div class="lcd-home">
      <div class="lcd-hud-top">
        <span>${esc(petDisplayName(p))} Nv${p.level}</span>
        <span>${p.bits}B</span>
      </div>
      <div class="lcd-mini-bars">
        <div class="mb"><b>H</b><i><em style="width:${Math.round(p.hunger)}%;background:${theme.mono ? theme.inkPrimary : '#f59e0b'}"></em></i></div>
        <div class="mb"><b>F</b><i><em style="width:${Math.round(p.happiness)}%;background:${theme.mono ? theme.inkPrimary : '#ef4444'}"></em></i></div>
        <div class="mb"><b>E</b><i><em style="width:${Math.round(p.energy)}%;background:${theme.mono ? theme.inkPrimary : '#38bdf8'}"></em></i></div>
        <div class="mb"><b>XP</b><i><em style="width:${Math.round(expRatio * 100)}%;background:${theme.mono ? theme.inkPrimary : '#a855f7'}"></em></i></div>
      </div>
      <canvas class="px-canvas home-stage-canvas" data-draw="home" width="220" height="122"></canvas>
      ${bottomChip}
    </div>`;
  }

  _clockHTML() {
    const e = this.engine;
    return `<div class="lcd-panel lcd-center">
      <div class="lcd-tiny">${esc(e.currentDateText)}</div>
      <div class="lcd-clock-big">${esc(e.currentTimeText)}</div>
      <canvas class="px-canvas" data-draw="clockPet" width="60" height="60"></canvas>
      <div class="lcd-tiny">${esc(petDisplayName(e.pet))} • B/C: Volver</div>
    </div>`;
  }

  _pomodoroHTML() {
    const e = this.engine;
    return `<div class="lcd-panel lcd-center">
      <div class="lcd-title hl">📚 MODO POMODORO (25m)</div>
      <div class="lcd-clock-big">${esc(e.formatSeconds(e.pomodoroRemaining))}</div>
      <canvas class="px-canvas" data-draw="pomoPet" width="56" height="56"></canvas>
      <div class="lcd-tiny">+65 EXP +60 Bits al completar</div>
      <div class="lcd-footer">C: Pausar y salir</div>
    </div>`;
  }

  _foodMenuHTML(theme) {
    const e = this.engine;
    const total = FOODS.length + 1;
    const start = Math.max(0, Math.min(e.menuCursor - 1, total - 4));
    const end = Math.min(total, start + 4);
    let rows = '';
    for (let i = start; i < end; i++) {
      const sel = i === e.menuCursor;
      if (i < FOODS.length) {
        const f = FOODS[i];
        const st = e.foodStockCount(f.id);
        const price = st > 0 ? `<span class="${sel ? '' : 'ok'}">GRATIS x${st}</span>` : (f.cost === 0 ? 'FREE' : `${f.cost}B`);
        rows += `<button class="lcd-row ${sel ? 'sel' : ''}" data-cursor="${i}">
          <div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}${esc(f.name)}</span><span>${price}</span></div>
          <div class="lcd-row-sub">${esc(f.subtitle)}</div>
        </button>`;
      } else {
        rows += `<button class="lcd-row ${sel ? 'sel' : ''}" data-cursor="${i}">
          <div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}★ IR A LA TIENDA</span><span></span></div>
        </button>`;
      }
    }
    return `<div class="lcd-panel"><div class="lcd-header">COMIDA • ${e.pet.bits}B</div>${rows}<div class="lcd-footer">A:Sig  B:Elegir  C:Salir</div></div>`;
  }

  _listMenuHTML(title, items, footer, maxVis = 4) {
    const e = this.engine;
    const start = Math.max(0, Math.min(e.menuCursor - 1, Math.max(0, items.length - maxVis)));
    const end = Math.min(items.length, start + maxVis);
    let rows = '';
    for (let i = start; i < end; i++) {
      const sel = e.menuCursor === i;
      rows += `<button class="lcd-row ${sel ? 'sel' : ''}" data-cursor="${i}">
        <div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}${esc(items[i][0])}</span></div>
        ${items[i][1] ? `<div class="lcd-row-sub">  ${esc(items[i][1])}</div>` : ''}
      </button>`;
    }
    return `<div class="lcd-panel"><div class="lcd-header">${esc(title)}</div>${rows}<div class="lcd-footer">${esc(footer)}</div></div>`;
  }

  _emptyPanelHTML(title, msg) {
    return `<div class="lcd-panel"><div class="lcd-header">${esc(title)}</div><div class="lcd-center lcd-tiny">${esc(msg)}</div><div class="lcd-footer">C:Salir</div></div>`;
  }

  _miniPowerHTML(theme) {
    const e = this.engine;
    return `<div class="lcd-panel lcd-center">
      <div class="lcd-header">MEDIDOR FUERZA R${e.powerRound}/5 • ${e.powerScore}pt</div>
      <canvas class="px-canvas" data-draw="clockPet" width="48" height="48"></canvas>
      <div class="power-bar"><div class="pz-med"></div><div class="pz-perf"></div><div class="pz-cur" style="left:${Math.round(e.powerCursor * 94)}%"></div></div>
      <div class="lcd-title hl">${esc(e.powerLastResult)}</div>
      <div class="lcd-footer">Pulsa B en el centro</div>
    </div>`;
  }

  _miniGuessHTML() {
    const e = this.engine;
    return `<div class="lcd-panel lcd-center">
      <div class="lcd-header">ADIVINA LADO R${e.guessRound}/5 • ✓${e.guessWins}</div>
      <div class="lcd-row-center">
        <span class="lcd-arrow ${e.guessPetFacing === -1 ? 'hl' : ''}">◄</span>
        <canvas class="px-canvas" data-draw="guessPet" width="58" height="58"></canvas>
        <span class="lcd-arrow ${e.guessPetFacing === 1 ? 'hl' : ''}">►</span>
      </div>
      <div class="lcd-title hl">${esc(e.guessStatusText)}</div>
      <div class="lcd-footer">A:Izquierda   C:Derecha</div>
    </div>`;
  }

  _walkResultHTML() {
    const r = this.engine.lastWalkResult || { zone: 'Paseo', completed: true, expGain: 0, bitsGain: 0 };
    return `<div class="lcd-panel lcd-center">
      <div class="lcd-title hl">${r.completed ? '🧭 ¡PASEO COMPLETADO!' : 'REGRESO ANTICIPADO'}</div>
      <div class="lcd-name">${esc(r.zone)}</div>
      <div class="lcd-sub">+${r.expGain} EXP • +${r.bitsGain} Bits</div>
      <div class="lcd-footer">Pulsa B para volver</div>
    </div>`;
  }

  _p2SelectHTML() {
    const r = RACES[this.engine.p2SelectCursor % RACES.length];
    return `<div class="lcd-panel lcd-center">
      <div class="lcd-header">RIVAL JUGADOR 2</div>
      <canvas class="px-canvas" data-draw="racePreview" data-race="${r.id}" width="50" height="50"></canvas>
      <div class="lcd-name">${esc(r.displayName)} [${r.shortTag}]</div>
      <div class="lcd-tiny">J2 usa J/K o clic</div>
      <div class="lcd-footer">A:Cambiar  B:¡Pelear!  C:Atrás</div>
    </div>`;
  }

  _arenaHTML(theme) {
    const e = this.engine;
    const f1 = e.p1Fighter, f2 = e.p2Fighter;
    if (!f1 || !f2) return '';
    const active = e.turnPhase === 'player2Select' ? f2 : f1;
    let cmd = '';
    if (e.turnPhase === 'executingTurn') {
      cmd = `<div class="arena-log">${esc(e.battleLogText)}</div>`;
    } else {
      const potBtns = e.turnPhase === 'player1Select'
        ? `${e.itemCount('hpPotion') > 0 ? `<button class="mini-item-btn" data-arena-item="hpPotion">HP(${e.itemCount('hpPotion')})</button>` : ''}${e.itemCount('energyCell') > 0 ? `<button class="mini-item-btn" data-arena-item="energyCell">EN(${e.itemCount('energyCell')})</button>` : ''}`
        : '';
      cmd = `<div class="arena-cmd-top"><span>${esc(e.battleLogText)}</span><span>${potBtns}</span></div>
        <div class="arena-grid">${BATTLE_ACTIONS.map((a, i) => {
          const sel = e.battleActionCursor === i;
          const dis = a.id === 'special' && active.energy < 100;
          return `<button class="arena-btn ${sel ? 'sel' : ''} ${dis ? 'dis' : ''}" data-arena-act="${a.id}">${sel ? '▸' : ' '}${a.label}</button>`;
        }).join('')}</div>`;
    }
    return `<div class="lcd-arena">
      <div class="arena-huds">
        <div class="ahud"><b>${esc(f1.name)}</b><div class="bar"><i style="width:${Math.round(f1.hp / f1.maxHP * 100)}%"></i></div><small>${f1.hp}/${f1.maxHP} • ${Math.round(f1.energy)}%EN</small></div>
        <div class="aturn">T${e.turnNumber}</div>
        <div class="ahud right"><b>${esc(f2.name)}</b><div class="bar"><i style="width:${Math.round(f2.hp / f2.maxHP * 100)}%"></i></div><small>${f2.hp}/${f2.maxHP} • ${Math.round(f2.energy)}%EN</small></div>
      </div>
      <canvas class="px-canvas" data-draw="arena" width="220" height="68"></canvas>
      <div class="arena-box">${cmd}</div>
    </div>`;
  }

  _battleResultHTML() {
    const r = this.engine.battleResult;
    if (!r) return '';
    return `<div class="lcd-panel lcd-center">
      <div class="lcd-title hl">${r.cupChamp ? '🏆 ¡CAMPEÓN COPA!' : (r.p1Won ? '★ ¡VICTORIA! ★' : 'DERROTA')}</div>
      <div class="lcd-tiny">Vs ${esc(r.oppName)}</div>
      <div class="lcd-sub">+${r.exp} EXP • +${r.bits} Bits</div>
      ${r.leveled ? `<div class="lcd-tiny ok">▲ ¡SUBIÓ DE NIVEL!</div>` : ''}
      <div class="lcd-footer">${r.cupRound && r.cupRound < 5 ? 'B: Siguiente Ronda' : 'B: Continuar'}</div>
    </div>`;
  }

  // MARK: - BATTLE TOWER RPG SCREENS (1:1 Classic Diagonal Handheld RPG!)
  _towerMenuHTML() {
    const e = this.engine, p = e.pet;
    const chk = e.towerCheckpointFloor;
    const best = e.pets.filter(x => x.stage !== 'egg').sort((a, b) => (b.towerLevel || 1) - (a.towerLevel || 1))[0] || p;
    const evo = petTowerEvoProgress(p);
    const opts = [
      ['EMPEZAR DESDE PISO 1', 'Tabla tipos x2/x½ • Aprende skills'],
      [`CHECKPOINT PISO ${chk}`, chk > 1 ? 'Salta al último múltiplo de 10' : 'Supera Piso 10 para desbloquear'],
      ['⚔️ RETAR A MI BESTIA', `Vs ${petDisplayName(best)} (Nv.T ${best.towerLevel || 1})`],
      ['↺ EMPEZAR DE NUEVO', 'Reinicia Nv.T, habilidades y 0B']
    ];
    const start = Math.max(0, Math.min(e.menuCursor - 1, opts.length - 3));
    const end = Math.min(opts.length, start + 3);
    let rows = '';
    for (let i = start; i < end; i++) {
      const sel = e.menuCursor === i;
      rows += `<button class="lcd-row ${sel ? 'sel' : ''}" data-cursor="${i}">
        <div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}${esc(opts[i][0])}</span></div>
        <div class="lcd-row-sub">  ${esc(opts[i][1])}</div>
      </button>`;
    }
    return `<div class="lcd-panel">
      <div class="lcd-header">🏰 TORRE RPG • Nv.T ${p.towerLevel || 1}</div>
      <div class="lcd-tiny accent">Forma: ${esc(petTowerSpeciesName(p))} (${STAGE_META[petTowerStage(p)].title}) • P${p.towerBestFloor || 0}/1000+∞</div>
      <div class="lcd-tiny">${esc(evo.hint)} • 💰${p.bits}B</div>
      ${rows}
      <div class="lcd-footer">A:Sig (${e.menuCursor + 1}/4)  B:Entrar  C:Salir</div>
    </div>`;
  }

  _towerResetConfirmHTML() {
    const e = this.engine, p = e.pet;
    return `<div class="lcd-panel">
      <div class="lcd-title warn">⚠ EMPEZAR TORRE DE NUEVO</div>
      <div class="reset-box">
        <div>Se restablecerá para <b>${esc(petDisplayName(p))}</b>:</div>
        <div>• Nv.T ${p.towerLevel || 1} y Récord P${p.towerBestFloor || 0} → Nv.1 / P0</div>
        <div>• Habilidades → Solo iniciales</div>
        <div>• Dinero obtenido (${p.bits}B) → 0B</div>
        <div class="accent">(Tu mascota fuera de la Torre no cambia)</div>
      </div>
      <button class="lcd-row compact ${e.menuCursor === 0 ? 'sel' : ''}" data-cursor="0"><div class="lcd-row-top"><span>${e.menuCursor === 0 ? '▸ ' : '  '}CANCELAR (Mantener todo)</span><span>C</span></div></button>
      <button class="lcd-row compact ${e.menuCursor === 1 ? 'sel' : ''}" data-cursor="1"><div class="lcd-row-top"><span>${e.menuCursor === 1 ? '▸ ' : '  '}⚠ SÍ, RESTABLECER TODO</span><span>Nv.1 • 0B</span></div></button>
      <div class="lcd-footer">A:Elegir  B:Confirmar  C:Cancelar</div>
    </div>`;
  }

  _statusPillsHTML(f, mono) {
    const e1 = MOVE_ELEMENTS[f.race] || MOVE_ELEMENTS.normal;
    let html = `<span class="el-tag" style="color:${mono ? 'inherit' : e1.color}">[${e1.label}]</span>`;
    if (f.secondaryRace) {
      const e2 = MOVE_ELEMENTS[f.secondaryRace];
      html += `<span class="el-tag" style="color:${mono ? 'inherit' : e2.color}">[${e2.label}]</span>`;
    }
    if (f.isBurned) html += `<span class="st-pill que">QUE</span>`;
    if (f.isParalyzed) html += `<span class="st-pill par">PAR</span>`;
    if (f.isPoisoned) html += `<span class="st-pill ven">VEN</span>`;
    if (f.sleepTurns > 0) html += `<span class="st-pill dor">DOR</span>`;
    if (f.atkStage > 0) html += `<span class="st-mod">A+${f.atkStage}</span>`;
    if (f.defStage > 0) html += `<span class="st-mod">D+${f.defStage}</span>`;
    return html;
  }

  _towerBattleHTML(theme) {
    const e = this.engine, pl = e.towerPlayer, en = e.towerEnemy;
    if (!pl || !en) return '';
    const mono = theme.mono;
    const hpColor = r => mono ? theme.inkPrimary : (r > 0.5 ? '#24cc3d' : (r > 0.22 ? '#f59e0b' : '#ef4444'));
    const expPct = Math.round(petTowerExpRatio(e.pet) * 100);
    const evo = petTowerEvoProgress(e.pet);

    let bottom = '';
    if (e.towerSubMenu === 'animating') {
      bottom = `<div class="gb-box gb-msg">${esc(e.towerMessage)}</div>`;
    } else if (e.towerSubMenu === 'root') {
      const hdr = e.towerIsBeastChallenge ? '⚔️ BESTIA' : `P${e.towerFloor}${e.towerFloor > 1000 ? '∞' : (e.towerFloor % 10 === 0 ? '🍖' : (e.towerFloor % 5 === 0 ? '★' : ''))}`;
      bottom = `<div class="gb-split">
        <div class="gb-box gb-left"><b>${hdr}</b><div class="gb-sub">${esc(e.towerMessage)}</div></div>
        <div class="gb-box gb-grid2">${TOWER_ROOT_OPTIONS.map((o, i) => `
          <button class="gb-btn" data-tower-root="${o.id}">${e.towerCursor === i ? '▸' : ' '}${o.label}</button>
        `).join('')}</div>
      </div>`;
    } else if (e.towerSubMenu === 'moves') {
      bottom = `<div class="gb-box gb-grid2 moves">${pl.towerMoves.map((eq, i) => {
        const mv = getTowerMove(eq.moveId);
        const eff = mv.power > 0 ? typeEffectiveness(mv.element, en.race, en.secondaryRace) : 1;
        const effTxt = eff >= 3.5 ? 'x4' : (eff >= 1.5 ? 'x2' : (eff <= 0.3 ? 'x¼' : (eff <= 0.6 ? 'x½' : '')));
        const effCls = eff >= 1.5 ? 'good' : 'bad';
        const el = MOVE_ELEMENTS[mv.element];
        return `<button class="gb-mv ${eq.currentPP <= 0 ? 'dis' : ''}" data-tower-move="${i}">
          <div class="mv-top"><span>${e.towerCursor === i ? '▸' : ' '}${esc(mv.name)}</span>${effTxt ? `<b class="${effCls}">${effTxt}</b>` : ''}</div>
          <div class="mv-bot"><span style="color:${mono ? 'inherit' : el.color}">${el.label}</span><span>PP ${eq.currentPP}/${eq.maxPP}</span></div>
        </button>`;
      }).join('')}</div>`;
    } else if (e.towerSubMenu === 'items') {
      bottom = `<div class="gb-box gb-grid2 items">${TOWER_COMBAT_ITEM_IDS.map((id, i) => {
        const it = SHOP_ITEM_MAP[id];
        const qty = e.itemCount(id);
        const need = (id === 'antiParalyze' && pl.isParalyzed) || (id === 'burnHeal' && pl.isBurned) || (id === 'antidote' && pl.isPoisoned) || (id === 'awakening' && pl.sleepTurns > 0);
        return `<button class="gb-btn sm ${qty === 0 ? 'dis' : ''} ${need ? 'need' : ''}" data-tower-item="${id}">${e.towerCursor === i ? '▸' : (need ? '!' : ' ')}${it.short} x${qty}</button>`;
      }).join('')}</div>`;
    } else if (e.towerSubMenu === 'switchPet') {
      const avail = e.availableTowerSwitchSlots;
      bottom = `<div class="gb-box gb-list">${avail.slice(0, 3).map((s, i) => `
        <button class="gb-btn" data-tower-switch="${s.index}"><span>${e.towerCursor === i ? '▸' : ' '} ${esc(petDisplayName(s.pet))} N${s.pet.towerLevel || 1}</span><span>${s.hp}/${s.maxHP}PS</span></button>
      `).join('')}</div>`;
    }

    return `<div class="tower-screen ${mono ? 'mono' : ''}">
      <div class="tower-field">
        <div class="plate enemy">
          <div class="pl-top"><b>${esc(en.name.toUpperCase())}</b><span>:N${en.level}</span></div>
          <div class="pl-tags">${this._statusPillsHTML(en, mono)}</div>
          <div class="pl-hp"><b>PS:</b><div class="hp-track"><i style="width:${Math.round(en.hp / en.maxHP * 100)}%;background:${hpColor(en.hp / en.maxHP)}"></i></div></div>
          <div class="l-bracket left"><span></span>▸</div>
        </div>
        <canvas class="px-canvas tower-canvas" data-draw="tower" width="220" height="126"></canvas>
        <div class="plate player">
          <div class="pl-top"><b>${esc(pl.name.toUpperCase())}</b><span>:N${pl.level}</span></div>
          <div class="pl-hp"><b>PS:</b><div class="hp-track"><i style="width:${Math.round(pl.hp / pl.maxHP * 100)}%;background:${hpColor(pl.hp / pl.maxHP)}"></i></div></div>
          <div class="pl-mid"><span>${this._statusPillsHTML(pl, mono)}</span><b>${pl.hp}/${pl.maxHP}</b></div>
          <div class="slim-row"><b>XP</b><div class="slim-track"><i style="width:${expPct}%;background:${mono ? theme.inkPrimary : '#249ef5'}"></i></div></div>
          <div class="slim-row"><b>EV</b><div class="slim-track"><i style="width:${Math.round(evo.ratio * 100)}%;background:${mono ? theme.inkPrimary : '#eb9e1a'}"></i></div><em>${evo.targetLabel}</em></div>
          <div class="l-bracket right">◂<span></span></div>
        </div>
      </div>
      <div class="tower-bottom">${bottom}</div>
    </div>`;
  }

  _towerLearnMoveHTML(theme) {
    const e = this.engine, p = e.pet;
    const nm = e.pendingLearnMove || getTowerMove('tackle');
    const cur = p.towerMoves || [];
    const adv = evaluateMoveReplacement(nm, cur, p.race, petTowerActiveFusionId(p) ? p.secondaryFusionRace : null);
    const vCls = adv.verdict === 'better' ? 'ok' : (adv.verdict === 'tactical' ? 'hl' : 'warn');

    return `<div class="lcd-panel">
      <div class="lcd-row-top"><span class="lcd-title">✨ NUEVA HABILIDAD</span><span class="verdict-badge ${vCls}">${esc(adv.badgeText)}</span></div>
      <div class="lcd-row-top">
        <span class="hl">★ ${esc(nm.name)} [${MOVE_ELEMENTS[nm.element].label}] ${adv.newMoveHasSTAB ? '<em>STAB</em>' : ''}</span>
        <span>${nm.power > 0 ? `P:${nm.power}` : 'APOYO'} V:${adv.newMoveRating}</span>
      </div>
      <div class="lcd-tiny ${vCls}">💡 ${esc(adv.reasonText)} • ${esc(nm.desc)}</div>
      ${cur.slice(0, 4).map((eq, i) => {
        const mv = getTowerMove(eq.moveId);
        const sel = e.menuCursor === i, rec = adv.recommendedSlotIndex === i;
        return `<button class="lcd-row compact ${sel ? 'sel' : ''} ${rec ? 'rec' : ''}" data-learn-idx="${i}">
          <div class="lcd-row-top"><span>${sel ? '▸' : ' '} ${esc(mv.name)} [${MOVE_ELEMENTS[mv.element].label}]</span><span>${rec ? '<b class="ok">★REC.</b> ' : ''}${mv.power > 0 ? `P:${mv.power}` : 'AP'} V:${adv.slotRatings[i]}</span></div>
        </button>`;
      }).join('')}
      <button class="lcd-row compact ${e.menuCursor === 4 ? 'sel' : ''} ${adv.recommendedSlotIndex === 4 ? 'rec' : ''}" data-learn-idx="4">
        <div class="lcd-row-top"><span>${e.menuCursor === 4 ? '▸' : ' '} NO APRENDER (Mantener 4)</span><span>${adv.recommendedSlotIndex === 4 ? '<b class="warn">★REC.</b>' : ''}</span></div>
      </button>
      <div class="lcd-footer">A:Sig  B:Confirmar  C:Omitir</div>
    </div>`;
  }

  _towerFloorClearHTML() {
    const e = this.engine;
    const is1000 = e.towerFloor === 1000, isFood = e.towerFloor % 10 === 0;
    const head = is1000 ? '👑 ¡PISO 1000 • MODO ∞! 👑' : (isFood ? `🍖 ¡JEFE P${e.towerFloor} VENCIDO! 🏆` : `★ PISO ${e.towerFloor} SUPERADO ★`);
    const nextFood = (Math.floor(e.towerFloor / 10) + 1) * 10;
    const opts = [
      [`SUBIR AL PISO ${e.towerFloor + 1}${e.towerFloor >= 1000 ? ' ∞' : ''}`, `Comida P${nextFood}`],
      [`🧪 POCIÓN HP (${e.towerPostBattlePrice('hpPotion')}B)`, `Tienes x${e.itemCount('hpPotion')}`],
      ['🛒 TIENDA REMEDIOS', 'PP/PAR/QUE/VEN/DOR'],
      ['COBRAR Y SALIR', `Nv.T ${e.pet.towerLevel || 1}`]
    ];
    return `<div class="lcd-panel">
      <div class="lcd-title hl">${head}</div>
      <div class="lcd-tiny accent pre-line">${esc(e.towerLastFloorSummary)}</div>
      <div class="lcd-row-top"><span class="lcd-tiny ok">${esc(e.towerLastHealNote)}</span><span class="lcd-tiny hl">💰${e.pet.bits}B</span></div>
      ${opts.map((o, i) => `<button class="lcd-row compact ${e.menuCursor === i ? 'sel' : ''}" data-cursor="${i}">
        <div class="lcd-row-top"><span>${e.menuCursor === i ? '▸ ' : '  '}${esc(o[0])}</span><span>${esc(o[1])}</span></div>
      </button>`).join('')}
      <div class="lcd-footer">A:Sig  B:Elegir  C:Salir</div>
    </div>`;
  }

  _towerShopHTML() {
    const e = this.engine;
    const total = TOWER_COMBAT_ITEM_IDS.length + 1;
    const start = Math.max(0, Math.min(e.menuCursor - 2, total - 5));
    const end = Math.min(total, start + 5);
    let rows = '';
    for (let i = start; i < end; i++) {
      const sel = e.menuCursor === i;
      if (i < TOWER_COMBAT_ITEM_IDS.length) {
        const id = TOWER_COMBAT_ITEM_IDS[i];
        const it = SHOP_ITEM_MAP[id];
        rows += `<button class="lcd-row compact ${sel ? 'sel' : ''}" data-cursor="${i}">
          <div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}${esc(it.title)} (${e.towerPostBattlePrice(id)}B)</span><span>x${e.itemCount(id)}</span></div>
        </button>`;
      } else {
        rows += `<button class="lcd-row compact ${sel ? 'sel' : ''}" data-cursor="${i}">
          <div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}◀ VOLVER AL PISO ${e.towerFloor}</span><span>C</span></div>
        </button>`;
      }
    }
    return `<div class="lcd-panel">
      <div class="lcd-row-top"><span class="lcd-title hl">🛒 TIENDA TORRE</span><span class="accent">💰${e.pet.bits}B</span></div>
      <div class="lcd-tiny">Compra pociones y remedios para OBJ.</div>
      ${rows}
      <div class="lcd-footer">A:Sig  B:Comprar  C:Volver</div>
    </div>`;
  }

  // MARK: - Status, Skills, Slots, Fusion, Shop, Glossary, Settings
  _statusMenuHTML() {
    const e = this.engine, p = e.pet;
    const st = petGlobalStats(p);
    const proj = BRANCHES[petProjectedBranch(p)];
    const canRebirth = p.stage === 'mega' && p.level >= 15;
    const opts = [
      [`Árbol Habilidades (SP: ${p.skillPoints})`, 'Mejora HP, ATK, DEF, SPD'],
      [`Mis Mascotas (${e.pets.length}/4 slots)`, 'Cambiar o adoptar nuevo huevo'],
      ['🧬 Laboratorio Fusión', `${e.compatibleFusionPartners.length} pareja(s) listas`],
      [canRebirth ? '★ Renacimiento Heredero' : 'Renombrar Mascota', canRebirth ? '+12% stats perm.' : petNextEvoText(p, e.settings.evolutionPace)]
    ];
    return `<div class="lcd-panel">
      <div class="lcd-header">${esc(petDisplayName(p))} • ${STAGE_META[p.stage].title} Nv${p.level}</div>
      <div class="lcd-tiny">HP:${st.hp} ATK:${st.atk} DEF:${st.def} SPD:${st.spd} • Disc:${Math.round(p.discipline)}%</div>
      <div class="lcd-tiny accent">Rama: ${proj.symbol}${proj.title} • ❤️Vínculo ${petBondLevel(p)}/10</div>
      ${opts.map((o, i) => `<button class="lcd-row compact ${e.menuCursor === i ? 'sel' : ''}" data-cursor="${i}">
        <div class="lcd-row-top"><span>${e.menuCursor === i ? '▸ ' : '  '}${esc(o[0])}</span></div>
      </button>`).join('')}
      <div class="lcd-footer">A:Sig  B:Abrir  C:Salir</div>
    </div>`;
  }

  _skillsMenuHTML() {
    const e = this.engine, p = e.pet;
    const start = Math.max(0, Math.min(e.menuCursor - 1, SKILL_NODES.length - 4));
    const end = Math.min(SKILL_NODES.length, start + 4);
    let rows = '';
    for (let i = start; i < end; i++) {
      const n = SKILL_NODES[i], r = petSkillRank(p, n.id), sel = e.menuCursor === i;
      rows += `<button class="lcd-row ${sel ? 'sel' : ''}" data-cursor="${i}">
        <div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}${esc(n.title)}</span><span>${r}/${n.maxRank}</span></div>
        <div class="lcd-row-sub">  ${esc(n.shortEffect)}</div>
      </button>`;
    }
    return `<div class="lcd-panel"><div class="lcd-header">HABILIDADES • ${p.skillPoints} SP</div>${rows}<div class="lcd-footer">A:Sig  B:Subir  C:Atrás</div></div>`;
  }

  _petSlotsHTML() {
    const e = this.engine;
    const rows = e.pets.map((p, i) => {
      const sel = e.menuCursor === i;
      return `<button class="lcd-row compact ${sel ? 'sel' : ''}" data-cursor="${i}">
        <div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}${esc(petDisplayName(p))} (${RACE_MAP[p.race].shortTag})</span><span>Nv${p.level}${i === e.activePetIndex ? ' ★' : ''}</span></div>
      </button>`;
    }).join('');
    const addBtn = e.pets.length < 4 ? `<button class="lcd-row compact ${e.menuCursor === e.pets.length ? 'sel' : ''}" data-cursor="${e.pets.length}"><div class="lcd-row-top"><span class="hl">${e.menuCursor === e.pets.length ? '▸ ' : '  '}+ ADOPTAR NUEVO HUEVO</span></div></button>` : '';
    return `<div class="lcd-panel"><div class="lcd-header">MIS MASCOTAS (${e.pets.length}/4)</div>${rows}${addBtn}<div class="lcd-footer">A:Sig  B:Elegir  C:Salir</div></div>`;
  }

  _fusionSelectHTML() {
    const e = this.engine, list = e.compatibleFusionPartners;
    if (!list.length) return this._emptyPanelHTML('🧬 FUSIÓN OCULTA', 'Necesitas 2 mascotas de distinta raza en fase Novato+ (sin fusionar).');
    return this._listMenuHTML('🧬 ELIGE COMPAÑERO', list.map(x => {
      const rec = findFusionRecipe(e.pet.race, x.pet.race);
      return [`${petDisplayName(x.pet)} → ${rec ? rec.name : '???'}`, `${e.itemCount('fusionCrystal') > 0 ? 'GRATIS (Cristal)' : '120 Bits'}`];
    }), 'A:Sig  B:¡Fusionar!  C:Salir');
  }

  _shopItemsHTML() {
    const e = this.engine, cat = e.screenParam || 0;
    if (cat === 0) {
      const start = Math.max(0, Math.min(e.menuCursor - 1, SHOP_ITEMS.length - 4));
      const end = Math.min(SHOP_ITEMS.length, start + 4);
      let rows = '';
      for (let i = start; i < end; i++) {
        const it = SHOP_ITEMS[i], sel = e.menuCursor === i;
        rows += `<button class="lcd-row ${sel ? 'sel' : ''}" data-cursor="${i}">
          <div class="lcd-row-top"><span>${sel ? '▸' : ' '}${esc(it.title)} (x${e.itemCount(it.id)})</span><span>${it.cost}B</span></div>
          <div class="lcd-row-sub">  ${esc(it.subtitle)}</div>
        </button>`;
      }
      return `<div class="lcd-panel"><div class="lcd-header">OBJETOS (${e.menuCursor + 1}/${SHOP_ITEMS.length}) • ${e.pet.bits}B</div>${rows}<div class="lcd-footer">A:Sig  B:Comprar  C:Atrás</div></div>`;
    }
    const arr = cat === 1 ? ACCESSORIES : ROOMS;
    const start = Math.max(0, Math.min(e.menuCursor - 1, Math.max(0, arr.length - 4)));
    const end = Math.min(arr.length, start + 4);
    let rows = '';
    for (let i = start; i < end; i++) {
      const it = arr[i], sel = e.menuCursor === i;
      const owned = cat === 1 ? e.unlockedAccessories.has(it.id) : e.unlockedRooms.has(it.id);
      const eq = cat === 1 ? e.pet.accessory === it.id : e.settings.activeRoom === it.id;
      rows += `<button class="lcd-row compact ${sel ? 'sel' : ''}" data-cursor="${i}">
        <div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}${esc(it.title)}</span><span>${eq ? '★ ON' : (owned ? 'Usar' : `${it.cost}B`)}</span></div>
      </button>`;
    }
    return `<div class="lcd-panel"><div class="lcd-header">${cat === 1 ? 'ACCESORIOS' : 'FONDOS'} • ${e.pet.bits}B</div>${rows}<div class="lcd-footer">A:Sig  B:Comprar/Usar  C:Atrás</div></div>`;
  }

  _dailyQuestsHTML() {
    const e = this.engine;
    const rows = e.dailyQuests.map(q => {
      const k = DAILY_QUEST_KINDS.find(x => x.id === q.kind);
      return `<div class="lcd-row-top lcd-tiny"><span>${q.claimed ? '✅' : '⬜'} ${esc(k.title)}</span><span>${q.progress}/${k.target}</span></div>`;
    }).join('');
    return `<div class="lcd-panel"><div class="lcd-header">MISIONES • RACHA 🔥${e.dailyStreak}d</div>${rows}<div class="lcd-tiny accent">3/3: +1 SP y +1 Poción HP</div><div class="lcd-footer">B/C: Volver</div></div>`;
  }

  _glossaryHubHTML() {
    const e = this.engine;
    const done = e.dailyQuests.filter(q => q.claimed).length;
    const masks = SPECIAL_MASKS.filter(m => e.isMaskUnlocked(m)).length;
    const items = [
      ['📢 Regañar / Disciplina', e.petNeedsScolding ? '¡REGAÑAR! 💢' : `${Math.round(e.pet.discipline)}%`],
      ['Máscaras Especiales', `${masks}/11 🎨`],
      ['Misiones Diarias', `${done}/3 🔥${e.dailyStreak}`],
      ['Glosario y Trucos', '6 páginas'],
      ['Guía + Tabla Tipos/Fusiones', 'Abrir Ventana'],
      ['Tienda de Bits', `${e.pet.bits}B`],
      ['Ajustes / LCD / Carcasa', EVOLUTION_PACES[e.settings.evolutionPace].shortName],
      ['Vista Reloj Retro', e.currentTimeText.slice(0, 5)]
    ];
    return this._listMenuHTML('LIBRO Y EXTRAS', items, `A:Sig (${e.menuCursor + 1}/8)  B:Abrir  C:Salir`, 4);
  }

  _masksMenuHTML() {
    const e = this.engine;
    const total = SPECIAL_MASKS.length + 1;
    const start = Math.max(0, Math.min(e.menuCursor - 1, total - 4));
    const end = Math.min(total, start + 4);
    let rows = '';
    for (let i = start; i < end; i++) {
      const sel = e.menuCursor === i;
      if (i < SPECIAL_MASKS.length) {
        const m = SPECIAL_MASKS[i], unl = e.isMaskUnlocked(m), act = e.settings.activeSpecialMask === m.id && !e.settings.customShell.enabled;
        rows += `<button class="lcd-row compact ${sel ? 'sel' : ''}" data-cursor="${i}">
          <div class="lcd-row-top"><span>${sel ? '▸' : ' '}${unl ? '🎨' : '🔒'} ${esc(m.name)}</span><span>${act ? '★' : (unl ? 'Usar' : '')}</span></div>
        </button>`;
      } else {
        rows += `<button class="lcd-row compact ${sel ? 'sel' : ''}" data-cursor="${i}"><div class="lcd-row-top"><span>${sel ? '▸ ' : '  '}Carcasa Lisa (Sin máscara)</span></div></button>`;
      }
    }
    return `<div class="lcd-panel"><div class="lcd-header">MÁSCARAS (${e.menuCursor + 1}/${total})</div>${rows}<div class="lcd-footer">A:Sig  B:Aplicar  C:Salir</div></div>`;
  }

  _glossaryPageHTML() {
    const idx = (this.engine.screenParam || 0) % GLOSSARY_PAGES.length;
    const pg = GLOSSARY_PAGES[idx];
    return `<div class="lcd-panel"><div class="lcd-header">${esc(pg.title)} (${idx + 1}/${GLOSSARY_PAGES.length})</div><div class="lcd-tiny pre-line">${esc(pg.body)}</div><div class="lcd-footer">A/B:Sig. pág.  C:Volver</div></div>`;
  }

  _careSettingsHTML() {
    const e = this.engine;
    const items = [
      ['📢 Disciplina / Regañar', `${Math.round(e.pet.discipline)}%`],
      ['Ritmo Evolución', EVOLUTION_PACES[e.settings.evolutionPace].shortName],
      ['Renombrar Mascota', petDisplayName(e.pet)],
      ['Pantalla LCD', (LCD_MODE_MAP[e.settings.lcdMode] || LCD_MODE_MAP.color).name],
      ['Formato Carcasa', (SHELL_FORMS.find(f => f.id === e.settings.shellForm) || SHELL_FORMS[0]).name],
      ['Color Carcasa', e.settings.shellSkin],
      ['Sonido Chiptune', e.settings.soundEnabled ? 'ON' : 'OFF']
    ];
    return this._listMenuHTML('AJUSTES RÁPIDOS', items, 'A:Sig  B:Cambiar  C:Salir', 4);
  }

  // MARK: - Event Binding & Pixel Canvas Drawing
  _bindEvents() {
    const e = this.engine;
    this.root.querySelectorAll('[data-icon]').forEach(el => el.onclick = () => { e.activateIcon(el.dataset.icon); });
    this.root.querySelectorAll('[data-cursor]').forEach(el => el.onclick = () => { e.menuCursor = Number(el.dataset.cursor); e.pressButtonB(); });
    this.root.querySelectorAll('[data-learn-idx]').forEach(el => el.onclick = () => { e.menuCursor = Number(el.dataset.learnIdx); e.confirmLearnTowerMove(Number(el.dataset.learnIdx)); e.emit(); });
    this.root.querySelectorAll('[data-tower-root]').forEach(el => el.onclick = () => { e.selectTowerRootOption(el.dataset.towerRoot); e.emit(); });
    this.root.querySelectorAll('[data-tower-move]').forEach(el => el.onclick = () => { e.executeTowerPlayerMove(Number(el.dataset.towerMove)); e.emit(); });
    this.root.querySelectorAll('[data-tower-item]').forEach(el => el.onclick = () => { e.useTowerItem(el.dataset.towerItem); e.emit(); });
    this.root.querySelectorAll('[data-tower-switch]').forEach(el => el.onclick = () => { e.switchTowerActivePet(Number(el.dataset.towerSwitch)); e.emit(); });
    this.root.querySelectorAll('[data-arena-act]').forEach(el => el.onclick = () => { e.selectTurnAction(el.dataset.arenaAct); e.emit(); });
    this.root.querySelectorAll('[data-arena-item]').forEach(el => el.onclick = () => { e.useArenaItem(el.dataset.arenaItem); });
    this.root.querySelectorAll('[data-action]').forEach(el => el.onclick = () => {
      const a = el.dataset.action;
      if (a === 'prevRace') { e.menuCursor = (e.menuCursor - 1 + RACES.length) % RACES.length; e.emit(); }
      else if (a === 'btnA') e.pressButtonA();
      else if (a === 'btnB') e.pressButtonB();
      else if (a === 'hintTap') e.handleSubtleHintTap();
    });
  }

  _paintCanvases(theme) {
    const e = this.engine;
    this.root.querySelectorAll('canvas.px-canvas').forEach(c => {
      const ctx = c.getContext('2d');
      ctx.imageSmoothingEnabled = false;
      ctx.clearRect(0, 0, c.width, c.height);
      const kind = c.dataset.draw;
      const mode = e.settings.lcdMode;

      if (kind === 'racePreview') {
        const r = c.dataset.race || 'pyro';
        drawSprite(ctx, getPetSpriteRows(r, 'rookie', 'warrior', e.animFrame), getSpritePalette(r, 'warrior', 'rookie'), mode, 4, 4, c.width - 8, c.height - 8);
      } else if (kind === 'home') {
        this._paintHomeCanvas(ctx, c.width, c.height, theme);
      } else if (kind === 'clockPet' || kind === 'pomoPet' || kind === 'guessPet') {
        drawPetWithAccessory(ctx, e.pet, e.animFrame, mode, c.width / 2, c.height / 2 + 2, c.height * 0.82, {
          flipX: kind === 'guessPet' ? e.guessPetFacing === -1 : !e.petFacingRight,
          forceGlasses: kind === 'pomoPet'
        });
      } else if (kind === 'feeding') {
        const pal = getPetPalette(e.pet);
        drawPetWithAccessory(ctx, e.pet, e.animFrame, mode, 56, 48, 60);
        const fRows = SPRITES['food_' + (e.screenParam || 'meat')] || SPRITES.food_meat;
        if (e.feedAnimProgress < 0.72) {
          const s = Math.max(12, 30 * (1 - e.feedAnimProgress * 0.45));
          drawSprite(ctx, fRows, pal, mode, 108, 40, s, s * 0.75);
        } else {
          drawSprite(ctx, SPRITES.heartSprite, pal, mode, 108, 34, 24, 20);
        }
      } else if (kind === 'dodge') {
        this._paintDodgeCanvas(ctx, c.width, c.height, theme);
      } else if (kind === 'arena') {
        this._paintArenaCanvas(ctx, c.width, c.height, theme);
      } else if (kind === 'tower') {
        this._paintTowerCanvas(ctx, c.width, c.height);
      } else if (kind === 'evo') {
        drawPetWithAccessory(ctx, e.pet, e.animFrame, mode, c.width / 2, c.height / 2, 68, { flashWhite: e.animFrame === 0 });
      }
    });
  }

  _paintHomeCanvas(ctx, w, h, theme) {
    const e = this.engine, p = e.pet, mode = e.settings.lcdMode, pal = getPetPalette(p);
    // Floor
    const room = ROOMS.find(r => r.id === e.settings.activeRoom) || ROOMS[0];
    ctx.fillStyle = theme.mono ? theme.floorBg : (p.activeWalk ? (WALK_ZONES.find(z => z.id === p.activeWalk.zone)?.ground || room.floor) : room.floor);
    ctx.fillRect(0, h - 26, w, 26);

    // Poops
    for (let i = 0; i < (p.poopCount || 0); i++) {
      drawSprite(ctx, SPRITES.poopSprite, pal, mode, w - 26 - i * 20, h - 30, 16, 16);
    }

    // Surprise Event
    if (e.activeSurpriseEvent && !p.activeWalk) {
      const sp = e.activeSurpriseEvent === 'bitChest' ? SPRITES.chestSprite : SPRITES.starSprite;
      drawSprite(ctx, sp, pal, mode, 18, h - 38 + (e.animFrame ? -2 : 0), 20, 20);
    }

    // Visiting Friend
    if (e.visitingPetIndex != null && e.pets[e.visitingPetIndex] && !p.activeWalk) {
      drawPetWithAccessory(ctx, e.pets[e.visitingPetIndex], (e.animFrame + 1) % 2, mode, w * 0.78, h - 42, 46, { flipX: true });
    }

    // Main Pet
    const sz = (p.stage === 'mega' || p.fusionId) ? 72 : 58;
    const cx = w * 0.5 + (p.activeWalk ? (e.animFrame ? 6 : -6) : e.petPosX * (w * 0.28));
    const cy = h - 46 + (p.isSleeping ? 4 : (e.animFrame ? -3 : 0));
    ctx.fillStyle = theme.mono ? 'rgba(0,0,0,0.14)' : 'rgba(0,0,0,0.24)';
    ctx.beginPath(); ctx.ellipse(cx, h - 18, sz * 0.28, 4, 0, 0, Math.PI * 2); ctx.fill();
    drawPetWithAccessory(ctx, p, e.animFrame, mode, cx, cy, sz, { flipX: p.activeWalk ? false : !e.petFacingRight });

    // Status icons above pet
    ctx.font = 'bold 11px monospace';
    ctx.textAlign = 'center';
    if (p.isSleeping) { ctx.fillStyle = theme.inkPrimary; ctx.fillText(e.animFrame ? 'zZZ' : 'Zzz', cx + 26, cy - 22); }
    if (p.isSick) { drawSprite(ctx, SPRITES.skullSprite, pal, mode, cx + 18, cy - 30, 18, 14); }
    if (e.scoldFeedbackTimer > 0) {
      ctx.fillStyle = theme.mono ? theme.inkPrimary : (e.scoldWasJustified ? '#22c55e' : '#f97316');
      ctx.fillText(e.scoldWasJustified ? '✓ 😇' : '💢 💧', cx, cy - 34);
    } else if (e.petNeedsScolding) {
      ctx.fillStyle = theme.mono ? theme.inkPrimary : '#ef4444';
      ctx.fillText(e.animFrame ? '! 💢' : '💢 !', cx + 24, cy - 26);
    } else if (e.heartParticles > 0) {
      drawSprite(ctx, SPRITES.heartSprite, pal, mode, cx - 8, cy - 42, 16, 14);
    }

    // Clean sweep
    if (e.cleanSweepProgress > 0) {
      ctx.fillStyle = theme.mono ? 'rgba(0,0,0,0.3)' : 'rgba(56,189,248,0.45)';
      ctx.fillRect(w * e.cleanSweepProgress - 9, 0, 18, h);
    }
  }

  _paintDodgeCanvas(ctx, w, h, theme) {
    const e = this.engine, pal = getPetPalette(e.pet), mode = e.settings.lcdMode;
    ctx.fillStyle = theme.panelBg; ctx.fillRect(0, 0, w, h);
    ctx.fillStyle = theme.inkPrimary; ctx.font = 'bold 10px monospace';
    ctx.fillText('♥'.repeat(Math.max(0, e.dodgeLives)), 6, 12);
    ctx.fillText(`${Math.ceil(e.dodgeTimeLeft)}s`, w / 2 - 10, 12);
    ctx.fillText(`${e.dodgeScore}pt`, w - 40, 12);
    for (const o of e.dodgeObjects) {
      drawSprite(ctx, o.isStar ? SPRITES.starSprite : SPRITES.meteorSprite, pal, mode, o.x * w - 8, o.y * h - 8, 16, 16);
    }
    drawSprite(ctx, getPetSpriteRows(e.pet.race, e.pet.stage, e.pet.branch, e.animFrame, e.pet.fusionId), pal, mode, e.dodgePlayerX * w - 16, h * 0.72, 32, 32, { flashWhite: e.dodgeHitFlash > 0 });
    ctx.font = 'bold 8px monospace'; ctx.fillStyle = theme.inkSecondary;
    ctx.fillText('A:◄   B:Centro   C:►', w / 2 - 48, h - 4);
  }

  _paintArenaCanvas(ctx, w, h, theme) {
    const e = this.engine, mode = e.settings.lcdMode;
    const f1 = e.p1Fighter, f2 = e.p2Fighter;
    if (!f1 || !f2) return;
    ctx.fillStyle = theme.mono ? theme.floorBg : '#242947';
    ctx.fillRect(0, h - 14, w, 14);
    const s1 = getPetSpriteRows(f1.race, f1.stage, f1.branch, e.animFrame, f1.fusionId);
    const s2 = getPetSpriteRows(f2.race, f2.stage, f2.branch, e.animFrame, f2.fusionId);
    drawSprite(ctx, s1, getPetPalette(f1), mode, 28 + (f1.lungeTimer > 0 ? 12 : 0), 10, 48, 48, { flipX: false, flashWhite: f1.hurtFlashTimer > 0 });
    drawSprite(ctx, s2, getPetPalette(f2), mode, w - 76 - (f2.lungeTimer > 0 ? 12 : 0), 10, 48, 48, { flipX: true, flashWhite: f2.hurtFlashTimer > 0 });
  }

  _paintTowerCanvas(ctx, w, h) {
    const e = this.engine, pl = e.towerPlayer, en = e.towerEnemy, mode = e.settings.lcdMode;
    if (!pl || !en) return;
    const eRows = getPetSpriteRows(en.race, en.stage, en.branch, e.animFrame, en.fusionId);
    const pRows = getPetSpriteRows(pl.race, pl.stage, pl.branch, e.animFrame, pl.fusionId);
    drawSprite(ctx, eRows, getPetPalette(en), mode, w - 64 - (e.towerEnemyAttackAnim > 0 ? 10 : 0), 8, 50, 50, { flipX: true, flashWhite: en.hurtFlashTimer > 0 });
    drawSprite(ctx, pRows, getPetPalette(pl), mode, 12 + (e.towerPlayerAttackAnim > 0 ? 10 : 0), h - 60, 54, 54, { flipX: false, flashWhite: pl.hurtFlashTimer > 0 });
  }
}
