// util.js — 数学工具 / 噪声 / 原作关键帧插值器移植
// 移植自 snow-to-space/src/camera.hpp 的 sample()：单调三次插值（同号取调和平均斜率，端点钳制）

export const clamp = (x, a, b) => x < a ? a : x > b ? b : x;
export const lerp = (a, b, w) => a + (b - a) * w;
export const saturate = x => clamp(x, 0, 1);
export const smooth = (a, b, x) => { const q = saturate((x - a) / (b - a)); return q * q * (3 - 2 * q); };
export const rad = d => d * Math.PI / 180;
export const deg = r => r * 180 / Math.PI;
export const expFog = (d, density) => 1 - Math.exp(-density * d);
export const TAU = Math.PI * 2;

/* ---------- 确定性随机（mulberry32） ---------- */
export function rng(seed) {
  let a = seed >>> 0;
  return function () {
    a |= 0; a = a + 0x6D2B79F5 | 0;
    let t = Math.imul(a ^ a >>> 15, 1 | a);
    t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t;
    return ((t ^ t >>> 14) >>> 0) / 4294967296;
  };
}
export function pick(r, arr) { return arr[Math.min(arr.length - 1, r() * arr.length) | 0]; }
export function rrange(r, a, b) { return a + (b - a) * r(); }

/* ---------- 哈希值噪声（对应原作的 seeded noise 体积） ---------- */
function hashi(x, y, z) {
  let h = (x * 374761393 + y * 668265263 + (z | 0) * 2147483647) | 0;
  h = (h ^ (h >>> 13)) | 0;
  h = Math.imul(h, 1274126177) | 0;
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}
export function noise2(x, y) {
  const xi = Math.floor(x), yi = Math.floor(y);
  const xf = x - xi, yf = y - yi;
  const u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf);
  const a = hashi(xi, yi, 0), b = hashi(xi + 1, yi, 0), c = hashi(xi, yi + 1, 0), d = hashi(xi + 1, yi + 1, 0);
  return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v;
}
export function noise3(x, y, z) {
  const xi = Math.floor(x), yi = Math.floor(y), zi = Math.floor(z);
  const xf = x - xi, yf = y - yi, zf = z - zi;
  const u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf), w = zf * zf * (3 - 2 * zf);
  const n = (X, Y, Z) => hashi(xi + X, yi + Y, zi + Z);
  const l1 = lerp(n(0, 0, 0), n(1, 0, 0), u), l2 = lerp(n(0, 1, 0), n(1, 1, 0), u);
  const l3 = lerp(n(0, 0, 1), n(1, 0, 1), u), l4 = lerp(n(0, 1, 1), n(1, 1, 1), u);
  return lerp(lerp(l1, l2, v), lerp(l3, l4, v), w);
}
export function fbm2(x, y, oct = 5, gain = 0.5, lac = 2.0) {
  let s = 0, a = 1, t = 0;
  for (let i = 0; i < oct; i++) { s += a * noise2(x, y); t += a; a *= gain; x = x * lac + 13.7; y = y * lac + 7.3; }
  return s / t;
}
export function fbm3(x, y, z, oct = 4, gain = 0.5, lac = 2.0) {
  let s = 0, a = 1, t = 0;
  for (let i = 0; i < oct; i++) { s += a * noise3(x, y, z); t += a; a *= gain; x = x * lac + 11.1; y = y * lac + 5.7; z = z * lac + 3.3; }
  return s / t;
}
// 山脊噪声（原作 alpine 的 ridged fBm 等效物）
export function ridged2(x, y, oct = 6, gain = 0.55, lac = 2.07) {
  let s = 0, a = 1, t = 0, w = 1;
  for (let i = 0; i < oct; i++) {
    const n = 1 - Math.abs(2 * noise2(x, y) - 1);
    s += a * (n * n * w); t += a;
    w = saturate(n * 1.6);
    a *= gain; x = x * lac + 3.1; y = y * lac + 9.7;
  }
  return s / t;
}

/* ---------- 原作关键帧插值器（camera.hpp::sample 的忠实移植） ---------- */
// keys: [[t, v0, v1, v2, v3], ...] 按 t 升序；返回 4 分量数组
export function sample4(t, keys) {
  const n = keys.length;
  if (t <= keys[0][0]) return keys[0].slice(1);
  if (t >= keys[n - 1][0]) return keys[n - 1].slice(1);
  let i = 0;
  while (keys[i + 1][0] < t) i++;
  const k0 = keys[i], k1 = keys[i + 1];
  const dt = k1[0] - k0[0], x = (t - k0[0]) / dt;
  const slope = (l, r) => (l * r <= 0 ? 0 : 2 * l * r / (l + r));
  const m = [0, 0, 0, 0], a = [0, 0, 0, 0], b = [0, 0, 0, 0], out = [0, 0, 0, 0];
  for (let c = 0; c < 4; c++) {
    m[c] = (k1[c + 1] - k0[c + 1]) / dt;
    if (i === 0) a[c] = m[c];
    else {
      const pm = (k0[c + 1] - keys[i - 1][c + 1]) / (k0[0] - keys[i - 1][0]);
      a[c] = slope(m[c], pm);
    }
    if (i + 2 >= n) b[c] = m[c];
    else {
      const nm = (keys[i + 2][c + 1] - k1[c + 1]) / (keys[i + 2][0] - k1[0]);
      b[c] = slope(m[c], nm);
    }
    const s = x * x * (3 - 2 * x);
    out[c] = k0[c + 1] + (k1[c + 1] - k0[c + 1]) * s + (a[c] * (1 - x) - b[c] * x) * (x * (1 - x) * dt);
  }
  return out;
}
// 标量轨道便捷版
export function sample1(t, keys) {
  const s = sample4(t, keys.map(k => [k[0], k[1], 0, 0, 0]));
  return s[0];
}

/* ---------- 颜色 ---------- */
import * as THREE from '../../vendor/three.module.js';
export const C = (hex) => new THREE.Color(hex);
// 原作调色板（terrain.metal / mesh.metal 摘录）
export const PAL = {
  snowAlbedo: C(0xb8c0c3), snowTint: [0.914, 0.973, 1.013],
  rockSlate: [0.941, 1.0, 1.034], rockDark: [0.152, 0.19, 0.217], granite: [0.49, 0.548, 0.58],
  hazeFar: [0.379, 0.427, 0.472], hazeNear: [0.562, 0.581, 0.599], aerialFog: [0.394, 0.458, 0.488],
  skyOvercast: [0.838, 0.956, 1.026], skyWarm: [0.094, 0.061, 0.028],
  cloudSilver: [0.894, 0.991, 1.046], cloudHigh: [0.863, 0.965, 1.034],
  nightSea: [0.008, 0.024, 0.031], iceDark: [0.074, 0.155, 0.183], iceLight: [0.284, 0.401, 0.437],
  cityWarm: [1.0, 0.62, 0.39], portWarm: [0.927, 0.676, 0.478],
  auroraGreen: [0.69, 0.94, 0.95], auroraPink: [0.98, 0.576, 0.612],
  auroraRose: [0.075, 0.046, 0.049], auroraCool: [0.101, 0.098, 0.092],
  rimBlue: [0.48, 0.789, 0.995], exhaustCore: [0.476, 0.849, 0.969],
  headlightWarm: [1.0, 0.852, 0.624], tailCold: [0.871, 0.949, 0.941],
  beaconRed: [1.0, 0.33, 0.221], workCold: [0.946, 0.971, 1.0],
  steel: 0x58656b, ice: 0xb3bec1, black: 0x343d41, zinc: 0x8c9ca1,
};

/* ---------- 其它 ---------- */
export function fmtTime(sec) {
  const m = Math.floor(sec / 60), s = Math.floor(sec % 60);
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
}
export function fmtTimeMs(sec) {
  const m = Math.floor(sec / 60), s = sec % 60;
  return `${String(m).padStart(2, '0')}:${s.toFixed(1).padStart(4, '0')}`;
}
export function ease(t) { return t < 0.5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2; }
