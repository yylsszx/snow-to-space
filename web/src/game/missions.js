// missions.js — 环门任务：四条赛道、计时、奖牌、本地最佳成绩
import * as THREE from '../../vendor/three.module.js';
import { fmtTimeMs } from '../core/util.js';

function ring(ctx, scene, p, r, yaw = 0, pitch = 0) {
  const geo = new THREE.TorusGeometry(r, r * 0.055, 10, 42);
  const mat = new THREE.MeshBasicMaterial({ color: 0xe8b06a, transparent: true, opacity: 0.92 });
  const m = new THREE.Mesh(geo, mat);
  m.position.set(...p);
  m.rotation.order = 'YXZ';
  m.rotation.y = yaw; m.rotation.x = pitch;
  scene.add(m);
  return m;
}

export const MISSIONS = [
  {
    id: 'well', name: '井道冲刺', desc: '俯冲进入九百米发射井，穿过井底环门后拉起',
    scene: 'ground', medal: [34, 42, 52], start: [0, 620, 1100], startLook: [0, 0, 0],
    gates: [
      { p: [0, 90, 260], r: 120, yaw: 0, pitch: Math.PI / 2 },
      { p: [0, -80, 0], r: 150, yaw: 0, pitch: Math.PI / 2 },
      { p: [0, -320, 0], r: 130, yaw: 0, pitch: Math.PI / 2 },
      { p: [0, -560, 0], r: 120, yaw: 0, pitch: Math.PI / 2 },
      { p: [0, -820, 0], r: 110, yaw: 0, pitch: Math.PI / 2 },
      { p: [0, -870, 0], r: 100, yaw: 0, pitch: 0 },
      { p: [120, -420, 0], r: 110, yaw: 0, pitch: 0 },
      { p: [260, 40, 60], r: 120, yaw: 0.4, pitch: 0 },
    ],
  },
  {
    id: 'ridge', name: '山脊回廊', desc: '沿北面山脊雪线穿行，九道环门',
    scene: 'ground', medal: [52, 64, 80], start: [-500, 480, -600], startLook: [-1200, 520, -1900],
    gates: [
      { p: [-950, 420, -1400], r: 110 }, { p: [-1450, 520, -2100], r: 110 },
      { p: [-1900, 620, -2700], r: 105 }, { p: [-1200, 680, -3200], r: 105 },
      { p: [-300, 700, -3300], r: 100 }, { p: [600, 640, -2900], r: 100 },
      { p: [1300, 560, -2200], r: 105 }, { p: [1700, 480, -1400], r: 110 },
      { p: [1400, 420, -700], r: 110 },
    ],
  },
  {
    id: 'cloud', name: '云上竞速', desc: '在云盖之上四千二百米，贴着晨光绕标',
    scene: 'ground', medal: [58, 72, 90], start: [-1500, 4300, 1500], startLook: [0, 4100, 0],
    gates: [
      { p: [-900, 4250, 900], r: 130 }, { p: [-300, 4200, 200], r: 125 },
      { p: [400, 4300, -400], r: 125 }, { p: [1000, 4200, -1100], r: 125 },
      { p: [900, 4350, -1900], r: 120 }, { p: [200, 4250, -2400], r: 120 },
      { p: [-600, 4300, -2100], r: 120 }, { p: [-1100, 4200, -1300], r: 125 },
    ],
  },
  {
    id: 'orbit', name: '入轨交接', desc: '跨越近地空间，最后穿过环站桁架完成交接',
    scene: 'space', medal: [46, 58, 74], start: [15000, 5000, 5000], startLook: [9200, 3400, -6600],
    gates: [
      { p: [13000, 4400, 3000], r: 320 }, { p: [11600, 3900, 1800], r: 300 },
      { p: [10500, 3600, 700], r: 280 }, { p: [9900, 3450, -200], r: 260 },
      { p: [9450, 3400, -3200], r: 300 }, { p: [9200, 3400, -5200], r: 340 },
      { p: [9200, 3400, -7400], r: 360, yaw: Math.PI / 2 },
    ],
  },
];

export class Missions {
  constructor(ctx) {
    this.ctx = ctx;
    this.active = null;
    this.gateMeshes = [];
    this.idx = 0;
    this.time = 0;
    this.running = false;
  }

  begin(mission) {
    this.end();
    this.active = mission;
    this.idx = 0;
    this.time = 0;
    this.running = true;
    const scene = this.ctx.app.getScene(mission.scene);
    this.gateMeshes = mission.gates.map(g => ring(this.ctx, scene, g.p, g.r, g.yaw || 0, g.pitch || 0));
    this._paintGates();
    this.ctx.app.setScene(mission.scene);
    this.ctx.flight.begin(mission.scene,
      new THREE.Vector3(...mission.start), this._lookQuat(mission));
    this.ctx.ui.hud && this.ctx.ui.hud.setObjective(mission.name, '穿过 ' + (this.idx + 1) + '/' + mission.gates.length + ' 号环门');
    this.ctx.audio && this.ctx.audio.sfx('ui');
  }

  _lookQuat(mission) {
    const cam = new THREE.PerspectiveCamera();
    cam.position.set(...mission.start);
    cam.lookAt(...mission.startLook);
    return cam.quaternion;
  }

  _paintGates() {
    this.gateMeshes.forEach((m, i) => {
      const active = i === this.idx;
      const done = i < this.idx;
      m.material.color.set(done ? 0x5c86b8 : active ? 0xe8b06a : 0x556270);
      m.material.opacity = done ? 0.4 : active ? 0.95 : 0.55;
    });
  }

  end() {
    for (const m of this.gateMeshes) { m.removeFromParent(); m.geometry.dispose(); m.material.dispose(); }
    this.gateMeshes = [];
    this.running = false;
    this.active = null;
  }

  update(dt, camera) {
    if (!this.running || !this.active) return;
    this.time += dt;
    const g = this.active.gates[this.idx];
    const mesh = this.gateMeshes[this.idx];
    if (!g) { this._finish(); return; }
    // 激活门脉动
    if (mesh) {
      mesh.scale.setScalar(1 + Math.sin(performance.now() * 0.004) * 0.03);
    }
    const p = this.ctx.flight.pos;
    const d = Math.hypot(p.x - g.p[0], p.y - g.p[1], p.z - g.p[2]);
    if (d < g.r * 0.92) {
      this.ctx.audio && this.ctx.audio.sfx('gate');
      this.idx++;
      if (this.idx >= this.active.gates.length) { this._finish(); return; }
      this._paintGates();
      this.ctx.ui.hud && this.ctx.ui.hud.setObjective(this.active.name, '穿过 ' + (this.idx + 1) + '/' + this.active.gates.length + ' 号环门');
    }
    // HUD：门方向箭头与距离
    this.ctx.ui.hud && this.ctx.ui.hud.gate(
      new THREE.Vector3(...g.p), d, camera);
    this.ctx.ui.hud && this.ctx.ui.hud.timer(this.time);
  }

  _finish() {
    this.running = false;
    const m = this.active;
    const t = this.time;
    const best = this.best(m.id);
    const medal = t <= m.medal[0] ? '金牌' : t <= m.medal[1] ? '银牌' : t <= m.medal[2] ? '铜牌' : '完成';
    if (!best || t < best) this.save(m.id, t);
    this.ctx.ui.showResults(m, t, Math.min(best ?? t, t), medal);
    this.ctx.audio && this.ctx.audio.sfx('medal');
    this.ctx.flight.end();
    this.end();
  }

  best(id) {
    const v = localStorage.getItem('sts_best_' + id);
    return v ? parseFloat(v) : null;
  }
  save(id, t) { localStorage.setItem('sts_best_' + id, t.toFixed(2)); }
}
