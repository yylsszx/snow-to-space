// mining.js — 矿区机械（斗轮龙门挖掘机×2 吊臂摆动 / 传送廊道 / 台阶泛光塔 / 爬行平台）
// 移植原作 mining.hpp yard::machines 与 galleries.hpp。
import * as THREE from '../../vendor/three.module.js';
import { Builder, FLAG } from './builder.js';
import { rng } from '../core/util.js';

const STEEL = 0x58656b, ICE = 0xb3bec1, BLACK = 0x343d41, ZINC = 0x8c9ca1;

/* 斗轮挖掘机：返回 { base: Mesh, booms: [Group, Group] } 吊臂独立成组以便摆动 */
export function buildExcavator(fogU, pos, yaw, scale = 1, detail = 1) {
  const b = new Builder(3311);
  b.begin();
  b.basis(pos, yaw, scale);
  // 履带底盘（原作 crawler tracks 36 长）
  for (const s of [-1, 1]) {
    b.box([s * 5.2, -2.4, 0], [3.6, 2.6, 30], 0x2c3238, 0);
    for (let i = -3; i <= 3; i++)
      b.pipe([s * 5.2, -3.4, i * 4.4], [s * 5.2, -3.4, i * 4.4 + 3.2], 1.7, 10, 0x23282d, 0);
  }
  b.box([0, 1.2, 0], [8.4, 3.4, 26], 0x46525b, FLAG.DECK);
  b.box([0, 3.6, 0], [8.8, 0.8, 26.4], ICE, FLAG.FROST);
  // 驾驶舱
  b.box([0, 7, -8], [5.4, 4.2, 5.2], 0xb1b9bb, 0);
  b.box([0, 7.4, -10.7], [4.2, 2.4, 0.5], 0x1a2a38, FLAG.WARMWIN);
  b.box([0, 10, -8], [1, 1, 1], 0x611d18, FLAG.BEACON);
  // 双桁架塔（原作 twin lattice towers h≈120）
  for (const s of [-1, 1]) {
    const tx = s * 3.4;
    for (const c of [[-2, -2], [2, -2], [-2, 2], [2, 2]])
      b.pipe([tx + c[0], 3, c[1] * 1.5], [tx + c[0], 46, c[1] * 1.5], 0.5, 5, STEEL, 0);
    for (let h = 6; h < 44; h += 6) {
      b.beam([tx - 2, h, -3], [tx + 2, h + 6, -3], 0.3, BLACK);
      b.beam([tx + 2, h, -3], [tx - 2, h + 6, -3], 0.3, BLACK);
      b.beam([tx - 2, h, 3], [tx + 2, h + 6, 3], 0.3, BLACK);
      b.beam([tx + 2, h, 3], [tx - 2, h + 6, 3], 0.3, BLACK);
      b.box([tx, h, 0], [4.6, 0.4, 6.6], STEEL, 0);
    }
  }
  // 传送桁架（伸向台阶外）
  b.beam([0, 3, 14], [0, 24, 62], 1.8, ZINC, 0);
  b.beam([0, 3, 17], [0, 26, 65], 1.2, STEEL, 0);
  b.box([0, 27, 66], [4.4, 1.4, 40], BLACK, 0);
  // 作业灯
  b.light([0, 40, -10], [0, -1, 0.4], 18, 1.0, 3);
  b.light([0, 47, 10], [0, -1, -0.3], 16, 0.9, 3);
  const base = b.buildMesh(fogU);
  base.castShadow = true;

  // 吊臂组（绕塔顶枢轴摆动）
  const booms = [];
  for (const s of [-1, 1]) {
    const ab = new Builder(4413 + s);
    ab.begin();
    ab.basis([0, 0, 0], 0, scale);
    // 悬臂梁
    ab.beam([0, 0, 0], [0, -4, 38], 1.6, STEEL, 0);
    ab.beam([0, 2.6, 0], [0, 4.6, 36], 0.8, BLACK, 0);
    for (let i = 4; i < 36; i += 6) {
      ab.beam([0, -3.2 + i * -0.1, i], [0, 3.8 + i * 0.05, i + 3], 0.28, BLACK);
    }
    // 斗轮（原作 cutting wheel r=16.5-18）
    ab.pipe([0, -8.5, 40], [0, -8.5, 40], 7.4, 16, 0x9aa6ad, 0);
    for (let i = 0; i < 12; i++) {
      const a = (i / 12) * Math.PI * 2;
      ab.box([Math.cos(a) * 7.2, -8.5 + Math.sin(a) * 7.2, 40], [1.5, 1.5, 2.4], 0x30363c, 0);
    }
    ab.box([0, -8.5, 40], [3, 3, 3], 0x611d18, FLAG.BEACON);
    const boomMesh = ab.buildMesh(null);
    const grp = new THREE.Group();
    grp.position.set(pos[0], pos[1] + 46 * scale, pos[2]);
    grp.rotation.y = yaw;
    grp.add(boomMesh);
    boomMesh.position.set(s * 3.4 * scale, 0, 0);
    boomMesh.rotation.y = s * 0.3; // 两侧反向
    booms.push(grp);
  }
  return { base, booms };
}

/* 传送廊道（台阶 → 井沿）+ 台阶设施 */
export function buildTerraceWorks(b, heights, detail = 1) {
  b.begin();
  b.basis([0, 0, 0], 0, 1);
  const r = rng(6011);
  // 三条传送线
  const lines = [[1360, 0.4], [1230, 2.5], [1180, 4.4]];
  for (const [rad, ang] of lines) {
    const x0 = Math.cos(ang) * rad, z0 = Math.sin(ang) * rad;
    const x1 = Math.cos(ang) * 380, z1 = Math.sin(ang) * 380;
    const y0 = heights.heightAt(x0, z0), y1 = heights.heightAt(x1, z1);
    const n = 9;
    for (let i = 0; i < n; i++) {
      const t0 = i / n, t1 = (i + 0.94) / n;
      const a = [x0 + (x1 - x0) * t0, y0 + (y1 - y0) * t0 + 8, z0 + (z1 - z0) * t0];
      const c = [x0 + (x1 - x0) * ((t0 + t1) / 2), y0 + (y1 - y0) * ((t0 + t1) / 2) + 10.5, z0 + (z1 - z0) * ((t0 + t1) / 2)];
      const d = [x0 + (x1 - x0) * t1, y0 + (y1 - y0) * t1 + 8, z1 === z0 ? z0 : z0 + (z1 - z0) * t1];
      b.beam(a, d, 1.5, STEEL, 0);
      b.box(c, [3.2, 1.1, Math.hypot(d[0] - a[0], d[2] - a[2]) * 0.34], BLACK, 0);
      // 支撑塔（贴地）
      if (i % 2 === 0) {
        const gx = (a[0] + d[0]) / 2, gz = (a[2] + d[2]) / 2;
        const gy = heights.heightAt(gx, gz) + 9;
        b.pipe([gx - 2.4, gy - 34, gz], [gx - 2.4, gy, gz], 0.42, 5, STEEL, 0);
        b.pipe([gx + 2.4, gy - 34, gz], [gx + 2.4, gy, gz], 0.42, 5, STEEL, 0);
        b.beam([gx - 2.4, gy - 16, gz], [gx + 2.4, gy - 10, gz], 0.24, BLACK);
        b.beam([gx + 2.4, gy - 16, gz], [gx - 2.4, gy - 10, gz], 0.24, BLACK);
      }
    }
    b.box([x1 * 0.98, y1 + 13, z1 * 0.98], [9, 9, 9], 0x3f4a52, FLAG.DECK);
  }
  // 台阶泛光塔（12 座，贴地）
  for (let i = 0; i < 12; i++) {
    const a = i * 0.52 + 0.2;
    const rad = 640 + (i % 4) * 190;
    const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
    const y = heights.heightAt(x, z);
    b.pipe([x, y - 4, z], [x, y + 28, z], 0.44, 6, STEEL, 0);
    b.box([x, y + 28, z], [5.6, 1.2, 1.2], ZINC, 0);
    b.light([x + 1.6, y + 27.4, z], [0.2, -1, 0.1], 26, 1.5, 3);
    b.light([x - 1.6, y + 27.4, z], [-0.2, -1, -0.1], 26, 1.5, 3);
  }
  // 爬行平台（原作 pitTransit 13 台，贴地）
  if (detail > 0.5) {
    for (let i = 0; i < 13; i++) {
      const a = r() * Math.PI * 2;
      const rad = 470 + r() * 830;
      const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
      const y = heights.heightAt(x, z);
      b.basis([x, y - 1, z], a, 0.8 + r() * 0.5);
      b.box([0, 1.8, 0], [9, 3.2, 15], 0x46525b, FLAG.DECK);
      b.box([0, 4.2, 0], [9.4, 0.7, 15.4], ICE, FLAG.FROST);
      b.box([0, 5.6, -5], [3.6, 2.6, 3.4], 0xb1b9bb, 0);
      b.box([0, 7.4, -5], [0.8, 0.8, 0.8], 0x611d18, FLAG.BEACON);
      b.basis([0, 0, 0], 0, 1);
    }
  }
  // 台阶配电所 / 工棚（贴地）
  if (detail > 0.5) {
    for (let i = 0; i < 10; i++) {
      const a = 0.63 * i + 0.4;
      const rad = 560 + (i % 3) * 300;
      const x = Math.cos(a) * rad, z = Math.sin(a) * rad;
      const y = heights.heightAt(x, z);
      b.box([x, y + 2.4, z], [12, 4.8, 9], i % 2 ? 0x4a545c : 0x3c464e, FLAG.DECK);
      b.box([x, y + 5, z], [12.4, 0.35, 9.4], ICE, FLAG.FROST);
    }
  }
  return b;
}
