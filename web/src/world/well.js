// well.js — 发射竖井（内衬井筒 / 层站环廊 / 导轨 / 井底发射轨道）
// 与井沿结构（绞盘塔 / 提升机房 / 筒仓 / 缆车房 / 泛光灯阵）。移植 liner.hpp / galleries.hpp。
import * as THREE from '../../vendor/three.module.js';
import { Builder, FLAG } from './builder.js';
import { panelTile, softSprite } from '../core/assets.js';
import { rng, PAL, saturate } from '../core/util.js';
import { R_WELL, DEPTH_WELL } from './heights.js';

const STEEL = 0x58656b, ICE = 0xb3bec1, BLACK = 0x343d41, ZINC = 0x8c9ca1, DECKC = 0x6c7c85;

function ring(b, y, radius, tube, color, flag = 0, segs = 18) {
  for (let i = 0; i < segs; i++) {
    const a0 = (i / segs) * Math.PI * 2, a1 = ((i + 0.92) / segs) * Math.PI * 2;
    b.pipe([Math.cos(a0) * radius, y, Math.sin(a0) * radius],
           [Math.cos(a1) * radius, y, Math.sin(a1) * radius], tube, 6, color, flag);
  }
}

/* 井筒内衬 + 层站 */
export function buildWell(b, detail = 1) {
  b.begin();
  b.basis([0, 0, 0], 0, 1);
  const R = R_WELL - 6;
  const rings = detail > 0.6 ? 30 : 18;
  const step = DEPTH_WELL / rings;
  // 层站环廊
  for (let d = 0; d < rings; d++) {
    const y = -30 - d * step;
    const seg = detail > 0.6 ? 24 : 14;
    // 主环梁
    ring(b, y, R - 3, 1.1, STEEL, 0, seg);
    ring(b, y + 1.4, R - 3, 0.5, BLACK, 0, seg);
    // 栏杆环
    if (detail > 0.4) {
      for (let i = 0; i < seg; i++) {
        const a = (i / seg) * Math.PI * 2;
        b.pipe([Math.cos(a) * (R - 6.5), y, Math.sin(a) * (R - 6.5)],
               [Math.cos(a) * (R - 6.5), y + 2.2, Math.sin(a) * (R - 6.5)], 0.09, 4, 0x71848c, 0);
      }
      ring(b, y + 2.3, R - 6.5, 0.07, 0x71848c, 0, seg);
    }
    // 暖窗条 + 井壁灯（每 3 层）
    if (d % 3 === 0) {
      for (let i = 0; i < 6; i++) {
        const a = (i / 6) * Math.PI * 2 + d * 0.35;
        b.box([Math.cos(a) * (R - 2.2), y + 1.2, Math.sin(a) * (R - 2.2)],
              [8, 1.1, 0.7], 0x3a3020, FLAG.WARMWIN);
        b.basis([Math.cos(a) * (R - 2.2), 0, Math.sin(a) * (R - 2.2)], a + Math.PI / 2, 1);
        b.box([0, y + 1.2, 0], [0.7, 1.1, 8], 0x3a3020, FLAG.WARMWIN);
        b.basis([0, 0, 0], 0, 1);
      }
    }
    // 作业灯（冷白，指向井心）
    if (d % 2 === 0) {
      const a = d * 0.9;
      b.light([Math.cos(a) * (R - 4), y + 1.5, Math.sin(a) * (R - 4)],
              [-Math.cos(a), -0.35, -Math.sin(a)], 20, 1.0, 3);
    }
  }
  // 导轨（8 根，石墨 + 黄铜线）
  for (let i = 0; i < 8; i++) {
    const a = (i / 8) * Math.PI * 2 + 0.39;
    const x = Math.cos(a) * (R - 9), z = Math.sin(a) * (R - 9);
    b.box([x, -DEPTH_WELL / 2, z], [2.2, DEPTH_WELL - 24, 3.2], 0x2c3138, 0);
    b.box([x, -DEPTH_WELL / 2, z], [0.5, DEPTH_WELL - 24, 0.9], 0xc59966, 0);
  }
  // 井壁工棚（原作 works sheds）
  const r = rng(4242);
  const sheds = detail > 0.6 ? 26 : 12;
  for (let i = 0; i < sheds; i++) {
    const a = r() * Math.PI * 2;
    const y = -40 - r() * (DEPTH_WELL - 140);
    const rr = R - 8;
    b.basis([Math.cos(a) * rr, y, Math.sin(a) * rr], a + Math.PI / 2, 1);
    b.box([0, 0, 6], [10 + r() * 14, 5 + r() * 6, 12], 0x3f4a52, FLAG.DECK);
    b.box([0, 2.4, 0.5], [6, 1.4, 0.3], 0x3a3020, FLAG.WARMWIN);
    b.basis([0, 0, 0], 0, 1);
  }
  // 井底：混凝土地面 + 发射轨道 + 停泊滑橇位
  b.box([0, -DEPTH_WELL + 1.2, 0], [R * 1.9, 2.4, R * 1.9], 0x2a3038, FLAG.DECK);
  b.box([0, -DEPTH_WELL + 3, 0], [3.4, 1.6, 260], 0x3a424c, 0);
  for (const s of [-1, 1]) {
    b.box([s * 7, -DEPTH_WELL + 2.6, 0], [0.9, 1.2, 250], 0xc59966, 0);
    b.pipe([s * 7, -DEPTH_WELL + 3.6, -120], [s * 7, -DEPTH_WELL + 3.6, 120], 0.35, 6, 0xeace99, 0);
  }
  // 井底环灯
  for (let i = 0; i < 12; i++) {
    const a = (i / 12) * Math.PI * 2;
    b.light([Math.cos(a) * (R - 14), -DEPTH_WELL + 6, Math.sin(a) * (R - 14)], [0, 1, 0], 18, 1.2, 3);
  }
  // 井口信标环（红色，16 座）
  for (let i = 0; i < 16; i++) {
    const a = (i / 16) * Math.PI * 2;
    b.box([Math.cos(a) * (R_WELL - 12), 2.2, Math.sin(a) * (R_WELL - 12)], [1.3, 1.6, 1.3], 0x611d18, FLAG.BEACON);
  }
  // 井沿泛光灯阵（8 座桅杆，射向井内）
  for (let i = 0; i < 8; i++) {
    const a = (i / 8) * Math.PI * 2 + Math.PI / 8;
    const x = Math.cos(a) * (R_WELL + 36), z = Math.sin(a) * (R_WELL + 36);
    b.pipe([x, 0, z], [x, 30, z], 0.5, 6, STEEL, 0);
    b.box([x, 30, z], [5, 1.6, 1.6], ZINC, 0);
    for (let k = -1; k <= 1; k++)
      b.light([x + k * 2, 29.4, z], [-Math.cos(a) * 0.4, -1, -Math.sin(a) * 0.4], 24, 1.35, 3);
    b.box([x, 31.2, z], [1, 1, 1], 0x611d18, FLAG.BEACON);
  }
  return b;
}

/* 井沿建筑群 */
export function buildRimStructures(b, detail = 1) {
  b.begin();
  b.basis([0, 0, 0], 0, 1);
  const r = rng(9001);
  // 筒仓 × 10
  for (let i = 0; i < 10; i++) {
    const a = (i / 10) * Math.PI * 2 + 0.3;
    const rad = 1030 + r() * 90;
    const h = 60 + r() * 90;
    const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
    b.pipe([x, -6, z], [x, h, z], 7 + r() * 5, 14, 0x9aa6ad, 0);
    b.pipe([x, h, z], [x, h + 3, z], 8.4, 14, ICE, FLAG.FROST);
    b.pipe([x, h + 3, z], [x, h + 14, z], 0.3, 5, STEEL, 0);
    b.box([x, h + 15, z], [1.2, 1.2, 1.2], 0x611d18, FLAG.BEACON);
  }
  // 提升机房 + 集装箱场（原作 rimHeadworks）
  const hh = [420, 96];
  b.basis([hh[0], 0, -140], 0.4, 1);
  b.box([0, 13, 0], [120, 26, 55], 0x3f4a52, FLAG.DECK);
  b.box([0, 27, 0], [124, 2, 59], ICE, FLAG.FROST);
  b.box([0, 16, 28], [70, 6, 1.2], 0x2a333a, FLAG.WARMWIN);
  b.box([0, 40, 0], [3, 26, 3], STEEL, 0);
  b.basis([0, 0, 0], 0, 1);
  // 容器堆场
  if (detail > 0.4) {
    const cont = [0x5a6470, 0x46586a, 0x5d6a5e, 0x6e7278, 0x6a5f52];
    for (let i = 0; i < 60; i++) {
      const gx = 340 + (i % 12) * 15.5, gz = 190 + ((i / 12) | 0) * 7.6 + (i % 2) * 3.7;
      b.box([gx, 2.6 + (i % 2) * 5.2, gz], [14.6, 5, 6.1], cont[(r() * cont.length) | 0], 0);
    }
  }
  // 绞盘塔 × 2（A 形）
  for (const [rad, a] of [[1068, 1.1], [1110, 4.5]]) {
    const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
    b.basis([x, 0, z], a, 1);
    for (const s of [-1, 1]) b.beam([s * 16, 0, 0], [0, 92, 0], 2.6, STEEL);
    b.beam([-16, 40, 0], [16, 40, 0], 1.6, BLACK);
    b.beam([-11, 66, 0], [11, 66, 0], 1.2, BLACK);
    b.box([0, 92, 0], [10, 5, 10], 0x3f4a52, FLAG.DECK);
    b.box([0, 95.4, 0], [1.4, 1.4, 1.4], 0x611d18, FLAG.BEACON);
    b.basis([0, 0, 0], 0, 1);
  }
  // 缆车房 × 2（并排井沿，不再拉细缆线避免远看锯齿）
  for (const [px, pz] of [[-177, -820], [268, -800]]) {
    b.basis([px, 0, pz], 0.2, 1);
    b.box([0, 7, 0], [26, 14, 18], 0x4a545c, FLAG.DECK);
    b.box([0, 15, 0], [27, 1.5, 19], ICE, FLAG.FROST);
    b.pipe([0, 15, 0], [0, 44, 6], 0.9, 8, STEEL, 0);
    b.box([0, 45.5, 6], [1.2, 1.2, 1.2], 0x611d18, FLAG.BEACON);
    b.basis([0, 0, 0], 0, 1);
  }
  return b;
}

/* 井筒网格（贴程序化面板贴图的圆柱内壁） */
export function buildWellTube(fogU) {
  const R = R_WELL - 2;
  const geo = new THREE.CylinderGeometry(R, R, DEPTH_WELL - 8, 96, 1, true);
  geo.scale(-1, 1, 1); // 法线朝内
  geo.translate(0, -DEPTH_WELL / 2 - 2, 0);
  const tex = panelTile();
  tex.wrapS = tex.wrapT = THREE.RepeatWrapping;
  tex.repeat.set(22, 10);
  const mat = new THREE.MeshStandardMaterial({ map: tex, color: 0x8a929a, roughness: 0.85, metalness: 0.35, side: THREE.FrontSide });
  mat.onBeforeCompile = (shader) => {
    Object.assign(shader.uniforms, fogU);
    shader.uniforms.uDepthDark = { value: 1.0 };
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', '#include <common>\nvarying vec3 vWPos;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nvWPos=(modelMatrix*vec4(position,1.0)).xyz;');
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>', `#include <common>
        varying vec3 vWPos;
        uniform vec3 uFogColor; uniform float uFogDensity, uHaze, uHazeHeight; uniform vec3 uFogTint;`)
      .replace('#include <map_fragment>', `
        { float dk = mix(0.42, 1.0, smoothstep(-880.0, -60.0, vWPos.y));
          diffuseColor.rgb *= dk; }`)
      .replace('#include <tonemapping_fragment>', `
        { float dist = length(vWPos - cameraPosition);
          float fog = 1.0 - exp(-dist * uFogDensity * 2.2);
          float f = clamp(fog, 0.0, 1.0);
          gl_FragColor.rgb = mix(gl_FragColor.rgb, uFogColor * uFogTint * 0.55, f); }
        #include <tonemapping_fragment>`);
  };
  mat.customProgramCacheKey = () => 'welltube';
  const mesh = new THREE.Mesh(geo, mat);
  mesh.receiveShadow = true;
  return mesh;
}

/* 井内雾气（缓慢涡旋的点云） */
export class WellMist {
  constructor(scene) {
    const N = 900;
    const pos = new Float32Array(N * 3), ph = new Float32Array(N), rad = new Float32Array(N), spd = new Float32Array(N);
    const r = rng(777);
    for (let i = 0; i < N; i++) {
      const a = r() * Math.PI * 2;
      rad[i] = 30 + r() * 240;
      pos[i * 3] = Math.cos(a) * rad[i];
      pos[i * 3 + 1] = -DEPTH_WELL + 10 + r() * (DEPTH_WELL - 60);
      pos[i * 3 + 2] = Math.sin(a) * rad[i];
      ph[i] = a; spd[i] = 0.02 + r() * 0.06;
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('aPh', new THREE.BufferAttribute(ph, 1));
    geo.setAttribute('aRad', new THREE.BufferAttribute(rad, 1));
    geo.setAttribute('aSpd', new THREE.BufferAttribute(spd, 1));
    this.uni = {
      uTime: { value: 0 }, uAmt: { value: 0.35 }, uMap: { value: softSprite() }, uPixel: { value: 1 },
    };
    const mat = new THREE.ShaderMaterial({
      uniforms: this.uni, transparent: true, depthWrite: false,
      vertexShader: /* glsl */`
        attribute float aPh, aRad, aSpd;
        uniform float uTime, uPixel;
        varying float vA;
        void main(){
          float a = aPh + uTime * aSpd;
          vec3 p = vec3(cos(a) * aRad, position.y + sin(uTime * 0.14 + aPh * 3.0) * 9.0, sin(a) * aRad);
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          float dist = -mv.z;
          gl_Position = projectionMatrix * mv;
          gl_PointSize = clamp(uPixel * 22000.0 / max(dist, 30.0), 8.0, 900.0);
          vA = smoothstep(1300.0, 120.0, dist);
        }`,
      fragmentShader: /* glsl */`
        uniform sampler2D uMap; uniform float uAmt;
        varying float vA;
        void main(){
          float a = texture2D(uMap, gl_PointCoord).a * vA * uAmt * 0.16;
          if (a < 0.004) discard;
          gl_FragColor = vec4(vec3(0.62, 0.68, 0.74), a * 0.65);
        }`,
    });
    this.points = new THREE.Points(geo, mat);
    this.points.frustumCulled = false;
    this.points.renderOrder = 12;
    scene.add(this.points);
  }
  update(t, amt) { this.uni.uTime.value = t; this.uni.uAmt.value = amt; }
}
