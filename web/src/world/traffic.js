// traffic.js — 矿区交通：运矿车队（实例化）+ 货运无人机群 + 发射滑橇与点火特效
// 移植原作 traffic.hpp / haul.hpp / flight_path.hpp 的车流思想。
import * as THREE from '../../vendor/three.module.js';
import { Builder, FLAG } from './builder.js';
import { buildDroneGeometry } from './station.js';
import { glowSprite, softSprite } from '../core/assets.js';
import { rng, saturate, clamp, lerp } from '../core/util.js';
import { R_WELL, DEPTH_WELL } from './heights.js';

const STEEL = 0x58656b, BLACK = 0x343d41, ZINC = 0x8c9ca1;

/* ---------- 车辆几何 ---------- */
function dumperBuilder() {
  const b = new Builder(1177);
  b.begin(); b.basis([0, 0, 0], 0, 1);
  // +Z 为前进方向
  b.box([0, 1.7, 0], [3.6, 1.7, 15.5], 0x3c464e, 0);
  b.box([0, 3.1, -0.6], [4.3, 3.4, 10.8], 0x6b5648, 0);       // 翻斗
  b.box([0, 4.9, -2.4], [4.0, 0.6, 7.2], 0x7a4b32, 0);
  b.box([0, 3.4, 6.4], [3.2, 3.0, 2.9], 0xb1b9bb, 0);          // 驾驶室
  b.box([0, 3.7, 7.85], [2.4, 1.5, 0.4], 0x1a2a38, FLAG.WARMWIN);
  b.box([0, 5.4, 6.4], [0.7, 0.7, 0.7], 0x611d18, FLAG.BEACON);
  for (const s of [-1, 1]) {
    b.box([s * 1.55, 1.35, 6.1], [0.5, 0.55, 0.5], 0xfff2dd, FLAG.HEADLIGHT);
    b.box([s * 1.75, 2.6, -5.9], [0.4, 0.4, 0.4], 0xdedeff, 3);
  }
  for (const z of [-4.6, -1.4, 1.8, 5.0]) for (const s of [-1, 1])
    b.pipe([s * 1.95, 0.95, z], [s * 1.95, 0.95, z + 0.01], 1.05, 10, 0x1c2126, 0);
  return b;
}
function roverBuilder() {
  const b = new Builder(2288);
  b.begin(); b.basis([0, 0, 0], 0, 1);
  b.box([0, 1.5, 0], [2.7, 1.6, 8.6], 0x4a545c, 0);
  b.box([0, 2.9, 1.4], [2.5, 1.6, 4.2], 0xb1b9bb, 0);
  b.box([0, 3.0, 3.55], [1.8, 1.0, 0.3], 0x1a2a38, FLAG.WARMWIN);
  b.box([0, 4.2, 1.4], [0.5, 0.5, 0.5], 0x611d18, FLAG.BEACON);
  for (const s of [-1, 1]) {
    b.box([s * 1.15, 1.15, 4.15], [0.4, 0.45, 0.4], 0xfff2dd, FLAG.HEADLIGHT);
    b.box([s * 1.3, 2.0, -4.25], [0.35, 0.35, 0.35], 0xdedeff, 3);
  }
  for (const z of [-2.8, 0.6, 3.2]) for (const s of [-1, 1])
    b.pipe([s * 1.45, 0.75, z], [s * 1.45, 0.75, z + 0.01], 0.8, 8, 0x1c2126, 0);
  return b;
}

/* ---------- 车灯光点层（跟随车辆） ---------- */
class VehicleGlow {
  constructor(scene, max) {
    const pos = new Float32Array(max * 3), col = new Float32Array(max * 3), pow = new Float32Array(max);
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('aCol', new THREE.BufferAttribute(col, 3));
    geo.setAttribute('aPow', new THREE.BufferAttribute(pow, 1));
    geo.setDrawRange(0, 0);
    this.uni = { uTime: { value: 0 }, uMap: { value: glowSprite() }, uPixel: { value: 1 }, uI: { value: 1 } };
    const mat = new THREE.ShaderMaterial({
      uniforms: this.uni, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
      vertexShader: /* glsl */`
        attribute vec3 aCol; attribute float aPow;
        uniform float uPixel; varying vec3 vCol; varying float vI;
        void main(){
          vec4 mv = modelViewMatrix * vec4(position, 1.0);
          float dist = -mv.z;
          gl_Position = projectionMatrix * mv;
          gl_PointSize = clamp(aPow * 60.0 * uPixel * 120.0 / max(dist, 2.0), 3.5, 90.0);
          vI = smoothstep(3000.0, 200.0, dist);
          vCol = aCol;
        }`,
      fragmentShader: /* glsl */`
        uniform sampler2D uMap; uniform float uI;
        varying vec3 vCol; varying float vI;
        void main(){ float a = texture2D(uMap, gl_PointCoord).a; gl_FragColor = vec4(vCol * a * vI * uI * 2.6, a * vI * uI); }`,
    });
    this.points = new THREE.Points(geo, mat);
    this.points.frustumCulled = false;
    this.points.renderOrder = 16;
    scene.add(this.points);
    this.max = max;
  }
  begin() { this.n = 0; const p = this.points.geometry.attributes; }
  push(x, y, z, r, g_, b_, pow) {
    if (this.n >= this.max) return;
    const g = this.points.geometry.attributes;
    g.position.setXYZ(this.n, x, y, z);
    g.aCol.setXYZ(this.n, r, g_, b_);
    g.aPow.setX(this.n, pow);
    this.n++;
  }
  end() {
    const g = this.points.geometry.attributes;
    g.position.needsUpdate = true; g.aCol.needsUpdate = true; g.aPow.needsUpdate = true;
    this.points.geometry.setDrawRange(0, this.n);
  }
}

/* ---------- 主交通系统 ---------- */
export class Traffic {
  constructor(scene, fogU, roads, quality) {
    this.scene = scene;
    this.t = 0;
    this.speedScale = 1;
    this.lightsOn = 1;
    const detail = quality < 2 ? 0.4 : 1;

    // 车辆实例
    const mkInst = (b, n) => {
      const m = b.buildMesh(fogU);
      const im = new THREE.InstancedMesh(m.geometry, m.material, n);
      im.castShadow = true;
      im.count = n;
      im.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
      im.frustumCulled = false; // 实例包围球在原点，避免被误剔除
      scene.add(im);
      return im;
    };
    this.dumpers = mkInst(dumperBuilder(), detail > 0.5 ? 66 : 30);
    this.rovers = mkInst(roverBuilder(), detail > 0.5 ? 22 : 10);

    // 无人机
    const db = buildDroneGeometry(1.0);
    const dm = db.buildMesh(fogU);
    this.drones = new THREE.InstancedMesh(dm.geometry, dm.material, detail > 0.5 ? 42 : 18);
    this.drones.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
    this.drones.frustumCulled = false;
    scene.add(this.drones);

    this.glow = new VehicleGlow(scene, 400);

    // 路线：approach / spiral / ring（speed = 每秒走过的弧长比例）
    this.routes = [];
    const r = rng(7001);
    // 进场公路（南谷 → 场南门，全程约 250 秒）
    this.routes.push({ curve: roads.approach, n: 14, speed: 0.004, kind: 0, span: 0.75, lane: 2.6 });
    // 螺旋矿道（下行重载 / 上行空载）
    this.routes.push({ curve: roads.spiral, n: 20, speed: 0.008, kind: 0, span: 1.0, lane: 2.9 });
    this.routes.push({ curve: roads.spiral, n: 12, speed: -0.01, kind: 1, span: 0.9, lane: -2.9 });
    // 井沿环道（约 354 秒一圈）
    this.routes.push({ curve: roads.ring, n: 9, speed: 0.0028, kind: 1, span: 1.0, lane: 4.5 });

    // 无人机路径（椭圆轨道 + 井口吊运）
    this.dronePaths = [];
    for (let i = 0; i < 42; i++) {
      const a = r() * Math.PI * 2;
      this.dronePaths.push({
        cx: Math.cos(a) * (120 + r() * 620), cz: Math.sin(a) * (120 + r() * 620),
        rx: 60 + r() * 220, rz: 50 + r() * 200, h: 60 + r() * 320,
        spd: (0.05 + r() * 0.1) * (r() < 0.5 ? 1 : -1), ph: r() * Math.PI * 2,
        bob: 2 + r() * 5,
      });
    }
    this.dronePaths[0] = { cx: 0, cz: 0, rx: 190, rz: 190, h: -60, spd: 0.1, ph: 0, bob: 8 }; // 井内巡航

    // 发射滑橇
    this._buildSled(fogU);
    this.launchP = -1; // -1 隐藏
    this._buildLaunchFX();
    this._m4 = new THREE.Matrix4();
    this._q = new THREE.Quaternion();
    this._vA = new THREE.Vector3(0, 1, 0);
    this._up = new THREE.Vector3(0, 1, 0);
  }

  _buildSled(fogU) {
    const b = new Builder(81001);
    b.begin(); b.basis([0, 0, 0], 0, 1);
    b.box([0, 1.1, 0], [9, 1.8, 56], 0x2c343c, 0);
    for (const s of [-1, 1]) {
      b.box([s * 4.6, 0.5, 0], [1.5, 1.2, 54], 0x1f262c, 0);
      b.box([s * 4.2, 2.6, 0], [0.6, 0.5, 50], 0xc59966, 0);   // 导电轨
    }
    // 货舱（三层集装箱）
    const cont = [0x5a6470, 0x46586a, 0x5d6a5e, 0x6e7278];
    const rc = rng(311);
    for (let row = 0; row < 3; row++) {
      const z0 = -21 + row * 17;
      for (let col = 0; col < 2; col++) {
        b.box([(col - 0.5) * 3.9, 4.3, z0], [3.6, 4.4, 15.4], cont[(rc() * cont.length) | 0], 0);
      }
    }
    b.box([0, 8.2, 0], [8.6, 1.1, 40], STEEL, 0);
    b.box([0, 9.6, -18], [2.2, 2.0, 4.0], 0x611d18, FLAG.BEACON);
    b.box([0, 9.6, 18], [2.2, 2.0, 4.0], 0x611d18, FLAG.BEACON);
    b.box([0, 2.2, 28.4], [5.5, 0.7, 0.7], 0xbfe6ff, 5);
    const m = b.buildMesh(fogU);
    this.sled = new THREE.Group();
    this.sled.add(m);
    this.sled.visible = false;
    this.scene.add(this.sled);
  }

  _buildLaunchFX() {
    // 尾焰粒子
    const N = 700;
    const pos = new Float32Array(N * 3), seed = new Float32Array(N);
    for (let i = 0; i < N; i++) seed[i] = Math.random();
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('aSeed', new THREE.BufferAttribute(seed, 1));
    this.fxU = {
      uTime: { value: 0 }, uMap: { value: softSprite() }, uI: { value: 0 },
      uOrigin: { value: new THREE.Vector3() }, uPixel: { value: 1 },
    };
    const mat = new THREE.ShaderMaterial({
      uniforms: this.fxU, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
      vertexShader: /* glsl */`
        attribute float aSeed;
        uniform float uTime, uPixel; uniform vec3 uOrigin;
        varying float vA; varying float vHot;
        void main(){
          float life = fract(uTime * (0.55 + aSeed * 0.7) + aSeed * 7.7);
          float rad = (0.1 + life * 1.7) * (8.0 + aSeed * 13.0);
          float ang = aSeed * 43.0 + uTime * (1.5 + aSeed);
          vec3 p = uOrigin + vec3(cos(ang) * rad, -life * (300.0 + aSeed * 200.0), sin(ang) * rad);
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          float dist = -mv.z;
          gl_Position = projectionMatrix * mv;
          gl_PointSize = clamp(uPixel * (3000.0 + aSeed * 6000.0) / max(dist, 20.0), 3.0, 460.0);
          vA = (1.0 - life) * smoothstep(4000.0, 300.0, dist);
          vHot = 1.0 - life;
        }`,
      fragmentShader: /* glsl */`
        uniform sampler2D uMap; uniform float uI;
        varying float vA; varying float vHot;
        void main(){
          float a = texture2D(uMap, gl_PointCoord).a * vA * uI;
          vec3 c = mix(vec3(0.30, 0.55, 0.95), vec3(1.0, 0.85, 0.6), pow(vHot, 2.0));
          gl_FragColor = vec4(c * a * 2.2, a);
        }`,
    });
    this.plume = new THREE.Points(geo, mat);
    this.plume.frustumCulled = false;
    this.plume.renderOrder = 18;
    this.scene.add(this.plume);
    // 冲击波环
    const ringGeo = new THREE.RingGeometry(0.72, 1.0, 64);
    this.ringU = { uI: { value: 0 } };
    const ringMat = new THREE.ShaderMaterial({
      uniforms: this.ringU, transparent: true, depthWrite: false, side: THREE.DoubleSide,
      blending: THREE.AdditiveBlending,
      vertexShader: `varying vec2 vUv; void main(){ vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position,1.0); }`,
      fragmentShader: `uniform float uI; varying vec2 vUv;
        void main(){ float a = uI * smoothstep(1.0, 0.0, vUv.y) * 0.8; gl_FragColor = vec4(vec3(0.75,0.85,1.0) * a, a); }`,
    });
    this.shock = new THREE.Mesh(ringGeo, ringMat);
    this.shock.rotation.x = -Math.PI / 2;
    this.shock.visible = false;
    this.scene.add(this.shock);
    // 头部强光精灵
    const hgMat = new THREE.SpriteMaterial({
      map: glowSprite(), color: 0xbfe0ff, blending: THREE.AdditiveBlending,
      transparent: true, depthWrite: false,
    });
    this.headGlow = new THREE.Sprite(hgMat);
    this.headGlow.visible = false;
    this.scene.add(this.headGlow);
  }

  setLaunch(p) { // p<0 隐藏；0..1 发射进度；>1 继续爬升（第五章接力）
    this.launchP = p;
    this.sled.visible = p >= 0;
    if (p >= 0) {
      // 加速曲线：慢起 → 猛推 → 出井后匀速继续
      const q = Math.pow(clamp(p, 0, 1), 2.6) + Math.max(0, p - 1) * 0.22;
      const y = -DEPTH_WELL + 26 + q * (DEPTH_WELL + 3200);
      this.sled.position.set(0, y, 0);
      const thrust = p > 0.02 && p < 3.5;
      this.fxU.uI.value = thrust ? 1 : (p < 0.02 ? 0.4 : 0);
      this.fxU.uOrigin.value.set(0, y - 30, 0);
      // 头部强光（远看如星）
      if (this.headGlow) {
        this.headGlow.visible = thrust;
        this.headGlow.position.set(0, y + 34, 0);
        const s = 46 + Math.min(90, p * 26);
        this.headGlow.scale.set(s, s, 1);
      }
      // 出井冲击波
      if (y > -40 && y < 400) {
        const k = (y + 40) / 440;
        this.shock.visible = true;
        this.shock.position.set(0, 4, 0);
        const s = 300 + k * 2400;
        this.shock.scale.set(s, s, 1);
        this.ringU.uI.value = (1 - k) * 1.4;
      } else this.shock.visible = false;
    } else {
      this.fxU.uI.value = 0;
      this.shock.visible = false;
      if (this.headGlow) this.headGlow.visible = false;
    }
  }

  update(dt, wallT) {
    this.t += dt * this.speedScale;
    const t = this.t;
    this.glow.begin();
    let dI = 0, rI = 0;
    const up = this._up, mA = this._vA;
    const place = (im, idx, p, dir, scl) => {
      const m = this._m4;
      // 朝向：+Z 前进方向
      const look = new THREE.Matrix4().lookAt(new THREE.Vector3(0, 0, 0), dir.clone().negate(), up);
      const q = this._q.setFromRotationMatrix(look);
      m.compose(p, q, new THREE.Vector3(scl, scl, scl));
      im.setMatrixAt(idx, m);
    };
    for (const route of this.routes) {
      const im = route.kind === 0 ? this.dumpers : this.rovers;
      const dirSign = Math.sign(route.speed) || 1;
      for (let i = 0; i < route.n; i++) {
        let idx = route.kind === 0 ? dI++ : rI++;
        if (route.kind === 0 && idx >= this.dumpers.count) break;
        if (route.kind === 1 && idx >= this.rovers.count) break;
        let s = (t * route.speed + i / route.n) % 1;
        if (s < 0) s += 1;
        // 限速停等（发射准备时全停）
        const p = route.curve.getPointAt(s);
        const tan = route.curve.getTangentAt(s).multiplyScalar(dirSign).normalize();
        const side = new THREE.Vector3(-tan.z, 0, tan.x);
        p.addScaledVector(side, route.lane);
        place(im, idx, p, tan, 1);
        // 车灯
        if (this.lightsOn > 0.1) {
          const front = p.clone().addScaledVector(tan, 6.5);
          this.glow.push(front.x, front.y + 1.6, front.z, 1.0, 0.852, 0.624, 3.0);
          const back = p.clone().addScaledVector(tan, -6.5);
          this.glow.push(back.x, back.y + 2.6, back.z, 0.871, 0.949, 0.941, 1.6);
        }
      }
    }
    this.dumpers.instanceMatrix.needsUpdate = true;
    this.rovers.instanceMatrix.needsUpdate = true;
    // 无人机
    const dN = this.drones.count;
    for (let i = 0; i < dN; i++) {
      const P = this.dronePaths[i % this.dronePaths.length];
      const a = wallT * P.spd + P.ph;
      const x = P.cx + Math.cos(a) * P.rx;
      const z = P.cz + Math.sin(a) * P.rz;
      const y = P.h + Math.sin(wallT * 0.5 + P.ph) * P.bob;
      const dir = new THREE.Vector3(-Math.sin(a) * P.rx, 0, Math.cos(a) * P.rz).normalize();
      place(this.drones, i, new THREE.Vector3(x, y, z), dir, 1);
      if (this.lightsOn > 0.1 && i % 3 === 0)
        this.glow.push(x, y + 1.2, z, 0.95, 0.95, 1.0, 0.35);
    }
    this.drones.instanceMatrix.needsUpdate = true;
    this.glow.end();
    this.fxU.uTime.value = wallT;
  }
  dispose() {
    this.scene.remove(this.dumpers, this.rovers, this.drones, this.sled, this.plume, this.shock, this.glow.points);
  }
}
