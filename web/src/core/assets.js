// assets.js — 程序化纹理（零外部资源：全部在 Canvas 上即时生成）
import * as THREE from '../../vendor/three.module.js';
import { rng, clamp, saturate } from './util.js';

const cache = new Map();

function canvasTex(key, w, h, draw, srgb = true) {
  if (cache.has(key)) return cache.get(key);
  const cv = document.createElement('canvas');
  cv.width = w; cv.height = h;
  draw(cv.getContext('2d'), w, h);
  const tex = new THREE.CanvasTexture(cv);
  tex.colorSpace = srgb ? THREE.SRGBColorSpace : THREE.NoColorSpace;
  tex.wrapS = tex.wrapT = THREE.ClampToEdgeWrapping;
  tex.minFilter = THREE.LinearFilter;
  tex.magFilter = THREE.LinearFilter;
  tex.generateMipmaps = false;
  cache.set(key, tex);
  return tex;
}

/* 光晕点精灵 — 原作 star_profile 的 PSF：exp(-r²·3.08) + 0.023·exp(-r²·0.571) */
export function glowSprite() {
  return canvasTex('glow', 128, 128, (ctx, w, h) => {
    const img = ctx.createImageData(w, h);
    const cx = w / 2, cy = h / 2;
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const dx = (x - cx) / (w / 2), dy = (y - cy) / (h / 2);
      const r2 = dx * dx + dy * dy;
      let a = Math.exp(-r2 * 3.08) + 0.023 * Math.exp(-r2 * 0.571);
      a = saturate(a) * saturate(1 - Math.sqrt(r2));
      const i = (y * w + x) * 4;
      img.data[i] = 255; img.data[i + 1] = 255; img.data[i + 2] = 255; img.data[i + 3] = a * 255;
    }
    ctx.putImageData(img, 0, 0);
  });
}

/* 柔和粒子（雪、烟、尘） */
export function softSprite() {
  return canvasTex('soft', 64, 64, (ctx, w, h) => {
    const g = ctx.createRadialGradient(w / 2, h / 2, 0, w / 2, h / 2, w / 2);
    g.addColorStop(0, 'rgba(255,255,255,1)');
    g.addColorStop(0.4, 'rgba(255,255,255,.55)');
    g.addColorStop(1, 'rgba(255,255,255,0)');
    ctx.fillStyle = g;
    ctx.fillRect(0, 0, w, h);
  });
}

/* 积云团块精灵（多八度噪声塑造体积感） */
export function cloudSprite(seed = 1) {
  return canvasTex('cloud' + seed, 256, 256, (ctx, w, h) => {
    const img = ctx.createImageData(w, h);
    const r = rng(seed * 7919);
    const perm = new Uint8Array(512);
    for (let i = 0; i < 256; i++) perm[i] = perm[i + 256] = (r() * 256) | 0;
    const val = (x, y) => perm[(perm[x & 255] + (y & 255)) & 255] / 255;
    const noise = (x, y) => {
      const xi = Math.floor(x), yi = Math.floor(y), xf = x - xi, yf = y - yi;
      const u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf);
      const a = val(xi, yi), b = val(xi + 1, yi), c = val(xi, yi + 1), d = val(xi + 1, yi + 1);
      return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v;
    };
    const cx = w / 2, cy = h / 2;
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const dx = (x - cx) / cx, dy = (y - cy) / cy;
      const rr = Math.sqrt(dx * dx + dy * dy);
      // 基础半径衰减 + 噪声侵蚀边缘 + 顶部更亮
      let n = 0, amp = 1, tot = 0, fx = x / w * 4, fy = y / h * 4;
      for (let o = 0; o < 5; o++) { n += amp * noise(fx, fy); tot += amp; amp *= 0.55; fx = fx * 2.3 + 7; fy = fy * 2.3 + 3; }
      n /= tot;
      let a = saturate(1.28 - rr * 1.55) * saturate((n - 0.28) * 3.1);
      a = Math.pow(a, 1.4);
      const lit = saturate(0.62 + 0.5 * (n - 0.5) - dy * 0.22);
      const i = (y * w + x) * 4;
      img.data[i] = 255 * lit; img.data[i + 1] = 255 * (lit * 0.99 + 0.01); img.data[i + 2] = 255; img.data[i + 3] = a * 255;
    }
    ctx.putImageData(img, 0, 0);
  });
}

/* 平铺噪声图（着色器用，线性色彩空间，带 mipmap 抗远处闪烁） */
export function noiseTile(size = 256) {
  const key = 'noise';
  if (cache.has(key)) return cache.get(key);
  const cv = document.createElement('canvas');
  cv.width = size; cv.height = size;
  const ctx = cv.getContext('2d');
  const img = ctx.createImageData(size, size);
  const r = rng(32761); // 原作噪声体积种子
  const g = new Float32Array(size * size);
  for (let i = 0; i < size * size; i++) g[i] = r();
  const val = (x, y) => g[((y & (size - 1)) * size + (x & (size - 1)))];
  const noise = (x, y) => {
    const xi = Math.floor(x), yi = Math.floor(y), xf = x - xi, yf = y - yi;
    const u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf);
    const a = val(xi, yi), b = val(xi + 1, yi), c = val(xi, yi + 1), d = val(xi + 1, yi + 1);
    return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v;
  };
  for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) {
    let n = 0, amp = 1, tot = 0, fx = x / 8, fy = y / 8;
    for (let o = 0; o < 6; o++) { n += amp * noise(fx, fy); tot += amp; amp *= 0.5; fx = fx * 2 + 5; fy = fy * 2 + 9; }
    n /= tot;
    const i = (y * size + x) * 4;
    const v = n * 255;
    img.data[i] = v; img.data[i + 1] = val(x + 11, y + 3) * 255; img.data[i + 2] = val(x + 29, y + 17) * 255; img.data[i + 3] = 255;
  }
  ctx.putImageData(img, 0, 0);
  const tex = new THREE.CanvasTexture(cv);
  tex.wrapS = tex.wrapT = THREE.RepeatWrapping;
  tex.minFilter = THREE.LinearMipmapLinearFilter;
  tex.magFilter = THREE.LinearFilter;
  tex.generateMipmaps = true;
  tex.colorSpace = THREE.NoColorSpace;
  cache.set(key, tex);
  return tex;
}

/* 星点小精灵（锐利核心+微光晕） */
export function starSprite() {
  return canvasTex('star', 32, 32, (ctx, w, h) => {
    const g = ctx.createRadialGradient(w / 2, h / 2, 0, w / 2, h / 2, w / 2);
    g.addColorStop(0, 'rgba(255,255,255,1)');
    g.addColorStop(0.18, 'rgba(255,255,255,.9)');
    g.addColorStop(0.5, 'rgba(230,240,255,.12)');
    g.addColorStop(1, 'rgba(230,240,255,0)');
    ctx.fillStyle = g;
    ctx.fillRect(0, 0, w, h);
  });
}

/* 井筒内壁面板贴图（程序化栅格 + 污渍） */
export function panelTile() {
  return canvasTex('panel', 512, 512, (ctx, w, h) => {
    ctx.fillStyle = '#1a2129';
    ctx.fillRect(0, 0, w, h);
    const r = rng(4242);
    // 大面板分隔
    for (let gx = 0; gx < 8; gx++) for (let gy = 0; gy < 8; gy++) {
      const px = gx * 64, py = gy * 64;
      const tone = 24 + r() * 14;
      ctx.fillStyle = `rgb(${tone | 0},${(tone + 7) | 0},${(tone + 12) | 0})`;
      ctx.fillRect(px + 2, py + 2, 60, 60);
      // 铆钉
      ctx.fillStyle = 'rgba(160,175,190,.25)';
      for (const [ox, oy] of [[8, 8], [56, 8], [8, 56], [56, 56]]) ctx.fillRect(px + ox - 1, py + oy - 1, 2, 2);
      // 污渍
      if (r() < 0.4) {
        ctx.fillStyle = 'rgba(10,14,18,.28)';
        ctx.fillRect(px + 4 + r() * 30, py + 4, 12 + r() * 24, 60);
      }
      // 警示条纹（偶尔）
      if (r() < 0.07) {
        ctx.save(); ctx.beginPath(); ctx.rect(px + 2, py + 2, 60, 60); ctx.clip();
        ctx.strokeStyle = 'rgba(200,150,60,.5)'; ctx.lineWidth = 5;
        for (let s = -64; s < 128; s += 16) { ctx.beginPath(); ctx.moveTo(px + s, py); ctx.lineTo(px + s + 64, py + 64); ctx.stroke(); }
        ctx.restore();
      }
    }
  });
}

/* 城市灯光点精灵（暖核+光晕） */
export function citySprite() {
  return canvasTex('city', 64, 64, (ctx, w, h) => {
    const g = ctx.createRadialGradient(w / 2, h / 2, 0, w / 2, h / 2, w / 2);
    g.addColorStop(0, 'rgba(255,220,180,1)');
    g.addColorStop(0.22, 'rgba(255,180,100,.75)');
    g.addColorStop(0.55, 'rgba(255,150,80,.18)');
    g.addColorStop(1, 'rgba(255,140,70,0)');
    ctx.fillStyle = g;
    ctx.fillRect(0, 0, w, h);
  });
}

export function disposeAll() {
  for (const t of cache.values()) t.dispose();
  cache.clear();
}
