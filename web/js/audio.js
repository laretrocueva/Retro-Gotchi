// 1:1 Procedural 8-Bit Chiptune Sound Engine (Web Audio API — zero external assets!)

class ChiptuneSoundEngine {
  constructor() {
    this.isEnabled = true;
    this.ctx = null;
  }

  _ensureContext() {
    if (!this.isEnabled) return null;
    if (!this.ctx && typeof window !== 'undefined') {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (AC) this.ctx = new AC();
    }
    if (this.ctx && this.ctx.state === 'suspended') {
      this.ctx.resume().catch(() => {});
    }
    return this.ctx;
  }

  _playSequence(notes) {
    const ctx = this._ensureContext();
    if (!ctx) return;
    let t = ctx.currentTime + 0.005;
    for (const [freq, dur, wave = 'square', gainVal = 0.11] of notes) {
      if (freq > 0) {
        const osc = ctx.createOscillator();
        const g = ctx.createGain();
        osc.type = wave;
        osc.frequency.setValueAtTime(freq, t);
        g.gain.setValueAtTime(0.0001, t);
        g.gain.linearRampToValueAtTime(gainVal, t + 0.008);
        g.gain.exponentialRampToValueAtTime(0.0001, t + Math.max(0.02, dur));
        osc.connect(g);
        g.connect(ctx.destination);
        osc.start(t);
        osc.stop(t + dur + 0.01);
      }
      t += dur;
    }
  }

  _playNoise(dur = 0.09, gainVal = 0.08) {
    const ctx = this._ensureContext();
    if (!ctx) return;
    const bufferSize = Math.floor(ctx.sampleRate * dur);
    const buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < bufferSize; i++) data[i] = (Math.random() * 2 - 1) * (1 - i / bufferSize);
    const src = ctx.createBufferSource();
    src.buffer = buffer;
    const g = ctx.createGain();
    g.gain.value = gainVal;
    src.connect(g);
    g.connect(ctx.destination);
    src.start();
  }

  playButtonA() { this._playSequence([[660, 0.045, 'square', 0.08]]); }
  playButtonB() { this._playSequence([[880, 0.045, 'square', 0.09], [1175, 0.055, 'square', 0.08]]); }
  playButtonC() { this._playSequence([[440, 0.05, 'triangle', 0.10], [330, 0.06, 'triangle', 0.08]]); }
  playEat() { this._playSequence([[523, 0.05], [659, 0.05], [784, 0.06]]); }
  playHappy() { this._playSequence([[523, 0.06], [659, 0.06], [784, 0.06], [1046, 0.10]]); }
  playClean() { this._playSequence([[700, 0.04, 'triangle'], [950, 0.04, 'triangle'], [1200, 0.06, 'triangle']]); }
  playHit() { this._playNoise(0.08, 0.12); this._playSequence([[180, 0.06, 'sawtooth', 0.11], [110, 0.07, 'sawtooth', 0.09]]); }
  playPerfectBlock() { this._playSequence([[988, 0.045], [1480, 0.08]]); }
  playSpecial() { this._playSequence([[440, 0.045, 'sawtooth'], [660, 0.045, 'sawtooth'], [880, 0.055, 'sawtooth'], [1320, 0.11, 'square']]); }
  playLevelUp() { this._playSequence([[523, 0.06], [659, 0.06], [784, 0.06], [1046, 0.08], [1318, 0.14]]); }
  playVictory() { this._playSequence([[523, 0.07], [659, 0.07], [784, 0.07], [0, 0.03], [784, 0.06], [1046, 0.18]]); }
  playEvolution() { this._playSequence([[392, 0.07], [494, 0.07], [587, 0.07], [784, 0.08], [988, 0.08], [1175, 0.10], [1568, 0.22]]); }
  playError() { this._playSequence([[240, 0.08, 'sawtooth', 0.09], [175, 0.11, 'sawtooth', 0.08]]); }
}

export const soundEngine = new ChiptuneSoundEngine();
