// orbit.js — 轨道环站「北冕」（在建）：环段 + 桁架 + 泊舱 + 施工无人机 + 万点灯光
// 灯光分布移植原作 lights.hpp 的 hubs/bands/lattice 思想。
import * as THREE from '../../vendor/three.module.js';
import { Builder, FLAG } from './builder.js';
import { buildDroneGeometry } from './station.js';
import { glowSprite } from '../core/assets.js';
import { rng, TAU } from '../core/util.js';
import { buildEarth, buildSpaceSky } from './earth.js';

const STEEL = 0x58656b, BLACK = 0x343d41, ICE = 0xb3bec1, HULL = 0x9aa6ad;

export const STATION_POS = new THREE.Vector3(9200, 3400, -6600);
export const RING_R = 1500;

export function buildStation() {
  const b = new Builder(77003);
  const r = rng(4242);
  const T = 260; // 环管半径
  const P = STATION_POS;
  const segs = 5; // 5 段环弧，3 段完成 2 段骨架
  const arcSpan = (TAU / segs) * 0.86;

  for (let s = 0; s < segs; s++) {
    const a0 = s * TAU / segs + 0.06;
    const done = s < 3;
    const NS = 26;
    for (let i = 0; i < NS; i++) {
      const a = a0 + (i / NS) * arcSpan;
      const a2 = a0 + ((i + 0.94) / NS) * arcSpan;
      const cx = Math.cos(a) * RING_R, cz = Math.sin(a) * RING_R;
      const cx2 = Math.cos(a2) * RING_R, cz2 = Math.sin(a2) * RING_R;
      if (done) {
        // 环管（十二面管簇）
        for (const [oy, oz, rr] of [[0, 0, T * 0.72], [T * 0.62, 0, T * 0.3], [-T * 0.62, 0, T * 0.3], [0, T * 0.62, T * 0.3], [0, -T * 0.62, T * 0.3]]) {
          b.pipe([P.x + cx + oy, P.y + oz, P.z + cz], [P.x + cx2 + oy, P.y + oz, P.z + cz2 + oz * 0], rr, 10, HULL, 0);
        }
        // 窗带
        if (i % 2 === 0) b.box([P.x + cx, P.y + T * 0.5, P.z + cz], [140, 26, 40], 0x1a2a38, FLAG.WARMWIN);
        // 连接辐条
        if (i % 6 === 0) {
          b.pipe([P.x + cx, P.y, P.z + cz], [P.x, P.y, P.z], 26, 6, STEEL, 0);
        }
      } else {
        // 骨架桁架
        b.beam([P.x + cx, P.y - T * 0.5, P.z + cz], [P.x + cx2, P.y - T * 0.5, P.z + cz2], 18, STEEL);
        b.beam([P.x + cx, P.y + T * 0.5, P.z + cz], [P.x + cx2, P.y + T * 0.5, P.z + cz2], 18, STEEL);
        b.beam([P.x + cx, P.y - T * 0.5, P.z + cz], [P.x + cx, P.y + T * 0.5, P.z + cz], 12, BLACK);
        if (i % 3 === 0) b.pipe([P.x + cx, P.y, P.z + cz], [P.x, P.y, P.z], 8, 5, 0x71848c, 0);
      }
    }
  }
  // 中枢（六棱柱 + 对接塔）
  b.basis([P.x, P.y, P.z], 0, 1);
  b.pipe([0, -420, 0], [0, 420, 0], 300, 12, HULL, 0);
  b.pipe([0, -460, 0], [0, -420, 0], 340, 12, ICE, FLAG.FROST);
  b.pipe([0, 420, 0], [0, 470, 0], 250, 12, 0x707f85, 0);
  b.box([0, 500, 0], [180, 180, 180], 0x3f4a52, FLAG.DECK);
  for (let j = 0; j < 6; j++) {
    const a = j * TAU / 6;
    b.box([Math.cos(a) * 360, 60, Math.sin(a) * 360], [90, 220, 90], 0x4a545c, 0);
    b.box([Math.cos(a) * 360, 190, Math.sin(a) * 360], [96, 40, 96], ICE, FLAG.FROST);
    b.box([Math.cos(a) * 360, 225, Math.sin(a) * 360], [30, 30, 30], 0x611d18, FLAG.BEACON);
  }
  // 太阳能板
  for (const s of [-1, 1]) {
    b.box([s * 1300, 120, 0], [900, 14, 520], 0x23344c, FLAG.WINDOW);
    b.pipe([s * 800, 0, 0], [s * 1300, 100, 0], 24, 6, STEEL, 0);
  }
  b.basis([0, 0, 0], 0, 1);

  const mesh = b.buildMesh(null); // 太空无大气雾
  return { mesh, builder: b };
}

/* 万点灯光（窗带/泊舱/信标，分布致敬 lights.hpp） */
export function buildStationLights(scene) {
  const N = 10000;
  const pos = new Float32Array(N * 3), col = new Float32Array(N * 3), pow = new Float32Array(N);
  const r = rng(77291); // 原作发射器种子
  const P = STATION_POS;
  let i = 0;
  const push = (x, y, z, c, p) => {
    if (i >= N) return;
    pos[i * 3] = x; pos[i * 3 + 1] = y; pos[i * 3 + 2] = z;
    col[i * 3] = c[0]; col[i * 3 + 1] = c[1]; col[i * 3 + 2] = c[2];
    pow[i] = p; i++;
  };
  const warm = [1.0, 0.72, 0.42], cold = [0.87, 0.93, 1.0], red = [1.0, 0.33, 0.221], green = [0.35, 1.0, 0.45];
  const segs = 5, arcSpan = (TAU / segs) * 0.86;
  // 环段灯光带（完成段密集窗光，骨架段稀疏施工灯）
  for (let s = 0; s < segs; s++) {
    const done = s < 3;
    const n = done ? 1600 : 700;
    for (let k = 0; k < n && i < N - 100; k++) {
      const a = s * TAU / segs + 0.06 + r() * arcSpan;
      const rr = RING_R + (r() - 0.5) * 60;
      const yy = P.y + (r() - 0.5) * T() * 1.6;
      const c = done ? (r() < 0.7 ? warm : cold) : (r() < 0.5 ? cold : red);
      push(P.x + Math.cos(a) * rr, yy, P.z + Math.sin(a) * rr, c, 0.5 + r() * 0.9);
    }
  }
  function T() { return 260 * 2; }
  // 中枢密集窗光
  for (let k = 0; k < 2200 && i < N; k++) {
    const a = r() * TAU, u = r() * 2 - 1;
    const y = P.y + u * 440, rad = 305 * Math.sqrt(1 - u * u * 0.96);
    push(P.x + Math.cos(a) * rad, y, P.z + Math.sin(a) * rad, r() < 0.75 ? warm : cold, 0.4 + r() * 0.8);
  }
  // 泊舱与节点灯（收拢到结构附近）
  for (let k = 0; k < 1400 && i < N; k++) {
    const a = r() * TAU;
    const rr = RING_R * (0.96 + r() * 0.08);
    push(P.x + Math.cos(a) * rr, P.y + (r() - 0.5) * 380, P.z + Math.sin(a) * rr, r() < 0.6 ? cold : warm, 0.6 + r());
  }
  // 信标（红绿，贴结构）
  for (let k = 0; k < 260 && i < N; k++) {
    const a = r() * TAU, rr = RING_R * (0.94 + r() * 0.12);
    push(P.x + Math.cos(a) * rr, P.y + (r() - 0.5) * 300, P.z + Math.sin(a) * rr, r() < 0.6 ? red : green, 1.2 + r());
  }
  // 填满剩余（细点，紧贴环带）
  while (i < N) {
    const a = r() * TAU, rr = RING_R * (0.9 + r() * 0.2);
    push(P.x + Math.cos(a) * rr, P.y + (r() - 0.5) * 340, P.z + Math.sin(a) * rr, cold, 0.22 + r() * 0.35);
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  geo.setAttribute('aCol', new THREE.BufferAttribute(col, 3));
  geo.setAttribute('aPow', new THREE.BufferAttribute(pow, 1));
  const uni = { uMap: { value: glowSprite() }, uTime: { value: 0 }, uPixel: { value: 1 }, uI: { value: 1 } };
  const mat = new THREE.ShaderMaterial({
    uniforms: uni, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `
      attribute vec3 aCol; attribute float aPow;
      uniform float uTime, uPixel;
      varying vec3 vCol; varying float vI;
      void main(){
        vec4 mv = modelViewMatrix * vec4(position, 1.0);
        float dist = -mv.z;
        gl_Position = projectionMatrix * mv;
        float flick = 0.88 + 0.12 * sin(uTime * (2.0 + aPow * 5.0) + aPow * 90.0);
        gl_PointSize = clamp(aPow * 42.0 * uPixel * 240.0 / max(dist, 10.0), 1.5, 60.0);
        vI = flick * smoothstep(90000.0, 2000.0, dist);
        vCol = aCol;
      }`,
    fragmentShader: `
      uniform sampler2D uMap; uniform float uI;
      varying vec3 vCol; varying float vI;
      void main(){ float a = texture2D(uMap, gl_PointCoord).a; gl_FragColor = vec4(vCol * a * vI * uI * 1.9, a * vI * uI); }`,
  });
  const points = new THREE.Points(geo, mat);
  points.frustumCulled = false;
  points.renderOrder = 15;
  if (scene) scene.add(points);
  return { points, uni, group: null };
}

/* 泊舱（instanced 集装箱）+ 施工无人机 */
export function buildStationProps(scene) {
  const r = rng(515);
  const podGeo = new THREE.BoxGeometry(90, 60, 150);
  const podMat = new THREE.MeshStandardMaterial({ color: 0x5d6a74, roughness: 0.7, metalness: 0.4 });
  const pods = new THREE.InstancedMesh(podGeo, podMat, 42);
  const m = new THREE.Matrix4(), q = new THREE.Quaternion(), up = new THREE.Vector3(0, 1, 0);
  for (let i = 0; i < 42; i++) {
    const s = i % 5;
    if (s >= 3) { m.makeScale(0, 0, 0); pods.setMatrixAt(i, m); continue; }
    const a = s * TAU / 5 + 0.06 + r() * (TAU / 5) * 0.8;
    const rr = RING_R + (r() - 0.5) * 500;
    const p = new THREE.Vector3(STATION_POS.x + Math.cos(a) * rr, STATION_POS.y + (r() - 0.5) * 600, STATION_POS.z + Math.sin(a) * rr);
    q.setFromAxisAngle(up, -a + Math.PI / 2);
    m.compose(p, q, new THREE.Vector3(1, 1, 1).multiplyScalar(0.8 + r() * 0.7));
    pods.setMatrixAt(i, m);
  }
  pods.instanceMatrix.needsUpdate = true;
  pods.frustumCulled = false;
  scene.add(pods);

  // 施工无人机
  const db = buildDroneGeometry(14);
  const dm = db.buildMesh(null);
  const drones = new THREE.InstancedMesh(dm.geometry, dm.material, 26);
  drones.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
  drones.frustumCulled = false;
  scene.add(drones);
  return { pods, drones };
}
