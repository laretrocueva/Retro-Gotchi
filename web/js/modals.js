// 1:1 Studio Modal (11 Masks, 50 LCD Papers, 8 Charms, PNG Workshop) & Glossary Modal (Evolutions, 15 Fusions, Type Chart, Pet Profile + Export/Import Save)
import {
  RACES, RACE_MAP, STAGE_META, FUSION_RECIPES, ACHIEVEMENTS, SPECIAL_MASKS,
  KEYCHAIN_CHARMS, LCD_PAPERS, MOVE_ELEMENTS, typeEffectiveness, SKILL_NODES,
  getTowerMove, petDisplayName, petSpeciesName, petTowerSpeciesName, petTowerStage,
  petTowerEvoProgress, petSkillRank, petBondLevel, petPersonality, petNextEvoText,
  DAILY_QUEST_KINDS, SHELL_FORMS, SHELL_SKINS, LCD_MODES
} from './models.js';
import { getFusionSpriteRows, getFusionPalette, renderSpriteDataURL } from './sprite-renderer.js';

function esc(s) {
  return String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

export class ModalsController {
  constructor(engine, modalRoot) {
    this.engine = engine;
    this.root = modalRoot;
    this.activeModal = null; // 'studio' | 'glossary' | null
    this.studioTab = 'masks';
    this.glossaryTab = 'profile';
  }

  openStudio(tab = 'masks') { this.activeModal = 'studio'; this.studioTab = tab; this.render(); }
  openGlossary(tab = 'profile') { this.activeModal = 'glossary'; this.glossaryTab = tab; this.render(); }
  close() { this.activeModal = null; this.root.innerHTML = ''; this.root.classList.remove('open'); }

  render() {
    if (!this.activeModal) { this.root.classList.remove('open'); this.root.innerHTML = ''; return; }
    this.root.classList.add('open');
    if (this.activeModal === 'studio') this._renderStudio();
    else this._renderGlossary();
  }

  _renderStudio() {
    const e = this.engine, cs = e.settings.customShell;
    const unlMasks = SPECIAL_MASKS.filter(m => e.isMaskUnlocked(m)).length;
    const unlPapers = LCD_PAPERS.filter(p => e.isPaperUnlocked(p)).length;
    const unlCharms = KEYCHAIN_CHARMS.filter(c => e.isCharmUnlocked(c)).length;

    let body = '';
    if (this.studioTab === 'masks') {
      body = `
        <div class="studio-bar">
          <div><b>Formato:</b> ${SHELL_FORMS.map(f => `<button class="chip ${e.settings.shellForm === f.id ? 'active' : ''}" data-form="${f.id}">${f.name}</button>`).join('')}</div>
          <div><b>Pantalla LCD:</b> ${LCD_MODES.map(m => `<button class="chip ${e.settings.lcdMode === m.id ? 'active' : ''}" data-lcd="${m.id}">${m.name}</button>`).join('')}</div>
          <div><b>Colores Lisos:</b> ${SHELL_SKINS.map(s => `<button class="swatch ${!e.settings.activeSpecialMask && !cs.enabled && e.settings.shellSkin === s.id ? 'active' : ''}" data-skin="${s.id}" title="${s.name}" style="background:linear-gradient(135deg,${s.top},${s.bottom})"></button>`).join('')}</div>
        </div>
        <div class="card-grid">${SPECIAL_MASKS.map(m => {
          const unl = e.isMaskUnlocked(m), act = e.settings.activeSpecialMask === m.id && !cs.enabled;
          return `<button class="studio-card ${act ? 'active' : ''} ${unl ? '' : 'locked'}" data-mask="${m.id}">
            <div class="mask-preview" style="background:linear-gradient(145deg,${m.top},${m.bottom});border-color:${m.bezel}">${unl ? '🎨' : '🔒'}</div>
            <b>${esc(m.name)}</b><small>${unl ? (act ? '★ Activa' : 'Clic para aplicar') : esc(m.hint)}</small>
          </button>`;
        }).join('')}</div>`;
    } else if (this.studioTab === 'papers') {
      body = `
        <div class="studio-bar"><label><input type="checkbox" id="chkPaper" ${e.settings.showRetroLCDPaper ? 'checked' : ''}/> Mostrar cartulina impresa de fondo LCD</label></div>
        <div class="card-grid small">${LCD_PAPERS.map(p => {
          const unl = e.isPaperUnlocked(p), act = e.settings.activePaperInsertId === p.id;
          return `<button class="studio-card ${act ? 'active' : ''} ${unl ? '' : 'locked'}" data-paper="${p.id}">
            <div class="paper-swatch" style="background:linear-gradient(135deg,${p.c1},${p.c2})">${unl ? `#${p.id}` : '🔒'}</div>
            <b>${esc(p.name)}</b><small>${unl ? (act ? '★ Activa' : p.style) : esc(p.hint)}</small>
          </button>`;
        }).join('')}</div>`;
    } else if (this.studioTab === 'charms') {
      body = `
        <div class="studio-bar"><label><input type="checkbox" id="chkChain" ${e.settings.showBeadedChain ? 'checked' : ''}/> Mostrar cadena cromada de bolas</label></div>
        <div class="card-grid">${KEYCHAIN_CHARMS.map(c => {
          const unl = e.isCharmUnlocked(c), act = e.settings.activeCharm === c.id;
          return `<button class="studio-card ${act ? 'active' : ''} ${unl ? '' : 'locked'}" data-charm="${c.id}">
            <div class="charm-icon">${unl ? c.emoji : '🔒'}</div>
            <b>${esc(c.name)}</b><small>${unl ? (act ? '★ Equipado' : 'Clic para equipar') : esc(c.hint)}</small>
          </button>`;
        }).join('')}</div>`;
    } else {
      body = `
        <div class="workshop-box">
          <h4>1. Imagen Personalizada (PNG / JPG — Anime, Fan-Art, Foto)</h4>
          <div class="row-gap">
            <label class="btn-primary">Importar PNG / JPG...<input type="file" id="pngFileInput" accept="image/*" hidden/></label>
            <button class="btn-secondary" id="btnClearPng">Quitar Imagen</button>
          </div>
          <div class="sliders">
            <label>Zoom <input type="range" id="slZoom" min="0.5" max="2.5" step="0.05" value="${cs.imageZoom}"/></label>
            <label>Mover X <input type="range" id="slOffX" min="-120" max="120" step="2" value="${cs.imageOffsetX}"/></label>
            <label>Mover Y <input type="range" id="slOffY" min="-120" max="120" step="2" value="${cs.imageOffsetY}"/></label>
            <label>Opacidad <input type="range" id="slOpa" min="0.1" max="1" step="0.05" value="${cs.imageOpacity}"/></label>
          </div>
          <h4>2. Colores de Carcasa, Bisel y Botones</h4>
          <div class="color-row">
            <label>Sup <input type="color" id="colTop" value="${cs.topHex}"/></label>
            <label>Inf <input type="color" id="colBot" value="${cs.bottomHex}"/></label>
            <label>Bisel <input type="color" id="colBez" value="${cs.bezelHex}"/></label>
            <label>Botones <input type="color" id="colBtn" value="${cs.buttonHex}"/></label>
            <label>Logo <input type="color" id="colLog" value="${cs.logoHex}"/></label>
          </div>
          <button class="btn-primary" id="btnApplyCustom">★ ACTIVAR MI CARCASA PERSONALIZADA</button>
        </div>`;
    }

    this.root.innerHTML = `<div class="modal-card">
      <div class="modal-head">
        <div>
          <h3>🎨 ESTUDIO DE PERSONALIZACIÓN RETRO-GOTCHI</h3>
          <small>Máscaras ${unlMasks}/11 • Cartulinas ${unlPapers}/50 • Colgantes ${unlCharms}/8 • Taller PNG</small>
        </div>
        <button class="modal-close" id="btnModalClose">✕</button>
      </div>
      <div class="modal-tabs">
        <button class="tab ${this.studioTab === 'masks' ? 'active' : ''}" data-stab="masks">Máscaras (11)</button>
        <button class="tab ${this.studioTab === 'papers' ? 'active' : ''}" data-stab="papers">Cartulinas (50)</button>
        <button class="tab ${this.studioTab === 'charms' ? 'active' : ''}" data-stab="charms">Colgantes (8)</button>
        <button class="tab ${this.studioTab === 'workshop' ? 'active' : ''}" data-stab="workshop">Taller + PNG</button>
      </div>
      <div class="modal-body">${body}</div>
    </div>`;

    this._bindStudioEvents();
  }

  _bindStudioEvents() {
    const e = this.engine, cs = e.settings.customShell;
    this.root.querySelector('#btnModalClose').onclick = () => this.close();
    this.root.querySelectorAll('[data-stab]').forEach(b => b.onclick = () => { this.studioTab = b.dataset.stab; this.render(); });
    this.root.querySelectorAll('[data-form]').forEach(b => b.onclick = () => { e.settings.shellForm = b.dataset.form; e.saveGame(); e.emit(); this.render(); });
    this.root.querySelectorAll('[data-lcd]').forEach(b => b.onclick = () => { e.settings.lcdMode = b.dataset.lcd; e.saveGame(); e.emit(); this.render(); });
    this.root.querySelectorAll('[data-skin]').forEach(b => b.onclick = () => { e.settings.shellSkin = b.dataset.skin; e.settings.activeSpecialMask = null; cs.enabled = false; e.saveGame(); e.emit(); this.render(); });
    this.root.querySelectorAll('[data-mask]').forEach(b => b.onclick = () => { e.selectSpecialMask(b.dataset.mask); this.render(); });
    this.root.querySelectorAll('[data-paper]').forEach(b => b.onclick = () => { e.selectPaperInsert(Number(b.dataset.paper)); this.render(); });
    this.root.querySelectorAll('[data-charm]').forEach(b => b.onclick = () => { e.selectCharm(b.dataset.charm); this.render(); });

    const chkP = this.root.querySelector('#chkPaper');
    if (chkP) chkP.onchange = () => { e.settings.showRetroLCDPaper = chkP.checked; e.saveGame(); e.emit(); };
    const chkC = this.root.querySelector('#chkChain');
    if (chkC) chkC.onchange = () => { e.settings.showBeadedChain = chkC.checked; e.saveGame(); e.emit(); };

    const pngIn = this.root.querySelector('#pngFileInput');
    if (pngIn) pngIn.onchange = () => {
      const f = pngIn.files?.[0]; if (!f) return;
      const reader = new FileReader();
      reader.onload = () => { e.setCustomShellImage(reader.result); this.render(); };
      reader.readAsDataURL(f);
    };
    const clrPng = this.root.querySelector('#btnClearPng');
    if (clrPng) clrPng.onclick = () => { e.setCustomShellImage(null); this.render(); };

    const bindSlide = (id, key) => {
      const el = this.root.querySelector(id);
      if (el) el.oninput = () => { cs[key] = parseFloat(el.value); cs.enabled = true; e.saveGame(); e.emit(); };
    };
    bindSlide('#slZoom', 'imageZoom'); bindSlide('#slOffX', 'imageOffsetX'); bindSlide('#slOffY', 'imageOffsetY'); bindSlide('#slOpa', 'imageOpacity');
    const bindCol = (id, key) => {
      const el = this.root.querySelector(id);
      if (el) el.oninput = () => { cs[key] = el.value; cs.enabled = true; e.saveGame(); e.emit(); };
    };
    bindCol('#colTop', 'topHex'); bindCol('#colBot', 'bottomHex'); bindCol('#colBez', 'bezelHex'); bindCol('#colBtn', 'buttonHex'); bindCol('#colLog', 'logoHex');
    const applyBtn = this.root.querySelector('#btnApplyCustom');
    if (applyBtn) applyBtn.onclick = () => { cs.enabled = true; e.saveGame(); e.emit(); e.showBanner('¡Carcasa personalizada activa!', 2.2); };
  }

  _renderGlossary() {
    const e = this.engine, p = e.pet;
    let body = '';
    if (this.glossaryTab === 'profile') {
      const evo = petTowerEvoProgress(p);
      body = `
        <div class="profile-card">
          <h4>${esc(petDisplayName(p))} (${esc(petSpeciesName(p))}) — Nv.${p.level} • ${STAGE_META[p.stage].title}</h4>
          <p>Gen.${p.generation || 1} • ❤️ Vínculo Nv.${petBondLevel(p)}/10 • Personalidad: <b>${petPersonality(p).title}</b> — <em>"${petPersonality(p).quote}"</em></p>
          <p>Próx. evolución real: <b>${petNextEvoText(p, e.settings.evolutionPace)}</b> (Edad: ${Math.floor(p.ageMinutes || 0)} min)</p>
          <div class="row-gap">
            <button class="btn-primary" id="btnRenamePet">Renombrar Mascota</button>
            <button class="btn-secondary" id="btnExportSave">Exportar save.json</button>
            <label class="btn-secondary">Importar save.json<input type="file" id="importSaveInput" accept=".json" hidden/></label>
          </div>
        </div>
        <div class="profile-card">
          <h4>🏰 TORRE DE BATALLA RPG • NV. TORRE ${p.towerLevel || 1} • FORMA: ${esc(petTowerSpeciesName(p).toUpperCase())} (${STAGE_META[petTowerStage(p)].title})</h4>
          <p>Evolución independiente en Torre: Cría (Nv.1) → Novato (Nv.7) → Campeón (Nv.20) → Mega/Fusión (Nv.45) • ${esc(evo.hint)}</p>
          <div class="moves-grid">${(p.towerMoves || []).map(eq => {
            const mv = getTowerMove(eq.moveId), el = MOVE_ELEMENTS[mv.element];
            return `<div class="move-chip"><span class="el-pill" style="background:${el.color}">${el.label}</span><b>${esc(mv.name)}</b><small>Pot:${mv.power} • PP:${eq.currentPP}/${eq.maxPP}</small></div>`;
          }).join('')}</div>
        </div>
        <div class="profile-card">
          <h4>DIARIO DE RECUERDOS (${(p.memories || []).length})</h4>
          ${(p.memories || []).length ? p.memories.slice(0, 12).map(m => `<div class="mem-row">${m.icon} <small>${new Date(m.date).toLocaleString()}</small> ${esc(m.text)}</div>`).join('') : '<small>Aún no hay recuerdos registrados.</small>'}
        </div>`;
    } else if (this.glossaryTab === 'types') {
      body = `
        <div class="profile-card">
          <h4>TABLA DE TIPOS RPG — TORRE DE BATALLA (×2.0 / ×0.5 • STAB ×1.25)</h4>
          <p>Los ataques del mismo tipo que tu mascota infligen +25% STAB. Contra fusiones de doble tipo se multiplican ambos (¡hasta ×4.0!).</p>
          ${RACES.map(r => {
            const strong = RACES.filter(d => typeEffectiveness(r.id, d.id) >= 1.5).map(d => d.shortTag).join(', ');
            const weak = RACES.filter(d => typeEffectiveness(r.id, d.id) <= 0.6).map(d => d.shortTag).join(', ');
            return `<div class="type-row">
              <span class="el-pill" style="background:${r.accentColor}">${r.shortTag}</span>
              <span class="ok"><b>×2.0:</b> ${strong}</span>
              <span class="bad"><b>×0.5:</b> ${weak}</span>
            </div>`;
          }).join('')}
        </div>
        <div class="profile-card">
          <h4>PASIVAS RACIALES Y LOGROS (${e.unlockedAchievements.size}/${ACHIEVEMENTS.length})</h4>
          ${RACES.map(r => `<div class="type-row"><span class="el-pill" style="background:${r.accentColor}">${r.shortTag}</span><b>${esc(r.passiveName)}</b><small>${esc(r.passiveDesc)}</small></div>`).join('')}
          <div class="card-grid small" style="margin-top:10px">${ACHIEVEMENTS.map(a => {
            const done = e.unlockedAchievements.has(a.id);
            return `<div class="studio-card ${done ? 'active' : 'locked'}"><div>${done ? '🏆' : '🔒'}</div><b>${esc(a.title)}</b><small>${esc(a.desc)}</small></div>`;
          }).join('')}</div>
        </div>`;
    } else {
      body = `
        <div class="card-grid">${FUSION_RECIPES.map(f => {
          const unl = e.discoveredDex.has(`fusion_${f.id}`);
          const url = renderSpriteDataURL(getFusionSpriteRows(f.spriteStyle, 0), getFusionPalette(f), 'color', 56, { silhouetteOnly: !unl });
          return `<div class="studio-card ${unl ? 'active' : 'locked'}">
            <img src="${url}" class="pixel-img" width="52" height="52"/>
            <b>${unl ? esc(f.name) : '??? (Oculta)'}</b>
            <small>${unl ? esc(f.title) : 'Receta: ' + esc(f.hint)}</small>
            <small class="accent">${unl ? '★ ' + esc(f.specialMove) : 'Doble Pasiva'}</small>
          </div>`;
        }).join('')}</div>`;
    }

    this.root.innerHTML = `<div class="modal-card">
      <div class="modal-head">
        <div><h3>📖 GLOSARIO, TABLA DE TIPOS Y FUSIONES</h3><small>Retro-Dex descubierta: ${e.discoveredDex.size} formas</small></div>
        <button class="modal-close" id="btnModalClose">✕</button>
      </div>
      <div class="modal-tabs">
        <button class="tab ${this.glossaryTab === 'profile' ? 'active' : ''}" data-gtab="profile">Mi Mascota y Save</button>
        <button class="tab ${this.glossaryTab === 'types' ? 'active' : ''}" data-gtab="types">Tabla Tipos y Logros</button>
        <button class="tab ${this.glossaryTab === 'fusions' ? 'active' : ''}" data-gtab="fusions">15 Fusiones Ocultas</button>
      </div>
      <div class="modal-body">${body}</div>
    </div>`;

    this.root.querySelector('#btnModalClose').onclick = () => this.close();
    this.root.querySelectorAll('[data-gtab]').forEach(b => b.onclick = () => { this.glossaryTab = b.dataset.gtab; this.render(); });
    const ren = this.root.querySelector('#btnRenamePet');
    if (ren) ren.onclick = () => {
      const name = prompt('Nuevo nombre para tu mascota (máx 12 caracteres):', p.customName || '');
      if (name !== null) { p.customName = name.trim().slice(0, 12); e.saveGame(); e.emit(); this.render(); }
    };
    const expBtn = this.root.querySelector('#btnExportSave');
    if (expBtn) expBtn.onclick = () => {
      const blob = new Blob([e.exportSaveJSON()], { type: 'application/json' });
      const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = 'retro-gotchi-save.json'; a.click();
    };
    const impIn = this.root.querySelector('#importSaveInput');
    if (impIn) impIn.onchange = () => {
      const f = impIn.files?.[0]; if (!f) return;
      f.text().then(txt => { if (e.importSaveJSON(txt)) this.render(); else alert('Archivo JSON no válido.'); });
    };
  }
}
