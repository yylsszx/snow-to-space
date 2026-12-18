// station.js — 主雷达站（移植原作 station.hpp beaconStation：二十面体雷达罩、
// 服务甲板环、四柱支撑、检修塔、信标阵）与基地营、货运无人机
import { Builder, FLAG } from './builder.js';
import { rng } from '../core/util.js';

const STEEL = 0x58656b, ICE = 0xb3bec1, BLACK = 0x343d41, ZINC = 0x8c9ca1;

/* 环形管（短管段拼成） */
function ring(b, y, radius, tube, color, flag = 0, segs = 20) {
  for (let i = 0; i < segs; i++) {
    const a0 = (i / segs) * Math.PI * 2, a1 = ((i + 0.92) / segs) * Math.PI * 2;
    b.pipe([Math.cos(a0) * radius, y, Math.sin(a0) * radius],
           [Math.cos(a1) * radius, y, Math.sin(a1) * radius], tube, 6, color, flag);
  }
}

/* 二十面体雷达罩（Y 轴向上；原作：12 顶点、成对面细分、陶瓷白随机取色） */
function radome(b, radius, cy, rngf) {
  const pts = [[0, 1, 0], [0, -1, 0]];
  for (let i = 0; i < 10; i++) {
    const a = i * Math.PI / 5 + 0.06;
    pts.push([0.89442719 * Math.cos(a), i % 2 ? 0.4472136 : -0.4472136, 0.89442719 * Math.sin(a)]);
  }
  const whites = [0xf9f9f9, 0xfdfdfd, 0xfafafa, 0xffffff, 0xefefef];
  const n = 5;
  const dist = (p, q) => Math.hypot(p[0] - q[0], p[1] - q[1], p[2] - q[2]);
  for (let i = 0; i < 10; i++) for (let j = i + 1; j < 11; j++) for (let k = j + 1; k < 12; k++) {
    if (dist(pts[i], pts[j]) > 1.06 || dist(pts[i], pts[k]) > 1.06 || dist(pts[j], pts[k]) > 1.06) continue;
    const unit = (a, bb) => {
      const v = [
        pts[i][0] * (n - a - bb) + pts[j][0] * a + pts[k][0] * bb,
        pts[i][1] * (n - a - bb) + pts[j][1] * a + pts[k][1] * bb,
        pts[i][2] * (n - a - bb) + pts[j][2] * a + pts[k][2] * bb,
      ];
      const l = Math.hypot(v[0], v[1], v[2]);
      return [v[0] / l * radius, v[1] / l * radius + cy, v[2] / l * radius];
    };
    const panel = (a, b2, c) => {
      // 原作的绕序检查：确保面法线朝外
      const ab = [b2[0] - a[0], b2[1] - a[1], b2[2] - a[2]], ac = [c[0] - a[0], c[1] - a[1], c[2] - a[2]];
      const nx = ab[1] * ac[2] - ab[2] * ac[1], ny = ab[2] * ac[0] - ab[0] * ac[2], nz = ab[0] * ac[1] - ab[1] * ac[0];
      if (nx * a[0] + ny * (a[1] - cy) + nz * a[2] < 0) { const t = b2; b2 = c; c = t; }
      b._tri(a, b2, c, whites[(rngf() * whites.length) | 0], FLAG.CERAMIC);
    };
    for (let u = 0; u < n; u++) for (let v = 0; v < n - u; v++) {
      panel(unit(u, v), unit(u + 1, v), unit(u, v + 1));
      if (u + v + 2 <= n) panel(unit(u + 1, v), unit(u + 1, v + 1), unit(u, v + 1));
    }
  }
}

/* 主雷达站。pos = 甲板原点（建议 ground + 71），radius ≈ 40 */
export function buildMainStation(b, pos, radius = 40, detail = 1) {
  const rngf = rng(20071);
  b.begin();
  b.basis(pos, 0.34, 1);
  const H = radius / 6.61;
  const colTop = -4.7 * H, colBot = -12.41 * H;

  radome(b, radius, -4.1 * H, rngf);
  // 裙环
  ring(b, -4.63 * H, radius * 1.094, 0.9 * H, STEEL, 0, 24);
  ring(b, -3.92 * H, radius * 1.100, 0.95 * H, ICE, FLAG.FROST, 24);
  ring(b, -3.47 * H, radius * 0.882, 0.35 * H, ICE, FLAG.FROST, 24);

  // 四柱支撑
  const nCols = 4;
  for (let i = 0; i < nCols; i++) {
    const a = 0.5 * Math.PI * i - 0.156;
    const cx = 5.53 * Math.sin(a) * H, cz = -5.53 * Math.cos(a) * H;
    b.basis([pos[0] + cx, pos[1], pos[2] + cz], a, 1);
    b.pipe([0, colBot, 0], [0, colTop, 0], 0.753 * H, 12, ZINC, 0);
    b.pipe([0, -11.88 * H, 0], [0, -10.43 * H, 0], 1.12 * H, 10, STEEL, 0);
    for (const h of [-4.79, -5.27, -6.97, -9.07, -10.41]) {
      b.pipe([0, h * H - 0.208 * H, 0], [0, h * H, 0], 0.981 * H, 14, STEEL, 0);
      b.pipe([0, h * H, 0], [0, h * H + 0.094 * H, 0], 1.071 * H, 14, ICE, FLAG.FROST);
    }
    if (detail > 0.6) for (let j = 0; j < 8; j++) {
      const q = Math.PI * j * 0.25;
      const x = 0.787 * Math.cos(q) * H, z = 0.787 * Math.sin(q) * H;
      b.pipe([x, -10.92 * H, z], [x, -4.58 * H, z], 0.049 * H, 5, 0x71848c, 0);
      b.box([x, -5.34 * H, z], [0.15 * H, 0.16 * H, 0.42 * H], BLACK);
    }
    b.box([0, colTop - 0.6, 0], [1.4, 1.4, 1.4], 0x611d18, FLAG.BEACON);
  }
  // 柱间交叉撑
  b.basis(pos, 0.34, 1);
  for (let i = 0; i < nCols; i++) {
    const a1 = 0.5 * Math.PI * i - 0.156, a2 = 0.5 * Math.PI * ((i + 1) % nCols) - 0.156;
    const p1 = [Math.sin(a1) * 5.53 * H, 0, -Math.cos(a1) * 5.53 * H];
    const p2 = [Math.sin(a2) * 5.53 * H, 0, -Math.cos(a2) * 5.53 * H];
    b.beam([pos[0] + p1[0], pos[1] - 10.4 * H, pos[2] + p1[2]], [pos[0] + p2[0], pos[1] - 6.4 * H, pos[2] + p2[2]], 0.32 * H, STEEL);
    b.beam([pos[0] + p1[0], pos[1] - 6.4 * H, pos[2] + p1[2]], [pos[0] + p2[0], pos[1] - 10.4 * H, pos[2] + p2[2]], 0.32 * H, BLACK);
  }

  // 服务甲板环（8 段：栏杆 + 格栅 + 冰凌 + 作业灯）
  for (let j = 0; j < 8; j++) {
    const angle = Math.PI * (j + 0.5) / 4;
    const bx = pos[0] + 6.667 * Math.sin(angle) * H, bz = pos[2] - 6.667 * Math.cos(angle) * H;
    b.basis([bx, pos[1], bz], angle + 0.34, 1);
    for (let v = -5; v <= 5; v++) {
      const x = v * 0.483 * H;
      b.box([x, 0, -4.267 * H], [0.19 * H, 0.23 * H, 0.63 * H], v % 2 ? STEEL : BLACK);
      b.box([x, 0.071 * H, -3.67 * H], [0.042 * H, 0.052 * H, 0.357 * H], ICE, FLAG.FROST);
    }
    for (const h of [-3.51, -3.7, -4.1, -4.57])
      b.box([0, 0, h * H], [5.54 * H, 0.081 * H, 0.056 * H], h > -4 ? ICE : STEEL);
    if (detail > 0.5) for (let u = 0; u < 12; u++) {
      const x = b.rand(-2.6, 2.6) * H, hgt = b.rand(0.13, 0.72) * H;
      b.pipe([x, -4.71 * H - hgt, 0], [x, -4.55 * H, 0], b.rand(0.011, 0.048) * H, 4, ICE, FLAG.FROST);
    }
    if (j % 2 === 0) b.light([2.2 * H, -3.9 * H, 0], [0, -1, 0], 12, 0.45, 3);
  }

  // 中央构件 + 十二向斜撑
  b.basis(pos, 0.34, 1);
  b.pipe([0, -5.04 * H, 0], [0, -4.62 * H, 0], 1.08 * H, 8, 0x34414b, 0);
  for (let j = 0; j < 12; j++) {
    const a = j * Math.PI / 6;
    const u = [Math.sin(a), 0, -Math.cos(a)];
    b.beam([u[0] * 2.31 * H, -5.69 * H, u[2] * 2.31 * H],
           [u[0] * 5.87 * H, -4.81 * H, u[2] * 5.87 * H], 0.231 * H, BLACK);
  }
  // 顶部信标（略高出穹顶）
  b.box([0, radius * 1.03 - 4.1 * H, 0], [1.6, 1.6, 1.6], 0x611d18, FLAG.BEACON);

  // 检修塔
  const tx = pos[0] + radius * 1.55, tz = pos[2] + radius * 0.3;
  b.basis([tx, pos[1] - 12.41 * H, tz], -0.19, 1);
  for (const x of [-0.536, 0.536]) for (const y of [-0.55, 0.55])
    b.pipe([x * 3, -2, y * 3], [x * 3, 6.74 * 3 + 12.41 * H - 2, y * 3], 0.174, 5, STEEL, 0);
  const twTop = 6.74 * 3 + 12.41 * H - 2;
  for (let j = 0; j < 9; j++) {
    const h = j * (twTop / 9);
    for (const y of [-0.56 * 3, 0.56 * 3]) {
      b.beam([-0.513 * 3, y, h], [0.513 * 3, y, h + twTop / 9 * 0.94], 0.144, STEEL);
      b.beam([-0.513 * 3, y, h + twTop / 9 * 0.94], [0.513 * 3, y, h], 0.126, BLACK);
    }
    b.box([0, 0, h], [3.7, 3.7, 0.33], STEEL);
  }
  b.box([0, 0, twTop], [3.8, 3.8, 0.4], 0x707f85, FLAG.FROST);
  b.box([1.44, 4.4, 17.4], [3.6, 9.7, 0.39], BLACK);
  b.basis(pos, 0, 1);
  return b;
}

/* 基地营（章一车队出发地）：小雷达站 + 营房 + 储罐 + 桅杆 */
export function buildBaseCamp(b, pos) {
  const rngf = rng(811);
  b.begin();
  // 混凝土平台
  b.basis(pos, 0, 1);
  b.box([14, 0.15, 14], [64, 0.3, 56], 0x59626b, FLAG.DECK);
  // 小雷达罩（直径约 27m）
  b.basis([pos[0] - 18, pos[1], pos[2] - 10], 1.2, 0.34);
  radome(b, 40, 14, rngf);
  ring(b, -1.5, 42, 1.8, STEEL, 0, 16);
  ring(b, 0.5, 43, 0.7, ICE, FLAG.FROST, 16);
  b.basis(pos, 0, 1);
  // 营房
  for (let i = 0; i < 5; i++) {
    const bx = 26 + (i % 3) * 16, bz = -18 + ((i * 37) % 5) * 9;
    b.box([bx, 2.2, bz], [13, 4.4, 8], i % 2 ? 0x4a545c : 0x3c464e, FLAG.DECK);
    b.box([bx, 4.5, bz], [13.4, 0.3, 8.4], 0xdde3e8, FLAG.FROST);
    b.box([bx - 4, 2.2, bz + 4.2], [3.4, 1.6, 0.1], 0x2a333a, FLAG.WARMWIN);
    b.box([bx + 1, 2.2, bz + 4.2], [3.4, 1.6, 0.1], 0x2a333a, FLAG.WARMWIN);
  }
  // 储罐
  b.pipe([30, 0, 26], [30, 9, 26], 3.4, 14, 0x9aa6ad, 0);
  b.pipe([30, 9, 26], [30, 9.7, 26], 3.6, 14, ICE, FLAG.FROST);
  b.pipe([39, 0, 30], [39, 7, 30], 2.6, 12, 0x9aa6ad, 0);
  b.pipe([39, 7, 30], [39, 7.5, 30], 2.8, 12, ICE, FLAG.FROST);
  // 桅杆
  b.pipe([-26, 0, 8], [-26, 22, 8], 0.28, 6, STEEL, 0);
  b.beam([-26, 20, 8], [-21, 21.5, 6], 0.12, BLACK);
  b.beam([-26, 19, 8], [-31, 21, 10], 0.12, BLACK);
  b.box([-26, 22.5, 8], [0.5, 1.1, 0.5], 0x611d18, FLAG.BEACON);
  // 泊位灯
  b.light([14, 6, -6], [0, -1, 0.2], 14, 0.9, 3);
  b.light([14, 6, 34], [0, -1, -0.2], 14, 0.9, 3);
  b.pipe([14, 0, -6], [14, 6, -6], 0.22, 6, STEEL, 0);
  b.pipe([14, 0, 34], [14, 6, 34], 0.22, 6, STEEL, 0);
  return b;
}

/* 货运无人机几何（移植 cargoDrones；+Z 前进，Y 向上；返回独立 Builder 供 InstancedMesh 用） */
export function buildDroneGeometry(scale = 1) {
  const b = new Builder(51703);
  const white = 0xb1b9bb, dark = 0x283336;
  b.begin();
  b.basis([0, 0, 0], 0, scale);
  // 主机身（宽 2 × 高 0.75 × 长 4.28，比例取自原作）
  b.box([0, 0.7, 0], [2.0, 0.75, 4.28], white);
  b.box([0, 1.25, 1.45], [1.7, 0.52, 1.5], dark, FLAG.WINDOW);
  b.box([0, 1.3, -1.1], [2.4, 0.9, 2.6], 0xdde2dd);
  b.box([0, 0.9, -2.35], [0.5, 0.6, 0.7], dark);
  // 尾梁架
  for (const y of [-1.0, 1.0]) b.box([0, y * 0.8, -1.3], [0.18, 0.24, 2.2], STEEL);
  // 四臂 + 环形涵道（原作 ring ducts）
  for (const s of [-1, 1]) {
    b.beam([s * 0.9, 0.7, 1.2], [s * 3.43, 0.85, 1.69], 0.4, white);
    b.beam([s * 0.9, 0.7, -1.2], [s * 3.43, 0.85, -1.69], 0.4, white);
    for (const a of [-1, 1]) {
      const px = s * 3.43, pz = a * 1.69;
      b.pipe([px, 0.5, pz], [px, 1.1, pz], 1.23, 10, 0x889398, 0);
      b.pipe([px, 0.44, pz], [px, 1.16, pz], 0.977, 10, dark, 0);
      b.pipe([px, 0.62, pz], [px, 0.98, pz], 0.44, 8, white, 0);
    }
    b.box([s * 0.81, 0.85, -2.0], [0.29, 0.3, 0.32], 0xed9775, FLAG.BEACON);
  }
  // 前照灯
  b.box([0, 0.62, 2.18], [0.55, 0.42, 0.2], 0xfff2dd, FLAG.HEADLIGHT);
  return b;
}
