// terrain.js — 极坐标环形地形网格（井口开洞）+ 雪岩材质 + 矿区道路
import * as THREE from '../../vendor/three.module.js';
import { noiseTile } from '../core/assets.js';
import { saturate, smooth } from '../core/util.js';
import { R_WELL } from './heights.js';

/* 极坐标环形网格：内圈贴井沿，外圈 10.5km，指数间距 */
export function buildTerrain(heights, quality, fogU) {
  const ANG = quality && quality < 2 ? 200 : 288;
  const RINGS = quality && quality < 2 ? 150 : 216;
  const R_IN = R_WELL + 4, R_OUT = 10500;
  const pos = [], idx = [];
  const logStep = Math.log(R_OUT / R_IN) / RINGS;
  for (let i = 0; i <= RINGS; i++) {
    const r = R_IN * Math.exp(logStep * i);
    for (let j = 0; j < ANG; j++) {
      const a = (j / ANG) * Math.PI * 2;
      const x = Math.cos(a) * r, z = Math.sin(a) * r;
      pos.push(x, heights.height(x, z), z);
    }
  }
  for (let i = 0; i < RINGS; i++) {
    for (let j = 0; j < ANG; j++) {
      const j2 = (j + 1) % ANG;
      const a = i * ANG + j, b = i * ANG + j2, c = (i + 1) * ANG + j, d = (i + 1) * ANG + j2;
      idx.push(a, c, b, b, c, d);
    }
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  geo.setIndex(idx);
  geo.computeVertexNormals();

  const mat = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.96, metalness: 0.0 });
  const noiseTex = noiseTile(256);
  mat.onBeforeCompile = (shader) => {
    shader.uniforms.uNoise = { value: noiseTex };
    shader.uniforms.uSparkle = { value: 0.55 };
    Object.assign(shader.uniforms, fogU);
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', '#include <common>\nvarying vec3 vWPos;\nvarying vec3 vWNorm;')
      .replace('#include <begin_vertex>',
        '#include <begin_vertex>\nvWPos = (modelMatrix * vec4(position,1.0)).xyz;\nvWNorm = normalize(mat3(modelMatrix) * objectNormal);');
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>', `#include <common>
        varying vec3 vWPos; varying vec3 vWNorm;
        uniform sampler2D uNoise; uniform float uSparkle;
        uniform vec3 uFogColor; uniform float uFogDensity, uHaze, uHazeHeight; uniform vec3 uFogTint;
        float tfbm(vec2 p){ float s=0.,a=.5,t=0.; for(int i=0;i<5;i++){ s+=a*texture2D(uNoise,p).r; t+=a; a*=.5; p=p*2.07+11.3;} return s/t; }`)
      .replace('#include <map_fragment>', /* glsl */`
        {
          vec2 p = vWPos.xz;
          float slope = clamp(vWNorm.y, 0.0, 1.0);
          float strata = tfbm(p * 0.013);
          float rough = tfbm(p * 0.11);
          vec3 slate = mix(vec3(0.152,0.19,0.217), vec3(0.49,0.548,0.58), strata);
          slate = mix(slate, vec3(0.30,0.33,0.36), rough * 0.4);
          float windN = tfbm(p * 0.021 + vec2(3.1, 7.7));
          float cover = smoothstep(0.60, 0.86, slope * 0.72 + windN * 0.34);
          float snowHi = smoothstep(300.0, 900.0, vWPos.y);
          cover = clamp(cover + snowHi * 0.35, 0.0, 1.0);
          vec3 snow = vec3(0.721, 0.751, 0.766) * (0.86 + 0.14 * rough);
          vec3 albedo = mix(slate, snow, cover);
          float sp = texture2D(uNoise, p * 1.7).r;
          float glint = smoothstep(0.962, 0.995, sp) * cover * uSparkle;
          diffuseColor.rgb *= albedo;
        }`)
      .replace('#include <emissivemap_fragment>', `
        { float sp2 = texture2D(uNoise, vWPos.xz * 1.7).r;
          float glint2 = smoothstep(0.962, 0.995, sp2) * 0.5;
          totalEmissiveRadiance += vec3(1.0, 0.98, 0.9) * glint2 * uSparkle * 0.55; }
        #include <emissivemap_fragment>`)
      .replace('#include <tonemapping_fragment>', `
        { float dist = length(vWPos - cameraPosition);
          float fog = 1.0 - exp(-dist * uFogDensity);
          float hf = exp(-max(vWPos.y + 420.0, 0.0) * uHazeHeight);
          float haze = uHaze * hf * (1.0 - exp(-dist * 0.00021));
          float f = clamp(max(fog, haze), 0.0, 1.0);
          gl_FragColor.rgb = mix(gl_FragColor.rgb, uFogColor * uFogTint, f); }
        #include <tonemapping_fragment>`);
  };
  mat.customProgramCacheKey = () => 'terrain';
  const mesh = new THREE.Mesh(geo, mat);
  mesh.receiveShadow = true;
  mesh.castShadow = false;
  mesh.userData.isTerrain = true;
  return mesh;
}

/* 悬挂道路：沿 Catmull-Rom 曲线的带状网格（曲线携带真实高度，供车流使用） */
export function buildRoad(heights, points, width = 9, mat = null) {
  const curve = new THREE.CatmullRomCurve3(points.map(p => {
    const y = heights.heightAt(p[0], p[1]);
    return new THREE.Vector3(p[0], y + 0.35, p[1]);
  }));
  const SEG = Math.max(140, points.length * 22);
  const pos = [], uv = [], idx = [];
  const up = new THREE.Vector3(0, 1, 0);
  for (let i = 0; i <= SEG; i++) {
    const t = i / SEG;
    const pt = curve.getPoint(t);
    const tan = curve.getTangent(t).normalize();
    const side = new THREE.Vector3().crossVectors(up, tan).normalize();
    const y0 = heights.heightAt(pt.x - side.x * width * 0.5, pt.z - side.z * width * 0.5);
    const y1 = heights.heightAt(pt.x + side.x * width * 0.5, pt.z + side.z * width * 0.5);
    const yc = heights.heightAt(pt.x, pt.z);
    const y = Math.max(yc, Math.min(y0, y1) * 0.35 + yc * 0.65) + 0.35;
    pos.push(pt.x - side.x * width * 0.5, y, pt.z - side.z * width * 0.5);
    pos.push(pt.x + side.x * width * 0.5, y, pt.z + side.z * width * 0.5);
    uv.push(0, t * 60, 1, t * 60);
  }
  for (let i = 0; i < SEG; i++) {
    const a = i * 2, b = i * 2 + 1, c = (i + 1) * 2, d = (i + 1) * 2 + 1;
    idx.push(a, c, b, b, c, d);
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  geo.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
  geo.setIndex(idx);
  geo.computeVertexNormals();
  const material = mat || new THREE.MeshStandardMaterial({ color: 0x2b3238, roughness: 0.9, metalness: 0 });
  const mesh = new THREE.Mesh(geo, material);
  mesh.receiveShadow = true;
  mesh.userData.isRoad = true;
  return { mesh, curve };
}

/* 进场公路：南谷盘山至场址（章一车队） */
export function buildApproachRoad(heights, mat) {
  const pts = [
    [0, 4600], [-140, 4300], [-420, 3900], [-700, 3550], [-820, 3100],
    [-640, 2760], [-260, 2560], [40, 2320], [180, 1980], [60, 1700],
    [-220, 1500], [-360, 1240], [-300, 980], [-40, 830], [180, 720],
  ];
  return buildRoad(heights, pts, 9.5, mat);
}

/* 环形运矿道：从台阶区盘旋降至井沿环道 */
export function buildSpiralRoad(heights, mat) {
  const pts = [];
  const turns = 2.35, N = 150, aStart = Math.PI * 0.5;
  for (let i = 0; i <= N; i++) {
    const t = i / N;
    const a = aStart + t * Math.PI * 2 * turns;
    const r = 1060 - t * 715;
    pts.push([Math.cos(a) * r, Math.sin(a) * r]);
  }
  return buildRoad(heights, pts, 13, mat);
}

/* 远山剪影环（双层，避免网格拉伸条带与地平缝隙） */
export function buildFarRidges() {
  const group = new THREE.Group();
  const makeRing = (R0, R1, seed, color, hMul) => {
    const ANG = 220;
    const pos = [], idx = [];
    const rand = (i => () => ((i = (i * 16807) % 2147483647) / 2147483647))(seed);
    const heightsArr = [];
    for (let j = 0; j <= ANG; j++) {
      const a = (j / ANG) * Math.PI * 2;
      let h = 0;
      h += Math.pow(0.5 + 0.5 * Math.sin(a * 23 + Math.sin(a * 5 + seed * 0.01) * 3), 1.6) * 900;
      h += Math.pow(0.5 + 0.5 * Math.sin(a * 61 + 2.4 + seed), 2) * 350;
      h += Math.pow(0.5 + 0.5 * Math.sin(a * 11 + 0.7), 1.2) * 500;
      h += rand() * 120;
      heightsArr.push(h * hMul);
    }
    for (let j = 0; j <= ANG; j++) {
      const a = (j / ANG) * Math.PI * 2;
      const h = heightsArr[j];
      pos.push(Math.cos(a) * R0, -500, Math.sin(a) * R0);
      pos.push(Math.cos(a) * R1, -500, Math.sin(a) * R1);
      pos.push(Math.cos(a) * R0, h, Math.sin(a) * R0);
      pos.push(Math.cos(a) * R1, h * 0.55, Math.sin(a) * R1);
    }
    for (let j = 0; j < ANG; j++) {
      const b = j * 4;
      idx.push(b + 2, b + 6, b + 3, b + 3, b + 6, b + 7);
      idx.push(b + 1, b + 5, b + 7, b + 1, b + 7, b + 3);
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    geo.setIndex(idx);
    geo.computeVertexNormals();
    const mat = new THREE.MeshBasicMaterial({ color, fog: false });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.frustumCulled = false;
    mesh.renderOrder = -50;
    return mesh;
  };
  group.add(makeRing(11000, 21000, 12345, 0x6d8093, 1.0));   // 近层剪影
  group.add(makeRing(19000, 30000, 54321, 0x8296a8, 0.72));  // 远层淡影
  return group;
}

/* 井沿混凝土环（连接地形与井筒） */
export function buildApron(fogU) {
  const shape = new THREE.RingGeometry(R_WELL - 26, R_WELL + 42, 128);
  const mat = new THREE.MeshStandardMaterial({ color: 0x59626b, roughness: 0.92, metalness: 0.05 });
  const mesh = new THREE.Mesh(shape, mat);
  mesh.rotation.x = -Math.PI / 2;
  mesh.position.y = 0.4;
  mesh.receiveShadow = true;
  return mesh;
}
