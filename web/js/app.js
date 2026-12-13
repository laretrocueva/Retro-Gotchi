// Retro-Gotchi Multiplatform Entrypoint (Web / PWA / Tauri Windows & Linux / Capacitor Android)
import { RetroGotchiEngine } from './engine.js';
import { LCDRenderer } from './lcd-view.js';
import { ModalsController } from './modals.js';
import { SHELL_SKIN_MAP, SPECIAL_MASKS, KEYCHAIN_CHARMS, LCD_MODE_MAP } from './models.js';

const isTauri = typeof window !== 'undefined' && Boolean(window.__TAURI_INTERNALS__ || window.__TAURI__);
if (isTauri) document.documentElement.classList.add('tauri-transparent');

const engine = new RetroGotchiEngine();
const lcdRoot = document.getElementById('lcdScreen');
const modalRoot = document.getElementById('modalRoot');
const shellEl = document.getElementById('deviceShell');
const shellMaskArt = document.getElementById('shellMaskArt');
const shellPngImg = document.getElementById('shellPngImg');
const bezelEl = document.getElementById('lcdBezel');
const logoEl = document.getElementById('shellLogo');
const lcdTagEl = document.getElementById('lcdModeBadge');
const charmEl = document.getElementById('charmBadge');
const chainEl = document.getElementById('beadedChain');
const btnEls = [document.getElementById('btnA'), document.getElementById('btnB'), document.getElementById('btnC')];

const lcd = new LCDRenderer(engine, lcdRoot);
const modals = new ModalsController(engine, modalRoot);

engine.onOpenGlossaryModal = () => modals.openGlossary('profile');
engine.onOpenStudioModal = () => modals.openStudio('masks');
engine.onRequestRename = () => {
  const cur = engine.pet.customName || '';
  const name = prompt('Bautiza a tu mascota (máx 12 caracteres):', cur);
  if (name !== null) { engine.pet.customName = name.trim().slice(0, 12); engine.saveGame(); engine.emit(); }
};

function updateShellVisuals() {
  const s = engine.settings;
  const cs = s.customShell;
  const skin = SHELL_SKIN_MAP[s.shellSkin] || SHELL_SKIN_MAP.atomicPurple;
  const mask = (!cs.enabled && s.activeSpecialMask) ? SPECIAL_MASKS.find(m => m.id === s.activeSpecialMask) : null;

  shellEl.dataset.form = s.shellForm || 'classicOval';
  document.getElementById('deviceWrapper').dataset.size = s.displaySize || 'medium';

  const topCol = cs.enabled ? cs.topHex : (mask ? mask.top : skin.top);
  const botCol = cs.enabled ? cs.bottomHex : (mask ? mask.bottom : skin.bottom);
  const bezCol = cs.enabled ? cs.bezelHex : (mask ? mask.bezel : skin.bezel);
  const btnCol = cs.enabled ? cs.buttonHex : skin.btn;
  const logoCol = cs.enabled ? cs.logoHex : (mask ? '#ffffff' : skin.logo);

  shellEl.style.background = `linear-gradient(155deg, ${topCol}, ${botCol})`;
  bezelEl.style.background = bezCol;
  logoEl.style.color = logoCol;
  btnEls.forEach(b => { b.style.setProperty('--btn-col', btnCol); });

  const mode = LCD_MODE_MAP[s.lcdMode] || LCD_MODE_MAP.color;
  lcdTagEl.textContent = mode.id === 'color' ? 'CLR' : (mode.id === 'dmgDotMatrix' ? 'DMG' : (mode.id === 'gbPocket' ? 'PKT' : 'RET'));

  // Illustrated special mask overlay
  shellMaskArt.dataset.pattern = mask ? mask.pattern : '';
  shellMaskArt.style.opacity = mask ? '1' : '0';

  // Custom imported PNG strictly clipped inside the shell silhouette!
  if (cs.enabled && cs.hasImportedImage && engine.customShellImageDataURL) {
    shellPngImg.src = engine.customShellImageDataURL;
    shellPngImg.style.display = 'block';
    shellPngImg.style.opacity = String(cs.imageOpacity ?? 0.92);
    shellPngImg.style.transform = `translate(${cs.imageOffsetX || 0}px, ${cs.imageOffsetY || 0}px) scale(${cs.imageZoom || 1})`;
  } else {
    shellPngImg.style.display = 'none';
  }

  // Chain & Keychain Charm
  chainEl.style.display = s.showBeadedChain ? 'flex' : 'none';
  const ch = KEYCHAIN_CHARMS.find(c => c.id === s.activeCharm);
  if (ch && ch.id !== 'none') {
    charmEl.textContent = ch.emoji;
    charmEl.style.display = 'flex';
  } else {
    charmEl.style.display = 'none';
  }
}

engine.subscribe(() => {
  updateShellVisuals();
  lcd.render();
});
updateShellVisuals();
lcd.render();

// Physical Shell Buttons A / B / C
document.getElementById('btnA').onclick = () => engine.pressButtonA();
document.getElementById('btnB').onclick = () => engine.pressButtonB();
document.getElementById('btnC').onclick = () => engine.pressButtonC();

// Quick Toolbar Buttons
document.getElementById('tbStudio').onclick = () => modals.openStudio('masks');
document.getElementById('tbGlossary').onclick = () => modals.openGlossary('profile');
document.getElementById('tbTower').onclick = () => {
  if (engine.pets.length && engine.pet.stage !== 'egg') { engine.menuCursor = 0; engine.screen = 'battleTowerMenu'; engine.selectedIcon = null; engine.emit(); }
};
document.getElementById('tbScold').onclick = () => engine.disciplineAction();
document.getElementById('tbSize').onclick = () => {
  const sizes = ['small', 'medium', 'large'];
  engine.settings.displaySize = sizes[(sizes.indexOf(engine.settings.displaySize) + 1) % sizes.length];
  engine.saveGame(); engine.emit();
};
document.getElementById('tbSound').onclick = () => {
  engine.settings.soundEnabled = !engine.settings.soundEnabled;
  engine.showBanner(engine.settings.soundEnabled ? 'Sonido: ON' : 'Sonido: OFF', 1.4);
  engine.saveGame(); engine.emit();
};

// Keyboard Shortcuts (1:1 with macOS!)
window.addEventListener('keydown', (ev) => {
  if (modals.activeModal) { if (ev.key === 'Escape') modals.close(); return; }
  if (ev.target && ['INPUT', 'TEXTAREA'].includes(ev.target.tagName)) return;
  const k = ev.key.toLowerCase();
  if (k === 'arrowleft' || k === 'a') { ev.preventDefault(); engine.pressButtonA(); }
  else if (k === ' ' || k === 'enter' || k === 'b') { ev.preventDefault(); engine.pressButtonB(); }
  else if (k === 'arrowright' || k === 'escape' || k === 'c') { ev.preventDefault(); engine.pressButtonC(); }
  else if (k === 'j' && engine.screen === 'battleActive' && engine.turnPhase === 'player2Select') { engine.pressButtonA(); }
  else if (k === 'k' && engine.screen === 'battleActive' && engine.turnPhase === 'player2Select') { engine.pressButtonB(); }
});

// Tauri Desktop Frameless Window Dragging (Windows & Linux floating desktop pet!)
if (isTauri) {
  shellEl.addEventListener('mousedown', (ev) => {
    if (ev.target.closest('button, #lcdScreen, input')) return;
    const invoke = window.__TAURI_INTERNALS__?.invoke || window.__TAURI__?.core?.invoke;
    if (invoke) invoke('plugin:window|start_dragging').catch(() => {});
  });
}

// Register PWA Service Worker when served over HTTP(S)
if ('serviceWorker' in navigator && location.protocol.startsWith('http')) {
  navigator.serviceWorker.register('./sw.js').catch(() => {});
}
