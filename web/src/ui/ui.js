// ui.js — HUD / toast / 菜单构建 / 结算 / 设置
import { MISSIONS } from '../game/missions.js';
import { CHAPTERS } from '../film/shots.js';
import { fmtTimeMs } from '../core/util.js';

const $ = (id) => document.getElementById(id);

export class Hud {
  constructor() {
    this._compassBuilt = false;
  }
  buildCompass() {
    const strip = $('compass-strip');
    if (!strip || this._compassBuilt) return;
    this._compassBuilt = true;
    const marks = [['北', 0], ['东', 90], ['南', 180], ['西', 270]];
    for (let d = 0; d < 360; d += 15) {
      const s = document.createElement('span');
      const card = marks.find(m => m[1] === d);
      s.textContent = card ? card[0] : String(d).padStart(3, '0');
      if (card) s.className = 'card';
      s.dataset.deg = d;
      strip.appendChild(s);
    }
  }
  update(speed, alt, throttle, heading) {
    $('hud-speed').textContent = Math.round(speed);
    $('hud-alt').textContent = Math.round(alt);
    $('hud-speed-bar').style.width = Math.min(100, speed / 4.2) + '%';
    $('hud-alt-bar').style.width = Math.min(100, alt / 120) + '%';
    $('hud-thr-bar').style.width = (throttle * 100) + '%';
    // 罗盘
    const strip = $('compass-strip');
    if (strip && strip.children.length) {
      const w = strip.parentElement.clientWidth;
      for (const s of strip.children) {
        let d = (+s.dataset.deg - heading + 540) % 360 - 180;
        s.style.left = (w / 2 + d * 3.2) + 'px';
        s.style.opacity = Math.abs(d) > 70 ? '0' : '1';
      }
    }
  }
  setObjective(title, text) {
    $('obj-title').textContent = title;
    $('obj-text').textContent = text;
    $('obj-timer').classList.add('hidden');
  }
  timer(t) {
    const el = $('obj-timer');
    el.classList.remove('hidden');
    el.textContent = fmtTimeMs(t);
  }
  gate(worldPos, dist, camera) {
    const arrow = $('gate-arrow'), label = $('gate-dist');
    const v = worldPos.clone().project(camera);
    if (v.z < 1 && Math.abs(v.x) < 0.92 && Math.abs(v.y) < 0.92) {
      arrow.classList.remove('hidden');
      const x = (v.x * 0.5 + 0.5) * window.innerWidth;
      const y = (-v.y * 0.5 + 0.5) * window.innerHeight;
      const dx = x - window.innerWidth / 2, dy = y - window.innerHeight / 2;
      const ang = Math.atan2(dy, dx) + Math.PI / 2;
      arrow.style.transform = `translate(${dx * 0.62}px,${dy * 0.62}px) rotate(${ang}rad)`;
      label.classList.remove('hidden');
      label.style.transform = `translate(calc(-50% + ${dx * 0.62}px), calc(0px + ${dy * 0.62 + 40}px))`;
      label.textContent = Math.round(dist) + ' m';
    } else {
      // 屏幕外：贴边指示
      arrow.classList.remove('hidden');
      const ang = Math.atan2(v.y, v.x);
      const rx = Math.cos(ang) * window.innerWidth * 0.4;
      const ry = -Math.sin(ang) * window.innerHeight * 0.4;
      arrow.style.transform = `translate(${rx}px,${ry}px) rotate(${ang - Math.PI / 2}rad)`;
      label.classList.remove('hidden');
      label.style.transform = `translate(calc(-50% + ${rx}px), calc(0px + ${ry + 40}px))`;
      label.textContent = Math.round(dist) + ' m';
    }
  }
  clearGate() {
    $('gate-arrow').classList.add('hidden');
    $('gate-dist').classList.add('hidden');
    $('obj-timer').classList.add('hidden');
  }
}

export class UI {
  constructor(ctx) {
    this.ctx = ctx;
    this.hud = new Hud();
    this.hud.buildCompass();
    this._toastTimer = null;
    this._buildChapters();
    this._buildMissions();
  }
  toast(msg, dur = 2600) {
    const t = $('toast');
    t.textContent = msg;
    t.classList.add('show');
    clearTimeout(this._toastTimer);
    this._toastTimer = setTimeout(() => t.classList.remove('show'), dur);
  }
  _buildChapters() {
    const grid = $('ch-grid');
    grid.innerHTML = '';
    CHAPTERS.forEach((ch, i) => {
      const unlocked = i === 0 || this.ctx.app.isChapterUnlocked(i - 1);
      const b = document.createElement('button');
      b.className = 'ch-card';
      b.innerHTML = `<div class="n">${ch.idx}</div><div class="t">${ch.title}</div><div class="d">${unlocked ? '可播放' : '未解锁'}</div>`;
      if (!unlocked) b.style.opacity = '0.35';
      b.onclick = () => {
        if (!unlocked) { this.toast('先观看前一章节解锁'); return; }
        this.ctx.app.startFilm(i);
      };
      grid.appendChild(b);
    });
  }
  refreshChapters() { this._buildChapters(); }
  _buildMissions() {
    const grid = $('ms-grid');
    grid.innerHTML = '';
    MISSIONS.forEach(m => {
      const b = document.createElement('button');
      b.className = 'ms-card';
      const best = this.ctx.missions.best(m.id);
      b.innerHTML = `<div class="t">${m.name}</div><div class="d">${m.desc}</div><div class="b">最佳 ${best ? fmtTimeMs(best) : '—'}</div>`;
      b.onclick = () => this.ctx.app.startMission(m);
      grid.appendChild(b);
    });
  }
  refreshMissions() { this._buildMissions(); }
  showResults(m, time, best, medal) {
    $('r-title').textContent = m.name;
    const medalEl = $('r-medal');
    medalEl.textContent = medal;
    medalEl.className = 'r-medal ' + (medal.includes('金') ? 'gold' : medal.includes('银') ? 'silver' : medal.includes('铜') ? 'bronze' : '');
    $('r-time').textContent = fmtTimeMs(time);
    $('r-best').textContent = '历史最佳 ' + fmtTimeMs(best);
    $('results').classList.remove('hidden');
    const $missions = this.ctx.missions;
    $('r-retry').onclick = () => { $('results').classList.add('hidden'); this.ctx.app.startMission(m); };
    $('r-next').onclick = () => {
      $('results').classList.add('hidden');
      const i = MISSIONS.findIndex(x => x.id === m.id);
      const next = MISSIONS[(i + 1) % MISSIONS.length];
      this.ctx.app.startMission(next);
    };
    $('r-exit').onclick = () => { $('results').classList.add('hidden'); this.ctx.app.toMenu(); };
  }
}
