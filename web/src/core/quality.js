// quality.js — 画质分档与自动调速（要稳：帧率探针 + 平滑降档/升档）
export const TIERS = {
  1: { name: '低', scale: 0.78, shadow: 0, particles: 0.4, cloudLayers: 1, farField: 0, anisotropy: 1 },
  2: { name: '中', scale: 1.0, shadow: 1024, particles: 0.7, cloudLayers: 2, farField: 1, anisotropy: 2 },
  3: { name: '高', scale: Math.min(window.devicePixelRatio || 1, 1.5), shadow: 2048, particles: 1.0, cloudLayers: 3, farField: 1, anisotropy: 4 },
  4: { name: '极致', scale: Math.min(window.devicePixelRatio || 1, 2), shadow: 2048, particles: 1.0, cloudLayers: 3, farField: 1, anisotropy: 8 },
};

export class Quality {
  constructor(engine) {
    this.engine = engine;
    this.mode = 'auto';           // 'auto' | 1..4
    this.current = 3;
    this._samples = [];
    this._cooldown = 4;           // 秒，避免频繁切换
    this.listeners = [];
    const mobile = /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent);
    this.isMobile = mobile || (('ontouchstart' in window) && (window.innerWidth < 900));
    if (this.isMobile) this.current = 2;
    this.apply(this.current);
  }
  onTier(fn) { this.listeners.push(fn); }
  apply(tier) {
    const t = TIERS[tier];
    this.current = tier;
    this.engine.setSize(this.engine.W || window.innerWidth, this.engine.H || window.innerHeight, t.scale);
    if (t.shadow > 0) {
      this.engine.renderer.shadowMap.enabled = true;
    } else {
      this.engine.renderer.shadowMap.enabled = false;
    }
    for (const fn of this.listeners) fn(tier, t);
  }
  setMode(m) {
    this.mode = m;
    if (m !== 'auto') this.apply(parseInt(m));
    else { this._samples = []; this.apply(this.isMobile ? 2 : 3); }
  }
  // 每帧调用
  update(dt, fps) {
    if (this.mode !== 'auto') return;
    this._samples.push(fps);
    if (this._samples.length > 90) this._samples.shift();
    this._cooldown -= dt;
    if (this._cooldown > 0 || this._samples.length < 60) return;
    const avg = this._samples.reduce((a, b) => a + b, 0) / this._samples.length;
    if (avg < 26 && this.current > 1) { this.apply(this.current - 1); this._cooldown = 6; this._samples = []; }
    else if (avg < 42 && this.current > (this.isMobile ? 2 : 2)) { this.apply(this.current - 1); this._cooldown = 8; this._samples = []; }
    else if (avg > 56 && this.current < (this.isMobile ? 3 : 4)) { this.apply(this.current + 1); this._cooldown = 12; this._samples = []; }
  }
  get tier() { return TIERS[this.current]; }
}
