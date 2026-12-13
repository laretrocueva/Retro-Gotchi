// 1:1 Port of GameEngine.swift — Complete Virtual Pet + Mini-Games + Turn-Based Arena + Battle Tower RPG (1000+∞)
import {
  RACES, RACE_MAP, STAGE_META, FUSION_RECIPES, FUSION_MAP, findFusionRecipe,
  EVOLUTION_PACES, FOODS, SHOP_ITEMS, SHOP_ITEM_MAP, TOWER_COMBAT_ITEM_IDS,
  ACCESSORIES, ROOMS, SKILL_NODES, WALK_ZONES, WALK_DURATIONS, AI_DIFFICULTIES,
  DAILY_QUEST_KINDS, LCD_MODES, SHELL_FORMS, SHELL_SKINS, SPECIAL_MASKS,
  KEYCHAIN_CHARMS, LCD_PAPERS, TOWER_MOVES, getTowerMove, starterMovesForRace,
  learnableMoveAtLevel, typeEffectiveness, evaluateMoveReplacement,
  createNewEgg, petSpeciesName, petDisplayName, petProjectedBranch,
  petTowerStage, petTowerBranch, petTowerActiveFusionId, petTowerSpeciesName,
  petTowerExpToNext, petTowerRPGStats, petGlobalStats, petPersonality,
  petCanEvolve, petExpToNext, petBondLevel, petSkillRank, GLOSSARY_PAGES
} from './models.js';
import { soundEngine } from './audio.js';

const SAVE_KEY = 'retrogotchi_save_v6';
const CUSTOM_IMG_KEY = 'retrogotchi_custom_shell_img';

export const TAMA_ICONS = [
  { id: 'feed',     title: 'Comida / Tienda',         emoji: '🍴' },
  { id: 'light',    title: 'Luz / Reloj / Foco',      emoji: '💡' },
  { id: 'games',    title: 'Juegos / Paseo',          emoji: '🎮' },
  { id: 'battle',   title: 'Combate / Torre RPG',     emoji: '🔥' },
  { id: 'heal',     title: 'Curar / Objetos',         emoji: '✚'  },
  { id: 'clean',    title: 'Limpiar',                 emoji: '✨' },
  { id: 'status',   title: 'Estado / Skills / Fusión',emoji: '📊' },
  { id: 'glossary', title: 'Libro / Regañar / Skins', emoji: '📖' }
];

export const BATTLE_ACTIONS = [
  { id: 'attack',  label: 'ATACAR',   desc: 'Daño sólido +25% EN' },
  { id: 'guard',   label: 'GUARDIA',  desc: 'Bloquea + cura PS' },
  { id: 'charge',  label: 'CARGAR',   desc: '+45% EN y +35% ATK' },
  { id: 'special', label: 'ESPECIAL', desc: 'Requiere 100% EN' }
];

export const TOWER_ROOT_OPTIONS = [
  { id: 'fight',     label: 'LUCHA' },
  { id: 'petSwitch', label: 'MASC.' },
  { id: 'items',     label: 'OBJ.'  },
  { id: 'escape',    label: 'ESC.'  }
];

function todayKey() {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

export class RetroGotchiEngine {
  constructor() {
    this.listeners = new Set();
    this.pets = [];
    this.activePetIndex = 0;
    this.discoveredDex = new Set();
    this.unlockedAchievements = new Set();
    this.unlockedRooms = new Set(['classicMeadow']);
    this.unlockedAccessories = new Set(['none']);
    this.inventory = { hpPotion: 1 };
    this.foodStock = {};
    this.dailyQuestsDate = '';
    this.dailyQuests = [];
    this.dailyStreak = 0;
    this.lastCompletedStreakDate = null;

    this.settings = {
      shellForm: 'classicOval',
      shellSkin: 'atomicPurple',
      activeSpecialMask: 'cosmicGalaxy',
      lcdMode: 'color',
      displaySize: 'medium',
      evolutionPace: 'classicVPets',
      activeRoom: 'classicMeadow',
      soundEnabled: true,
      notificationsEnabled: true,
      showBeadedChain: true,
      activeCharm: 'pixelStar',
      showRetroLCDPaper: true,
      activePaperInsertId: 1,
      customShell: {
        enabled: false, topHex: '#7A3EE8', bottomHex: '#42209E', bezelHex: '#24E6D6',
        buttonHex: '#FFFFFF', logoHex: '#FFFFFF', pattern: 'none',
        hasImportedImage: false, imageZoom: 1.0, imageOffsetX: 0.0, imageOffsetY: 0.0, imageOpacity: 0.92
      }
    };
    this.customShellImageDataURL = null;

    // UI & Navigation
    this.screen = 'starterSelect';
    this.screenParam = null;
    this.selectedIcon = null;
    this.menuCursor = 0;
    this.bannerText = '';
    this.bannerTimer = 0;

    // Living Room
    this.animFrame = 0;
    this.petPosX = 0;
    this.petFacingRight = true;
    this.visitingPetIndex = null;
    this.visitTimeLeft = 0;
    this.heartParticles = 0;
    this.heartTimer = 0;
    this.scoldFeedbackTimer = 0;
    this.scoldWasJustified = true;
    this.cleanSweepProgress = 0;
    this.feedAnimProgress = 0;
    this.currentWeather = 'clear';
    this.activeSurpriseEvent = null;
    this.currentTimeText = '00:00:00';
    this.currentDateText = '';
    this.charmSwingAngle = 0;

    // Pomodoro & Walk Result
    this.pomodoroRemaining = 25 * 60;
    this.pomodoroRunning = false;
    this.lastWalkResult = null;

    // Mini-Games
    this.powerCursor = 0; this.powerDir = 1; this.powerRound = 1; this.powerScore = 0;
    this.powerLastResult = 'Pulsa B en el centro'; this.powerPauseTimer = 0;
    this.dodgePlayerX = 0.5; this.dodgeObjects = []; this.dodgeScore = 0;
    this.dodgeLives = 3; this.dodgeTimeLeft = 18; this.dodgeSpawnTimer = 0.4; this.dodgeHitFlash = 0;
    this.guessRound = 1; this.guessWins = 0; this.guessPetFacing = 0;
    this.guessStatusText = '¿Izq (A) o Der (C)?'; this.guessRevealTimer = 0;

    // Turn-Based Arena
    this.battleMode = null;
    this.p1Fighter = null; this.p2Fighter = null;
    this.turnPhase = 'player1Select'; this.turnNumber = 1;
    this.battleActionCursor = 0; this.battleLogText = '¡Elige tu jugada!';
    this.battleResult = null; this.p2SelectCursor = 0;
    this.pendingP1Action = null; this.turnQueue = []; this.turnStepTimer = 0;
    this.tournamentCarryHP = null; this.screenShake = 0;

    // Battle Tower RPG (1000+∞)
    this.towerFloor = 1;
    this.towerPlayer = null; this.towerEnemy = null;
    this.towerSubMenu = 'root'; this.towerCursor = 0;
    this.towerMessage = '';
    this.towerSessionExp = 0; this.towerSessionBits = 0; this.towerSessionFloors = 0;
    this.towerLastFloorSummary = ''; this.towerLastHealNote = '';
    this.towerPlayerAttackAnim = 0; this.towerEnemyAttackAnim = 0;
    this.towerIsBeastChallenge = false;
    this.pendingLearnMove = null;
    this.towerHPBySlot = {};
    this.towerStatusBySlot = {};
    this.towerPendingQueue = [];
    this.towerEndOfTurnChecked = false;
    this.towerStepTimer = 0;

    // Evolution Sequence
    this.evoSeq = null;

    // Internal Timers
    this._dirtyAcc = 0; this._neglectAcc = 0;
    this._weatherTimer = 900; this._surpriseTimer = 240;
    this._tickAcc = 0; this._simAcc = 0; this._saveAcc = 0; this._moveTimer = 1.8;
    this._lastTs = performance.now();

    // UI Callbacks (Modals)
    this.onOpenGlossaryModal = null;
    this.onOpenStudioModal = null;
    this.onRequestRename = null;

    this.loadGame();
    soundEngine.isEnabled = this.settings.soundEnabled;
    this.updateClockStrings();
    this._startLoop();
  }

  subscribe(fn) { this.listeners.add(fn); return () => this.listeners.delete(fn); }
  emit() { for (const fn of this.listeners) fn(this); }

  get pet() {
    if (!this.pets.length) return createNewEgg('pyro');
    return this.pets[this.activePetIndex] || this.pets[0];
  }

  set pet(val) {
    if (this.pets[this.activePetIndex]) this.pets[this.activePetIndex] = val;
  }

  // MARK: - Persistence (1:1 Compatible with macOS save.json!)
  saveGame() {
    if (this.pets[this.activePetIndex]) {
      this.pets[this.activePetIndex].lastUpdatedAt = new Date().toISOString();
    }
    const payload = {
      pets: this.pets,
      activePetIndex: this.activePetIndex,
      discoveredDex: [...this.discoveredDex].sort(),
      unlockedAchievements: [...this.unlockedAchievements].sort(),
      unlockedRooms: [...this.unlockedRooms].sort(),
      unlockedAccessories: [...this.unlockedAccessories].sort(),
      inventory: this.inventory,
      foodStock: this.foodStock,
      dailyQuestsDate: this.dailyQuestsDate,
      dailyQuests: this.dailyQuests,
      dailyStreak: this.dailyStreak,
      lastCompletedStreakDate: this.lastCompletedStreakDate,
      settings: this.settings
    };
    try { localStorage.setItem(SAVE_KEY, JSON.stringify(payload)); } catch {}
  }

  exportSaveJSON() {
    this.saveGame();
    return localStorage.getItem(SAVE_KEY) || '{}';
  }

  importSaveJSON(jsonText) {
    try {
      const d = JSON.parse(jsonText);
      if (!d.pets || !d.pets.length) return false;
      this._hydrateSave(d);
      this.screen = 'home';
      this.selectedIcon = null;
      this.saveGame();
      soundEngine.playVictory();
      this.showBanner(`¡Partida importada (${this.pets.length} mascotas)!`, 3.0);
      this.emit();
      return true;
    } catch { return false; }
  }

  _hydrateSave(d) {
    this.pets = d.pets.map(p => ({
      ...createNewEgg(p.race || 'pyro'),
      ...p,
      towerLevel: p.towerLevel ?? 1,
      towerExp: p.towerExp ?? 0,
      towerMoves: (p.towerMoves && p.towerMoves.length) ? p.towerMoves : starterMovesForRace(p.race || 'pyro')
    }));
    this.activePetIndex = Math.min(d.activePetIndex || 0, this.pets.length - 1);
    this.discoveredDex = new Set(d.discoveredDex || []);
    this.unlockedAchievements = new Set(d.unlockedAchievements || []);
    this.unlockedRooms = new Set([...(d.unlockedRooms || []), 'classicMeadow']);
    this.unlockedAccessories = new Set([...(d.unlockedAccessories || []), 'none']);
    this.inventory = d.inventory || { hpPotion: 1 };
    this.foodStock = d.foodStock || {};
    this.dailyQuestsDate = d.dailyQuestsDate || '';
    this.dailyQuests = d.dailyQuests || [];
    this.dailyStreak = d.dailyStreak || 0;
    this.lastCompletedStreakDate = d.lastCompletedStreakDate || null;
    if (d.settings) {
      this.settings = {
        ...this.settings,
        ...d.settings,
        customShell: { ...this.settings.customShell, ...(d.settings.customShell || {}) }
      };
    }
    this.ensureDailyQuestsForToday();
    soundEngine.isEnabled = this.settings.soundEnabled;
  }

  loadGame() {
    try {
      const img = localStorage.getItem(CUSTOM_IMG_KEY);
      if (img) this.customShellImageDataURL = img;
      const raw = localStorage.getItem(SAVE_KEY);
      if (raw) {
        const d = JSON.parse(raw);
        if (d.pets && d.pets.length) {
          this._hydrateSave(d);
          this._applyOfflineTime();
          this.registerDex(this.pet);
          this.screen = 'home';
          return;
        }
      }
    } catch {}
    this.pets = [];
    this.ensureDailyQuestsForToday();
    this.screen = 'starterSelect';
    this.menuCursor = 0;
  }

  _applyOfflineTime() {
    const now = Date.now();
    for (const p of this.pets) {
      const last = p.lastUpdatedAt ? Date.parse(p.lastUpdatedAt) : now;
      const mins = Math.max(0, (now - last) / 60000);
      if (mins >= 1 && p.stage !== 'egg') {
        p.ageMinutes = (p.ageMinutes || 0) + mins;
        const capped = Math.min(mins, 480);
        if (!p.activeWalk) {
          if (p.isSleeping) {
            p.energy = Math.min(100, p.energy + capped * 0.8);
            p.hunger = Math.max(20, p.hunger - capped * 0.05);
            if (p.energy >= 100) p.isSleeping = false;
          } else {
            p.hunger = Math.max(15, p.hunger - capped * 0.08);
            p.happiness = Math.max(18, p.happiness - capped * 0.06);
            p.energy = Math.max(15, p.energy - capped * 0.05);
          }
        }
      }
      p.lastUpdatedAt = new Date(now).toISOString();
    }
  }

  // MARK: - Main Loop
  _startLoop() {
    const step = (ts) => {
      const dt = Math.min(0.1, Math.max(0.001, (ts - this._lastTs) / 1000));
      this._lastTs = ts;
      this.tick(dt);
      requestAnimationFrame(step);
    };
    requestAnimationFrame(step);
  }

  tick(dt) {
    let changed = false;
    this._tickAcc += dt;
    if (this._tickAcc >= 0.44) {
      this._tickAcc = 0;
      this.animFrame = (this.animFrame + 1) % 2;
      changed = true;
    }

    if (this.bannerTimer > 0) {
      this.bannerTimer = Math.max(0, this.bannerTimer - dt);
      if (this.bannerTimer === 0) this.bannerText = '';
      changed = true;
    }
    if (this.heartTimer > 0) {
      this.heartTimer = Math.max(0, this.heartTimer - dt);
      if (this.heartTimer === 0) this.heartParticles = 0;
      changed = true;
    }
    if (this.scoldFeedbackTimer > 0) {
      this.scoldFeedbackTimer = Math.max(0, this.scoldFeedbackTimer - dt);
      changed = true;
    }
    if (this.cleanSweepProgress > 0) {
      this.cleanSweepProgress += dt * 1.4;
      if (this.cleanSweepProgress >= 1) this.cleanSweepProgress = 0;
      changed = true;
    }
    if (this.screenShake > 0) {
      this.screenShake = Math.max(0, this.screenShake - dt);
      changed = true;
    }

    this._simAcc += dt;
    if (this._simAcc >= 1.0) {
      this._simAcc = 0;
      this.updateClockStrings();
      this.ensureDailyQuestsForToday();
      if (this.visitTimeLeft > 0) {
        this.visitTimeLeft = Math.max(0, this.visitTimeLeft - 1);
        if (this.visitTimeLeft === 0) {
          this.visitingPetIndex = null;
          this.showBanner('¡Tu amigo regresó a su slot!', 2.0);
        }
      }
      if (this.pets.length) {
        this._stepPetSim(1.0);
        this._stepWeatherAndEvents(1.0);
        this._stepPomodoro(1.0);
      }
      changed = true;
    }

    this._saveAcc += dt;
    if (this._saveAcc >= 20) {
      this._saveAcc = 0;
      if (this.pets.length) this.saveGame();
    }

    if (this.screen === 'home' || this.screen === 'clockMode') {
      if (this._updateHomeMovement(dt)) changed = true;
    } else if (this.screen === 'feedingAnimation') {
      this.feedAnimProgress += dt * 0.85;
      if (this.feedAnimProgress >= 1) {
        this.feedAnimProgress = 0;
        this.screen = 'home';
        this.checkEvolutionTrigger();
      }
      changed = true;
    } else if (this.screen === 'miniGamePower') {
      this._updateMiniGamePower(dt); changed = true;
    } else if (this.screen === 'miniGameDodge') {
      this._updateMiniGameDodge(dt); changed = true;
    } else if (this.screen === 'miniGameGuess') {
      if (this.guessRevealTimer > 0) {
        this.guessRevealTimer = Math.max(0, this.guessRevealTimer - dt);
        if (this.guessRevealTimer === 0) this._advanceGuessRound();
        changed = true;
      }
    } else if (this.screen === 'battleActive') {
      this._updateTurnBattle(dt); changed = true;
    } else if (this.screen === 'battleTowerActive') {
      this._updateBattleTower(dt); changed = true;
    } else if (this.screen === 'evolutionSequence' && this.evoSeq) {
      this.evoSeq.timer += dt;
      if (this.evoSeq.timer >= 2.8) {
        this.evoSeq = null;
        this.screen = 'home';
      }
      changed = true;
    }

    if (changed) this.emit();
  }

  updateClockStrings() {
    const now = new Date();
    this.currentTimeText = now.toTimeString().slice(0, 8);
    const days = ['DOM', 'LUN', 'MAR', 'MIÉ', 'JUE', 'VIE', 'SÁB'];
    const months = ['ENE', 'FEB', 'MAR', 'ABR', 'MAY', 'JUN', 'JUL', 'AGO', 'SEP', 'OCT', 'NOV', 'DIC'];
    this.currentDateText = `${days[now.getDay()]} ${now.getDate()} ${months[now.getMonth()]}`;
  }

  _updateHomeMovement(dt) {
    if (!this.pets.length || this.pet.stage === 'egg' || this.pet.isSleeping || this.pet.activeWalk) {
      this.petPosX = 0; return false;
    }
    this._moveTimer -= dt;
    if (this._moveTimer <= 0) {
      this._moveTimer = 1.4 + Math.random() * 1.6;
      const target = Math.max(-0.56, Math.min(0.56, this.petPosX + (Math.random() * 0.48 - 0.24)));
      this.petFacingRight = target >= this.petPosX;
      this.petPosX = target;
      return true;
    }
    return false;
  }

  _stepWeatherAndEvents(sec) {
    this._weatherTimer -= sec;
    if (this._weatherTimer <= 0) {
      this._weatherTimer = 720 + Math.random() * 680;
      const h = new Date().getHours();
      const pool = (h >= 20 || h < 6) ? ['clear', 'clear', 'meteorShower', 'rain', 'snow'] : ['clear', 'clear', 'clear', 'rain', 'snow'];
      this.currentWeather = pool[Math.floor(Math.random() * pool.length)];
    }
    if (this.screen === 'home' && this.pet.stage !== 'egg' && !this.pet.isSleeping && !this.pet.activeWalk && !this.activeSurpriseEvent) {
      this._surpriseTimer -= sec;
      if (this._surpriseTimer <= 0) {
        this._surpriseTimer = 300 + Math.random() * 240;
        const evts = ['bitChest', 'expStar', 'freeFruit'];
        this.activeSurpriseEvent = evts[Math.floor(Math.random() * evts.length)];
        this.showBanner('¡Evento sorpresa! Pulsa B', 3.0);
        soundEngine.playHappy();
      }
    }
  }

  _stepPomodoro(sec) {
    if (!this.pomodoroRunning) return;
    this.pomodoroRemaining = Math.max(0, this.pomodoroRemaining - sec);
    if (this.pomodoroRemaining <= 0) {
      this.pomodoroRunning = false;
      this.pomodoroRemaining = 25 * 60;
      const mult = this.expAndBitsMultiplier(this.pet);
      const expGain = Math.floor(65 * mult);
      const bitsGain = Math.floor(60 * mult);
      this.pet.bits += bitsGain;
      this.pet.discipline = Math.min(100, this.pet.discipline + 15);
      this.pet.happiness = Math.min(100, this.pet.happiness + 18);
      this.grantExp(expGain, true);
      this.gainBond(45);
      this.recordMemory('📚', 'Estudió contigo 25 min en Pomodoro (+65XP)');
      this.advanceDailyQuest('focusPomodoro');
      this.unlockAchievement('pomodoroHero');
      this.showBanner(`¡Pomodoro listo! +${expGain}XP +${bitsGain}B`, 4.0);
      soundEngine.playVictory();
      if (this.screen === 'pomodoroMode') this.screen = 'home';
      this.saveGame();
      this.checkEvolutionTrigger();
    }
  }

  _stepPetSim(sec) {
    const p = this.pet;
    if (p.stage === 'egg') {
      p.eggHatchProgress = Math.min(100, p.eggHatchProgress + sec * 6.0);
      if (p.eggHatchProgress >= 100) {
        p.stage = 'baby';
        this.registerDex(p);
        this.recordMemory('🥚', `¡Nació ${petSpeciesName(p)} (${RACE_MAP[p.race].displayName})!`);
        this.unlockAchievement('firstHatch');
        soundEngine.playEvolution();
        this.showBanner(`¡Nació ${petSpeciesName(p)}!`, 3.5);
        this.saveGame();
      }
      return;
    }

    p.ageMinutes += sec / 60;
    if (p.activeWalk || this.pomodoroRunning) return;

    if (p.isSleeping) {
      p.energy = Math.min(100, p.energy + 0.50 * sec);
      p.hunger = Math.max(0, p.hunger - 0.004 * sec);
      if (p.energy >= 100) {
        p.isSleeping = false;
        this.showBanner(`¡${petDisplayName(p)} despertó!`, 2.5);
        soundEngine.playHappy();
      }
    } else {
      p.hunger = Math.max(0, p.hunger - 0.013 * sec);
      p.happiness = Math.max(0, p.happiness - 0.010 * sec);
      p.energy = Math.max(0, p.energy - 0.008 * sec);
      p.secondsUntilNextPoop -= sec;
      if (p.secondsUntilNextPoop <= 0) {
        p.secondsUntilNextPoop = 840 + Math.random() * 480;
        if (p.poopCount < 3) {
          p.poopCount += 1;
          this.showBanner('¡Hora de limpiar!', 2.4);
        }
      }
      if (p.poopCount >= 3 && !p.isSick) {
        this._dirtyAcc += sec;
        if (this._dirtyAcc >= 240) {
          this._dirtyAcc = 0; p.isSick = true; p.careMistakes += 1;
          this.showBanner('¡Se enfermó! Cúralo', 3.0);
          soundEngine.playError();
        }
      } else { this._dirtyAcc = 0; }

      if (p.hunger < 10 || p.happiness < 10 || p.isSick) {
        this._neglectAcc += sec;
        if (this._neglectAcc >= 360) { this._neglectAcc = 0; p.careMistakes += 1; }
      } else { this._neglectAcc = 0; }

      if (p.hunger < 25 || p.happiness < 25 || p.isSick || p.poopCount >= 2) {
        p.wantsAttention = true;
      } else if (Math.floor(Math.random() * 600) === 0) {
        p.wantsAttention = true;
      }
    }

    if (this.screen === 'home' && petCanEvolve(p, this.settings.evolutionPace)) {
      this.checkEvolutionTrigger();
    }
  }

  showBanner(text, duration = 2.4) {
    this.bannerText = text;
    this.bannerTimer = duration;
  }

  // MARK: - Subtle Care Hints & Scold / Discipline
  get petNeedsScolding() {
    if (!this.pets.length) return false;
    const p = this.pet;
    return p.stage !== 'egg' && !p.isSleeping && p.wantsAttention &&
           p.hunger >= 30 && p.happiness >= 30 && !p.isSick && p.poopCount === 0;
  }

  get activeSubtleHint() {
    if (!this.pets.length) return null;
    const p = this.pet;
    if (p.stage === 'egg') return { message: '🥚 Pulsa B para ayudar a nacer', extraCount: 0, targetIcon: null, isUrgent: false };
    if (p.activeWalk) {
      if (Date.now() >= Date.parse(p.activeWalk.endsAt)) {
        return { message: '🎁 ¡Paseo listo! Pulsa B para cobrar', extraCount: 0, targetIcon: null, isUrgent: true };
      }
      return null;
    }
    const alerts = [];
    if (p.isSick) alerts.push({ msg: '🤒 Enfermo • Revisa Botiquín (Curar)', icon: 'heal', urgent: true });
    if (p.poopCount > 0) alerts.push({ msg: `✨ Hay ${p.poopCount > 1 ? p.poopCount + ' cacas' : 'caca'} • Pulsa Limpiar`, icon: 'clean', urgent: true });
    if (p.hunger < 28) alerts.push({ msg: '🍖 Tiene hambre • Revisa Comida', icon: 'feed', urgent: true });
    if (p.energy < 22 && !p.isSleeping) alerts.push({ msg: '😴 Cansado • Apaga la Luz (Dormir)', icon: 'light', urgent: true });
    if (p.happiness < 28 && !p.isSleeping) alerts.push({ msg: '🎮 Aburrido • Juega o acaricia (B)', icon: 'games', urgent: false });
    if (this.petNeedsScolding) alerts.push({ msg: '📢 ¡Travesura! Pulsa aquí para Regañar', icon: 'glossary', urgent: true });
    else if (p.wantsAttention && !p.isSleeping) alerts.push({ msg: '📢 Llama tu atención • Revisa sus barras', icon: null, urgent: false });
    if (this.activeSurpriseEvent && !p.isSleeping) alerts.push({ msg: '⭐ Evento sorpresa • Pulsa B para abrir', icon: null, urgent: false });
    if (p.skillPoints > 0) alerts.push({ msg: `⬆ ${p.skillPoints} SP libre • Revisa Estado → Skills`, icon: 'status', urgent: false });
    if (!alerts.length) return null;
    return { message: alerts[0].msg, extraCount: alerts.length - 1, targetIcon: alerts[0].icon, isUrgent: alerts[0].urgent };
  }

  iconAlertReason(iconId) {
    if (!this.pets.length) return null;
    const p = this.pet;
    if (iconId === 'feed') return (p.stage !== 'egg' && p.hunger < 28) ? 'Tiene hambre' : null;
    if (iconId === 'light') return (p.stage !== 'egg' && p.energy < 22 && !p.isSleeping) ? 'Tiene sueño / poca energía' : null;
    if (iconId === 'games') return (p.stage !== 'egg' && p.happiness < 28 && !p.isSleeping) ? 'Está aburrido' : null;
    if (iconId === 'heal') return p.isSick ? '¡Está enfermo! Necesita medicina' : null;
    if (iconId === 'clean') return p.poopCount > 0 ? `Hay ${p.poopCount} caca(s) por limpiar` : null;
    if (iconId === 'status') return p.skillPoints > 0 ? `Tienes ${p.skillPoints} SP para habilidades` : null;
    if (iconId === 'glossary') return this.petNeedsScolding ? '¡Hace travesura! Regáñale en Disciplina' : (p.wantsAttention ? 'Llama tu atención' : null);
    return null;
  }

  handleSubtleHintTap() {
    const h = this.activeSubtleHint;
    if (!h) return;
    if (h.targetIcon === 'glossary' && this.petNeedsScolding) {
      this.disciplineAction();
    } else if (h.targetIcon === 'status' && this.pet.skillPoints > 0) {
      soundEngine.playButtonB(); this.menuCursor = 0; this.screen = 'skillsMenu'; this.selectedIcon = null;
    } else if (h.targetIcon) {
      soundEngine.playButtonB(); this.activateIcon(h.targetIcon);
    } else {
      this.pressButtonB();
    }
    this.emit();
  }

  disciplineAction() {
    if (!this.pets.length) return;
    if (this.pet.stage === 'egg') { soundEngine.playError(); this.showBanner('Espera a que nazca el huevo', 1.8); return; }
    if (this.pet.isSleeping) { soundEngine.playError(); this.showBanner('Shhh... está durmiendo', 1.6); return; }
    const p = this.pet;
    if (this.petNeedsScolding) {
      p.discipline = Math.min(100, p.discipline + 20);
      p.careMistakes = Math.max(0, p.careMistakes - 1);
      p.wantsAttention = false;
      this.gainBond(12);
      this.scoldWasJustified = true;
      this.scoldFeedbackTimer = 1.9;
      soundEngine.playLevelUp();
      this.showBanner(`¡Bien regañado! Disciplina +20% (${Math.round(p.discipline)}%)`, 2.6);
    } else {
      p.discipline = Math.min(100, p.discipline + 6);
      p.happiness = Math.max(0, p.happiness - 6);
      this.scoldWasJustified = false;
      this.scoldFeedbackTimer = 1.7;
      soundEngine.playError();
      this.showBanner('No hacía travesura • Disc +6% / Fel -6%', 2.4);
    }
    this.screen = 'home'; this.selectedIcon = null;
    this.advanceDailyQuest('petOrDiscipline');
    this.saveGame();
    this.emit();
  }

  // MARK: - Helpers (Unlocks, Quests, Economy, Inventory)
  expAndBitsMultiplier(p) { return 1 + petSkillRank(p, 'fortunePaw') * 0.10; }
  itemCount(id) { return this.inventory[id] || 0; }
  addItem(id, delta = 1) { this.inventory[id] = Math.max(0, (this.inventory[id] || 0) + delta); }
  foodStockCount(id) { return this.foodStock[id] || 0; }
  addFreeFood(id, count = 1) { this.foodStock[id] = (this.foodStock[id] || 0) + count; }

  registerDex(p) {
    if (p.fusionId) this.discoveredDex.add(`fusion_${p.fusionId}`);
    else this.discoveredDex.add(`${p.race}_${p.stage}_${p.branch}`);
    if (this.discoveredDex.size >= 10) this.unlockAchievement('collector');
  }

  unlockAchievement(id) {
    if (this.unlockedAchievements.has(id)) return;
    this.unlockedAchievements.add(id);
    this.saveGame();
  }

  recordMemory(icon, text) {
    if (!this.pets.length) return;
    const p = this.pet;
    p.memories = p.memories || [];
    p.memories.unshift({ id: String(Date.now() + Math.random()), date: new Date().toISOString(), icon, text });
    if (p.memories.length > 30) p.memories.length = 30;
  }

  gainBond(xp) {
    if (!this.pets.length) return;
    this.pet.bondXP = Math.min(1000, (this.pet.bondXP || 0) + xp);
  }

  ensureDailyQuestsForToday() {
    const tk = todayKey();
    if (this.dailyQuestsDate === tk && this.dailyQuests.length) return;
    this.dailyQuestsDate = tk;
    const shuffled = [...DAILY_QUEST_KINDS].sort(() => Math.random() - 0.5).slice(0, 3);
    this.dailyQuests = shuffled.map(k => ({ id: k.id, kind: k.id, progress: 0, claimed: false }));
  }

  advanceDailyQuest(kindId, by = 1) {
    this.ensureDailyQuestsForToday();
    let allDoneBefore = this.dailyQuests.every(q => q.claimed);
    for (const q of this.dailyQuests) {
      if (q.kind === kindId && !q.claimed) {
        const meta = DAILY_QUEST_KINDS.find(k => k.id === kindId);
        q.progress = Math.min(meta.target, q.progress + by);
        if (q.progress >= meta.target) {
          q.claimed = true;
          this.pet.bits += 40;
          this.grantExp(35, true);
          this.gainBond(20);
          this.showBanner(`✅ Misión: +40B +35XP`, 2.4);
        }
      }
    }
    if (!allDoneBefore && this.dailyQuests.every(q => q.claimed)) {
      const tk = todayKey();
      if (this.lastCompletedStreakDate !== tk) {
        this.dailyStreak += 1;
        this.lastCompletedStreakDate = tk;
        this.pet.skillPoints += 1;
        this.addItem('hpPotion', 1);
        this.showBanner(`🔥 ¡3 Misiones! Racha ${this.dailyStreak}d (+1SP +Poción)`, 3.2);
      }
    }
  }

  grantExp(amount, silent = false) {
    if (!this.pets.length || this.pet.stage === 'egg') return false;
    const p = this.pet;
    p.exp += amount;
    let leveled = false;
    while (p.exp >= petExpToNext(p)) {
      p.exp -= petExpToNext(p);
      p.level += 1;
      p.skillPoints += 1;
      leveled = true;
    }
    if (leveled && !silent) {
      soundEngine.playLevelUp();
      this.showBanner(`¡NIVEL ${p.level}! (+1 SP)`, 2.6);
    }
    return leveled;
  }

  checkEvolutionTrigger() {
    if (!this.pets.length) return;
    const p = this.pet;
    if (!petCanEvolve(p, this.settings.evolutionPace)) return;
    const fromStage = p.stage;
    const nextMap = { baby: 'rookie', rookie: 'champion', champion: 'mega' };
    const toStage = nextMap[fromStage];
    if (!toStage) return;
    const newBranch = toStage === 'champion' ? petProjectedBranch(p) : p.branch;
    p.stage = toStage;
    p.branch = newBranch;
    this.registerDex(p);
    this.unlockAchievement('firstEvo');
    if (toStage === 'mega') this.unlockAchievement('megaMaster');
    this.recordMemory('✨', `Evolucionó a ${petSpeciesName(p)} (${STAGE_META[toStage].title})`);
    soundEngine.playEvolution();
    this.evoSeq = { fromStage, toStage, branch: newBranch, fusionId: null, timer: 0 };
    this.screen = 'evolutionSequence';
    this.saveGame();
  }

  // MARK: - Unlocks for Masks, Charms, Papers
  isMaskUnlocked(mask) {
    if (mask.starter) return true;
    const wins = this.pets.reduce((a, p) => a + (p.wins || 0), 0);
    const games = this.pets.reduce((a, p) => a + (p.miniGamesPlayed || 0), 0);
    const walks = this.pets.reduce((a, p) => a + (p.walksCompleted || 0), 0);
    const maxLvl = Math.max(1, ...this.pets.map(p => p.level || 1));
    const maxFloor = Math.max(0, ...this.pets.map(p => p.towerBestFloor || 0));
    const hasStage = st => this.pets.some(p => STAGE_META[p.stage].idx >= STAGE_META[st].idx);
    switch (mask.id) {
      case 'sakuraFestival': return this.unlockedAchievements.has('firstHatch') || this.pets.some(p => p.stage !== 'egg');
      case 'cyberCircuit':   return wins >= 3;
      case 'dragonEmber':    return maxLvl >= 5;
      case 'abyssalCoral':   return walks >= 1;
      case 'candyPop':       return games >= 3;
      case 'arcadeMatrix':   return maxFloor >= 5;
      case 'goldenPharaoh':  return this.unlockedAchievements.has('cupWinner') || maxFloor >= 15;
      case 'crystalAurora':  return hasStage('champion');
      case 'phantomEclipse': return this.unlockedAchievements.has('fusionAlch');
      case 'royalPrism':     return hasStage('mega') || maxFloor >= 20;
      default: return true;
    }
  }

  isCharmUnlocked(charm) {
    if (charm.starter) return true;
    const wins = this.pets.reduce((a, p) => a + (p.wins || 0), 0);
    const walks = this.pets.reduce((a, p) => a + (p.walksCompleted || 0), 0);
    const maxFloor = Math.max(0, ...this.pets.map(p => p.towerBestFloor || 0));
    const maxBond = Math.max(1, ...this.pets.map(p => petBondLevel(p)));
    if (charm.id === 'flameOrb') return wins >= 3;
    if (charm.id === 'lightning') return maxFloor >= 5;
    if (charm.id === 'royalCrown') return this.unlockedAchievements.has('cupWinner') || maxFloor >= 15;
    if (charm.id === 'lunarGem') return walks >= 2;
    if (charm.id === 'prismHeart') return maxBond >= 4;
    return true;
  }

  isPaperUnlocked(paper) {
    if (paper.starter) return true;
    const score = this.pets.reduce((a, p) => a + (p.wins || 0) + (p.miniGamesPlayed || 0) + (p.walksCompleted || 0) * 2 + (p.towerBestFloor || 0) + (p.level || 1), 0) + this.discoveredDex.size * 2;
    return score >= paper.reqFloors;
  }

  // MARK: - Physical Buttons A / B / C & Icon Activation
  activateIcon(iconId) {
    if (!this.pets.length || this.screen === 'starterSelect') return;
    const p = this.pet;
    if (p.stage === 'egg' && !['status', 'glossary'].includes(iconId)) {
      soundEngine.playError(); this.showBanner('¡Pulsa B para incubar!', 1.8); return;
    }
    this.selectedIcon = iconId;
    this.menuCursor = 0;
    if (iconId === 'feed') { this.screen = 'foodMenu'; }
    else if (iconId === 'light') {
      if (p.activeWalk) { this.showBanner('Está de paseo', 1.6); return; }
      p.isSleeping = !p.isSleeping;
      this.selectedIcon = null;
      soundEngine.playButtonB();
      this.showBanner(p.isSleeping ? 'Buenas noches... Zzz' : '¡Buenos días!', 2.0);
      this.saveGame();
    } else if (iconId === 'games') {
      if (p.isSleeping) { this.showBanner('Está durmiendo...', 1.6); return; }
      this.screen = 'activitiesHubMenu';
    } else if (iconId === 'battle') {
      if (p.isSleeping || p.activeWalk) { this.showBanner('No disponible ahora', 1.6); return; }
      this.screen = 'battleMenu';
    } else if (iconId === 'heal') {
      this.healPet();
    } else if (iconId === 'clean') {
      this.cleanPoop();
    } else if (iconId === 'status') {
      this.screen = 'statusMenu';
    } else if (iconId === 'glossary') {
      this.screen = 'glossaryHubMenu';
    }
    this.emit();
  }

  pressButtonA() {
    switch (this.screen) {
      case 'starterSelect': case 'newEggMenu': case 'rebirthSelectMenu':
        soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % RACES.length; break;
      case 'home': {
        soundEngine.playButtonA();
        if (!this.selectedIcon) this.selectedIcon = TAMA_ICONS[0].id;
        else {
          const idx = TAMA_ICONS.findIndex(i => i.id === this.selectedIcon);
          this.selectedIcon = TAMA_ICONS[(idx + 1) % TAMA_ICONS.length].id;
        }
        break;
      }
      case 'foodMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % (FOODS.length + 1); break;
      case 'activitiesHubMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 4; break;
      case 'gamesMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 3; break;
      case 'walkZoneMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % WALK_ZONES.length; break;
      case 'walkDurationMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % WALK_DURATIONS.length; break;
      case 'battleMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 5; break;
      case 'battleDifficultyMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % AI_DIFFICULTIES.length; break;
      case 'battleP2Select': soundEngine.playButtonA(); this.p2SelectCursor = (this.p2SelectCursor + 1) % RACES.length; break;
      case 'battleSlotSparMenu': case 'slotVisitSelectMenu': {
        const c = this.otherSlotPets.length; if (c) { soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % c; }
        break;
      }
      case 'battleTowerMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 4; break;
      case 'battleTowerResetConfirm': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 2; break;
      case 'battleTowerActive': this._handleTowerA(); break;
      case 'battleTowerLearnMove': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 5; break;
      case 'battleTowerFloorClear': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 4; break;
      case 'battleTowerShop': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % (TOWER_COMBAT_ITEM_IDS.length + 1); break;
      case 'statusMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 4; break;
      case 'skillsMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % SKILL_NODES.length; break;
      case 'petSlotsMenu': {
        soundEngine.playButtonA();
        const cnt = Math.min(4, this.pets.length + (this.pets.length < 4 ? 1 : 0));
        this.menuCursor = (this.menuCursor + 1) % Math.max(1, cnt);
        break;
      }
      case 'fusionSelectMenu': {
        const c = this.compatibleFusionPartners.length; if (c) { soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % c; }
        break;
      }
      case 'shopCategoryMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 3; break;
      case 'shopItemsMenu': {
        soundEngine.playButtonA();
        const cat = this.screenParam || 0;
        const n = cat === 0 ? SHOP_ITEMS.length : (cat === 1 ? ACCESSORIES.length : ROOMS.length);
        this.menuCursor = (this.menuCursor + 1) % n;
        break;
      }
      case 'glossaryHubMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 8; break;
      case 'masksMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % (SPECIAL_MASKS.length + 1); break;
      case 'glossaryPage': soundEngine.playButtonA(); this.screenParam = ((this.screenParam || 0) + 1) % GLOSSARY_PAGES.length; break;
      case 'careSettingsMenu': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor + 1) % 7; break;
      case 'miniGamePower': this.triggerPowerStrike(); break;
      case 'miniGameDodge': this.dodgePlayerX = Math.max(0.10, this.dodgePlayerX - 0.14); soundEngine.playButtonA(); break;
      case 'miniGameGuess': this.submitGuess(true); break;
      case 'battleActive':
        if (this.turnPhase === 'player1Select' || this.turnPhase === 'player2Select') {
          soundEngine.playButtonA();
          this.battleActionCursor = (this.battleActionCursor + 1) % BATTLE_ACTIONS.length;
        }
        break;
      case 'battleResult': this.exitBattleToHome(); break;
      case 'dailyQuestsMenu': this.screen = 'home'; this.selectedIcon = null; break;
    }
    this.emit();
  }

  pressButtonB() {
    switch (this.screen) {
      case 'starterSelect': case 'newEggMenu':
        this.adoptStarterRace(RACES[this.menuCursor % RACES.length].id); break;
      case 'rebirthSelectMenu':
        this.performLegacyRebirth(RACES[this.menuCursor % RACES.length].id); break;
      case 'clockMode': this.toggleClockMode(); break;
      case 'pomodoroMode': this.showBanner(`Foco activo • ${this.formatSeconds(this.pomodoroRemaining)}`, 1.8); break;
      case 'home':
        if (this.selectedIcon) { soundEngine.playButtonB(); this.activateIcon(this.selectedIcon); }
        else if (this.pet.activeWalk) { this.collectOrCancelWalk(); }
        else if (this.activeSurpriseEvent) { this.collectSurpriseEvent(); }
        else if (this.pet.stage === 'egg') {
          soundEngine.playButtonB();
          this.pet.eggHatchProgress = Math.min(100, this.pet.eggHatchProgress + 34);
          this.heartParticles = 2; this.heartTimer = 0.8;
          if (this.pet.eggHatchProgress >= 100) {
            this.pet.stage = 'baby';
            this.registerDex(this.pet);
            this.unlockAchievement('firstHatch');
            soundEngine.playEvolution();
            this.showBanner(`¡Nació ${petSpeciesName(this.pet)}!`, 3.5);
            this.saveGame();
          } else { this.showBanner('¡El huevo se mueve!', 1.4); }
        } else { this.petAffectionAction(); }
        break;
      case 'foodMenu':
        if (this.menuCursor === FOODS.length) { soundEngine.playButtonB(); this.menuCursor = 0; this.screen = 'shopCategoryMenu'; }
        else this.feedPet(FOODS[this.menuCursor % FOODS.length].id);
        break;
      case 'activitiesHubMenu':
        soundEngine.playButtonB();
        if (this.menuCursor === 0) { this.menuCursor = 0; this.screen = 'gamesMenu'; }
        else if (this.menuCursor === 1) { this.menuCursor = 0; this.screen = 'walkZoneMenu'; }
        else if (this.menuCursor === 2) { this.togglePomodoroMode(); }
        else { this.menuCursor = 0; this.screen = 'slotVisitSelectMenu'; }
        break;
      case 'slotVisitSelectMenu': {
        const f = this.otherSlotPets;
        if (f[this.menuCursor]) this.startSlotVisit(f[this.menuCursor].index);
        else { soundEngine.playError(); this.showBanner('Adopta otra mascota primero', 2.0); }
        break;
      }
      case 'dailyQuestsMenu': soundEngine.playButtonB(); this.screen = 'home'; this.selectedIcon = null; break;
      case 'gamesMenu': this.startMiniGame(this.menuCursor % 3); break;
      case 'walkZoneMenu':
        soundEngine.playButtonB();
        this.screenParam = WALK_ZONES[this.menuCursor % WALK_ZONES.length].id;
        this.menuCursor = 0; this.screen = 'walkDurationMenu';
        break;
      case 'walkDurationMenu':
        this.startWalk(this.screenParam, WALK_DURATIONS[this.menuCursor % WALK_DURATIONS.length]); break;
      case 'walkResult': soundEngine.playButtonB(); this.screen = 'home'; this.checkEvolutionTrigger(); break;
      case 'battleMenu':
        soundEngine.playButtonB();
        if (this.menuCursor === 0) { this.menuCursor = 0; this.screen = 'battleTowerMenu'; }
        else if (this.menuCursor === 1) { this.menuCursor = 0; this.screen = 'battleDifficultyMenu'; }
        else if (this.menuCursor === 2) { this.startTournamentCup(1); }
        else if (this.menuCursor === 3) { this.menuCursor = 0; this.screen = 'battleSlotSparMenu'; }
        else { this.p2SelectCursor = 0; this.screen = 'battleP2Select'; }
        break;
      case 'battleTowerMenu':
        soundEngine.playButtonB();
        if (this.menuCursor === 0) this.startBattleTower(1);
        else if (this.menuCursor === 1) this.startBattleTower(this.towerCheckpointFloor);
        else if (this.menuCursor === 2) this.startBattleTowerBeastChallenge();
        else { this.menuCursor = 0; this.screen = 'battleTowerResetConfirm'; }
        break;
      case 'battleTowerResetConfirm':
        if (this.menuCursor === 1) this.resetBattleTowerProgress();
        else { soundEngine.playButtonC(); this.menuCursor = 0; this.screen = 'battleTowerMenu'; }
        break;
      case 'battleTowerActive': this._handleTowerB(); break;
      case 'battleTowerLearnMove': this.confirmLearnTowerMove(this.menuCursor); break;
      case 'battleTowerFloorClear':
        if (this.menuCursor === 0) { soundEngine.playButtonB(); this.advanceToNextTowerFloor(); }
        else if (this.menuCursor === 1) { this.buyTowerPostBattleItem('hpPotion'); }
        else if (this.menuCursor === 2) { soundEngine.playButtonB(); this.menuCursor = 0; this.screen = 'battleTowerShop'; }
        else { soundEngine.playButtonB(); this.exitBattleTower(true); }
        break;
      case 'battleTowerShop':
        if (this.menuCursor < TOWER_COMBAT_ITEM_IDS.length) this.buyTowerPostBattleItem(TOWER_COMBAT_ITEM_IDS[this.menuCursor]);
        else { soundEngine.playButtonC(); this.menuCursor = 0; this.screen = 'battleTowerFloorClear'; }
        break;
      case 'battleSlotSparMenu': {
        const f = this.otherSlotPets;
        if (f[this.menuCursor]) this.startBattleVSMySlot(f[this.menuCursor].index);
        else { soundEngine.playError(); this.showBanner('Necesitas 2+ mascotas en slots', 2.0); }
        break;
      }
      case 'battleDifficultyMenu': this.startBattleVSAI(AI_DIFFICULTIES[this.menuCursor % AI_DIFFICULTIES.length]); break;
      case 'battleP2Select': this.startBattleVSLocal2P(RACES[this.p2SelectCursor % RACES.length].id); break;
      case 'statusMenu':
        soundEngine.playButtonB();
        if (this.menuCursor === 0) { this.menuCursor = 0; this.screen = 'skillsMenu'; }
        else if (this.menuCursor === 1) { this.menuCursor = this.activePetIndex; this.screen = 'petSlotsMenu'; }
        else if (this.menuCursor === 2) { this.menuCursor = 0; this.screen = 'fusionSelectMenu'; }
        else if (this.pet.stage === 'mega' && this.pet.level >= 15) { this.menuCursor = 0; this.screen = 'rebirthSelectMenu'; }
        else { if (this.onRequestRename) this.onRequestRename(); }
        break;
      case 'skillsMenu': this.upgradeSkill(SKILL_NODES[this.menuCursor % SKILL_NODES.length].id); break;
      case 'petSlotsMenu':
        soundEngine.playButtonB();
        if (this.menuCursor < this.pets.length) {
          this.activePetIndex = this.menuCursor; this.screen = 'home'; this.selectedIcon = null;
          this.showBanner(`Activo: ${petDisplayName(this.pet)}`, 2.0); this.saveGame();
        } else if (this.pets.length < 4) { this.menuCursor = 0; this.screen = 'newEggMenu'; }
        break;
      case 'fusionSelectMenu': {
        const pList = this.compatibleFusionPartners;
        if (pList[this.menuCursor]) this.performFusion(pList[this.menuCursor].index);
        else { soundEngine.playError(); this.showBanner('Requiere 2 razas Novato+', 2.0); }
        break;
      }
      case 'shopCategoryMenu':
        soundEngine.playButtonB(); this.screenParam = this.menuCursor; this.menuCursor = 0; this.screen = 'shopItemsMenu'; break;
      case 'shopItemsMenu': {
        const cat = this.screenParam || 0;
        if (cat === 0) this.buyShopItem(SHOP_ITEMS[this.menuCursor % SHOP_ITEMS.length].id);
        else if (cat === 1) this.buyOrEquipAccessory(ACCESSORIES[this.menuCursor % ACCESSORIES.length].id);
        else this.buyOrEquipRoom(ROOMS[this.menuCursor % ROOMS.length].id);
        break;
      }
      case 'glossaryHubMenu':
        soundEngine.playButtonB();
        if (this.menuCursor === 0) this.disciplineAction();
        else if (this.menuCursor === 1) { this.menuCursor = 0; this.screen = 'masksMenu'; }
        else if (this.menuCursor === 2) { this.screen = 'dailyQuestsMenu'; }
        else if (this.menuCursor === 3) { this.screenParam = 0; this.screen = 'glossaryPage'; }
        else if (this.menuCursor === 4) { this.screen = 'home'; this.selectedIcon = null; if (this.onOpenGlossaryModal) this.onOpenGlossaryModal(); }
        else if (this.menuCursor === 5) { this.menuCursor = 0; this.screen = 'shopCategoryMenu'; }
        else if (this.menuCursor === 6) { this.menuCursor = 0; this.screen = 'careSettingsMenu'; }
        else { this.toggleClockMode(); }
        break;
      case 'masksMenu':
        if (this.menuCursor === SPECIAL_MASKS.length) this.selectSpecialMask(null);
        else this.selectSpecialMask(SPECIAL_MASKS[this.menuCursor % SPECIAL_MASKS.length].id);
        break;
      case 'glossaryPage':
        soundEngine.playButtonB(); this.screenParam = ((this.screenParam || 0) + 1) % GLOSSARY_PAGES.length; break;
      case 'careSettingsMenu': this._execCareSettings(this.menuCursor); break;
      case 'miniGamePower': this.triggerPowerStrike(); break;
      case 'miniGameDodge': this.dodgePlayerX = 0.5; soundEngine.playButtonB(); break;
      case 'battleActive':
        if (this.turnPhase === 'player1Select' || this.turnPhase === 'player2Select') {
          this.selectTurnAction(BATTLE_ACTIONS[this.battleActionCursor % BATTLE_ACTIONS.length].id);
        }
        break;
      case 'battleResult': this.exitBattleToHome(); break;
    }
    this.emit();
  }

  pressButtonC() {
    switch (this.screen) {
      case 'starterSelect': soundEngine.playButtonA(); this.menuCursor = (this.menuCursor - 1 + RACES.length) % RACES.length; break;
      case 'clockMode': this.toggleClockMode(); break;
      case 'pomodoroMode': this.togglePomodoroMode(); break;
      case 'home':
        if (this.selectedIcon) { soundEngine.playButtonC(); this.selectedIcon = null; }
        else if (this.pet.stage !== 'egg' && !this.pet.activeWalk) { this.petAffectionAction(); }
        break;
      case 'glossaryPage': soundEngine.playButtonC(); this.menuCursor = 0; this.screen = 'glossaryHubMenu'; break;
      case 'shopItemsMenu': soundEngine.playButtonC(); this.menuCursor = 0; this.screen = 'shopCategoryMenu'; break;
      case 'walkDurationMenu': soundEngine.playButtonC(); this.menuCursor = 0; this.screen = 'walkZoneMenu'; break;
      case 'miniGameDodge': this.dodgePlayerX = Math.min(0.90, this.dodgePlayerX + 0.14); soundEngine.playButtonA(); break;
      case 'miniGameGuess': this.submitGuess(false); break;
      case 'battleTowerActive': this._handleTowerC(); break;
      case 'battleTowerLearnMove': this.confirmLearnTowerMove(4); break;
      case 'battleTowerFloorClear': soundEngine.playButtonC(); this.exitBattleTower(true); break;
      case 'battleTowerShop': soundEngine.playButtonC(); this.menuCursor = 0; this.screen = 'battleTowerFloorClear'; break;
      case 'battleTowerResetConfirm': soundEngine.playButtonC(); this.menuCursor = 0; this.screen = 'battleTowerMenu'; break;
      case 'battleActive':
        if (this.turnPhase === 'player1Select' || this.turnPhase === 'player2Select') {
          soundEngine.playButtonC(); this.tournamentCarryHP = null; this.screen = 'home'; this.selectedIcon = null;
          this.showBanner('Retirada del combate', 1.8);
        }
        break;
      case 'battleResult': this.exitBattleToHome(); break;
      case 'feedingAnimation': case 'evolutionSequence': break;
      default: soundEngine.playButtonC(); this.screen = 'home'; this.selectedIcon = null; this.menuCursor = 0;
    }
    this.emit();
  }

  // MARK: - Core Actions
  adoptStarterRace(raceId) {
    soundEngine.playVictory();
    const egg = createNewEgg(raceId, 1, 120);
    this.pets.push(egg);
    this.activePetIndex = this.pets.length - 1;
    this.registerDex(egg);
    this.screen = 'home'; this.selectedIcon = null;
    this.showBanner(`¡Huevo ${RACE_MAP[raceId].displayName} adoptado!`, 2.6);
    this.saveGame();
  }

  performLegacyRebirth(newRaceId) {
    const prev = this.pet;
    const child = createNewEgg(newRaceId, (prev.generation || 1) + 1, prev.bits + 80);
    child.towerBestFloor = prev.towerBestFloor;
    this.pets[this.activePetIndex] = child;
    this.unlockAchievement('legacyReborn');
    soundEngine.playEvolution();
    this.screen = 'home'; this.selectedIcon = null;
    this.showBanner(`✨ ¡Gen.${child.generation} heredero (+${(child.generation - 1) * 12}% stats)!`, 3.2);
    this.saveGame();
  }

  feedPet(foodId) {
    const f = FOODS.find(x => x.id === foodId);
    if (!f) return;
    const p = this.pet;
    const freeStock = this.foodStockCount(foodId);
    if (freeStock > 0) {
      this.foodStock[foodId] = freeStock - 1;
    } else {
      if (p.bits < f.cost) { soundEngine.playError(); this.showBanner(`Faltan Bits (${f.cost}B)`, 1.8); return; }
      p.bits -= f.cost;
    }
    p.hunger = Math.min(100, p.hunger + f.hunger);
    p.happiness = Math.min(100, p.happiness + f.happy);
    p.energy = Math.min(100, p.energy + f.energy);
    p.weight = Math.min(99, p.weight + f.weight);
    p.bonusATK += f.atk; p.bonusHP += f.hp; p.wantsAttention = false;
    if (foodId === 'protein') { p.proteinEaten += 1; p.recentSweetCount = Math.max(0, p.recentSweetCount - 1); }
    else if (foodId === 'mysticFruit') { p.mysticFruitEaten += 1; p.recentSweetCount = Math.max(0, p.recentSweetCount - 1); }
    else if (foodId === 'iceCream') { p.recentSweetCount += 1; if (p.recentSweetCount >= 4) { p.isSick = true; this.showBanner('¡Demasiados dulces! Se enfermó', 2.6); } }
    else { p.recentSweetCount = Math.max(0, p.recentSweetCount - 1); }
    p.secondsUntilNextPoop = Math.max(180, p.secondsUntilNextPoop - 90);
    this.grantExp(f.exp, true);
    this.gainBond(6);
    this.advanceDailyQuest('feedPet');
    soundEngine.playEat();
    this.feedAnimProgress = 0;
    this.screenParam = foodId;
    this.screen = 'feedingAnimation';
    this.selectedIcon = null;
    this.saveGame();
  }

  healPet() {
    const p = this.pet;
    if (p.isSick) {
      p.isSick = false; p.recentSweetCount = 0; p.happiness = Math.min(100, p.happiness + 15); p.wantsAttention = false;
      soundEngine.playHappy(); this.heartParticles = 3; this.heartTimer = 1.4;
      this.showBanner('¡Curado por completo!', 2.2); this.saveGame();
    } else if (this.itemCount('chronoCore') > 0) {
      this.addItem('chronoCore', -1); p.ageMinutes += 360;
      soundEngine.playLevelUp(); this.showBanner('¡Núcleo Crono! +6h edad evolutiva', 2.4);
      this.checkEvolutionTrigger(); this.saveGame();
    } else {
      soundEngine.playButtonB(); this.showBanner('¡Está sanísimo!', 1.6);
    }
    this.selectedIcon = null;
  }

  cleanPoop() {
    const p = this.pet;
    if (p.poopCount > 0) {
      p.poopCount = 0; this._dirtyAcc = 0; p.happiness = Math.min(100, p.happiness + 12); p.wantsAttention = false;
      this.cleanSweepProgress = 0.01; soundEngine.playClean();
      this.showBanner('¡Todo reluciente!', 2.0); this.saveGame();
    } else { soundEngine.playButtonB(); this.showBanner('¡Ya está limpio!', 1.5); }
    this.selectedIcon = null;
  }

  petAffectionAction() {
    if (this.pet.isSleeping) { this.showBanner('Shhh... está durmiendo', 1.4); return; }
    this.pet.happiness = Math.min(100, this.pet.happiness + 8);
    this.gainBond(10); this.advanceDailyQuest('petOrDiscipline');
    this.heartParticles = 3; this.heartTimer = 1.2;
    soundEngine.playHappy();
    this.showBanner(petPersonality(this.pet).quote, 2.2);
  }

  collectSurpriseEvent() {
    const evt = this.activeSurpriseEvent;
    this.activeSurpriseEvent = null;
    if (evt === 'bitChest') { this.pet.bits += 45; this.showBanner('🎁 ¡Cofre! +45 Bits', 2.4); }
    else if (evt === 'expStar') { this.grantExp(38, false); this.showBanner('⭐ ¡Estrella! +38 EXP', 2.4); }
    else { this.addFreeFood('mysticFruit', 1); this.showBanner('🍇 ¡Fruta Mística GRATIS!', 2.4); }
    soundEngine.playVictory(); this.saveGame();
  }

  toggleClockMode() {
    soundEngine.playButtonB();
    this.screen = this.screen === 'clockMode' ? 'home' : 'clockMode';
    this.selectedIcon = null;
  }

  togglePomodoroMode() {
    soundEngine.playButtonB();
    if (this.pomodoroRunning) { this.pomodoroRunning = false; this.screen = 'home'; this.showBanner('Pomodoro pausado', 1.8); }
    else { this.pomodoroRunning = true; this.pomodoroRemaining = 25 * 60; this.screen = 'pomodoroMode'; this.selectedIcon = null; }
  }

  get otherSlotPets() {
    return this.pets.map((p, index) => ({ index, pet: p })).filter(x => x.index !== this.activePetIndex && x.pet.stage !== 'egg');
  }

  startSlotVisit(partnerIndex) {
    this.visitingPetIndex = partnerIndex; this.visitTimeLeft = 45;
    this.pet.happiness = Math.min(100, this.pet.happiness + 14);
    this.gainBond(18); soundEngine.playHappy();
    this.screen = 'home'; this.selectedIcon = null;
    this.showBanner(`¡${petDisplayName(this.pets[partnerIndex])} vino de visita!`, 2.4);
  }

  get compatibleFusionPartners() {
    if (STAGE_META[this.pet.stage].idx < 2 || this.pet.fusionId) return [];
    return this.otherSlotPets.filter(x => STAGE_META[x.pet.stage].idx >= 2 && !x.pet.fusionId && x.pet.race !== this.pet.race);
  }

  performFusion(partnerIndex) {
    const partner = this.pets[partnerIndex];
    const recipe = findFusionRecipe(this.pet.race, partner.race);
    if (!recipe) return;
    const cost = this.itemCount('fusionCrystal') > 0 ? 0 : 120;
    if (cost > 0 && this.pet.bits < cost) { soundEngine.playError(); this.showBanner('Necesitas 120B o Cristal Fusión', 2.2); return; }
    if (cost === 0) this.addItem('fusionCrystal', -1); else this.pet.bits -= cost;
    this.pet.fusionId = recipe.id;
    this.pet.secondaryFusionRace = partner.race;
    this.pet.stage = 'mega';
    this.registerDex(this.pet);
    this.unlockAchievement('fusionAlch');
    this.recordMemory('🧬', `¡Fusión oculta desbloqueada: ${recipe.name}!`);
    soundEngine.playEvolution();
    this.evoSeq = { fromStage: 'champion', toStage: 'mega', branch: this.pet.branch, fusionId: recipe.id, timer: 0 };
    this.screen = 'evolutionSequence';
    this.saveGame();
  }

  upgradeSkill(nodeId) {
    const node = SKILL_NODES.find(n => n.id === nodeId);
    if (!node) return;
    const cur = petSkillRank(this.pet, nodeId);
    if (cur >= node.maxRank) { soundEngine.playError(); this.showBanner('¡Rango máximo!', 1.5); return; }
    if (this.pet.skillPoints <= 0) { soundEngine.playError(); this.showBanner('Sin SP (sube de nivel)', 1.8); return; }
    this.pet.skillPoints -= 1;
    this.pet.skills[nodeId] = cur + 1;
    soundEngine.playLevelUp();
    this.showBanner(`${node.title} Rango ${cur + 1}/${node.maxRank}`, 2.0);
    this.saveGame();
  }

  buyShopItem(id) {
    const item = SHOP_ITEM_MAP[id];
    if (!item || this.pet.bits < item.cost) { soundEngine.playError(); this.showBanner(`Faltan Bits (${item?.cost}B)`, 1.8); return; }
    this.pet.bits -= item.cost;
    this.addItem(id, 1);
    soundEngine.playHappy();
    this.showBanner(`¡+1 ${item.title}! (x${this.itemCount(id)})`, 2.0);
    this.saveGame();
  }

  buyOrEquipAccessory(id) {
    const acc = ACCESSORIES.find(a => a.id === id);
    if (!acc) return;
    if (!this.unlockedAccessories.has(id)) {
      if (this.pet.bits < acc.cost) { soundEngine.playError(); this.showBanner(`Faltan Bits (${acc.cost}B)`, 1.8); return; }
      this.pet.bits -= acc.cost; this.unlockedAccessories.add(id);
    }
    this.pet.accessory = id; soundEngine.playHappy(); this.showBanner(`Accesorio: ${acc.title}`, 2.0); this.saveGame();
  }

  buyOrEquipRoom(id) {
    const r = ROOMS.find(x => x.id === id);
    if (!r) return;
    if (!this.unlockedRooms.has(id)) {
      if (this.pet.bits < r.cost) { soundEngine.playError(); this.showBanner(`Faltan Bits (${r.cost}B)`, 1.8); return; }
      this.pet.bits -= r.cost; this.unlockedRooms.add(id);
    }
    this.settings.activeRoom = id; soundEngine.playHappy(); this.showBanner(`Fondo: ${r.title}`, 2.0); this.saveGame();
  }

  selectSpecialMask(maskId) {
    if (!maskId) {
      this.settings.activeSpecialMask = null; this.settings.customShell.enabled = false;
      soundEngine.playButtonB(); this.showBanner('Carcasa Lisa activada', 1.8); this.saveGame(); this.emit(); return;
    }
    const m = SPECIAL_MASKS.find(x => x.id === maskId);
    if (!m || !this.isMaskUnlocked(m)) { soundEngine.playError(); this.showBanner(`Bloqueada • ${m?.hint || ''}`, 2.2); return; }
    this.settings.activeSpecialMask = maskId; this.settings.customShell.enabled = false;
    soundEngine.playHappy(); this.showBanner(`Máscara: ${m.name}`, 2.0); this.saveGame(); this.emit();
  }

  selectCharm(charmId) {
    const c = KEYCHAIN_CHARMS.find(x => x.id === charmId);
    if (!c || !this.isCharmUnlocked(c)) { soundEngine.playError(); this.showBanner(`Bloqueado • ${c?.hint || ''}`, 2.2); return; }
    this.settings.activeCharm = charmId; if (charmId !== 'none') this.settings.showBeadedChain = true;
    soundEngine.playHappy(); this.showBanner(`Colgante: ${c.name}`, 2.0); this.saveGame(); this.emit();
  }

  selectPaperInsert(id) {
    const p = LCD_PAPERS.find(x => x.id === id);
    if (!p || !this.isPaperUnlocked(p)) { soundEngine.playError(); this.showBanner(`Bloqueada • ${p?.hint || ''}`, 2.2); return; }
    this.settings.activePaperInsertId = id; this.settings.showRetroLCDPaper = true;
    soundEngine.playButtonB(); this.showBanner(`Cartulina: ${p.name}`, 2.0); this.saveGame(); this.emit();
  }

  setCustomShellImage(dataURL) {
    this.customShellImageDataURL = dataURL;
    this.settings.customShell.hasImportedImage = !!dataURL;
    this.settings.customShell.enabled = true;
    try { if (dataURL) localStorage.setItem(CUSTOM_IMG_KEY, dataURL); else localStorage.removeItem(CUSTOM_IMG_KEY); } catch {}
    soundEngine.playVictory();
    this.showBanner(dataURL ? '¡Imagen PNG aplicada!' : 'Imagen quitada', 2.2);
    this.saveGame(); this.emit();
  }

  _execCareSettings(idx) {
    if (idx === 0) { this.disciplineAction(); }
    else if (idx === 1) {
      const ids = Object.keys(EVOLUTION_PACES);
      this.settings.evolutionPace = ids[(ids.indexOf(this.settings.evolutionPace) + 1) % ids.length];
      soundEngine.playButtonB(); this.showBanner(`Ritmo: ${EVOLUTION_PACES[this.settings.evolutionPace].shortName}`, 2.0);
    } else if (idx === 2) {
      if (this.onRequestRename) this.onRequestRename();
    } else if (idx === 3) {
      const i = LCD_MODES.findIndex(m => m.id === this.settings.lcdMode);
      this.settings.lcdMode = LCD_MODES[(i + 1) % LCD_MODES.length].id;
      soundEngine.playButtonB(); this.showBanner(`LCD: ${LCD_MODES[(i + 1) % LCD_MODES.length].name}`, 1.8);
    } else if (idx === 4) {
      const i = SHELL_FORMS.findIndex(f => f.id === this.settings.shellForm);
      this.settings.shellForm = SHELL_FORMS[(i + 1) % SHELL_FORMS.length].id;
      soundEngine.playButtonB(); this.showBanner(SHELL_FORMS[(i + 1) % SHELL_FORMS.length].name, 1.8);
    } else if (idx === 5) {
      const i = SHELL_SKINS.findIndex(s => s.id === this.settings.shellSkin);
      this.settings.shellSkin = SHELL_SKINS[(i + 1) % SHELL_SKINS.length].id;
      this.settings.activeSpecialMask = null; this.settings.customShell.enabled = false;
      soundEngine.playButtonB(); this.showBanner(SHELL_SKINS[(i + 1) % SHELL_SKINS.length].name, 1.8);
    } else {
      this.settings.soundEnabled = !this.settings.soundEnabled;
      soundEngine.isEnabled = this.settings.soundEnabled;
      this.showBanner(this.settings.soundEnabled ? 'Sonido: ON' : 'Sonido: OFF', 1.6);
    }
    this.saveGame();
  }

  // MARK: - Walk Expeditions (1h-3h)
  startWalk(zoneId, dur) {
    if (this.pet.isSleeping || this.pet.isSick) { soundEngine.playError(); this.showBanner('No puede pasear ahora', 2.0); return; }
    const now = Date.now();
    this.pet.activeWalk = { zone: zoneId, duration: dur.hours, startedAt: new Date(now).toISOString(), endsAt: new Date(now + dur.sec * 1000).toISOString() };
    this.screen = 'home'; this.selectedIcon = null;
    soundEngine.playHappy();
    const z = WALK_ZONES.find(x => x.id === zoneId);
    this.showBanner(`¡De paseo: ${z.title} (${dur.title})!`, 2.6);
    this.saveGame();
  }

  collectOrCancelWalk() {
    const w = this.pet.activeWalk;
    if (!w) return;
    const z = WALK_ZONES.find(x => x.id === w.zone) || WALK_ZONES[0];
    const d = WALK_DURATIONS.find(x => x.hours === w.duration) || WALK_DURATIONS[0];
    const done = Date.now() >= Date.parse(w.endsAt);
    const ratio = done ? 1.0 : Math.min(0.6, Math.max(0.15, (Date.now() - Date.parse(w.startedAt)) / Math.max(1, Date.parse(w.endsAt) - Date.parse(w.startedAt))));
    const mult = this.expAndBitsMultiplier(this.pet) * d.mult * ratio;
    const expGain = Math.max(8, Math.floor(z.baseExp * mult));
    const bitsGain = Math.max(6, Math.floor(z.baseBits * mult));
    this.pet.activeWalk = null;
    this.pet.bits += bitsGain;
    this.pet.happiness = Math.min(100, this.pet.happiness + 18);
    if (done) {
      this.pet.walksCompleted += 1;
      this.unlockAchievement('explorer');
      this.advanceDailyQuest('completeWalk');
      this.recordMemory('🧭', `Completó paseo en ${z.title} (+${expGain}XP, +${bitsGain}B)`);
    }
    this.grantExp(expGain, true);
    this.gainBond(done ? 22 : 8);
    soundEngine.playVictory();
    this.lastWalkResult = { zone: z.title, completed: done, expGain, bitsGain };
    this.screen = 'walkResult';
    this.saveGame();
  }

  // MARK: - 3 Mini-Games
  startMiniGame(idx) {
    soundEngine.playButtonB();
    if (idx === 0) {
      this.powerCursor = 0; this.powerDir = 1; this.powerRound = 1; this.powerScore = 0;
      this.powerLastResult = 'Pulsa B en el centro'; this.powerPauseTimer = 0;
      this.screen = 'miniGamePower';
    } else if (idx === 1) {
      this.dodgePlayerX = 0.5; this.dodgeObjects = []; this.dodgeScore = 0;
      this.dodgeLives = 3; this.dodgeTimeLeft = 18; this.dodgeSpawnTimer = 0.35; this.dodgeHitFlash = 0;
      this.screen = 'miniGameDodge';
    } else {
      this.guessRound = 1; this.guessWins = 0; this.guessPetFacing = 0;
      this.guessStatusText = '¿Izq (A) o Der (C)?'; this.guessRevealTimer = 0;
      this.screen = 'miniGameGuess';
    }
  }

  _updateMiniGamePower(dt) {
    if (this.powerPauseTimer > 0) {
      this.powerPauseTimer = Math.max(0, this.powerPauseTimer - dt);
      if (this.powerPauseTimer === 0) {
        if (this.powerRound >= 5) this._finishMiniGame('Medidor Fuerza', this.powerScore);
        else { this.powerRound += 1; this.powerLastResult = `Ronda ${this.powerRound}/5 • ¡B!`; }
      }
      return;
    }
    this.powerCursor += this.powerDir * dt * (1.25 + this.powerRound * 0.16);
    if (this.powerCursor >= 1) { this.powerCursor = 1; this.powerDir = -1; }
    else if (this.powerCursor <= 0) { this.powerCursor = 0; this.powerDir = 1; }
  }

  triggerPowerStrike() {
    if (this.powerPauseTimer > 0) return;
    const dist = Math.abs(this.powerCursor - 0.5);
    if (dist <= 0.09) { this.powerScore += 30; this.powerLastResult = '¡PERFECTO! +30'; soundEngine.playVictory(); }
    else if (dist <= 0.22) { this.powerScore += 16; this.powerLastResult = '¡BIEN! +16'; soundEngine.playHappy(); }
    else { this.powerScore += 4; this.powerLastResult = 'Casi... +4'; soundEngine.playError(); }
    this.powerPauseTimer = 0.72;
  }

  _updateMiniGameDodge(dt) {
    this.dodgeTimeLeft = Math.max(0, this.dodgeTimeLeft - dt);
    if (this.dodgeHitFlash > 0) this.dodgeHitFlash = Math.max(0, this.dodgeHitFlash - dt);
    this.dodgeSpawnTimer -= dt;
    if (this.dodgeSpawnTimer <= 0) {
      this.dodgeSpawnTimer = 0.42;
      this.dodgeObjects.push({ id: Math.random(), x: 0.12 + Math.random() * 0.76, y: 0.08, isStar: Math.random() < 0.42 });
    }
    const kept = [];
    for (const o of this.dodgeObjects) {
      o.y += dt * 0.58;
      if (o.y >= 0.74 && o.y <= 0.90 && Math.abs(o.x - this.dodgePlayerX) < 0.13) {
        if (o.isStar) { this.dodgeScore += 18; soundEngine.playHappy(); }
        else { this.dodgeLives -= 1; this.dodgeHitFlash = 0.35; soundEngine.playHit(); }
      } else if (o.y < 1.0) { kept.push(o); }
    }
    this.dodgeObjects = kept;
    if (this.dodgeLives <= 0 || this.dodgeTimeLeft <= 0) {
      this._finishMiniGame('Esquiva Meteoros', this.dodgeScore + this.dodgeLives * 12);
    }
  }

  submitGuess(left) {
    if (this.guessRevealTimer > 0) return;
    const dir = Math.random() < 0.5 ? -1 : 1;
    this.guessPetFacing = dir;
    const win = (left && dir === -1) || (!left && dir === 1);
    if (win) { this.guessWins += 1; this.guessStatusText = '¡ACERTASTE! ★'; soundEngine.playHappy(); }
    else { this.guessStatusText = '¡Fallaste!'; soundEngine.playError(); }
    this.guessRevealTimer = 0.78;
  }

  _advanceGuessRound() {
    if (this.guessRound >= 5) { this._finishMiniGame('Adivina Lado', this.guessWins * 26); return; }
    this.guessRound += 1; this.guessPetFacing = 0; this.guessStatusText = '¿Izq (A) o Der (C)?';
  }

  _finishMiniGame(name, score) {
    const mult = this.expAndBitsMultiplier(this.pet);
    const exp = Math.max(12, Math.floor((18 + score * 0.35) * mult));
    const bits = Math.max(8, Math.floor((12 + score * 0.25) * mult));
    this.pet.bits += bits;
    this.pet.happiness = Math.min(100, this.pet.happiness + 18);
    this.pet.energy = Math.max(8, this.pet.energy - 10);
    this.pet.miniGamesPlayed += 1;
    this.grantExp(exp, true); this.gainBond(12);
    this.advanceDailyQuest('playMiniGame');
    soundEngine.playVictory();
    this.screen = 'home'; this.selectedIcon = null;
    this.showBanner(`${name}: ${score}pt • +${exp}XP +${bits}B`, 3.0);
    this.saveGame();
    this.checkEvolutionTrigger();
  }

  // MARK: - Turn-Based Arena (VS AI, Cup 5R, My Slots, Local 2P)
  _makeArenaFighter(p, levelMult = 1.0) {
    const st = petGlobalStats(p);
    return {
      name: petDisplayName(p), race: p.race, secondaryRace: p.secondaryFusionRace, fusionId: p.fusionId,
      stage: p.stage, branch: p.branch, level: p.level,
      maxHP: Math.max(30, Math.floor(st.hp * levelMult)), hp: Math.max(30, Math.floor(st.hp * levelMult)),
      atk: Math.max(8, Math.floor(st.atk * levelMult)), def: Math.max(6, Math.floor(st.def * levelMult)),
      spd: Math.max(6, Math.floor(st.spd * levelMult)),
      energy: p.race === 'volt' ? 45 : 30, isGuarding: false, isCharged: false, isBurned: false,
      hurtFlashTimer: 0, lungeTimer: 0
    };
  }

  startBattleVSAI(diff) {
    const r = RACES[Math.floor(Math.random() * RACES.length)];
    const opp = createNewEgg(r.id); opp.stage = this.pet.stage === 'egg' ? 'rookie' : this.pet.stage;
    opp.branch = ['warrior', 'mystic', 'wild'][Math.floor(Math.random() * 3)]; opp.level = this.pet.level;
    this._launchArena({ type: 'vsAI', diff }, this._makeArenaFighter(this.pet), this._makeArenaFighter(opp, diff.mult));
  }

  startTournamentCup(round = 1) {
    const r = RACES[Math.floor(Math.random() * RACES.length)];
    const opp = createNewEgg(r.id); opp.stage = round >= 4 ? 'mega' : (round >= 2 ? 'champion' : 'rookie');
    opp.branch = ['warrior', 'mystic', 'wild'][round % 3]; opp.level = this.pet.level + round - 1;
    const f1 = this._makeArenaFighter(this.pet);
    if (round > 1 && this.tournamentCarryHP) f1.hp = Math.min(f1.maxHP, Math.max(10, this.tournamentCarryHP + Math.floor(f1.maxHP * 0.30)));
    this._launchArena({ type: 'cup', round }, f1, this._makeArenaFighter(opp, 0.85 + round * 0.10));
  }

  startBattleVSMySlot(slotIdx) {
    this._launchArena({ type: 'slot', slotIdx }, this._makeArenaFighter(this.pet), this._makeArenaFighter(this.pets[slotIdx]));
  }

  startBattleVSLocal2P(p2Race) {
    const opp = createNewEgg(p2Race); opp.stage = this.pet.stage === 'egg' ? 'rookie' : this.pet.stage;
    opp.branch = this.pet.branch; opp.level = this.pet.level;
    this._launchArena({ type: 'p2' }, this._makeArenaFighter(this.pet), this._makeArenaFighter(opp));
  }

  _launchArena(mode, f1, f2) {
    soundEngine.playSpecial();
    this.battleMode = mode; this.p1Fighter = f1; this.p2Fighter = f2;
    this.turnPhase = 'player1Select'; this.turnNumber = 1; this.battleActionCursor = 0;
    this.battleLogText = `Turno 1 • ¡Elige jugada!`;
    this.turnQueue = []; this.turnStepTimer = 0; this.battleResult = null;
    this.screen = 'battleActive'; this.selectedIcon = null;
  }

  useArenaItem(id) {
    if (this.turnPhase !== 'player1Select' || !this.p1Fighter || this.itemCount(id) <= 0) return;
    this.addItem(id, -1);
    if (id === 'hpPotion') {
      const h = Math.floor(this.p1Fighter.maxHP * 0.45);
      this.p1Fighter.hp = Math.min(this.p1Fighter.maxHP, this.p1Fighter.hp + h);
      this.battleLogText = `¡Poción HP! +${h} PS`;
    } else {
      this.p1Fighter.energy = Math.min(100, this.p1Fighter.energy + 65);
      this.battleLogText = '¡Batería! +65% EN';
    }
    soundEngine.playHappy(); this.saveGame(); this.emit();
  }

  selectTurnAction(act) {
    const active = this.turnPhase === 'player2Select' ? this.p2Fighter : this.p1Fighter;
    if (act === 'special' && active.energy < 100) { soundEngine.playError(); this.battleLogText = '¡Falta 100% Energía!'; return; }
    soundEngine.playButtonB();
    if (this.turnPhase === 'player1Select') {
      this.pendingP1Action = act;
      if (this.battleMode.type === 'p2') {
        this.turnPhase = 'player2Select'; this.battleActionCursor = 0; this.battleLogText = 'Turno J2 (J/K o clic)';
      } else {
        const aiAct = this.p2Fighter.energy >= 100 ? 'special' : (['attack', 'attack', 'guard', 'charge'][Math.floor(Math.random() * 4)]);
        this._queueArenaTurn(act, aiAct);
      }
    } else if (this.turnPhase === 'player2Select') {
      this._queueArenaTurn(this.pendingP1Action || 'attack', act);
    }
  }

  _queueArenaTurn(a1, a2) {
    const p1First = (a1 === 'guard' && a2 !== 'guard') || (a1 !== 'guard' && a2 !== 'guard' && this.p1Fighter.spd >= this.p2Fighter.spd);
    this.turnQueue = p1First ? [{ isP1: true, act: a1 }, { isP1: false, act: a2 }] : [{ isP1: false, act: a2 }, { isP1: true, act: a1 }];
    this.p1Fighter.isGuarding = false; this.p2Fighter.isGuarding = false;
    this.turnPhase = 'executingTurn'; this.turnStepTimer = 0.1;
  }

  _updateTurnBattle(dt) {
    if (this.p1Fighter) { this.p1Fighter.lungeTimer = Math.max(0, this.p1Fighter.lungeTimer - dt); this.p1Fighter.hurtFlashTimer = Math.max(0, this.p1Fighter.hurtFlashTimer - dt); }
    if (this.p2Fighter) { this.p2Fighter.lungeTimer = Math.max(0, this.p2Fighter.lungeTimer - dt); this.p2Fighter.hurtFlashTimer = Math.max(0, this.p2Fighter.hurtFlashTimer - dt); }
    if (this.turnPhase !== 'executingTurn') return;
    this.turnStepTimer -= dt;
    if (this.turnStepTimer > 0) return;

    if (this.p2Fighter.hp <= 0) { this._concludeArena(true); return; }
    if (this.p1Fighter.hp <= 0) { this._concludeArena(false); return; }

    if (!this.turnQueue.length) {
      this.turnNumber += 1; this.turnPhase = 'player1Select'; this.battleActionCursor = 0;
      this.battleLogText = `Turno ${this.turnNumber} • ¡Tu turno!`;
      return;
    }

    const step = this.turnQueue.shift();
    const atk = step.isP1 ? this.p1Fighter : this.p2Fighter;
    const def = step.isP1 ? this.p2Fighter : this.p1Fighter;

    if (step.act === 'guard') {
      atk.isGuarding = true;
      const heal = Math.floor(atk.maxHP * (atk.race === 'aqua' ? 0.24 : 0.16));
      atk.hp = Math.min(atk.maxHP, atk.hp + heal);
      atk.energy = Math.min(100, atk.energy + 18);
      soundEngine.playPerfectBlock();
      this.battleLogText = `${atk.name}: ¡GUARDIA (+${heal}PS)!`;
    } else if (step.act === 'charge') {
      atk.isCharged = true; atk.energy = Math.min(100, atk.energy + 45);
      soundEngine.playLevelUp();
      this.battleLogText = `${atk.name}: ¡CARGA (+45%EN)!`;
    } else {
      const isSpec = step.act === 'special';
      if (isSpec) atk.energy = 0; else atk.energy = Math.min(100, atk.energy + 25);
      const eff = typeEffectiveness(atk.race, def.race, def.secondaryRace);
      let dmg = Math.max(4, Math.floor((atk.atk * (isSpec ? 1.75 : 1.0) * (atk.isCharged ? 1.35 : 1.0) - def.def * 0.45) * eff * (0.9 + Math.random() * 0.2)));
      atk.isCharged = false;
      if (def.isGuarding) dmg = Math.max(2, Math.floor(dmg * 0.42));
      def.hp = Math.max(0, def.hp - dmg);
      atk.lungeTimer = 0.25; def.hurtFlashTimer = 0.25; this.screenShake = isSpec ? 0.25 : 0.1;
      if (atk.race === 'flora') atk.hp = Math.min(atk.maxHP, atk.hp + Math.max(2, Math.floor(dmg * 0.2)));
      if (isSpec) soundEngine.playSpecial(); else soundEngine.playHit();
      this.battleLogText = `${atk.name} ${isSpec ? '★ESPECIAL' : 'ataca'} (-${dmg})${eff >= 2 ? ' x2!' : ''}`;
    }
    this.turnStepTimer = 0.9;
  }

  _concludeArena(p1Won) {
    const m = this.expAndBitsMultiplier(this.pet);
    let exp = 30, bits = 18, cupRound = null, cupChamp = false;
    if (this.battleMode.type === 'vsAI') {
      exp = Math.floor((p1Won ? this.battleMode.diff.exp : 14) * m);
      bits = Math.floor((p1Won ? this.battleMode.diff.bits : 8) * m);
    } else if (this.battleMode.type === 'cup') {
      if (p1Won) {
        cupRound = this.battleMode.round;
        this.tournamentCarryHP = this.p1Fighter.hp;
        cupChamp = cupRound >= 5;
        exp = Math.floor((cupChamp ? 220 : 45 + cupRound * 15) * m);
        bits = Math.floor((cupChamp ? 180 : 30 + cupRound * 12) * m);
      } else { this.tournamentCarryHP = null; }
    }
    if (p1Won) { this.pet.wins += 1; this.pet.happiness = Math.min(100, this.pet.happiness + 18); if (cupChamp) { this.pet.cupTrophies += 1; this.unlockAchievement('cupWinner'); } }
    else { this.pet.losses += 1; }
    this.pet.bits += bits;
    const leveled = this.grantExp(exp, true);
    if (p1Won) { this.gainBond(14); this.advanceDailyQuest('winBattles'); soundEngine.playVictory(); } else soundEngine.playError();
    this.battleResult = { p1Won, oppName: this.p2Fighter.name, exp, bits, leveled, cupRound, cupChamp };
    this.screen = 'battleResult';
    this.saveGame();
  }

  exitBattleToHome() {
    soundEngine.playButtonB();
    if (this.battleResult && this.battleResult.cupRound && this.battleResult.cupRound < 5) {
      this.startTournamentCup(this.battleResult.cupRound + 1); return;
    }
    this.tournamentCarryHP = null; this.screen = 'home'; this.selectedIcon = null;
    this.checkEvolutionTrigger();
  }

  // MARK: - BATTLE TOWER RPG (1000+∞ — 100% 1:1 with macOS v6.0!)
  get towerCheckpointFloor() {
    const best = this.pets.length ? (this.pet.towerBestFloor || 0) : 0;
    return Math.max(1, Math.floor(best / 10) * 10 + 1);
  }

  towerPostBattlePrice(id) {
    if (id === 'hpPotion') return 25;
    if (id === 'energyCell') return 30;
    if (['antiParalyze', 'burnHeal', 'antidote', 'awakening'].includes(id)) return 15;
    return SHOP_ITEM_MAP[id]?.cost || 25;
  }

  startBattleTower(fromFloor) {
    if (!this.pets.length || this.pet.stage === 'egg') return;
    soundEngine.playSpecial();
    this.towerIsBeastChallenge = false;
    this.towerFloor = Math.max(1, fromFloor);
    this.towerSessionExp = 0; this.towerSessionBits = 0; this.towerSessionFloors = 0;
    this.pendingLearnMove = null;
    this._initTowerTeamState();
    this._spawnTowerFloor(this.towerFloor);
    this.screen = 'battleTowerActive';
  }

  startBattleTowerBeastChallenge() {
    if (!this.pets.length || this.pet.stage === 'egg') return;
    soundEngine.playSpecial();
    this.towerIsBeastChallenge = true;
    this.towerSessionExp = 0; this.towerSessionBits = 0; this.towerSessionFloors = 0;
    this.pendingLearnMove = null;
    this._initTowerTeamState();
    const champ = this.pets.filter(p => p.stage !== 'egg').sort((a, b) => (b.towerLevel || 1) - (a.towerLevel || 1))[0] || this.pet;
    this.towerFloor = Math.max(1, champ.towerLevel || 1);
    this.towerPlayer = this._makeTowerFighter(this.pet, true, false);
    const beast = this._makeTowerFighter(champ, true, false);
    beast.name = `BESTIA ${petDisplayName(champ).toUpperCase()}`;
    beast.maxHP = Math.floor(beast.maxHP * 1.15); beast.hp = beast.maxHP;
    this.towerEnemy = beast;
    this.towerSubMenu = 'root'; this.towerCursor = 0;
    this.towerPendingQueue = []; this.towerEndOfTurnChecked = false; this.towerStepTimer = 0;
    this.towerMessage = `¡Duelo vs tu ${beast.name} :N${beast.level}!`;
    this.screen = 'battleTowerActive';
  }

  _initTowerTeamState() {
    this.towerHPBySlot = {}; this.towerStatusBySlot = {};
    this.pets.forEach((p, i) => {
      if (p.stage === 'egg') return;
      if (!p.towerMoves || !p.towerMoves.length) p.towerMoves = starterMovesForRace(p.race);
      else p.towerMoves.forEach(m => { m.currentPP = m.maxPP; });
      this.towerHPBySlot[i] = petTowerRPGStats(p, false).hp;
      this.towerStatusBySlot[i] = { burned: false, paralyzed: false, poisoned: false };
    });
  }

  _makeTowerFighter(p, restorePP = false, isEnemy = false) {
    const st = petTowerRPGStats(p, isEnemy);
    const activeStage = isEnemy ? p.stage : petTowerStage(p);
    const activeBranch = isEnemy ? p.branch : petTowerBranch(p);
    const activeFusion = isEnemy ? p.fusionId : petTowerActiveFusionId(p);
    const moves = (p.towerMoves && p.towerMoves.length ? p.towerMoves : starterMovesForRace(p.race)).map(m => ({
      moveId: m.moveId, currentPP: restorePP ? m.maxPP : m.currentPP, maxPP: m.maxPP
    }));
    return {
      name: petDisplayName(p), race: p.race, secondaryRace: activeFusion ? p.secondaryFusionRace : null,
      fusionId: activeFusion, stage: activeStage, branch: activeBranch, level: p.towerLevel || 1,
      maxHP: st.hp, hp: st.hp, atk: st.atk, def: st.def, spd: st.spd,
      critBonus: petSkillRank(p, 'swiftReflex') * 3,
      isGuarding: false, isBurned: false, isParalyzed: false, isPoisoned: false, sleepTurns: 0,
      atkStage: 0, defStage: 0, towerMoves: moves, hurtFlashTimer: 0
    };
  }

  _spawnTowerFloor(floor) {
    const f1 = this._makeTowerFighter(this.pet, false, false);
    if (this.towerHPBySlot[this.activePetIndex] != null) f1.hp = Math.max(1, Math.min(f1.maxHP, this.towerHPBySlot[this.activePetIndex]));
    const st = this.towerStatusBySlot[this.activePetIndex];
    if (st) { f1.isBurned = st.burned; f1.isParalyzed = st.paralyzed; f1.isPoisoned = st.poisoned; }
    this.towerPlayer = f1;

    const isFoodBoss = floor % 10 === 0;
    const isMiniBoss = floor % 5 === 0;
    const isFloor1000 = floor === 1000;
    const rivalRace = RACES[Math.floor(Math.random() * RACES.length)].id;
    const rivalBranch = ['warrior', 'mystic', 'wild'][Math.floor(Math.random() * 3)];

    let stage = 'baby', fusionId = null;
    if (isFloor1000) { stage = 'mega'; fusionId = FUSION_RECIPES[Math.floor(Math.random() * FUSION_RECIPES.length)].id; }
    else if (floor <= 4) stage = 'baby';
    else if (floor === 5) stage = 'rookie';
    else if (floor <= 14) stage = (isFoodBoss || Math.random() * 100 < 35 + (floor - 5) * 6) ? 'rookie' : 'baby';
    else if (floor <= 34) stage = (isFoodBoss || Math.random() * 100 < Math.min(85, (floor - 14) * 5)) ? 'champion' : 'rookie';
    else if (floor <= 79) {
      stage = ((isFoodBoss && floor >= 50) || (floor >= 48 && Math.random() * 100 < Math.min(85, (floor - 45) * 3))) ? 'mega' : 'champion';
      if (isFoodBoss && floor >= 40) fusionId = FUSION_RECIPES[Math.floor(Math.random() * FUSION_RECIPES.length)].id;
    } else if (floor <= 199) {
      stage = 'mega';
      if (isFoodBoss || (floor >= 100 && Math.random() * 100 < 25)) fusionId = FUSION_RECIPES[Math.floor(Math.random() * FUSION_RECIPES.length)].id;
    } else {
      stage = 'mega';
      if (isFoodBoss || isMiniBoss || Math.random() * 100 < 42) fusionId = FUSION_RECIPES[Math.floor(Math.random() * FUSION_RECIPES.length)].id;
    }

    const enemyLvl = Math.max(1, floor + (isFloor1000 ? 6 : (isFoodBoss ? 1 : 0)));
    const ep = createNewEgg(rivalRace);
    ep.stage = stage; ep.branch = rivalBranch; ep.fusionId = fusionId; ep.towerLevel = enemyLvl;
    if (fusionId && FUSION_MAP[fusionId]) ep.secondaryFusionRace = FUSION_MAP[fusionId].raceA === rivalRace ? FUSION_MAP[fusionId].raceB : FUSION_MAP[fusionId].raceA;

    const eMoves = starterMovesForRace(rivalRace);
    for (const lvl of [3, 6, 10, 15, 22, 32, 45, 70, 100]) {
      if (enemyLvl >= lvl) {
        const lm = learnableMoveAtLevel(rivalRace, lvl);
        if (lm) {
          const eq = { moveId: lm.id, currentPP: lm.maxPP, maxPP: lm.maxPP };
          if (eMoves.length < 4) eMoves.push(eq); else eMoves[eMoves.length - 1] = eq;
        }
      }
    }
    ep.towerMoves = eMoves;

    const f2 = this._makeTowerFighter(ep, true, true);
    const normalMult = floor <= 10 ? 0.88 : (floor <= 50 ? 0.92 : 0.95);
    const bossMult = (isFloor1000 ? 1.28 : (isFoodBoss ? 1.10 : (isMiniBoss ? 1.03 : normalMult))) * (fusionId ? 0.92 : 1.0);
    f2.maxHP = Math.max(18, Math.floor(f2.maxHP * bossMult)); f2.hp = f2.maxHP;
    f2.atk = Math.max(6, Math.floor(f2.atk * bossMult));
    f2.def = Math.max(5, Math.floor(f2.def * bossMult));
    if (isFloor1000) f2.name = `EMPERADOR ${f2.name.toUpperCase()}`;
    else if (isFoodBoss) f2.name = `★${f2.name.toUpperCase()}`;

    this.towerEnemy = f2;
    this.towerSubMenu = 'root'; this.towerCursor = 0;
    this.towerPendingQueue = []; this.towerEndOfTurnChecked = false; this.towerStepTimer = 0;
    const inf = floor > 1000 ? ' ∞' : '';
    const evoTag = fusionId ? 'Fusión' : STAGE_META[stage].title;
    this.towerMessage = isFoodBoss ? `¡JEFE P${floor}${inf} (${evoTag}): ${f2.name}!` : `P${floor}${inf} (${evoTag}): ¡${f2.name}!`;
  }

  get availableTowerSwitchSlots() {
    return this.pets.map((p, index) => {
      if (index === this.activePetIndex || p.stage === 'egg') return null;
      const maxHP = petTowerRPGStats(p, false).hp;
      const hp = this.towerHPBySlot[index] ?? maxHP;
      return hp > 0 ? { index, pet: p, hp, maxHP } : null;
    }).filter(Boolean);
  }

  _handleTowerA() {
    if (this.towerSubMenu === 'root') { soundEngine.playButtonA(); this.towerCursor = (this.towerCursor + 1) % 4; }
    else if (this.towerSubMenu === 'moves') { soundEngine.playButtonA(); this.towerCursor = (this.towerCursor + 1) % Math.max(1, this.towerPlayer?.towerMoves.length || 1); }
    else if (this.towerSubMenu === 'items') { soundEngine.playButtonA(); this.towerCursor = (this.towerCursor + 1) % TOWER_COMBAT_ITEM_IDS.length; }
    else if (this.towerSubMenu === 'switchPet') { const a = this.availableTowerSwitchSlots; if (a.length) { soundEngine.playButtonA(); this.towerCursor = (this.towerCursor + 1) % a.length; } }
  }

  _handleTowerB() {
    if (this.towerSubMenu === 'root') this.selectTowerRootOption(TOWER_ROOT_OPTIONS[this.towerCursor % 4].id);
    else if (this.towerSubMenu === 'moves') this.executeTowerPlayerMove(this.towerCursor);
    else if (this.towerSubMenu === 'items') this.useTowerItem(TOWER_COMBAT_ITEM_IDS[this.towerCursor % TOWER_COMBAT_ITEM_IDS.length]);
    else if (this.towerSubMenu === 'switchPet') {
      const a = this.availableTowerSwitchSlots;
      if (a[this.towerCursor]) this.switchTowerActivePet(a[this.towerCursor].index);
      else { this.towerSubMenu = 'root'; this.towerCursor = 0; }
    }
  }

  _handleTowerC() {
    if (['moves', 'items', 'switchPet'].includes(this.towerSubMenu)) {
      soundEngine.playButtonC(); this.towerSubMenu = 'root'; this.towerCursor = 0;
    } else if (this.towerSubMenu === 'root') {
      soundEngine.playButtonC(); this.exitBattleTower(false);
    }
  }

  selectTowerRootOption(optId) {
    soundEngine.playButtonB();
    if (optId === 'fight') { this.towerSubMenu = 'moves'; this.towerCursor = 0; }
    else if (optId === 'petSwitch') {
      if (!this.availableTowerSwitchSlots.length) { soundEngine.playError(); this.towerMessage = '¡Sin otros slots listos!'; }
      else { this.towerSubMenu = 'switchPet'; this.towerCursor = 0; }
    } else if (optId === 'items') { this.towerSubMenu = 'items'; this.towerCursor = 0; }
    else { this.exitBattleTower(false); }
  }

  executeTowerPlayerMove(idx) {
    const p = this.towerPlayer, e = this.towerEnemy;
    if (!p || !e || !p.towerMoves[idx]) return;
    if (p.towerMoves[idx].currentPP <= 0) { soundEngine.playError(); this.towerMessage = `¡Sin PP en ${getTowerMove(p.towerMoves[idx].moveId).name}!`; return; }
    soundEngine.playButtonB();
    const eIdx = this._chooseSmartTowerAIMove(e, p);
    const pm = getTowerMove(p.towerMoves[idx].moveId);
    const em = getTowerMove(e.towerMoves[eIdx]?.moveId);
    const pPri = (pm.effect === 'priority' || pm.effect === 'boostDefHeal' ? 1000 : 0) + (p.isParalyzed ? p.spd / 2 : p.spd);
    const ePri = (em.effect === 'priority' || em.effect === 'boostDefHeal' ? 1000 : 0) + (e.isParalyzed ? e.spd / 2 : e.spd);
    this.towerPendingQueue = pPri >= ePri ? [{ isPlayer: true, idx }, { isPlayer: false, idx: eIdx }] : [{ isPlayer: false, idx: eIdx }, { isPlayer: true, idx }];
    p.isGuarding = false; e.isGuarding = false;
    this.towerEndOfTurnChecked = false;
    this.towerSubMenu = 'animating'; this.towerStepTimer = 0.06;
  }

  _chooseSmartTowerAIMove(enemy, player) {
    if (!enemy.towerMoves.length) return 0;
    if (enemy.hp / enemy.maxHP < 0.35) {
      const h = enemy.towerMoves.findIndex(m => ['healSelf', 'boostDefHeal'].includes(getTowerMove(m.moveId).effect) && m.currentPP > 0);
      if (h >= 0 && Math.random() < 0.45) return h;
    }
    if (player.sleepTurns <= 0) {
      const s = enemy.towerMoves.findIndex(m => getTowerMove(m.moveId).effect === 'sleep' && m.currentPP > 0);
      if (s >= 0 && Math.random() < 0.30) return s;
    }
    let best = 0, bestS = -1;
    enemy.towerMoves.forEach((eq, i) => {
      if (eq.currentPP <= 0) return;
      const m = getTowerMove(eq.moveId);
      if (m.effect === 'sleep' && player.sleepTurns > 0) return;
      const eff = typeEffectiveness(m.element, player.race, player.secondaryRace);
      const sc = (m.power > 0 ? m.power * eff : 34) * (0.85 + Math.random() * 0.3);
      if (sc > bestS) { bestS = sc; best = i; }
    });
    return best;
  }

  useTowerItem(id) {
    const p = this.towerPlayer, e = this.towerEnemy;
    if (!p || !e) return;
    if (this.itemCount(id) <= 0) { soundEngine.playError(); this.towerMessage = `¡Sin ${SHOP_ITEM_MAP[id].title}!`; return; }

    if (id === 'hpPotion') {
      if (p.hp >= p.maxHP) { soundEngine.playError(); this.towerMessage = '¡PS ya al máximo!'; return; }
      this.addItem(id, -1);
      const h = Math.max(14, Math.floor(p.maxHP * 0.50));
      p.hp = Math.min(p.maxHP, p.hp + h); this.towerMessage = `¡Poción HP! +${h} PS`;
    } else if (id === 'energyCell') {
      this.addItem(id, -1);
      p.towerMoves.forEach(m => { m.currentPP = Math.min(m.maxPP, m.currentPP + 5); });
      this.pet.towerMoves = p.towerMoves; this.towerMessage = '¡Batería PP! +5 PP a todos';
    } else if (id === 'antiParalyze') {
      if (!p.isParalyzed) { soundEngine.playError(); this.towerMessage = '¡No está paralizado!'; return; }
      this.addItem(id, -1); p.isParalyzed = false; this.towerMessage = '¡Antiparalizante! Curó PAR';
    } else if (id === 'burnHeal') {
      if (!p.isBurned) { soundEngine.playError(); this.towerMessage = '¡No está quemado!'; return; }
      this.addItem(id, -1); p.isBurned = false; this.towerMessage = '¡Antiquemar! Curó QUE';
    } else if (id === 'antidote') {
      if (!p.isPoisoned) { soundEngine.playError(); this.towerMessage = '¡No está envenenado!'; return; }
      this.addItem(id, -1); p.isPoisoned = false; this.towerMessage = '¡Antídoto! Curó VEN';
    } else if (id === 'awakening') {
      if (p.sleepTurns <= 0) { soundEngine.playError(); this.towerMessage = '¡No está dormido!'; return; }
      this.addItem(id, -1); p.sleepTurns = 0; this.towerMessage = `¡Despertar! ¡${p.name} despertó!`;
    } else return;

    this.towerHPBySlot[this.activePetIndex] = p.hp;
    this.towerStatusBySlot[this.activePetIndex] = { burned: p.isBurned, paralyzed: p.isParalyzed, poisoned: p.isPoisoned };
    soundEngine.playHappy();
    this.towerEndOfTurnChecked = false;
    this.towerPendingQueue = [{ isPlayer: false, idx: this._chooseSmartTowerAIMove(e, p) }];
    this.towerSubMenu = 'animating'; this.towerStepTimer = 0.78;
    this.saveGame();
  }

  switchTowerActivePet(slotIdx) {
    if (!this.pets[slotIdx] || slotIdx === this.activePetIndex) return;
    if (this.towerPlayer) {
      this.towerHPBySlot[this.activePetIndex] = this.towerPlayer.hp;
      this.towerStatusBySlot[this.activePetIndex] = { burned: this.towerPlayer.isBurned, paralyzed: this.towerPlayer.isParalyzed, poisoned: this.towerPlayer.isPoisoned };
      this.pet.towerMoves = this.towerPlayer.towerMoves;
    }
    this.activePetIndex = slotIdx;
    const sw = this._makeTowerFighter(this.pet, false, false);
    sw.hp = Math.max(1, Math.min(sw.maxHP, this.towerHPBySlot[slotIdx] ?? sw.maxHP));
    const st = this.towerStatusBySlot[slotIdx];
    if (st) { sw.isBurned = st.burned; sw.isParalyzed = st.paralyzed; sw.isPoisoned = st.poisoned; }
    this.towerPlayer = sw;
    soundEngine.playHappy();
    this.towerEndOfTurnChecked = false;
    this.towerPendingQueue = [{ isPlayer: true, switchedName: sw.name }, { isPlayer: false, idx: this._chooseSmartTowerAIMove(this.towerEnemy, sw) }];
    this.towerSubMenu = 'animating'; this.towerStepTimer = 0.08;
  }

  _stageMult(s) { return s >= 0 ? 1 + s * 0.25 : 1 / (1 - s * 0.25); }

  _updateBattleTower(dt) {
    this.towerPlayerAttackAnim = Math.max(0, this.towerPlayerAttackAnim - dt);
    this.towerEnemyAttackAnim = Math.max(0, this.towerEnemyAttackAnim - dt);
    if (this.towerPlayer) this.towerPlayer.hurtFlashTimer = Math.max(0, this.towerPlayer.hurtFlashTimer - dt);
    if (this.towerEnemy) this.towerEnemy.hurtFlashTimer = Math.max(0, this.towerEnemy.hurtFlashTimer - dt);
    if (this.towerSubMenu !== 'animating') return;

    this.towerStepTimer -= dt;
    if (this.towerStepTimer > 0) return;

    if (this.towerEnemy && this.towerEnemy.hp <= 0) { this._handleTowerFloorVictory(); return; }
    if (this.towerPlayer && this.towerPlayer.hp <= 0) { this._handleTowerPlayerFainted(); return; }

    if (!this.towerPendingQueue.length) {
      if (!this.towerEndOfTurnChecked) {
        this.towerEndOfTurnChecked = true;
        const msgs = [];
        for (const [f, isP] of [[this.towerEnemy, false], [this.towerPlayer, true]]) {
          if (!f || f.hp <= 0) continue;
          if (f.isBurned) { const d = Math.max(2, Math.floor(f.maxHP * 0.08)); f.hp = Math.max(0, f.hp - d); msgs.push(`${f.name} QUE(-${d})`); }
          if (f.isPoisoned && f.hp > 0) { const d = Math.max(2, Math.floor(f.maxHP * 0.10)); f.hp = Math.max(0, f.hp - d); msgs.push(`${f.name} VEN(-${d})`); }
          if (isP) this.towerHPBySlot[this.activePetIndex] = f.hp;
        }
        if (msgs.length) {
          soundEngine.playHit(); this.towerMessage = `¡Estado! ${msgs.join(' • ')}`; this.towerStepTimer = 0.85; return;
        }
      }
      this.towerSubMenu = 'root'; this.towerCursor = 0;
      this.towerMessage = `P${this.towerFloor} • ¿Qué hará ${this.towerPlayer?.name}?`;
      return;
    }

    const step = this.towerPendingQueue.shift();
    if (step.switchedName) { this.towerMessage = `¡Adelante, ${step.switchedName}!`; this.towerStepTimer = 0.75; return; }
    const actor = step.isPlayer ? this.towerPlayer : this.towerEnemy;
    const target = step.isPlayer ? this.towerEnemy : this.towerPlayer;
    if (!actor || !target || !actor.towerMoves[step.idx]) return;

    if (actor.sleepTurns > 0) {
      actor.sleepTurns -= 1;
      if (actor.sleepTurns > 0) { soundEngine.playError(); this.towerMessage = `¡${actor.name} está dormido... Zzz!`; this.towerStepTimer = 0.82; return; }
    }
    if (actor.isParalyzed && Math.random() < 0.25) {
      soundEngine.playError(); this.towerMessage = `¡${actor.name} está paralizado!`; this.towerStepTimer = 0.78; return;
    }

    actor.towerMoves[step.idx].currentPP = Math.max(0, actor.towerMoves[step.idx].currentPP - 1);
    const mv = getTowerMove(actor.towerMoves[step.idx].moveId);

    if (mv.power === 0) {
      if (mv.effect === 'sleep') {
        if (target.sleepTurns > 0) this.towerMessage = `¡${target.name} ya está dormido!`;
        else if (Math.random() < 0.78) { target.sleepTurns = 2 + Math.floor(Math.random() * 2); soundEngine.playSpecial(); this.towerMessage = `¡${actor.name}: ${mv.name}! ¡${target.name} se durmió!`; }
        else { soundEngine.playError(); this.towerMessage = `¡${actor.name} usó ${mv.name}, pero falló!`; }
      } else if (mv.effect === 'boostAtk') {
        actor.atkStage = Math.min(4, actor.atkStage + 1); soundEngine.playLevelUp(); this.towerMessage = `¡${actor.name} usa ${mv.name}! ¡ATK sube!`;
      } else if (mv.effect === 'boostDefHeal') {
        actor.isGuarding = true; actor.defStage = Math.min(4, actor.defStage + 1);
        const h = Math.max(4, Math.floor(actor.maxHP * (actor.race === 'aqua' ? 0.30 : 0.22)));
        actor.hp = Math.min(actor.maxHP, actor.hp + h); soundEngine.playPerfectBlock(); this.towerMessage = `¡${actor.name}: GUARDIA +DEF +${h}PS!`;
      } else if (mv.effect === 'healSelf') {
        const h = Math.max(8, Math.floor(actor.maxHP * 0.48));
        actor.hp = Math.min(actor.maxHP, actor.hp + h); soundEngine.playHappy(); this.towerMessage = `¡${actor.name} recupera +${h} PS!`;
      }
      this.towerStepTimer = 0.88;
    } else {
      const effAtk = actor.atk * this._stageMult(actor.atkStage) * (actor.isBurned ? 0.80 : 1.0);
      const effDef = Math.max(1, target.def * this._stageMult(target.defStage));
      const stab = (mv.element === actor.race || mv.element === actor.secondaryRace) ? 1.25 : 1.0;
      const tEff = typeEffectiveness(mv.element, target.race, target.secondaryRace);
      const crit = Math.random() * 100 < (10 + actor.critBonus + (mv.effect === 'highCrit' ? 25 : 0) + (actor.race === 'umbra' ? 15 : 0));
      const lvlF = (2 * actor.level / 5) + 2;
      const base = ((lvlF * mv.power * (effAtk / effDef)) / 24) + 2;
      let dmg = Math.max(3, Math.floor(base * stab * tEff * (crit ? 1.45 : 1.0) * (0.92 + Math.random() * 0.14)));
      if (target.isGuarding) dmg = Math.max(2, Math.floor(dmg * 0.45));
      target.hp = Math.max(0, target.hp - dmg);
      target.hurtFlashTimer = 0.24;
      if (step.isPlayer) this.towerPlayerAttackAnim = 0.26; else this.towerEnemyAttackAnim = 0.26;
      if (mv.power >= 120) soundEngine.playSpecial(); else soundEngine.playHit();

      let extra = tEff >= 2 ? ' ¡SÚPER EFICAZ!' : (tEff <= 0.5 ? ' Poco eficaz...' : (crit ? ' ¡CRÍTICO!' : ''));
      if (target.hp > 0) {
        if (mv.effect === 'burn' && !target.isBurned && Math.random() < 0.35) { target.isBurned = true; extra += ' ¡Quemado!'; }
        else if (mv.effect === 'paralyze' && !target.isParalyzed && Math.random() < 0.35) { target.isParalyzed = true; extra += ' ¡Paralizado!'; }
        else if (mv.effect === 'poison' && !target.isPoisoned && Math.random() < 0.40) { target.isPoisoned = true; extra += ' ¡Envenenado!'; }
        else if (mv.effect === 'sleep' && target.sleepTurns <= 0 && Math.random() < 0.35) { target.sleepTurns = 2 + Math.floor(Math.random() * 2); extra += ' ¡Dormido!'; }
        else if (mv.effect === 'lowerDef' && target.defStage > -2) { target.defStage -= 1; extra += ' -DEF'; }
      }
      if (mv.effect === 'drain') {
        const h = Math.max(3, Math.floor(dmg * 0.45));
        actor.hp = Math.min(actor.maxHP, actor.hp + h); extra += ` +${h}PS`;
      }
      this.towerMessage = `¡${actor.name}: ${mv.name} (-${dmg})!${extra}`;
      this.towerStepTimer = 0.98;
    }

    if (step.isPlayer) {
      this.towerHPBySlot[this.activePetIndex] = actor.hp;
      this.towerStatusBySlot[this.activePetIndex] = { burned: actor.isBurned, paralyzed: actor.isParalyzed, poisoned: actor.isPoisoned };
      this.pet.towerMoves = actor.towerMoves;
    } else {
      this.towerHPBySlot[this.activePetIndex] = target.hp;
      this.towerStatusBySlot[this.activePetIndex] = { burned: target.isBurned, paralyzed: target.isParalyzed, poisoned: target.isPoisoned };
    }
  }

  _handleTowerFloorVictory() {
    const floor = this.towerFloor;
    const isFood = !this.towerIsBeastChallenge && floor % 10 === 0;
    const isBoss = !this.towerIsBeastChallenge && floor % 5 === 0;
    const p = this.pet;
    if (this.towerPlayer) p.towerMoves = this.towerPlayer.towerMoves;
    const prevStage = petTowerStage(p);
    const prevSpecies = petTowerSpeciesName(p);

    // Balanced RPG EXP with anti-farming
    const baseExp = 24 + floor * 11.5 + (floor * floor) / 28 + (isFood ? 35 : (isBoss ? 15 : 0));
    const delta = (p.towerLevel || 1) - floor;
    const scale = delta > 3 ? Math.max(0.35, 1 - (delta - 3) * 0.07) : (delta < -2 ? Math.min(1.18, 1 + (-delta - 2) * 0.04) : 1.0);
    const expGain = Math.max(12, Math.round(baseExp * scale));
    p.towerExp = (p.towerExp || 0) + expGain;
    let learnedMove = null, leveledUp = false;
    while (p.towerExp >= petTowerExpToNext(p)) {
      p.towerExp -= petTowerExpToNext(p);
      p.towerLevel = (p.towerLevel || 1) + 1;
      leveledUp = true;
      const cand = learnableMoveAtLevel(p.race, p.towerLevel);
      if (cand && !p.towerMoves.some(m => m.moveId === cand.id)) {
        if (p.towerMoves.length < 4) p.towerMoves.push({ moveId: cand.id, currentPP: cand.maxPP, maxPP: cand.maxPP });
        else learnedMove = cand;
      }
    }
    const evolved = STAGE_META[petTowerStage(p)].idx > STAGE_META[prevStage].idx;

    // Balanced Bits reduced to 80%
    const rawBits = (10 + floor * 1.4 + Math.sqrt(floor) * 3.2 + (isFood ? 18 : (isBoss ? 6 : 0))) * this.expAndBitsMultiplier(p);
    const cap = isFood ? 220 : 160;
    const sharedBits = Math.max(1, Math.floor(Math.min(cap, rawBits) * 0.80));
    p.bits += sharedBits;

    const notes = [];
    if (!this.towerIsBeastChallenge) {
      p.towerTotalFloorsCleared = (p.towerTotalFloorsCleared || 0) + 1;
      if (floor > (p.towerBestFloor || 0)) p.towerBestFloor = floor;
      if (floor >= 20) this.unlockAchievement('towerLegend');
      if (isFood) {
        const pool = ['ramen', 'protein', 'mysticFruit', 'vitaminX'];
        const won = FOODS.find(f => f.id === pool[((floor / 10) - 1) % pool.length]);
        const cnt = floor >= 100 ? 2 : 1;
        this.addFreeFood(won.id, cnt);
        notes.push(`🎁 +${cnt} ${won.name} GRATIS!`);
        this.recordMemory('🏰', `Superó Piso ${floor} de la Torre (Nv.T ${p.towerLevel}) y ganó ${won.name}`);
        p.towerMoves.forEach(m => { m.currentPP = m.maxPP; });
      }
    } else { notes.push('¡Venciste a tu Bestia de Torre!'); }

    this.advanceDailyQuest('winBattles');
    this.towerSessionExp += expGain; this.towerSessionBits += sharedBits; this.towerSessionFloors += 1;

    // Post-victory HP rule: restore UP TO 80% ONLY if below 80%
    const newMaxHP = petTowerRPGStats(p, false).hp;
    const cap80 = Math.max(1, Math.floor(newMaxHP * 0.80));
    const prevHP = Math.min(newMaxHP, this.towerPlayer?.hp ?? newMaxHP);
    if (prevHP < cap80) {
      this.towerHPBySlot[this.activePetIndex] = cap80;
      this.towerLastHealNote = `PS curados al 80% (${cap80}/${newMaxHP})`;
    } else {
      this.towerHPBySlot[this.activePetIndex] = prevHP;
      this.towerLastHealNote = `PS ≥80% (${prevHP}/${newMaxHP} • no cura)`;
    }
    for (const [k, hp] of Object.entries(this.towerHPBySlot)) {
      const idx = Number(k);
      if (idx !== this.activePetIndex && this.pets[idx] && hp > 0) {
        const bCap = Math.max(1, Math.floor(petTowerRPGStats(this.pets[idx], false).hp * 0.80));
        if (hp < bCap) this.towerHPBySlot[idx] = bCap;
      }
    }

    let sum = `+${expGain} XP Torre • +${sharedBits}B (80%)`;
    if (evolved) {
      sum += `\n✨ ¡EVO TORRE: ${prevSpecies} → ${petTowerSpeciesName(p)} (${STAGE_META[petTowerStage(p)].title})!`;
      this.recordMemory('✨', `Evolucionó en Torre a ${petTowerSpeciesName(p)} (solo en Torre)`);
    } else if (leveledUp) {
      sum += `\n▲ ¡NV. TORRE ${p.towerLevel}! (Global sin cambios)`;
    }
    if (notes.length) sum += '\n' + notes.join(' • ');
    this.towerLastFloorSummary = sum;

    if (evolved) soundEngine.playEvolution(); else soundEngine.playVictory();
    this.saveGame();

    if (learnedMove) {
      this.pendingLearnMove = learnedMove;
      const adv = evaluateMoveReplacement(learnedMove, p.towerMoves, p.race, petTowerActiveFusionId(p) ? p.secondaryFusionRace : null);
      this.menuCursor = adv.recommendedSlotIndex;
      this.screen = 'battleTowerLearnMove';
    } else if (this.towerIsBeastChallenge) {
      this.exitBattleTower(true);
    } else {
      this.menuCursor = 0; this.screen = 'battleTowerFloorClear';
    }
  }

  confirmLearnTowerMove(replaceIdx) {
    const nm = this.pendingLearnMove;
    this.pendingLearnMove = null;
    if (nm && replaceIdx >= 0 && replaceIdx < 4) {
      const eq = { moveId: nm.id, currentPP: nm.maxPP, maxPP: nm.maxPP };
      if (replaceIdx < this.pet.towerMoves.length) this.pet.towerMoves[replaceIdx] = eq;
      else this.pet.towerMoves.push(eq);
      soundEngine.playLevelUp(); this.showBanner(`¡Aprendió ${nm.name}!`, 2.4); this.saveGame();
    } else if (nm) {
      soundEngine.playButtonC(); this.showBanner(`No aprendió ${nm.name}`, 1.8);
    }
    this.menuCursor = 0;
    this.screen = this.towerIsBeastChallenge ? 'home' : 'battleTowerFloorClear';
  }

  _handleTowerPlayerFainted() {
    this.towerHPBySlot[this.activePetIndex] = 0;
    if (this.availableTowerSwitchSlots.length) {
      soundEngine.playError(); this.towerMessage = `¡${petDisplayName(this.pet)} cayó! Elige relevo:`;
      this.towerSubMenu = 'switchPet'; this.towerCursor = 0; return;
    }
    soundEngine.playError(); this.exitBattleTower(false);
  }

  buyTowerPostBattleItem(id) {
    const price = this.towerPostBattlePrice(id);
    if (this.pet.bits < price) { soundEngine.playError(); this.showBanner(`Faltan Bits (tienes ${this.pet.bits}B)`, 1.8); return; }
    this.pet.bits -= price;
    this.addItem(id, 1);
    soundEngine.playHappy();
    this.showBanner(`¡+1 ${SHOP_ITEM_MAP[id].title}! (x${this.itemCount(id)})`, 1.8);
    this.saveGame();
  }

  resetBattleTowerProgress() {
    const p = this.pet;
    p.towerLevel = 1; p.towerExp = 0; p.towerBestFloor = 0; p.towerTotalFloorsCleared = 0;
    p.towerMoves = starterMovesForRace(p.race);
    p.bits = 0;
    this.towerFloor = 1; this.towerSessionExp = 0; this.towerSessionBits = 0; this.towerSessionFloors = 0;
    this.towerHPBySlot = {}; this.towerStatusBySlot = {}; this.pendingLearnMove = null;
    this.menuCursor = 0; this.screen = 'battleTowerMenu';
    soundEngine.playError();
    this.showBanner('¡Torre reiniciada: Nv.T 1, movs. base y 0B!', 2.8);
    this.saveGame();
  }

  advanceToNextTowerFloor() {
    this.towerFloor += 1;
    this._spawnTowerFloor(this.towerFloor);
    this.screen = 'battleTowerActive';
  }

  exitBattleTower(won) {
    const f = this.towerSessionFloors;
    this.screen = 'home'; this.selectedIcon = null;
    if (this.towerIsBeastChallenge) this.showBanner(won ? `¡Venciste a tu Bestia! +${this.towerSessionBits}B` : 'Tu Bestia fue demasiado fuerte...', 3.0);
    else if (f > 0) this.showBanner(`Torre: ${f} pisos • Nv.T ${this.pet.towerLevel} • +${this.towerSessionBits}B`, 3.4);
    else this.showBanner('Saliste de la Torre de Batalla', 1.8);
    this.towerIsBeastChallenge = false;
    this.saveGame();
  }

  formatSeconds(total) {
    const s = Math.max(0, Math.floor(total));
    const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), sec = s % 60;
    if (h > 0) return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}:${String(sec).padStart(2, '0')}`;
    return `${String(m).padStart(2, '0')}:${String(sec).padStart(2, '0')}`;
  }
}
