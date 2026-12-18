// photo.js — 摄影模式：自由镜头 / 胶片滤镜 / 焦段 / 颗粒暗角 / 高分辨率导出
import * as THREE from '../../vendor/three.module.js';
import { clamp, lerp } from '../core/util.js';

export const FILTERS = [
  { id: 'std', name: '原片', tint: [1, 1, 1], sat: 1.1, grain: 0.9, vig: 1.0 },
  { id: 'teal', name: '青橙', tint: [0.94, 0.99, 1.08], sat: 1.2, grain: 0.8, vig: 1.2 },
  { id: 'silver', name: '银盐', tint: [0.96, 0.97, 1.02], sat: 0.35, grain: 1.6, vig: 1.35 },
  { id: 'warm', name: '暖阳', tint: [1.06, 1.0, 0.9], sat: 1.15, grain: 0.7, vig: 0.9 },
  { id: 'noir', name: '夜航', tint: [0.88, 0.95, 1.12], sat: 0.75, grain: 1.2, vig: 1.5 },
];

export class PhotoMode {
  constructor(ctx) {
    this.ctx = ctx;
    this.active = false;
    this.filter = FILTERS[0];
    this.focal = 35;
    this.grain = 45;
    this.vig = 60;
    this.bars = true;
    this.hiddenUI = false;
    this._pivot = new THREE.Vector3();
    this._dist = 60;
    this._yaw = 0; this._pitch = 0.2;
    this._saveCam = { pos: new THREE.Vector3(), quat: new THREE.Quaternion(), fov: 50 };
    this._buildPanel();
  }

  _buildPanel() {
    const $ = (id) => document.getElementById(id);
    const filters = $('ph-filters');
    if (filters) {
      FILTERS.forEach(f => {
        const b = document.createElement('button');
        b.textContent = f.name;
        b.className = f.id === 'std' ? 'on' : '';
        b.onclick = () => {
          this.filter = f;
          filters.querySelectorAll('button').forEach(x => x.classList.remove('on'));
          b.classList.add('on');
          this._apply();
          this.ctx.audio && this.ctx.audio.sfx('ui');
        };
        filters.appendChild(b);
      });
    }
    $('ph-focal').oninput = (e) => { this.focal = +e.target.value; $('ph-focal-v').textContent = this.focal + 'mm'; this._apply(); };
    $('ph-grain').oninput = (e) => { this.grain = +e.target.value; $('ph-grain-v').textContent = this.grain; this._apply(); };
    $('ph-vig').oninput = (e) => { this.vig = +e.target.value; $('ph-vig-v').textContent = this.vig; this._apply(); };
    $('ph-bar').onclick = (e) => { this.bars = !this.bars; e.target.textContent = this.bars ? '开' : '关'; this._apply(); };
    $('ph-hide').onclick = (e) => {
      this.hiddenUI = !this.hiddenUI;
      e.target.textContent = this.hiddenUI ? '是' : '否';
      document.getElementById('photo-ui').style.opacity = this.hiddenUI ? '0.06' : '1';
    };
    $('ph-shot').onclick = () => this.capture();
    $('ph-exit').onclick = () => this.ctx.app.exitPhoto();
  }

  enter(camera, pivot) {
    this.active = true;
    this._saveCam.pos.copy(camera.position);
    this._saveCam.quat.copy(camera.quaternion);
    this._saveCam.fov = camera.fov;
    if (pivot) this._pivot.copy(pivot);
    else this._pivot.copy(camera.position).add(camera.getWorldDirection(new THREE.Vector3()).multiplyScalar(40));
    this._dist = camera.position.distanceTo(this._pivot);
    const dir = camera.position.clone().sub(this._pivot).normalize();
    this._yaw = Math.atan2(dir.x, dir.z);
    this._pitch = Math.asin(clamp(dir.y, -1, 1));
    document.getElementById('photo-ui').classList.remove('hidden');
    document.getElementById('film-ui').classList.add('hidden');
    document.getElementById('game-ui').classList.add('hidden');
    this._apply();
  }

  exit(camera) {
    this.active = false;
    camera.position.copy(this._saveCam.pos);
    camera.quaternion.copy(this._saveCam.quat);
    camera.fov = this._saveCam.fov;
    camera.updateProjectionMatrix();
    document.getElementById('photo-ui').classList.add('hidden');
    this.ctx.engine.post.grainAmp = 1.0;
    this.ctx.engine.post.vignetteAmt = 1.0;
    this.ctx.engine.post.saturation = 1.1;
    this.ctx.engine.post.tint.set(1, 1, 1);
  }

  _apply() {
    const P = this.ctx.engine.post;
    P.tint.set(...this.filter.tint);
    P.saturation = this.filter.sat;
    P.grainAmp = (this.grain / 45) * this.filter.grain;
    P.vignetteAmt = (this.vig / 60) * this.filter.vig;
    const letter = document.getElementById('letterbox');
    if (this.bars) letter.classList.add('on'); else letter.classList.remove('on');
  }

  update(dt, camera) {
    if (!this.active) return;
    const inp = this.ctx.input;
    // 拖拽环绕
    if (inp.mouse.down || inp.locked) {
      if (!this._drag) this._drag = { x: inp.mouse.x, y: inp.mouse.y };
      this._yaw -= (inp.mouse.x - this._drag.x) * 0.006;
      this._pitch = clamp(this._pitch + (inp.mouse.y - this._drag.y) * 0.005, -1.35, 1.35);
      this._drag = { x: inp.mouse.x, y: inp.mouse.y };
    } else this._drag = null;
    // 滚轮缩放
    if (this._wheel) { this._dist = clamp(this._dist * this._wheel, 6, 20000); this._wheel = 0; }
    // WASD 平移 pivot
    const pan = this._dist * dt * 0.9;
    const fwd = new THREE.Vector3(Math.sin(this._yaw) * Math.cos(this._pitch), Math.sin(this._pitch), Math.cos(this._yaw) * Math.cos(this._pitch));
    const right = new THREE.Vector3(fwd.z, 0, -fwd.x).normalize();
    if (inp.key('KeyW')) this._pivot.addScaledVector(fwd, pan);
    if (inp.key('KeyS')) this._pivot.addScaledVector(fwd, -pan);
    if (inp.key('KeyA')) this._pivot.addScaledVector(right, -pan);
    if (inp.key('KeyD')) this._pivot.addScaledVector(right, pan);
    if (inp.key('KeyQ')) this._pivot.y -= pan;
    if (inp.key('KeyE')) this._pivot.y += pan;
    camera.position.copy(this._pivot).addScaledVector(fwd, -this._dist);
    camera.up.set(0, 1, 0);
    camera.lookAt(this._pivot);
    const fov = this.focal >= 35 ? 1800 / this.focal : 60;
    camera.fov = lerp(camera.fov, clamp(fov, 8, 75), 0.25);
    camera.updateProjectionMatrix();
  }

  wheel(dy) { this._wheel = Math.pow(1.0012, dy); }

  capture() {
    const cvs = this.ctx.engine.canvas;
    this.ctx.audio && this.ctx.audio.sfx('shutter');
    try {
      const url = cvs.toDataURL('image/png');
      const a = document.createElement('a');
      const d = new Date();
      const pad = (x) => String(x).padStart(2, '0');
      a.href = url;
      a.download = `雪岭升轨_${d.getFullYear()}${pad(d.getMonth() + 1)}${pad(d.getDate())}_${pad(d.getHours())}${pad(d.getMinutes())}${pad(d.getSeconds())}.png`;
      a.click();
      this.ctx.ui.toast('已保存照片');
    } catch (e) {
      this.ctx.ui.toast('导出失败：' + e.message);
    }
  }
}
