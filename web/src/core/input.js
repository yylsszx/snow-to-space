// input.js — 统一输入：键盘 / 鼠标 / 手柄 / 触控
export class Input {
  constructor(el) {
    this.el = el || document.body;
    this.keys = new Set();
    this.pressed = new Set();       // 本帧按下
    this.mouse = { dx: 0, dy: 0, x: 0, y: 0, down: false };
    this.locked = false;
    this.gamepadIdx = -1;
    this.touch = { active: false, sx: 0, sy: 0, vx: 0, vy: 0, throttle: 0.5, boost: false };
    this.enabled = true;

    window.addEventListener('keydown', (e) => {
      if (['Space', 'Tab', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'].includes(e.code)) e.preventDefault();
      if (!this.keys.has(e.code)) this.pressed.add(e.code);
      this.keys.add(e.code);
    });
    window.addEventListener('keyup', (e) => this.keys.delete(e.code));
    window.addEventListener('blur', () => this.keys.clear());

    const canvas = this.el;
    canvas.addEventListener('mousedown', (e) => { this.mouse.down = true; });
    window.addEventListener('mouseup', () => { this.mouse.down = false; });
    window.addEventListener('mousemove', (e) => {
      if (this.locked) {
        this.mouse.dx += e.movementX || 0;
        this.mouse.dy += e.movementY || 0;
      }
      this.mouse.x = e.clientX; this.mouse.y = e.clientY;
    });
    document.addEventListener('pointerlockchange', () => {
      this.locked = document.pointerLockElement === canvas;
    });

    window.addEventListener('gamepadconnected', (e) => { this.gamepadIdx = e.gamepad.index; });
    window.addEventListener('gamepaddisconnected', () => { this.gamepadIdx = -1; });

    // 触控
    const stick = document.getElementById('t-stick');
    const knob = document.getElementById('t-knob');
    const thr = document.getElementById('t-throttle');
    const thrFill = document.getElementById('t-th-fill');
    const boost = document.getElementById('t-boost');
    if (stick) {
      const R = 44;
      let tid = null;
      stick.addEventListener('touchstart', (e) => { tid = e.changedTouches[0].identifier; e.preventDefault(); }, { passive: false });
      stick.addEventListener('touchmove', (e) => {
        for (const t of e.changedTouches) if (t.identifier === tid) {
          const r = stick.getBoundingClientRect();
          let dx = t.clientX - (r.left + r.width / 2), dy = t.clientY - (r.top + r.height / 2);
          const len = Math.hypot(dx, dy) || 1;
          if (len > R) { dx *= R / len; dy *= R / len; }
          this.touch.active = true;
          this.touch.vx = dx / R; this.touch.vy = dy / R;
          if (knob) knob.style.transform = `translate(${dx}px,${dy}px)`;
        }
        e.preventDefault();
      }, { passive: false });
      const end = (e) => {
        for (const t of e.changedTouches) if (t.identifier === tid) {
          tid = null; this.touch.active = false; this.touch.vx = 0; this.touch.vy = 0;
          if (knob) knob.style.transform = '';
        }
      };
      stick.addEventListener('touchend', end); stick.addEventListener('touchcancel', end);
    }
    if (thr) {
      let tid = null;
      thr.addEventListener('touchstart', (e) => { tid = e.changedTouches[0].identifier; e.preventDefault(); }, { passive: false });
      thr.addEventListener('touchmove', (e) => {
        for (const t of e.changedTouches) if (t.identifier === tid) {
          const r = thr.getBoundingClientRect();
          this.touch.throttle = Math.min(1, Math.max(0, 1 - (t.clientY - r.top) / r.height));
          if (thrFill) thrFill.style.height = (this.touch.throttle * 100) + '%';
        }
        e.preventDefault();
      }, { passive: false });
      const end = () => { tid = null; };
      thr.addEventListener('touchend', end); thr.addEventListener('touchcancel', end);
    }
    if (boost) {
      boost.addEventListener('touchstart', (e) => { this.touch.boost = true; e.preventDefault(); }, { passive: false });
      boost.addEventListener('touchend', () => { this.touch.boost = false; });
    }
  }
  lock() {
    if (this.isMobile || !this.el.requestPointerLock) return;
    try {
      const p = this.el.requestPointerLock();
      if (p && p.catch) p.catch(() => {}); // 无手势时静默失败
    } catch (e) { /* 静默 */ }
  }
  unlock() { try { if (document.exitPointerLock) document.exitPointerLock(); } catch (e) {} }
  key(...codes) { return codes.some(c => this.keys.has(c)); }
  hit(...codes) { return codes.some(c => this.pressed.has(c)); }
  pad() {
    const pads = navigator.getGamepads ? navigator.getGamepads() : [];
    return this.gamepadIdx >= 0 ? pads[this.gamepadIdx] : null;
  }
  // 帧末调用
  endFrame() { this.pressed.clear(); this.mouse.dx = 0; this.mouse.dy = 0; }
  get isMobile() { return /Android|iPhone|iPad|Mobile/i.test(navigator.userAgent) || (('ontouchstart' in window) && window.innerWidth < 900); }
}
