// 1:1 Pixel-Art Sprite & Palette Renderer (Subpixel-seam-free integer snapping!)
import { SPRITES } from './sprites-data.js';
import { LCD_MODE_MAP, STAGE_META, FUSION_MAP } from './models.js';

function rgb(r, g, b) {
  return `rgb(${Math.round(r * 255)},${Math.round(g * 255)},${Math.round(b * 255)})`;
}

export function getSpritePalette(race, branch = 'mystic', stage = 'rookie') {
  const wild = STAGE_META[stage].idx >= 3 && branch === 'wild';
  const mystic = STAGE_META[stage].idx >= 3 && branch === 'mystic';

  switch (race) {
    case 'pyro':
      if (mystic) return { primary: rgb(1, .48, .14), secondary: rgb(.85, .22, .14), accent: rgb(1, .90, .34), highlight: rgb(1, .98, .84), outline: rgb(.20, .06, .04) };
      if (wild)   return { primary: rgb(.78, .16, .14), secondary: rgb(.32, .10, .12), accent: rgb(1, .56, .10), highlight: rgb(1, .88, .45), outline: rgb(.12, .04, .05) };
      return { primary: rgb(.96, .34, .16), secondary: rgb(.72, .14, .08), accent: rgb(1, .82, .20), highlight: rgb(1, .95, .72), outline: rgb(.18, .05, .04) };
    case 'aqua':
      if (mystic) return { primary: rgb(.22, .76, .96), secondary: rgb(.12, .46, .78), accent: rgb(.84, .96, 1), highlight: rgb(.98, .84, .96), outline: rgb(.06, .14, .26) };
      if (wild)   return { primary: rgb(.16, .38, .68), secondary: rgb(.10, .18, .38), accent: rgb(.22, .98, .74), highlight: rgb(.76, 1, .92), outline: rgb(.04, .08, .18) };
      return { primary: rgb(.18, .64, .98), secondary: rgb(.09, .36, .72), accent: rgb(.36, .96, .94), highlight: rgb(.86, .97, 1), outline: rgb(.05, .12, .24) };
    case 'flora':
      if (wild) return { primary: rgb(.32, .68, .20), secondary: rgb(.34, .16, .46), accent: rgb(.96, .28, .68), highlight: rgb(.86, 1, .46), outline: rgb(.08, .16, .08) };
      return { primary: rgb(.24, .78, .34), secondary: rgb(.11, .50, .22), accent: rgb(.98, .84, .26), highlight: rgb(.88, 1, .76), outline: rgb(.06, .18, .08) };
    case 'umbra':
      if (mystic) return { primary: rgb(.32, .28, .78), secondary: rgb(.16, .14, .44), accent: rgb(.46, .92, 1), highlight: rgb(1, .94, .68), outline: rgb(.06, .05, .18) };
      return { primary: rgb(.46, .24, .78), secondary: rgb(.24, .11, .46), accent: rgb(.98, .28, .56), highlight: rgb(.90, .80, 1), outline: rgb(.10, .04, .18) };
    case 'volt':
      if (wild) return { primary: rgb(.98, .76, .10), secondary: rgb(.26, .22, .36), accent: rgb(.20, .96, 1), highlight: rgb(1, .98, .76), outline: rgb(.12, .10, .16) };
      return { primary: rgb(1, .82, .14), secondary: rgb(.86, .54, .06), accent: rgb(.24, .86, 1), highlight: rgb(1, .98, .78), outline: rgb(.18, .12, .04) };
    default: // terra
      if (mystic) return { primary: rgb(.34, .86, .88), secondary: rgb(.18, .52, .68), accent: rgb(.96, .56, .96), highlight: rgb(.92, 1, 1), outline: rgb(.08, .18, .24) };
      if (wild)   return { primary: rgb(.44, .38, .36), secondary: rgb(.22, .18, .20), accent: rgb(1, .42, .14), highlight: rgb(1, .82, .42), outline: rgb(.10, .08, .09) };
      return { primary: rgb(.56, .48, .40), secondary: rgb(.34, .28, .24), accent: rgb(.24, .92, .80), highlight: rgb(.84, 1, .96), outline: rgb(.14, .11, .10) };
  }
}

export function getFusionPalette(recipe) {
  const pA = getSpritePalette(recipe.raceA, 'warrior', 'mega');
  const pB = getSpritePalette(recipe.raceB, 'mystic', 'mega');
  return { primary: pA.primary, secondary: pB.primary, accent: pB.accent, highlight: '#fffae0', outline: pA.outline };
}

export function getPetPalette(pet, stageOverride = null, branchOverride = null, fusionOverride = undefined) {
  const fId = fusionOverride === undefined ? pet.fusionId : fusionOverride;
  if (fId && FUSION_MAP[fId]) return getFusionPalette(FUSION_MAP[fId]);
  return getSpritePalette(pet.race, branchOverride || pet.branch, stageOverride || pet.stage);
}

export function getFusionSpriteRows(style, frame) {
  const f = frame % 2;
  const s = style % 3;
  if (s === 0) return SPRITES[f === 0 ? 'fusionCelestial0' : 'fusionCelestial1'];
  if (s === 1) return SPRITES[f === 0 ? 'fusionMechaDragon0' : 'fusionMechaDragon1'];
  return SPRITES[f === 0 ? 'fusionPrimordial0' : 'fusionPrimordial1'];
}

export function getPetSpriteRows(race, stage, branch, frame, fusionId = null) {
  if (fusionId && FUSION_MAP[fusionId]) return getFusionSpriteRows(FUSION_MAP[fusionId].spriteStyle, frame);
  const f = frame % 2;
  if (stage === 'egg') return SPRITES[f === 0 ? 'egg0' : 'egg1'];
  if (stage === 'baby') return SPRITES[`${race}Baby${f}`] || SPRITES.pyroBaby0;
  if (stage === 'rookie') return SPRITES[`${race}Rookie${f}`] || SPRITES.pyroRookie0;
  if (stage === 'champion') {
    if (branch === 'warrior') return SPRITES[`${race}ChampW${f}`] || SPRITES.pyroChampW0;
    if (branch === 'mystic') return SPRITES[`mysticChamp${f}`];
    return SPRITES[`wildChamp${f}`];
  }
  if (branch === 'warrior') return SPRITES[`${race}MegaW${f}`] || SPRITES.pyroMegaW0;
  if (branch === 'mystic') return SPRITES[`mysticMega${f}`];
  return SPRITES[`wildMega${f}`];
}

function resolveToken(ch, pal, lcdMode) {
  if (ch === '.' || ch === ' ') return null;
  const theme = LCD_MODE_MAP[lcdMode] || LCD_MODE_MAP.color;
  if (theme.mono) {
    if (ch === 'K' || ch === '2' || ch === 'R') return theme.shades[0];
    if (ch === '1' || ch === 'P' || ch === 'B' || ch === 'G') return theme.shades[1];
    if (ch === '3' || ch === 'Y') return theme.shades[2];
    if (ch === 'W' || ch === '4') return theme.shades[3];
    return theme.shades[0];
  }
  switch (ch) {
    case 'K': return pal.outline;
    case 'W': return '#ffffff';
    case '1': return pal.primary;
    case '2': return pal.secondary;
    case '3': return pal.accent;
    case '4': return pal.highlight;
    case 'R': return '#f5333d';
    case 'G': return '#38d15c';
    case 'B': return '#3394fa';
    case 'Y': return '#ffdb33';
    case 'P': return '#f270d1';
    default:  return pal.primary;
  }
}

export function drawSprite(ctx, rows, pal, lcdMode, x, y, w, h, opts = {}) {
  if (!rows || !rows.length) return;
  const { flipX = false, flashWhite = false, silhouetteOnly = false } = opts;
  const theme = LCD_MODE_MAP[lcdMode] || LCD_MODE_MAP.color;
  const cols = Math.max(1, rows[0].length);
  const rCount = Math.max(1, rows.length);
  const cellW = w / cols;
  const cellH = h / rCount;

  if (theme.dropShadow && !flashWhite) {
    const shift = Math.max(1, Math.floor(Math.min(cellW, cellH) * 0.25));
    ctx.fillStyle = theme.inkPrimary;
    ctx.globalAlpha = 0.14;
    for (let r = 0; r < rCount; r++) {
      const y0 = Math.floor(y + r * cellH);
      const y1 = Math.ceil(y + (r + 1) * cellH);
      const row = rows[r];
      for (let c = 0; c < row.length; c++) {
        if (!resolveToken(row[c], pal, lcdMode)) continue;
        const dc = flipX ? cols - 1 - c : c;
        const x0 = Math.floor(x + dc * cellW);
        const x1 = Math.ceil(x + (dc + 1) * cellW);
        ctx.fillRect(x0 + shift, y0 + shift, Math.max(1, x1 - x0), Math.max(1, y1 - y0));
      }
    }
    ctx.globalAlpha = 1;
  }

  for (let r = 0; r < rCount; r++) {
    const y0 = Math.floor(y + r * cellH);
    const y1 = Math.ceil(y + (r + 1) * cellH);
    const row = rows[r];
    for (let c = 0; c < row.length; c++) {
      const col = resolveToken(row[c], pal, lcdMode);
      if (!col) continue;
      const dc = flipX ? cols - 1 - c : c;
      const x0 = Math.floor(x + dc * cellW);
      const x1 = Math.ceil(x + (dc + 1) * cellW);
      ctx.fillStyle = flashWhite
        ? (theme.mono ? theme.shades[3] : '#ffffff')
        : (silhouetteOnly ? (theme.mono ? theme.shades[0] : 'rgba(255,255,255,0.92)') : col);
      ctx.fillRect(x0, y0, Math.max(1, x1 - x0), Math.max(1, y1 - y0));
    }
  }
}

export function drawPetWithAccessory(ctx, pet, frame, lcdMode, cx, cy, size, opts = {}) {
  const { flipX = false, forceGlasses = false, stageOverride = null, branchOverride = null, fusionOverride = undefined, flashWhite = false } = opts;
  const st = stageOverride || pet.stage;
  const br = branchOverride || pet.branch;
  const fId = fusionOverride === undefined ? pet.fusionId : fusionOverride;
  const rows = getPetSpriteRows(pet.race, st, br, frame, fId);
  const pal = getPetPalette(pet, st, br, fId);
  const theme = LCD_MODE_MAP[lcdMode] || LCD_MODE_MAP.color;
  const activeAcc = forceGlasses ? 'pixelGlasses' : (pet.accessory || 'none');

  if (activeAcc === 'starHalo' && st !== 'egg') {
    ctx.save();
    ctx.strokeStyle = theme.mono ? theme.inkPrimary : '#ffdb33';
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.ellipse(cx, cy - size * 0.48, size * 0.24, size * 0.07, 0, 0, Math.PI * 2);
    ctx.stroke();
    ctx.restore();
  }

  drawSprite(ctx, rows, pal, lcdMode, cx - size / 2, cy - size / 2, size, size, { flipX, flashWhite });

  if (st !== 'egg') {
    if (activeAcc === 'royalCrown') {
      drawSprite(ctx, SPRITES.crownAccessory, pal, lcdMode, cx - size * 0.21, cy - size * 0.54, size * 0.42, size * 0.20);
    } else if (activeAcc === 'pixelGlasses') {
      drawSprite(ctx, SPRITES.glassesAccessory, pal, lcdMode, cx - size * 0.22, cy - size * 0.19, size * 0.44, size * 0.14);
    } else if (activeAcc === 'redScarf') {
      drawSprite(ctx, SPRITES.scarfAccessory, pal, lcdMode, cx - size * 0.22, cy + size * 0.03, size * 0.44, size * 0.22);
    }
  }
}

export function renderSpriteDataURL(rows, pal, lcdMode = 'color', size = 64, opts = {}) {
  const c = document.createElement('canvas');
  c.width = size; c.height = size;
  const ctx = c.getContext('2d');
  ctx.imageSmoothingEnabled = false;
  drawSprite(ctx, rows, pal, lcdMode, 0, 0, size, size, opts);
  return c.toDataURL();
}
