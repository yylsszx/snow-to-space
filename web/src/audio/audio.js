// audio.js — 程序化音频：生成式配乐（ pads / plucks / 打击 / 混响）+ 引擎风雪音效
// 全部 WebAudio 实时合成，零音频文件。
const NOTE = (n) => 440 * Math.pow(2, (n - 69) / 12); // MIDI → Hz
// D 小调家族和弦（根音 MIDI）
const CHORDS = {
  Dm: [38, 45, 53, 57], Bb: [34, 41, 50, 53], F: [29, 41, 48, 57], C: [36, 43, 52, 55],
  Gm: [31, 38, 46, 50], A: [33, 40, 49, 52],
};
const PROGRESSIONS = {
  prologue: ['Dm', 'Bb', 'F', 'C'],
  mine: ['Dm', 'F', 'C', 'Gm'],
  shaft: ['Dm', 'Gm', 'Dm', 'Bb'],
  loading: ['Bb', 'F', 'C', 'Dm'],
  launch: ['Dm', 'Dm', 'Bb', 'C'],
  ascent: ['F', 'C', 'Dm', 'Bb'],
  night: ['Bb', 'Gm', 'Dm', 'F'],
  dock: ['C', 'F', 'Dm', 'Bb'],
  finale: ['Dm', 'Bb', 'F', 'C'],
  fly: ['Dm', 'F', 'C', 'Gm'],
};

const MOODS = {
  prologue: { pad: 0.5, pluck: 0.35, perc: 0, sub: 0.4, tempo: 0, bright: 0.3 },
  mine: { pad: 0.55, pluck: 0.3, perc: 0.25, sub: 0.5, tempo: 84, bright: 0.4 },
  shaft: { pad: 0.45, pluck: 0.25, perc: 0, sub: 0.75, tempo: 0, bright: 0.2 },
  loading: { pad: 0.6, pluck: 0.4, perc: 0.3, sub: 0.55, tempo: 92, bright: 0.45 },
  launch: { pad: 0.75, pluck: 0.35, perc: 1.0, sub: 0.9, tempo: 120, bright: 0.6 },
  ascent: { pad: 0.8, pluck: 0.5, perc: 0.15, sub: 0.35, tempo: 0, bright: 0.75 },
  night: { pad: 0.7, pluck: 0.3, perc: 0, sub: 0.4, tempo: 0, bright: 0.35 },
  dock: { pad: 0.8, pluck: 0.55, perc: 0.2, sub: 0.5, tempo: 70, bright: 0.6 },
  finale: { pad: 0.95, pluck: 0.6, perc: 0.5, sub: 0.7, tempo: 64, bright: 0.7 },
  fly: { pad: 0.5, pluck: 0.4, perc: 0.35, sub: 0.6, tempo: 96, bright: 0.55 },
};

export class AudioSys {
  constructor() {
    this.ready = false;
    this.ctx = null;
    this.musicVol = 0.7; this.sfxVol = 0.8;
    this.mood = MOODS.prologue; this.moodName = 'prologue';
    this.prog = PROGRESSIONS.prologue;
    this.chordIdx = 0;
    this._nextChord = 0; this._nextPluck = 0; this._nextPulse = 0;
    this._beat = 0;
    this._radioLast = 0;
    this._cuesFired = new Set();
    this._active = [];
  }

  init() {
    if (this.ready) return;
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    this.ctx = new AC();
    const c = this.ctx;
    // 主链
    this.master = c.createGain(); this.master.gain.value = 0.9;
    this.comp = c.createDynamicsCompressor();
    this.comp.threshold.value = -14; this.comp.ratio.value = 4; this.comp.knee.value = 18;
    this.master.connect(this.comp); this.comp.connect(c.destination);
    this.musicBus = c.createGain(); this.musicBus.gain.value = this.musicVol;
    this.sfxBus = c.createGain(); this.sfxBus.gain.value = this.sfxVol;
    this.musicBus.connect(this.master); this.sfxBus.connect(this.master);
    // 混响（程序化脉冲响应）
    this.verb = c.createConvolver();
    const len = c.sampleRate * 2.6;
    const ir = c.createBuffer(2, len, c.sampleRate);
    for (let ch = 0; ch < 2; ch++) {
      const d = ir.getChannelData(ch);
      for (let i = 0; i < len; i++) {
        d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / len, 2.6) * 0.5;
      }
    }
    this.verb.buffer = ir;
    this.verbGain = c.createGain(); this.verbGain.gain.value = 0.34;
    this.verb.connect(this.verbGain); this.verbGain.connect(this.musicBus);
    // 延迟
    this.delay = c.createDelay(1.2); this.delay.delayTime.value = 0.42;
    this.delayFb = c.createGain(); this.delayFb.gain.value = 0.32;
    this.delayWet = c.createGain(); this.delayWet.gain.value = 0.22;
    this.delay.connect(this.delayFb); this.delayFb.connect(this.delay);
    this.delay.connect(this.delayWet); this.delayWet.connect(this.verb);
    // 噪声缓冲
    const nb = c.createBuffer(1, c.sampleRate * 2, c.sampleRate);
    const nd = nb.getChannelData(0);
    let last = 0;
    for (let i = 0; i < nd.length; i++) {
      const w = Math.random() * 2 - 1;
      last = (last + 0.02 * w) / 1.02; // 棕噪声
      nd[i] = last * 3.5;
    }
    this.noiseBuf = nb;
    this.whiteBuf = c.createBuffer(1, c.sampleRate * 2, c.sampleRate);
    const wd = this.whiteBuf.getChannelData(0);
    for (let i = 0; i < wd.length; i++) wd[i] = Math.random() * 2 - 1;

    this._startWind();
    this._startEngine();
    this.ready = true;
    this._schedTimer = setInterval(() => this._scheduler(), 120);
  }
  resume() { if (this.ctx && this.ctx.state === 'suspended') this.ctx.resume(); }

  setVolumes(music, sfx) {
    this.musicVol = music; this.sfxVol = sfx;
    if (this.musicBus) this.musicBus.gain.value = music;
    if (this.sfxBus) this.sfxBus.gain.value = sfx;
  }

  chapter(id) {
    this.moodName = id in MOODS ? id : 'fly';
    this.mood = MOODS[this.moodName];
    this.prog = PROGRESSIONS[this.moodName] || PROGRESSIONS.fly;
    this.chordIdx = 0;
    this._cuesFired.clear();
  }

  /* ---------- 配乐调度 ---------- */
  _scheduler() {
    if (!this.ready || !this.ctx || this.ctx.state !== 'running') return;
    const c = this.ctx, now = c.currentTime, m = this.mood;
    // 和弦每 4 秒
    if (now >= this._nextChord) {
      this._playChord(this.prog[this.chordIdx % this.prog.length]);
      this.chordIdx++;
      this._nextChord = now + 4.0;
    }
    // 拨弦
    if (now >= this._nextPluck) {
      const chance = m.pluck;
      if (Math.random() < chance) this._pluck();
      this._nextPluck = now + 0.6 + Math.random() * 1.4;
    }
    // 节奏脉冲
    if (m.tempo > 0 && now >= this._nextPulse) {
      const beat = 60 / m.tempo;
      this._pulse(this._beat % 4 === 0);
      this._beat++;
      this._nextPulse = now + beat;
    }
  }

  _playChord(name) {
    const c = this.ctx, now = c.currentTime, m = this.mood;
    const notes = CHORDS[name] || CHORDS.Dm;
    for (let i = 0; i < notes.length; i++) {
      const osc = c.createOscillator();
      osc.type = i === 0 ? 'triangle' : 'sawtooth';
      osc.frequency.value = NOTE(notes[i]);
      osc.detune.value = (Math.random() - 0.5) * 9;
      const filt = c.createBiquadFilter();
      filt.type = 'lowpass';
      filt.frequency.value = 320 + m.bright * 1400;
      filt.Q.value = 0.6;
      const g = c.createGain();
      const amp = (i === 0 ? 0.16 : 0.075) * m.pad;
      g.gain.setValueAtTime(0.0001, now);
      g.gain.linearRampToValueAtTime(amp, now + 1.4);
      g.gain.setValueAtTime(amp, now + 3.0);
      g.gain.exponentialRampToValueAtTime(0.0001, now + 4.6);
      osc.connect(filt); filt.connect(g);
      g.connect(this.musicBus); g.connect(this.verb);
      osc.start(now); osc.stop(now + 4.7);
      this._gc(osc);
    }
  }

  _pluck() {
    const c = this.ctx, now = c.currentTime, m = this.mood;
    // D 小调五声
    const scale = [62, 65, 67, 69, 72, 74, 77];
    const n = scale[(Math.random() * scale.length) | 0] + (Math.random() < 0.25 ? 12 : 0);
    const osc = c.createOscillator();
    osc.type = 'sine';
    osc.frequency.setValueAtTime(NOTE(n) * 2, now);
    const mod = c.createOscillator(); mod.frequency.value = NOTE(n) * 3.01;
    const modG = c.createGain(); modG.gain.value = NOTE(n) * 0.8;
    mod.connect(modG); modG.connect(osc.frequency);
    const g = c.createGain();
    g.gain.setValueAtTime(0.0001, now);
    g.gain.exponentialRampToValueAtTime(0.11 * m.pluck, now + 0.012);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 1.8);
    osc.connect(g);
    g.connect(this.delay); g.connect(this.musicBus);
    osc.start(now); mod.start(now); osc.stop(now + 1.9); mod.stop(now + 1.9);
    this._gc(osc); this._gc(mod);
  }

  _pulse(strong) {
    const c = this.ctx, now = c.currentTime, m = this.mood;
    // 低频鼓点
    const osc = c.createOscillator();
    osc.frequency.setValueAtTime(strong ? 72 : 60, now);
    osc.frequency.exponentialRampToValueAtTime(38, now + 0.18);
    const g = c.createGain();
    g.gain.setValueAtTime(0.0001, now);
    g.gain.exponentialRampToValueAtTime((strong ? 0.5 : 0.22) * m.perc, now + 0.008);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.3);
    osc.connect(g); g.connect(this.musicBus);
    osc.start(now); osc.stop(now + 0.32);
    // 噪声帽
    if (!strong && m.perc > 0.4) {
      const src = c.createBufferSource(); src.buffer = this.whiteBuf;
      const hp = c.createBiquadFilter(); hp.type = 'highpass'; hp.frequency.value = 6000;
      const hg = c.createGain();
      hg.gain.setValueAtTime(0.05 * m.perc, now);
      hg.gain.exponentialRampToValueAtTime(0.0001, now + 0.06);
      src.connect(hp); hp.connect(hg); hg.connect(this.musicBus);
      src.start(now); src.stop(now + 0.08);
    }
    this._gc(osc);
  }

  /* ---------- 音效 ---------- */
  _startWind() {
    const c = this.ctx;
    this.windSrc = c.createBufferSource();
    this.windSrc.buffer = this.noiseBuf; this.windSrc.loop = true;
    this.windFilt = c.createBiquadFilter(); this.windFilt.type = 'bandpass';
    this.windFilt.frequency.value = 420; this.windFilt.Q.value = 0.5;
    this.windGain = c.createGain(); this.windGain.gain.value = 0.0;
    this.windSrc.connect(this.windFilt); this.windFilt.connect(this.windGain);
    this.windGain.connect(this.sfxBus);
    this.windSrc.start();
    // 阵风 LFO
    this.windLfo = c.createOscillator(); this.windLfo.frequency.value = 0.13;
    this.windLfoG = c.createGain(); this.windLfoG.gain.value = 160;
    this.windLfo.connect(this.windLfoG); this.windLfoG.connect(this.windFilt.frequency);
    this.windLfo.start();
  }
  setWind(amount) {
    if (!this.ready) return;
    const g = Math.pow(amount, 1.4) * 0.55;
    this.windGain.gain.setTargetAtTime(g, this.ctx.currentTime, 0.4);
  }

  _startEngine() {
    const c = this.ctx;
    this.engOsc = c.createOscillator(); this.engOsc.type = 'sawtooth'; this.engOsc.frequency.value = 42;
    this.engOsc2 = c.createOscillator(); this.engOsc2.type = 'triangle'; this.engOsc2.frequency.value = 84.3;
    this.engFilt = c.createBiquadFilter(); this.engFilt.type = 'lowpass'; this.engFilt.frequency.value = 240;
    this.engGain = c.createGain(); this.engGain.gain.value = 0;
    this.engOsc.connect(this.engFilt); this.engOsc2.connect(this.engFilt);
    this.engFilt.connect(this.engGain); this.engGain.connect(this.sfxBus);
    this.engOsc.start(); this.engOsc2.start();
  }
  setEngine(throttle, speed) {
    if (!this.ready) return;
    const t = this.ctx.currentTime;
    this.engGain.gain.setTargetAtTime(0.12 * throttle, t, 0.12);
    const f = 38 + speed * 0.5;
    this.engOsc.frequency.setTargetAtTime(f, t, 0.2);
    this.engOsc2.frequency.setTargetAtTime(f * 2.01, t, 0.2);
    this.engFilt.frequency.setTargetAtTime(200 + throttle * 700, t, 0.2);
  }

  sfx(name) {
    if (!this.ready) { return; }
    const c = this.ctx, now = c.currentTime;
    if (name === 'radio') {
      const src = c.createBufferSource(); src.buffer = this.whiteBuf;
      const bp = c.createBiquadFilter(); bp.type = 'bandpass'; bp.frequency.value = 2400; bp.Q.value = 2;
      const g = c.createGain();
      g.gain.setValueAtTime(0.08, now);
      g.gain.exponentialRampToValueAtTime(0.0001, now + 0.22);
      src.connect(bp); bp.connect(g); g.connect(this.sfxBus);
      src.start(now); src.stop(now + 0.25);
      // 尾音哔
      const o = c.createOscillator(); o.frequency.value = 1750;
      const og = c.createGain();
      og.gain.setValueAtTime(0.0001, now + 0.06);
      og.gain.linearRampToValueAtTime(0.045, now + 0.08);
      og.gain.exponentialRampToValueAtTime(0.0001, now + 0.19);
      o.connect(og); og.connect(this.sfxBus); o.start(now + 0.06); o.stop(now + 0.2);
      this._gc(o);
    } else if (name === 'ui') {
      const o = c.createOscillator(); o.type = 'triangle'; o.frequency.value = 880;
      const g = c.createGain();
      g.gain.setValueAtTime(0.06, now);
      g.gain.exponentialRampToValueAtTime(0.0001, now + 0.12);
      o.connect(g); g.connect(this.sfxBus); o.start(now); o.stop(now + 0.13);
      this._gc(o);
    } else if (name === 'countdown') {
      const o = c.createOscillator(); o.type = 'square'; o.frequency.value = 660;
      const g = c.createGain();
      g.gain.setValueAtTime(0.07, now);
      g.gain.exponentialRampToValueAtTime(0.0001, now + 0.18);
      o.connect(g); g.connect(this.sfxBus); o.start(now); o.stop(now + 0.2);
      this._gc(o);
    } else if (name === 'launch') {
      // 巨响：噪声扫频 + 深低音
      const src = c.createBufferSource(); src.buffer = this.noiseBuf; src.loop = true;
      const lp = c.createBiquadFilter(); lp.type = 'lowpass';
      lp.frequency.setValueAtTime(180, now);
      lp.frequency.exponentialRampToValueAtTime(2600, now + 2.4);
      lp.frequency.exponentialRampToValueAtTime(300, now + 9);
      const g = c.createGain();
      g.gain.setValueAtTime(0.0001, now);
      g.gain.linearRampToValueAtTime(0.85, now + 0.6);
      g.gain.setValueAtTime(0.85, now + 3.2);
      g.gain.exponentialRampToValueAtTime(0.0001, now + 10);
      src.connect(lp); lp.connect(g); g.connect(this.sfxBus);
      src.start(now); src.stop(now + 10.2);
      const sub = c.createOscillator();
      sub.frequency.setValueAtTime(55, now);
      sub.frequency.exponentialRampToValueAtTime(26, now + 6);
      const sg = c.createGain();
      sg.gain.setValueAtTime(0.0001, now);
      sg.gain.linearRampToValueAtTime(0.5, now + 0.5);
      sg.gain.exponentialRampToValueAtTime(0.0001, now + 8);
      sub.connect(sg); sg.connect(this.sfxBus);
      sub.start(now); sub.stop(now + 8.2);
      // 震动
      if (navigator.vibrate) navigator.vibrate([120, 60, 300, 60, 500]);
    } else if (name === 'gate') {
      const o = c.createOscillator(); o.type = 'sine'; o.frequency.value = 1180;
      const g = c.createGain();
      g.gain.setValueAtTime(0.09, now);
      g.gain.exponentialRampToValueAtTime(0.0001, now + 0.3);
      o.connect(g); g.connect(this.sfxBus); o.start(now); o.stop(now + 0.32);
      this._gc(o);
    } else if (name === 'medal') {
      [523, 659, 784, 1047].forEach((f, i) => {
        const o = c.createOscillator(); o.type = 'triangle'; o.frequency.value = f;
        const g = c.createGain();
        const t0 = now + i * 0.12;
        g.gain.setValueAtTime(0.0001, t0);
        g.gain.linearRampToValueAtTime(0.1, t0 + 0.02);
        g.gain.exponentialRampToValueAtTime(0.0001, t0 + 0.5);
        o.connect(g); g.connect(this.musicBus);
        o.start(t0); o.stop(t0 + 0.52);
        this._gc(o);
      });
    } else if (name === 'shutter') {
      const src = c.createBufferSource(); src.buffer = this.whiteBuf;
      const bp = c.createBiquadFilter(); bp.type = 'bandpass'; bp.frequency.value = 3800; bp.Q.value = 3;
      const g = c.createGain();
      g.gain.setValueAtTime(0.14, now);
      g.gain.exponentialRampToValueAtTime(0.0001, now + 0.09);
      src.connect(bp); bp.connect(g); g.connect(this.sfxBus);
      src.start(now); src.stop(now + 0.1);
    }
  }

  /* 影片内的提示音（字幕通讯行出现时） */
  tick(t, ch) {
    if (!this.ready) return;
    const subs = ch.subs || [];
    for (let i = 0; i < subs.length; i++) {
      const key = ch.id + ':' + i;
      if (t >= subs[i][0] && t < subs[i][0] + 0.4 && !this._cuesFired.has(key)) {
        this._cuesFired.add(key);
        if (subs[i][1] === '通讯') this.sfx('radio');
      }
    }
    if (ch.id === 'launch') {
      if (t >= 14.5 && t < 15.5) {
        const beatT = Math.floor((t - 14.5) / 1.0);
        const key = 'cd' + beatT;
        if (!this._cuesFired.has(key)) { this._cuesFired.add(key); this.sfx('countdown'); }
      }
      if (t >= 20.6 && !this._cuesFired.has('launch roar')) {
        this._cuesFired.add('launch roar');
        this.sfx('launch');
      }
    }
  }

  _gc(node) {
    node.onended = () => { try { node.disconnect(); } catch (e) {} };
  }
  dispose() {
    clearInterval(this._schedTimer);
    if (this.ctx) this.ctx.close();
    this.ready = false;
  }
}
