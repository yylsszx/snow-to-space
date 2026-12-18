// heights.js — 世界高度场（原作 alpine/aerial/sculpt 三层场的实时等效）
// 坐标：米。原点 = 发射井中心。井半径 300m，井口标高 0，井深 900m。
// +Y 向上（Three.js），+Z 为南（来路山谷），山体在北与西侧。
import { ridged2, fbm2, noise2, saturate, smooth, clamp, lerp } from '../core/util.js';

export const R_WELL = 300;
export const DEPTH_WELL = 900;
export const R_TERRACE_OUT = 1450;

export function makeHeights() {
  /* ---- 山体要素（参考原作：10 倍频 ridge fBm + 解析山脊棱柱） ---- */
  const ridges = [
    // {ax, az, bx, bz, h, w} 山脊棱柱：线段 AB，高度 h，半宽 w
    { ax: -2600, az: -3000, bx: -600, bz: -3900, h: 1150, w: 1300 },  // 西北主山脊
    { ax: -600, az: -3900, bx: 1800, bz: -2600, h: 940, w: 1100 },    // 北山脊
    { ax: 1800, az: -2600, bx: 3400, bz: -600, h: 1020, w: 900 },     // 东北山脊
    { ax: -3400, az: -800, bx: -2200, bz: 1200, h: 860, w: 900 },     // 西侧山脊
    { ax: 3200, az: 400, bx: 2200, bz: 2600, h: 640, w: 800 },        // 东南余脉
  ];

  function ridgePrism(x, z) {
    let h = 0;
    for (const r of ridges) {
      const dx = r.bx - r.ax, dz = (r.bz ?? r.az) - r.az;
      const len2 = dx * dx + dz * dz;
      let t = ((x - r.ax) * dx + (z - r.az) * dz) / len2;
      t = clamp(t, 0, 1);
      const px = r.ax + dx * t, pz = r.az + dz * t;
      const d = Math.hypot(x - px, z - pz);
      const prof = Math.max(0, 1 - d / r.w);
      h = Math.max(h, r.h * prof * prof * (3 - 2 * prof) * (0.82 + 0.18 * Math.sin(t * 7.3 + r.h)));
    }
    return h;
  }

  // 基础褶皱（大尺度 ridge fBm，定义域旋转如原作 rot(p,1.246)·2.107）
  function baseFbm(x, z) {
    const s = 2.107, c = Math.cos(1.246), si = Math.sin(1.246);
    const rx = (x * c - z * si) * s / 2100, rz = (x * si + z * c) * s / 2100;
    let h = ridged2(rx + 3.7, rz + 1.1, 7, 0.58) * 560;
    h += fbm2(x / 900 + 5, z / 900, 4) * 150 - 60;
    return h;
  }

  // 山谷：南侧开阔下沉（车队来路）
  function valley(x, z) {
    const d = (z - 400) / 3400;
    const side = 1 - saturate(Math.abs(x) / 2600);
    return -430 * saturate(d) * side;
  }

  const natural = (x, z) => {
    let h = baseFbm(x, z) + ridgePrism(x, z) + valley(x, z);
    // 场址盆地：压平到高原面（标高约 +36）
    const r = Math.hypot(x, z);
    const basin = smooth(2400, 760, r);       // r<760 → 1
    h = lerp(h, 36 + fbm2(x / 60, z / 60, 3) * 6, basin * 0.94);
    return h;
  };

  /* ---- 矿场阶梯（8 级，参考原作 haul.hpp 的台阶序列） ---- */
  const steps = [
    { r0: 1450, r1: 1240, y: 175 }, { r0: 1240, r1: 1065, y: 148 },
    { r0: 1065, r1: 915, y: 122 }, { r0: 915, r1: 790, y: 97 },
    { r0: 790, r1: 685, y: 73 }, { r0: 685, r1: 595, y: 51 },
    { r0: 595, r1: 515, y: 30 }, { r0: 515, r1: 440, y: 13 },
    { r0: 440, r1: 370, y: 2 },
  ];
  function terrace(r) {
    if (r >= 1450) return natural(r, 0) >= 0 ? 178 : 0; // 外缘由自然地形接管
    if (r <= 370) return 0;
    for (let i = 0; i < steps.length; i++) {
      const s = steps[i];
      if (r > s.r1) {
        const next = steps[i + 1];
        const rampW = 70; // 坡道宽度（环形运矿道）
        const edge = r - s.r1;
        if (edge < rampW && next) {
          return lerp(next.y, s.y, smooth(0, rampW, edge));
        }
        return s.y;
      }
    }
    return 0;
  }

  const height = (x, z) => {
    const r = Math.hypot(x, z);
    if (r < 302) { // 井内：场地地板（被井筒网格覆盖，此处仅防穿透）
      return -DEPTH_WELL;
    }
    if (r < 330) return 0; // 井沿混凝土环
    const ex = smooth(R_TERRACE_OUT + 260, R_TERRACE_OUT - 60, r); // 开挖区掩码
    if (ex <= 0) return natural(x, z);
    const t = terrace(r);
    // 台阶面细节（碎岩/积雪的微小起伏）
    const detail = (fbm2(x / 26 + 9, z / 26, 3) - 0.5) * 7 * ex;
    return lerp(natural(x, z), t, ex) + detail * (r > 400 ? 1 : 0.2);
  };

  const heightAt = (x, z) => height(x, z);

  function normalAt(x, z, e = 2.5) {
    const hL = height(x - e, z), hR = height(x + e, z);
    const hD = height(x, z - e), hU = height(x, z + e);
    const n = { x: hL - hR, y: 2 * e, z: hD - hU };
    const len = Math.hypot(n.x, n.y, n.z);
    return { x: n.x / len, y: n.y / len, z: n.z / len };
  }

  return { height, heightAt, natural, normalAt, ridges, steps };
}
