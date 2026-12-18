// earth.js — 地球与太空环境（移植原作 space.metal 分层思想：地表/云层/夜面城市/
// 大气边缘散射/晨昏线）。地球半径 8000 单位。
import * as THREE from '../../vendor/three.module.js';
import { noiseTile, starSprite, glowSprite } from '../core/assets.js';
import { rng, saturate, smooth, lerp, clamp } from '../core/util.js';

export const R_EARTH = 8000;

const EARTH_FRAG = /* glsl */`
uniform vec3 uSunDir;
uniform float uTime, uCity, uNight;
uniform sampler2D uNoise;
varying vec3 vN; varying vec3 vWPos;
float fbm(vec2 p){ float s=0.,a=.5,t=0.; for(int i=0;i<6;i++){ s+=a*texture2D(uNoise,p).r; t+=a; a*=.5; p=p*2.13+3.7;} return s/t; }
float hash21(vec2 p){ p=fract(p*vec2(127.1,311.7)); p+=dot(p,p+34.5); return fract(p.x*p.y); }
void main(){
  vec3 n = normalize(vN);
  vec3 sn = normalize(vWPos);
  // 经纬
  float lon = atan(sn.z, sn.x), lat = asin(clamp(sn.y, -1.0, 1.0));
  vec2 uv = vec2(lon / 6.2832 + 0.5, lat / 3.1416 + 0.5);
  // 大陆（warp fbm，尺度加大让大陆可辨识）
  vec2 wp = uv * 9.0;
  float warp = fbm(wp * 0.5 + 3.1);
  float cont = fbm(wp + warp * 1.4);
  float land = smoothstep(0.485, 0.53, cont);
  // 纬度带
  float absLat = abs(lat);
  float polar = smoothstep(1.05, 1.25, absLat + fbm(uv * 9.0) * 0.18);
  float desert = smoothstep(0.25, 0.42, absLat) * (1.0 - smoothstep(0.55, 0.72, absLat));
  // 地表颜色（原作 day.metal 调色）
  vec3 sea = mix(vec3(0.008, 0.024, 0.031), vec3(0.02, 0.09, 0.16), smoothstep(-0.5, 0.2, lat));
  vec3 vegetation = mix(vec3(0.05, 0.09, 0.045), vec3(0.10, 0.12, 0.06), fbm(wp * 3.0));
  vec3 desertC = vec3(0.35, 0.30, 0.22);
  vec3 landC = mix(vegetation, desertC, desert * smoothstep(0.5, 0.62, cont));
  landC = mix(landC, vec3(0.28, 0.30, 0.32), smoothstep(0.6, 0.75, absLat) * 0.5); // 高纬苔原
  vec3 ice = mix(vec3(0.305, 0.34, 0.41), vec3(0.91, 0.945, 0.912), smoothstep(1.05, 1.35, absLat + fbm(uv * 7.0 + 9.0) * 0.3));
  vec3 surf = mix(sea, landC, land);
  surf = mix(surf, ice, polar);
  // 海面高光
  float gloss = (1.0 - land) * (1.0 - polar);
  // 光照（晨昏线对比加强）
  float ndl = dot(n, uSunDir);
  float day = smoothstep(-0.04, 0.32, ndl);
  float twilight = smoothstep(-0.18, 0.02, ndl) * (1.0 - smoothstep(0.02, 0.28, ndl));
  vec3 lit = surf * (0.008 + day * 1.35);
  // 海面太阳耀斑（柔化）
  vec3 viewDir = normalize(cameraPosition - vWPos);
  vec3 h = normalize(uSunDir + viewDir);
  lit += vec3(1.0, 0.9, 0.75) * pow(max(dot(n, h), 0.0), 90.0) * gloss * day * 1.0;
  // 晨昏线暖调（原作 twilight）
  lit = mix(lit, surf * vec3(1.15, 0.72, 0.45) * 0.55 + vec3(0.08, 0.02, 0.0), twilight * 0.55);
  // 夜面城市灯光（移植 lights.hpp 的 hubs/bands 思想到着色器）
  float nightSide = 1.0 - smoothstep(-0.18, 0.06, ndl);
  if (nightSide > 0.01 && uCity > 0.01) {
    vec2 cuv = uv * 230.0;
    float grid = hash21(floor(cuv));
    float cluster = fbm(uv * 26.0 + 7.7);
    float cityMask = land * (1.0 - polar) * smoothstep(0.55, 0.75, cluster);
    float city = smoothstep(0.986, 0.9985, grid) * cityMask;
    // 沿海更亮
    float coast = smoothstep(0.5, 0.53, cont) * (1.0 - smoothstep(0.53, 0.58, cont));
    city += smoothstep(0.972, 0.996, grid) * coast * 0.7;
    lit += vec3(1.0, 0.62, 0.39) * city * nightSide * uCity * 2.6;
  }
  // 发射场光柱标记（雪岭，北半球中纬度）
  {
    vec2 siteLL = vec2(0.683, 0.392); // uv 近似
    float d = length((uv - siteLL) * vec2(6.2832, 3.1416));
    float siteGlow = exp(-d * d * 5200.0);
    lit += vec3(1.0, 0.75, 0.45) * siteGlow * uNight * 2.0;
  }
  // 大气边缘散射（前向近似，收窄）
  float rim = pow(1.0 - max(dot(n, viewDir), 0.0), 3.4);
  lit += vec3(0.48, 0.789, 0.995) * rim * (0.18 + day * 0.95) * 0.42;
  // 太空侧整体压暗下的大气辉光保持
  gl_FragColor = vec4(lit, 1.0);
}`;

const CLOUD_FRAG = /* glsl */`
uniform vec3 uSunDir; uniform float uTime, uMix;
uniform sampler2D uNoise;
varying vec3 vN; varying vec3 vWPos;
float fbm(vec2 p){ float s=0.,a=.5,t=0.; for(int i=0;i<5;i++){ s+=a*texture2D(uNoise,p).r; t+=a; a*=.5; p=p*2.31+5.1;} return s/t; }
void main(){
  if (uMix < 0.01) discard;
  vec3 sn = normalize(vWPos);
  float lon = atan(sn.z, sn.x), lat = asin(clamp(sn.y, -1.0, 1.0));
  vec2 uv = vec2(lon / 6.2832 + 0.5 + uTime * 0.0022, lat / 3.1416 + 0.5);
  float n = fbm(uv * 10.0);
  // 大尺度云系叠加（低频带状 + 涡旋）
  n = n * 0.62 + fbm(uv * 3.2 + vec2(uTime * 0.001, 0.0)) * 0.38;
  // 锋面涡旋（极地风暴，原作 polar storm）
  float pol = smoothstep(0.78, 1.0, abs(lat) / 1.5708);
  float swirl = fbm(vec2(uv.x * 22.0 + pol * 6.0, uv.y * 22.0));
  n = mix(n, swirl, pol * 0.6);
  float a = smoothstep(0.52, 0.74, n) * uMix;
  float ndl = dot(normalize(vN), uSunDir);
  float day = smoothstep(-0.1, 0.25, ndl);
  float twilight = smoothstep(-0.25, 0.0, ndl) * (1.0 - smoothstep(0.0, 0.25, ndl));
  vec3 col = vec3(0.92, 0.94, 0.97) * (0.03 + day * 1.2);
  col = mix(col, vec3(0.84, 1.0, 1.15), twilight * 0.6); // 晨昏云缘（原作 rim-lit cumulus）
  gl_FragColor = vec4(col, a * 0.92);
}`;

export function buildEarth(scene) {
  const group = new THREE.Group();

  const earthU = {
    uSunDir: { value: new THREE.Vector3(1, 0.2, 0.4).normalize() },
    uTime: { value: 0 }, uCity: { value: 1.0 }, uNight: { value: 0 },
    uNoise: { value: noiseTile(256) },
  };
  const earth = new THREE.Mesh(
    new THREE.SphereGeometry(R_EARTH, 128, 96),
    new THREE.ShaderMaterial({
      uniforms: earthU, vertexShader: `
        varying vec3 vN; varying vec3 vWPos;
        void main(){ vN = normalize(mat3(modelMatrix) * normal); vec4 w = modelMatrix * vec4(position,1.0); vWPos = w.xyz; gl_Position = projectionMatrix * viewMatrix * w; }`,
      fragmentShader: EARTH_FRAG,
    })
  );
  group.add(earth);

  const cloudU = {
    uSunDir: earthU.uSunDir, uTime: { value: 0 }, uMix: { value: 1 },
    uNoise: { value: noiseTile(256) },
  };
  const clouds = new THREE.Mesh(
    new THREE.SphereGeometry(R_EARTH * 1.012, 96, 64),
    new THREE.ShaderMaterial({
      uniforms: cloudU, vertexShader: earth.material.vertexShader, fragmentShader: CLOUD_FRAG,
      transparent: true, depthWrite: false,
    })
  );
  clouds.renderOrder = 2;
  group.add(clouds);

  // 大气边缘（外层加色壳）
  const atmoU = { uSunDir: earthU.uSunDir };
  const atmo = new THREE.Mesh(
    new THREE.SphereGeometry(R_EARTH * 1.045, 96, 64),
    new THREE.ShaderMaterial({
      uniforms: atmoU, side: THREE.BackSide, transparent: true, depthWrite: false,
      blending: THREE.AdditiveBlending,
      vertexShader: `varying vec3 vN; varying vec3 vWPos;
        void main(){ vN = normalize(mat3(modelMatrix) * normal); vec4 w = modelMatrix * vec4(position,1.0); vWPos = w.xyz; gl_Position = projectionMatrix * viewMatrix * w; }`,
      fragmentShader: `
        uniform vec3 uSunDir; varying vec3 vN; varying vec3 vWPos;
        void main(){
          vec3 n = normalize(vN);
          vec3 viewDir = normalize(cameraPosition - vWPos);
          float fres = pow(1.0 - abs(dot(n, viewDir)), 3.2);
          float sunSide = smoothstep(-0.45, 0.35, dot(normalize(-vWPos), uSunDir));
          float fwd = pow(max(dot(viewDir, -uSunDir), 0.0), 2.0);
          vec3 col = mix(vec3(0.10, 0.24, 0.55), vec3(0.55, 0.72, 1.0), sunSide);
          col = mix(col, vec3(1.0, 0.72, 0.5), smoothstep(0.75, 0.95, dot(normalize(-vWPos), uSunDir)) * 0.55); // 落日侧暖化
          gl_FragColor = vec4(col * fres * (0.4 + sunSide * 1.1 + fwd * 0.6), fres);
        }`,
    })
  );
  atmo.renderOrder = 3;
  group.add(atmo);

  return { group, earthU, cloudU, atmoU };
}

/* 星空 + 太阳 */
export function buildSpaceSky(scene) {
  // 星点
  const N = 6800;
  const pos = new Float32Array(N * 3), col = new Float32Array(N * 3), siz = new Float32Array(N), tw = new Float32Array(N);
  const r = rng(90001);
  let i = 0;
  while (i < N) {
    // 银河带密度加权（更紧更亮）
    const inBand = r() < 0.55;
    let y = 0, x = 0, z = 0;
    if (inBand) {
      const a = r() * Math.PI * 2;
      const band = (r() - 0.5) * (0.2 + r() * 0.14);
      y = band;
      x = Math.cos(a); z = Math.sin(a);
    } else {
      const u = r() * 2 - 1, a = r() * Math.PI * 2;
      const s = Math.sqrt(1 - u * u);
      x = Math.cos(a) * s; y = u; z = Math.sin(a) * s;
    }
    const len = Math.hypot(x, y, z);
    pos[i * 3] = x / len * 100000; pos[i * 3 + 1] = y / len * 100000; pos[i * 3 + 2] = z / len * 100000;
    const mag = Math.pow(r(), 2.6);
    const btemp = r();
    const bandBoost = inBand ? 1.5 : 1.0;
    col[i * 3] = (0.75 + btemp * 0.25) * bandBoost; col[i * 3 + 1] = (0.8 + 0.2 * r()) * bandBoost; col[i * 3 + 2] = (0.85 + 0.15 * (1 - btemp)) * bandBoost;
    siz[i] = (0.5 + mag * 3.2) * (inBand && r() < 0.3 ? 1.6 : 1.0);
    tw[i] = r();
    i++;
  }
  // 亮星
  for (let k = 0; k < 40; k++) {
    if (i >= N) break;
    const u = r() * 2 - 1, a = r() * Math.PI * 2;
    const s = Math.sqrt(1 - u * u);
    pos[i * 3] = Math.cos(a) * s * 100000; pos[i * 3 + 1] = u * 100000; pos[i * 3 + 2] = Math.sin(a) * s * 100000;
    col[i * 3] = 1; col[i * 3 + 1] = 0.96; col[i * 3 + 2] = 0.9;
    siz[i] = 4.5 + r() * 3;
    tw[i] = r();
    i++;
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  geo.setAttribute('aCol', new THREE.BufferAttribute(col, 3));
  geo.setAttribute('aSize', new THREE.BufferAttribute(siz, 1));
  geo.setAttribute('aTw', new THREE.BufferAttribute(tw, 1));
  const starU = { uMap: { value: starSprite() }, uTime: { value: 0 }, uPixel: { value: 1 } };
  const stars = new THREE.Points(geo, new THREE.ShaderMaterial({
    uniforms: starU, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `
      attribute vec3 aCol; attribute float aSize, aTw;
      uniform float uTime, uPixel;
      varying vec3 vCol; varying float vB;
      void main(){
        vec4 mv = modelViewMatrix * vec4(position, 1.0);
        gl_Position = projectionMatrix * mv;
        float tw = 0.75 + 0.25 * sin(uTime * (1.5 + aTw * 3.0) + aTw * 40.0);
        gl_PointSize = aSize * uPixel * tw;
        vCol = aCol; vB = tw;
      }`,
    fragmentShader: `
      uniform sampler2D uMap; varying vec3 vCol; varying float vB;
      void main(){ float a = texture2D(uMap, gl_PointCoord).a; gl_FragColor = vec4(vCol * a * vB * 1.4, a); }`,
  }));
  stars.frustumCulled = false;
  stars.renderOrder = -100;
  scene.add(stars);

  // 太阳（原作 solar() 三层 PSF → glowSprite 已内置该 PSF）
  const sunMat = new THREE.SpriteMaterial({
    map: glowSprite(), color: 0xfff6e8, blending: THREE.AdditiveBlending,
    transparent: true, depthWrite: false, depthTest: false,
  });
  const sun = new THREE.Sprite(sunMat);
  sun.position.set(60000, 12000, 30000);
  sun.scale.set(1, 1, 1);
  sun.frustumCulled = false;
  sun.renderOrder = 60;
  scene.add(sun);
  const sunU = { uI: { value: 1 } };
  return { stars, starU, sun, sunU };
}
