// builder.js — 程序化建模 Builder（移植自原作 mesh.hpp）
// 基元：box / pipe / beam / tri；材质旗标驱动着色器分支；作业灯收集为光场。
import * as THREE from '../../vendor/three.module.js';
import { rng, pick, rrange } from '../core/util.js';

export const FLAG = {
  METAL: 0, WINDOW: 1, BEACON: 2, FROST: 3, HEADLIGHT: 4, WORKLIGHT: 5, CERAMIC: 6, DECK: 7, WARMWIN: 8,
};

export class Builder {
  constructor(seed = 64183) { // 原作网格随机种子
    this.r = rng(seed);
    this.pos = []; this.nor = []; this.col = []; this.flg = [];
    this.lights = [];
    this._origin = new THREE.Vector3();
    this._yaw = 0; this._scale = 1;
    this.tris = 0;
  }
  begin() { this._origin.set(0, 0, 0); this._yaw = 0; this._scale = 1; }
  basis(origin, yaw = 0, scale = 1) {
    if (origin) this._origin.set(origin[0] || origin.x || 0, origin[1] || origin.y || 0, origin[2] || origin.z || 0);
    this._yaw = yaw || 0; this._scale = scale === undefined ? 1 : scale;
  }
  world(v) {
    const c = Math.cos(this._yaw), s = Math.sin(this._yaw);
    const x = v[0] * this._scale, y = (v[1] === undefined ? v.y : v[1]) * this._scale, z = v[2] * this._scale;
    return [
      this._origin.x + x * c + z * s,
      this._origin.y + y,
      this._origin.z - x * s + z * c,
    ];
  }
  rand(a, b) { return rrange(this.r, a, b); }
  pickOne(arr) { return pick(this.r, arr); }

  _tri(a, b, c, color, flag) {
    const A = new THREE.Vector3(...this.world(a));
    const B = new THREE.Vector3(...this.world(b));
    const C = new THREE.Vector3(...this.world(c));
    const n = new THREE.Vector3().subVectors(B, A).cross(new THREE.Vector3().subVectors(C, A)).normalize();
    if (!isFinite(n.x)) return;
    for (const P of [A, B, C]) { this.pos.push(P.x, P.y, P.z); this.nor.push(n.x, n.y, n.z); }
    const c3 = new THREE.Color(color);
    for (let i = 0; i < 3; i++) { this.col.push(c3.r, c3.g, c3.b); this.flg.push(flag || 0); }
    this.tris++;
  }
  box(p, dims, color, flag = 0) {
    const [x, y, z] = p, [w, h, d] = dims;
    const x0 = x - w / 2, x1 = x + w / 2, y0 = y - h / 2, y1 = y + h / 2, z0 = z - d / 2, z1 = z + d / 2;
    const q = (a, b, c, d2) => { this._tri(a, b, c, color, flag); this._tri(a, c, d2, color, flag); };
    // 按 Y 轴近似朝向（局部坐标）构造法线正确的面
    q([x0, y1, z0], [x0, y1, z1], [x1, y1, z1], [x1, y1, z0]); // top
    q([x0, y0, z1], [x0, y0, z0], [x1, y0, z0], [x1, y0, z1]); // bottom
    q([x0, y0, z1], [x0, y1, z1], [x0, y1, z0], [x0, y0, z0]); // -x
    q([x1, y0, z0], [x1, y1, z0], [x1, y1, z1], [x1, y0, z1]); // +x
    q([x0, y0, z0], [x0, y1, z0], [x1, y1, z0], [x1, y0, z0]); // -z
    q([x1, y0, z1], [x1, y1, z1], [x0, y1, z1], [x0, y0, z1]); // +z
  }
  beam(a, b, w, color, flag = 0) {
    const A = new THREE.Vector3(...a), B = new THREE.Vector3(...b);
    const dir = new THREE.Vector3().subVectors(B, A);
    const len = dir.length(); dir.normalize();
    const side = Math.abs(dir.y) > 0.92 ? new THREE.Vector3(1, 0, 0) : new THREE.Vector3(0, 1, 0);
    const s1 = new THREE.Vector3().crossVectors(dir, side).normalize().multiplyScalar(w / 2);
    const s2 = new THREE.Vector3().crossVectors(dir, s1).normalize().multiplyScalar(w / 2);
    const p = (o, v) => [A.x + o.x + v.x, A.y + o.y + v.y, A.z + o.z + v.z];
    const c1 = p(s1, s2), c2 = p(s1, s2.clone().negate()), c3 = p(s1.clone().negate(), s2.clone().negate()), c4 = p(s1.clone().negate(), s2);
    const d1 = [c1[0] + dir.x * len, c1[1] + dir.y * len, c1[2] + dir.z * len];
    const d2 = [c2[0] + dir.x * len, c2[1] + dir.y * len, c2[2] + dir.z * len];
    const d3 = [c3[0] + dir.x * len, c3[1] + dir.y * len, c3[2] + dir.z * len];
    const d4 = [c4[0] + dir.x * len, c4[1] + dir.y * len, c4[2] + dir.z * len];
    this._tri(c1, c2, d2, color, flag); this._tri(c1, d2, d1, color, flag);
    this._tri(c2, c3, d3, color, flag); this._tri(c2, d3, d2, color, flag);
    this._tri(c3, c4, d4, color, flag); this._tri(c3, d4, d3, color, flag);
    this._tri(c4, c1, d1, color, flag); this._tri(c4, d1, d4, color, flag);
  }
  pipe(a, b, radius, sides = 8, color = 0x8c9ca1, flag = 0) {
    const A = new THREE.Vector3(...a), B = new THREE.Vector3(...b);
    const dir = new THREE.Vector3().subVectors(B, A).normalize();
    const side = Math.abs(dir.y) > 0.92 ? new THREE.Vector3(1, 0, 0) : new THREE.Vector3(0, 1, 0);
    const u = new THREE.Vector3().crossVectors(dir, side).normalize().multiplyScalar(radius);
    const v = new THREE.Vector3().crossVectors(dir, u).normalize().multiplyScalar(radius);
    const ring = (P, flip) => {
      const pts = [];
      for (let i = 0; i < sides; i++) {
        const a1 = (i / sides) * Math.PI * 2, a2 = ((i + 1) / sides) * Math.PI * 2;
        const w1 = u.clone().multiplyScalar(Math.cos(a1)).add(v.clone().multiplyScalar(Math.sin(a1)));
        const w2 = u.clone().multiplyScalar(Math.cos(a2)).add(v.clone().multiplyScalar(Math.sin(a2)));
        pts.push([w1, w2]);
      }
      return pts;
    };
    const rA = ring(A), rB = ring(B);
    for (let i = 0; i < sides; i++) {
      const [w1A, w2A] = rA[i], [w1B, w2B] = rB[i];
      const a1 = [A.x + w1A.x, A.y + w1A.y, A.z + w1A.z];
      const a2 = [A.x + w2A.x, A.y + w2A.y, A.z + w2A.z];
      const b1 = [B.x + w1B.x, B.y + w1B.y, B.z + w1B.z];
      const b2 = [B.x + w2B.x, B.y + w2B.y, B.z + w2B.z];
      this._tri(a1, b1, b2, color, flag); this._tri(a1, b2, a2, color, flag);
    }
    // 端盖
    const capCenter = (P) => [P.x, P.y, P.z];
    for (let i = 0; i < sides; i++) {
      const [w1A, w2A] = rA[i];
      this._tri(capCenter(A), [A.x + w2A.x, A.y + w2A.y, A.z + w2A.z], [A.x + w1A.x, A.y + w1A.y, A.z + w1A.z], color, flag);
      const [w1B, w2B] = rB[i];
      this._tri(capCenter(B), [B.x + w1B.x, B.y + w1B.y, B.z + w1B.z], [B.x + w2B.x, B.y + w2B.y, B.z + w2B.z], color, flag);
    }
  }
  light(at, dir, span, power, type, color) {
    this.lights.push({
      pos: this.world(at),
      dir: dir ? this.world(dir).map((v, i) => v - this.world(at)[i]) : [0, -1, 0],
      span, power, type, color: color || null,
    });
  }

  /* 合并为单一网格 */
  buildMesh(fogU, opts = {}) {
    if (this.tris === 0) return null;
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.Float32BufferAttribute(this.pos, 3));
    geo.setAttribute('normal', new THREE.Float32BufferAttribute(this.nor, 3));
    geo.setAttribute('color', new THREE.Float32BufferAttribute(this.col, 3));
    geo.setAttribute('aFlag', new THREE.Float32BufferAttribute(this.flg, 1));
    const mat = new THREE.MeshStandardMaterial({
      vertexColors: true, roughness: 0.82, metalness: 0.28,
      emissive: new THREE.Color(0, 0, 0),
    });
    const timeU = { value: 0 };
    const nightU = { value: 0.65 };
    mat.onBeforeCompile = (shader) => {
      shader.uniforms.uTime = timeU;
      shader.uniforms.uNight = nightU;
      if (fogU) Object.assign(shader.uniforms, fogU);
      this._timeU = timeU;
      this._nightU = nightU;
      shader.vertexShader = shader.vertexShader
        .replace('#include <common>', '#include <common>\nattribute float aFlag;\nvarying float vFlag;\nvarying vec3 vWPos;\nvarying vec3 vWNorm;')
        .replace('#include <begin_vertex>', '#include <begin_vertex>\nvFlag = aFlag;\nvWPos = (modelMatrix * vec4(position,1.0)).xyz;\nvWNorm = normalize(mat3(modelMatrix) * objectNormal);');
      shader.fragmentShader = shader.fragmentShader
        .replace('#include <common>', `#include <common>
          varying float vFlag; varying vec3 vWPos; varying vec3 vWNorm;
          uniform float uTime, uNight;
          uniform vec3 uFogColor; uniform float uFogDensity, uHaze, uHazeHeight; uniform vec3 uFogTint;`)
        .replace('#include <map_fragment>', `
          { // 材质旗标分支（移植 mesh.metal 的 Finish 枚举）
            vec3 dc = diffuseColor.rgb;
            float upness = clamp(vWNorm.y, 0.0, 1.0);
            if (vFlag > 5.5 && vFlag < 6.5) { // 陶瓷雷达罩
              float seam = fract(vWPos.x * 0.18) * fract(vWPos.z * 0.18 + vWPos.y * 0.12);
              dc = mix(dc, vec3(0.88, 0.9, 0.92), 0.5 + 0.3 * seam);
            } else if (vFlag > 0.5 && vFlag < 1.5) { // 玻璃窗
              dc = vec3(0.073, 0.113, 0.128);
            } else if (vFlag > 2.5 && vFlag < 3.5) { // 霜冰
              dc = mix(dc, vec3(0.72, 0.78, 0.80), 0.55);
            } else if (vFlag > 7.5 && vFlag < 8.5) { // 混凝土
              float cell = fract(vWPos.x * 0.04) * fract(vWPos.z * 0.04 + vWPos.y * 0.02);
              dc = mix(dc, dc * 0.86, 0.4 + 0.3 * cell);
            }
            // 顶面覆雪（原作雪罩判据：坡度）
            if (vFlag < 0.5) {
              float snowM = smoothstep(0.62, 0.92, upness);
              dc = mix(dc, vec3(0.72, 0.75, 0.77), snowM * 0.85);
            }
            diffuseColor.rgb = dc;
          }`)
        .replace('#include <emissivemap_fragment>', `
          { // 发光旗标
            if (vFlag > 1.5 && vFlag < 2.5) { // 红色警示灯脉冲
              float pulse = 0.5 + 0.5 * sin(uTime * 5.6 + vWPos.x * 0.37 + vWPos.z * 0.29);
              totalEmissiveRadiance += vec3(1.0, 0.33, 0.221) * (0.25 + pulse * 1.5);
            } else if (vFlag > 3.5 && vFlag < 4.5) { // 前照灯
              totalEmissiveRadiance += vec3(1.0, 0.852, 0.624) * 3.2;
            } else if (vFlag > 4.5 && vFlag < 5.5) { // 冷作业灯
              totalEmissiveRadiance += vec3(0.946, 0.971, 1.0) * 2.4;
            } else if (vFlag > 7.5 && vFlag < 8.5) { // 暖窗（长夜章点亮）
              totalEmissiveRadiance += vec3(1.0, 0.72, 0.42) * uNight * 1.6;
            }
          }
          #include <emissivemap_fragment>`)
        .replace('#include <roughnessmap_fragment>', `#include <roughnessmap_fragment>
          if (vFlag > 5.5 && vFlag < 6.5) roughnessFactor = 0.38; // 陶瓷穹顶高光
          if (vFlag > 0.5 && vFlag < 1.5) roughnessFactor = 0.18; // 玻璃`)
        .replace('#include <tonemapping_fragment>', `
          { float dist = length(vWPos - cameraPosition);
            float fog = 1.0 - exp(-dist * uFogDensity);
            float hf = exp(-max(vWPos.y + 420.0, 0.0) * uHazeHeight);
            float haze = uHaze * hf * (1.0 - exp(-dist * 0.00021));
            float f = clamp(max(fog, haze), 0.0, 1.0);
            gl_FragColor.rgb = mix(gl_FragColor.rgb, uFogColor * uFogTint, f); }
          #include <tonemapping_fragment>`);
    };
    mat.customProgramCacheKey = () => 'builder';
    const mesh = new THREE.Mesh(geo, mat);
    mesh.castShadow = opts.castShadow !== false;
    mesh.receiveShadow = true;
    mesh.userData.timeU = timeU;
    mesh.userData.matRef = mat;
    return mesh;
  }
  get timeU() { return this._timeU; }
  get nightU() { return this._nightU; }
}

/* 作业灯光场（移植 siteLight：加法混合 + 深度遮挡） */
export class LightField {
  constructor(lights, scene) {
    this.items = lights;
    const N = lights.length;
    const pos = new Float32Array(N * 3), col = new Float32Array(N * 3), pow = new Float32Array(N), typ = new Float32Array(N);
    for (let i = 0; i < N; i++) {
      const L = lights[i];
      pos[i * 3] = L.pos[0]; pos[i * 3 + 1] = L.pos[1]; pos[i * 3 + 2] = L.pos[2];
      const c = L.color || (L.type === 0 ? [1.0, 0.852, 0.624] : L.type === 4 ? [0.871, 0.949, 0.941] : L.type === 2 ? [1.0, 0.33, 0.221] : [0.946, 0.971, 1.0]);
      col[i * 3] = c[0]; col[i * 3 + 1] = c[1]; col[i * 3 + 2] = c[2];
      pow[i] = L.power; typ[i] = L.type;
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('aCol', new THREE.BufferAttribute(col, 3));
    geo.setAttribute('aPow', new THREE.BufferAttribute(pow, 1));
    geo.setAttribute('aTyp', new THREE.BufferAttribute(typ, 1));
    this.uni = {
      uTime: { value: 0 }, uPixel: { value: 1 }, uI: { value: 1 },
      uMap: { value: null },
    };
    const mat = new THREE.ShaderMaterial({
      uniforms: this.uni, transparent: true, depthWrite: false,
      blending: THREE.AdditiveBlending,
      vertexShader: /* glsl */`
        attribute vec3 aCol; attribute float aPow, aTyp;
        uniform float uTime, uPixel;
        varying vec3 vCol; varying float vI;
        void main(){
          vec4 mv = modelViewMatrix * vec4(position, 1.0);
          float dist = -mv.z;
          gl_Position = projectionMatrix * mv;
          float flick = 0.92 + 0.08 * sin(uTime * (7.0 + aPow * 3.0) + aPow * 40.0);
          float pulse = aTyp > 1.5 && aTyp < 2.5 ? (0.35 + 0.65 * (0.5 + 0.5 * sin(uTime * 5.6 + position.x * 0.37 + position.z * 0.29))) : 1.0;
          gl_PointSize = clamp(aPow * 46.0 * uPixel * 100.0 / max(dist, 1.0), 2.0, 220.0);
          vI = flick * pulse * smoothstep(2600.0, 400.0, dist);
          vCol = aCol;
        }`,
      fragmentShader: /* glsl */`
        uniform sampler2D uMap; uniform float uI;
        varying vec3 vCol; varying float vI;
        void main(){
          float a = texture2D(uMap, gl_PointCoord).a;
          gl_FragColor = vec4(vCol * a * vI * uI * 1.8, a * vI * uI);
        }`,
    });
    this.points = new THREE.Points(geo, mat);
    this.points.frustumCulled = false;
    this.points.renderOrder = 15;
    if (scene) scene.add(this.points);
  }
  update(t, intensity = 1) { this.uni.uTime.value = t; this.uni.uI.value = intensity; }
  setMap(tex) { this.uni.uMap.value = tex; }
  dispose() { this.points.geometry.dispose(); this.points.material.dispose(); this.points.removeFromParent(); }
}
