// weather.js — 大气 / 天空 / 云 / 风雪 / 极光 / 光照
// 配色移植自原作 day.metal / terrain.metal / night_air.metal。
import * as THREE from '../../vendor/three.module.js';
import { noiseTile, cloudSprite, softSprite } from '../core/assets.js';
import { PAL, rng, saturate, smooth, lerp, clamp } from '../core/util.js';

/* 共享雾 uniforms（地形与建构筑物材质共用） */
export function makeFogUniforms() {
  return {
    uFogColor: { value: new THREE.Vector3(0.50, 0.55, 0.60) },
    uFogDensity: { value: 0.00035 },
    uHaze: { value: 0.45 },
    uHazeHeight: { value: 0.0016 },
    uFogTint: { value: new THREE.Vector3(1, 1, 1) },
  };
}
/* 注入到 MeshStandardMaterial 的雾代码（线性空间，tonemapping 点注入） */
export function patchAtmo(mat, fogU) {
  mat.onBeforeCompile = (shader) => {
    Object.assign(shader.uniforms, fogU);
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', '#include <common>\nvarying vec3 vWPos;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nvWPos = (modelMatrix * vec4(position,1.0)).xyz;');
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>', `#include <common>
        varying vec3 vWPos;
        uniform vec3 uFogColor; uniform float uFogDensity, uHaze, uHazeHeight; uniform vec3 uFogTint;`)
      .replace('#include <tonemapping_fragment>', `
        {
          float dist = length(vWPos - cameraPosition);
          float fog = 1.0 - exp(-dist * uFogDensity);
          float hf = exp(-max(vWPos.y + 420.0, 0.0) * uHazeHeight);
          float haze = uHaze * hf * (1.0 - exp(-dist * 0.00021));
          float f = clamp(max(fog, haze), 0.0, 1.0);
          gl_FragColor.rgb = mix(gl_FragColor.rgb, uFogColor * uFogTint, f);
        }
        #include <tonemapping_fragment>`);
  };
  mat.customProgramCacheKey = () => 'atmo';
}

const SKY_FRAG = /* glsl */`
uniform vec3 uZenith, uHorizon, uGround, uSunColor, uSunDir;
uniform float uSunI, uStars, uStorm, uSpaceMix, uTime, uWeatherY;
uniform sampler2D uNoise;
varying vec3 vDir;
float g(float d){ return exp(-d*d); }
float hash21(vec2 p){ p = fract(p*vec2(234.34,435.345)); p += dot(p,p+34.23); return fract(p.x*p.y); }
void main(){
  vec3 d = normalize(vDir);
  float h = d.y;
  vec3 sky = mix(uHorizon, uZenith, smoothstep(-0.02, 0.42, h));
  sky = mix(uGround, sky, smoothstep(-0.12, 0.015, h));
  // 风暴云堤（原作 storm banks：银顶）
  if (uStorm > 0.001 && h > 0.0) {
    vec2 sp = d.xz / (0.24 + h);
    float bank = texture2D(uNoise, sp * 0.6 + vec2(uTime * 0.004, 0.)).r;
    bank = smoothstep(0.45 - uStorm * 0.3, 0.75, bank) * smoothstep(0.5, 0.16, h);
    vec3 bankCol = mix(vec3(0.403,0.472,0.52), vec3(0.55,0.57,0.55), bank);
    sky = mix(sky, bankCol * (0.8 + 0.2 * smoothstep(0.0,0.4,h)), bank * uStorm);
  }
  // 太阳：原作 solar() 三层 PSF
  float sd = degrees(acos(clamp(dot(d, normalize(uSunDir)), -1.0, 1.0)));
  float sun = 1.01 * g(sd / 2.9) + 0.64 * g(sd / 6.6) + 0.18 * g(sd / 12.1);
  sky += uSunColor * sun * uSunI;
  // 星空（高空/夜间显现；圆形星点）
  if (uStars > 0.001) {
    vec2 sp = d.xz / (0.001 + abs(d.y) + 0.18) * 96.0;
    vec2 cell = floor(sp);
    vec2 fpos = fract(sp) - 0.5;
    vec2 off = vec2(hash21(cell), hash21(cell + 7.3)) - 0.5;
    float sdist = length(fpos - off * 0.55);
    float mag = hash21(cell + 7.7);
    float star = smoothstep(0.18, 0.0, sdist) * step(0.845, mag);
    star *= 0.55 + 0.45 * sin(uTime * 2.6 + mag * 40.0);
    float mw = exp(-abs(d.y - 0.18 - sin(atan(d.z, d.x) * 1.3) * 0.24) * 4.5);
    sky += vec3(0.86, 0.9, 1.0) * (star * 2.2 + mw * 0.028 * texture2D(uNoise, sp * 0.02).r) * uStars * smoothstep(-0.05, 0.12, h);
  }
  // 太空化：整体压暗并去雾感
  sky = mix(sky, vec3(0.004, 0.006, 0.012), uSpaceMix * smoothstep(0.02, 0.2, h));
  gl_FragColor = vec4(sky, 1.0);
}`;

export class Weather {
  constructor(scene) {
    this.scene = scene;
    this.fogU = makeFogUniforms();
    this.state = {
      sunDir: new THREE.Vector3(-0.6, 0.42, 0.76).normalize(),
      sunColor: new THREE.Color(1.0, 0.82, 0.62),
      sunI: 1.0, ambient: 0.5, snowAmt: 0.0, storm: 0.0, stars: 0.0,
      spaceMix: 0.0, auroraI: 0.0, cloudMix: 1.0, night: 0.0,
      wind: new THREE.Vector3(6, 0, 2),
    };
    this.t = 0;
    this._buildSky();
    this._buildLights();
    this._buildClouds();
    this._buildSnow();
    this._buildAurora();
  }

  /* ---------- 天空穹顶 ---------- */
  _buildSky() {
    this.skyU = {
      uZenith: { value: new THREE.Vector3(0.10, 0.15, 0.22) },
      uHorizon: { value: new THREE.Vector3(0.62, 0.66, 0.71) },
      uGround: { value: new THREE.Vector3(0.45, 0.50, 0.56) },
      uSunColor: { value: new THREE.Vector3(1.0, 0.74, 0.5) },
      uSunDir: { value: new THREE.Vector3(-0.6, 0.22, 0.76) },
      uSunI: { value: 1.0 }, uStars: { value: 0 }, uStorm: { value: 0 },
      uSpaceMix: { value: 0 }, uTime: { value: 0 }, uWeatherY: { value: 0.5 },
      uNoise: { value: noiseTile(256) },
    };
    const geo = new THREE.SphereGeometry(34000, 48, 32);
    const mat = new THREE.ShaderMaterial({
      vertexShader: `varying vec3 vDir; void main(){ vDir = position; vec4 mv = modelViewMatrix * vec4(position,1.0); gl_Position = projectionMatrix * mv; }`,
      fragmentShader: SKY_FRAG, uniforms: this.skyU, side: THREE.BackSide,
      depthWrite: false, depthTest: false,
    });
    this.sky = new THREE.Mesh(geo, mat);
    this.sky.frustumCulled = false;
    this.sky.renderOrder = -100;
    this.sky.followCam = true;
    this.scene.add(this.sky);
  }

  /* ---------- 光照 ---------- */
  _buildLights() {
    this.sun = new THREE.DirectionalLight(0xffffff, 2.6);
    this.sun.castShadow = true;
    this.sun.shadow.mapSize.set(2048, 2048);
    this.sun.shadow.camera.near = 10;
    this.sun.shadow.camera.far = 4000;
    this.sun.shadow.bias = -0.0004;
    this.sun.shadow.normalBias = 1.2;
    this.scene.add(this.sun);
    this.scene.add(this.sun.target);
    this.hemi = new THREE.HemisphereLight(0x9db8d8, 0x3a4148, 0.55);
    this.scene.add(this.hemi);
    this.amb = new THREE.AmbientLight(0x334455, 0.25);
    this.scene.add(this.amb);
  }

  /* ---------- 云层（点精灵积云场 + 层积云盖 + 卷层） ---------- */
  _buildClouds() {
    // 积云场：1800 个点精灵（一个绘制调用）
    const N = 1800;
    const pos = new Float32Array(N * 3), rnd = new Float32Array(N * 2), siz = new Float32Array(N);
    const r = rng(9917);
    for (let i = 0; i < N; i++) {
      const a = r() * Math.PI * 2;
      const rad = 500 + Math.pow(r(), 0.65) * 15000;
      const cluster = r() < 0.35;
      const ca = cluster ? -0.9 + r() * 1.2 : a; // 偏北成团
      pos[i * 3] = Math.cos(ca) * rad;
      pos[i * 3 + 1] = 1900 + r() * 1100 + (cluster ? 0 : r() * 400);
      pos[i * 3 + 2] = Math.sin(ca) * rad * 0.9;
      rnd[i * 2] = r(); rnd[i * 2 + 1] = r();
      siz[i] = 380 + r() * 950 + (cluster ? 350 : 0);
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('aRnd', new THREE.BufferAttribute(rnd, 2));
    geo.setAttribute('aSize', new THREE.BufferAttribute(siz, 1));
    this.cloudU = {
      uMap: { value: cloudSprite(1) }, uMap2: { value: cloudSprite(2) },
      uSunDir: { value: new THREE.Vector3() }, uSunColor: { value: new THREE.Color(1, 0.9, 0.8) },
      uAmb: { value: 0.55 }, uMix: { value: 1 }, uTime: { value: 0 }, uFogU: { value: 0.0002 },
      uPixel: { value: 1 },
    };
    const mat = new THREE.ShaderMaterial({
      uniforms: this.cloudU, transparent: true, depthWrite: false,
      vertexShader: /* glsl */`
        attribute vec2 aRnd; attribute float aSize;
        uniform float uTime, uPixel; varying vec2 vRnd; varying float vFade; varying vec3 vW;
        void main(){
          vRnd = aRnd;
          vec3 p = position;
          p.x += sin(uTime * 0.02 + aRnd.x * 40.0) * 60.0 + uTime * 2.2;
          p.z += cos(uTime * 0.016 + aRnd.y * 40.0) * 40.0;
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          float dist = -mv.z;
          gl_Position = projectionMatrix * mv;
          float size = aSize * (1.0 + aRnd.y * 0.6);
          gl_PointSize = clamp(size / dist * uPixel * 720.0, 2.0, 2400.0);
          vFade = smoothstep(26000.0, 4000.0, dist) * smoothstep(260.0, 1300.0, dist);
          vW = p;
        }`,
      fragmentShader: /* glsl */`
        uniform sampler2D uMap, uMap2; uniform vec3 uSunDir, uSunColor;
        uniform float uAmb, uMix, uTime;
        varying vec2 vRnd; varying float vFade; varying vec3 vW;
        void main(){
          vec4 a = texture2D(uMap, gl_PointCoord);
          vec4 b = texture2D(uMap2, gl_PointCoord);
          vec4 tex = mix(a, b, step(0.5, vRnd.x));
          float alpha = tex.a * vFade * uMix * 0.88;
          if (alpha < 0.012) discard;
          float lit = uAmb + 0.45 * max(dot(normalize(vec3(vW.x, 3000.0, vW.z) - vW), uSunDir), 0.0);
          vec3 col = mix(vec3(0.62, 0.66, 0.72), vec3(1.02, 0.99, 0.96), clamp(lit, 0.0, 1.2));
          gl_FragColor = vec4(col, alpha);
        }`,
    });
    this.clouds = new THREE.Points(geo, mat);
    this.clouds.frustumCulled = false;
    this.clouds.renderOrder = 6;
    this.scene.add(this.clouds);

    // 层积云盖（俯视/穿云用）
    this.deckU = {
      uTime: { value: 0 }, uNoise: { value: noiseTile(256) },
      uMix: { value: 1 }, uColor: { value: new THREE.Color(0.92, 0.94, 0.97) },
      uSunDir: { value: new THREE.Vector3() }, uCamY: { value: 0 },
    };
    const deck = new THREE.Mesh(
      new THREE.PlaneGeometry(46000, 46000, 1, 1),
      new THREE.ShaderMaterial({
        uniforms: this.deckU, transparent: true, depthWrite: false, side: THREE.DoubleSide,
        vertexShader: `varying vec2 vUv; varying vec3 vW; void main(){ vUv = uv; vec4 w = modelMatrix*vec4(position,1.0); vW = w.xyz; gl_Position = projectionMatrix * viewMatrix * w; }`,
        fragmentShader: /* glsl */`
          uniform sampler2D uNoise; uniform float uTime, uMix, uCamY; uniform vec3 uColor, uSunDir;
          varying vec2 vUv; varying vec3 vW;
          float fbm(vec2 p){ float s=0.,a=.5,t=0.; for(int i=0;i<5;i++){ s+=a*texture2D(uNoise,p).r; t+=a; a*=.5; p=p*2.13+7.7;} return s/t; }
          void main(){
            if (uMix < 0.01) discard;
            vec2 p = vUv * 26.0 + vec2(uTime * 0.004, uTime * 0.002);
            float n = fbm(p);
            float alpha = smoothstep(0.36, 0.72, n) * uMix;
            float edge = smoothstep(0.5, 0.36, length(vUv - 0.5));
            alpha *= edge;
            // 穿越时淡出（白场过渡掩盖）
            float dcam = abs(uCamY - 3700.0);
            alpha *= smoothstep(180.0, 750.0, dcam);
            float sun = 0.7 + 0.3 * max(uSunDir.y, 0.0);
            gl_FragColor = vec4(uColor * sun, alpha * 0.92);
          }`,
      })
    );
    deck.rotation.x = -Math.PI / 2;
    deck.position.y = 3700;
    deck.renderOrder = 7;
    deck.frustumCulled = false;
    this.deck = deck;
    this.scene.add(deck);

    // 卷层（高空薄纱）
    const cirrus = new THREE.Mesh(
      new THREE.PlaneGeometry(60000, 60000, 1, 1),
      new THREE.ShaderMaterial({
        uniforms: { uTime: { value: 0 }, uNoise: { value: noiseTile(256) }, uMix: { value: 1 } },
        transparent: true, depthWrite: false, side: THREE.DoubleSide,
        vertexShader: `varying vec2 vUv; void main(){ vUv=uv; gl_Position = projectionMatrix*modelViewMatrix*vec4(position,1.0); }`,
        fragmentShader: /* glsl */`
          uniform sampler2D uNoise; uniform float uTime, uMix; varying vec2 vUv;
          void main(){
            if (uMix < 0.01) discard;
            float n = texture2D(uNoise, vUv * 6.0 + vec2(uTime*0.002, 0.)).r;
            float streak = texture2D(uNoise, vec2(vUv.x * 42.0, vUv.y * 3.0 + uTime * 0.001)).r;
            float a = smoothstep(0.5, 0.85, n * 0.5 + streak * 0.5) * smoothstep(0.5, 0.4, length(vUv - 0.5)) * uMix * 0.26;
            gl_FragColor = vec4(vec3(0.9, 0.93, 0.98), a);
          }`,
      })
    );
    cirrus.rotation.x = -Math.PI / 2;
    cirrus.position.y = 8200;
    cirrus.renderOrder = 8;
    cirrus.frustumCulled = false;
    this.cirrus = cirrus;
    this.scene.add(cirrus);
  }

  /* ---------- 风雪（相机域包裹粒子） ---------- */
  _buildSnow() {
    const N = 9000;
    const pos = new Float32Array(N * 3), vel = new Float32Array(N * 3), ph = new Float32Array(N);
    const r = rng(5150);
    for (let i = 0; i < N; i++) {
      pos[i * 3] = (r() - 0.5) * 120; pos[i * 3 + 1] = (r() - 0.5) * 70; pos[i * 3 + 2] = (r() - 0.5) * 120;
      vel[i * 3] = (r() - 0.5) * 2; vel[i * 3 + 1] = -2.2 - r() * 3.4; vel[i * 3 + 2] = (r() - 0.5) * 2;
      ph[i] = r() * Math.PI * 2;
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    geo.setAttribute('aVel', new THREE.BufferAttribute(vel, 3));
    geo.setAttribute('aPh', new THREE.BufferAttribute(ph, 1));
    this.snowU = {
      uMap: { value: softSprite() }, uTime: { value: 0 }, uAmt: { value: 0 },
      uWind: { value: new THREE.Vector3(6, 0, 2) }, uCamPos: { value: new THREE.Vector3() },
      uPixel: { value: 1 }, uTint: { value: new THREE.Color(0.95, 0.97, 1.0) },
    };
    const mat = new THREE.ShaderMaterial({
      uniforms: this.snowU, transparent: true, depthWrite: false,
      vertexShader: /* glsl */`
        attribute vec3 aVel; attribute float aPh;
        uniform float uTime, uPixel; uniform vec3 uWind, uCamPos;
        varying float vA;
        void main(){
          vec3 p = position;
          float t = uTime;
          p += aVel * t + uWind * t * (0.6 + 0.4 * sin(aPh));
          p.x += sin(t * 1.7 + aPh) * 1.2; p.y += cos(t * 2.3 + aPh * 2.0) * 0.8;
          // 包裹到相机域
          vec3 rel = p - uCamPos;
          rel = mod(rel + 60.0, 120.0) - 60.0;
          rel.y = mod(rel.y + 35.0, 70.0) - 35.0;
          p = uCamPos + rel;
          vec4 mv = modelViewMatrix * vec4(p, 1.0);
          float dist = -mv.z;
          gl_Position = projectionMatrix * mv;
          gl_PointSize = clamp(uPixel * 260.0 / dist, 1.0, 26.0);
          vA = smoothstep(90.0, 20.0, dist);
        }`,
      fragmentShader: /* glsl */`
        uniform sampler2D uMap; uniform float uAmt; uniform vec3 uTint;
        varying float vA;
        void main(){
          if (uAmt < 0.02) discard;
          float a = texture2D(uMap, gl_PointCoord).a * vA * uAmt;
          if (a < 0.02) discard;
          gl_FragColor = vec4(uTint, a);
        }`,
    });
    this.snow = new THREE.Points(geo, mat);
    this.snow.frustumCulled = false;
    this.snow.renderOrder = 20;
    this.scene.add(this.snow);
  }

  /* ---------- 极光（着色器纤维幕，移植 curtain.hpp 色板） ---------- */
  _buildAurora() {
    this.auroraU = { uTime: { value: 0 }, uI: { value: 0 } };
    const group = new THREE.Group();
    const r = rng(31337);
    for (let i = 0; i < 9; i++) {
      const w = 9000 + r() * 9000;
      const geo = new THREE.PlaneGeometry(w, 3400 + r() * 1600, 96, 8);
      const mat = new THREE.ShaderMaterial({
        uniforms: this.auroraU, transparent: true, depthWrite: false, side: THREE.DoubleSide,
        blending: THREE.AdditiveBlending,
        vertexShader: /* glsl */`
          uniform float uTime; varying vec2 vUv; varying float vFold;
          void main(){
            vUv = uv;
            vec3 p = position;
            float sway = sin(uv.x * 4.7 + uTime * 0.11) * 130.0 + sin(uv.x * 11.3 + uTime * 0.23) * 55.0;
            p.x += sway * uv.y;
            p.z += cos(uv.x * 3.1 + uTime * 0.08) * 220.0 * uv.y;
            vFold = sway;
            gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
          }`,
        fragmentShader: /* glsl */`
          uniform float uTime, uI; varying vec2 vUv; varying float vFold;
          float hash(vec2 p){ p=fract(p*vec2(127.1,311.7)); p+=dot(p,p+34.5); return fract(p.x*p.y); }
          void main(){
            if (uI < 0.01) discard;
            // 垂直纤维（模拟 ~10900 条 curtain 纤维的观感）
            float rays = hash(vec2(floor(vUv.x * 260.0), 3.7));
            rays = 0.35 + 0.65 * smoothstep(0.35, 0.95, rays);
            float rays2 = 0.5 + 0.5 * sin(vUv.x * 190.0 + sin(vUv.x * 47.0 + uTime * 0.31) * 6.0);
            float body = smoothstep(0.0, 0.35, vUv.y) * pow(1.0 - vUv.y, 1.6);
            float top = smoothstep(0.55, 1.0, vUv.y) * (1.0 - smoothstep(0.9, 1.0, vUv.y));
            float edge = smoothstep(0.0, 0.12, vUv.x) * smoothstep(1.0, 0.88, vUv.x);
            vec3 green = vec3(0.179, 0.197, 0.183) + vec3(0.69, 0.94, 0.95) * body * 2.6;
            vec3 pink = vec3(0.98, 0.576, 0.612) * top * 1.1;
            vec3 cool = vec3(0.101, 0.098, 0.092);
            float a = (body * rays + top * rays2 * 0.4) * edge * uI * 1.5;
            gl_FragColor = vec4(green * a + pink * a * 0.8 + cool * a * 0.15, a);
          }`,
      });
      const m = new THREE.Mesh(geo, mat);
      const ang = (i / 9) * Math.PI * 2 + r() * 0.5;
      const dist = 16000 + r() * 8000;
      m.position.set(Math.cos(ang) * dist, 10000 + r() * 5000, Math.sin(ang) * dist);
      m.lookAt(0, m.position.y - 3500, 0);
      m.rotation.z = (r() - 0.5) * 0.2;
      m.renderOrder = 9;
      m.frustumCulled = false;
      group.add(m);
    }
    this.aurora = group;
    group.visible = false;
    this.scene.add(group);
  }

  /* ---------- 每帧 ---------- */
  update(dt, cam) {
    const s = this.state;
    this.t += dt;
    const U = this.skyU;
    U.uTime.value = this.t;
    U.uSunDir.value.copy(s.sunDir);
    U.uSunI.value = s.sunI * 0.85;
    U.uStars.value = Math.max(s.stars, s.spaceMix);
    U.uStorm.value = s.storm;
    U.uSpaceMix.value = s.spaceMix;
    U.uSunColor.value.set(s.sunColor.r, s.sunColor.g, s.sunColor.b);
    // 黄昏 → 夜晚的天顶/地平线插值
    const dusk = s.night;
    U.uZenith.value.set(lerp(0.10, 0.012, dusk), lerp(0.15, 0.02, dusk), lerp(0.22, 0.05, dusk));
    U.uHorizon.value.set(lerp(0.62, 0.05, dusk) + s.sunColor.r * 0.12 * (1 - dusk), lerp(0.66, 0.07, dusk) + s.sunColor.g * 0.08 * (1 - dusk), lerp(0.71, 0.13, dusk));
    U.uGround.value.set(lerp(0.45, 0.05, dusk), lerp(0.50, 0.07, dusk), lerp(0.56, 0.12, dusk));
    this.sky.position.copy(cam.position);

    // 光照
    this.sun.position.copy(s.sunDir).multiplyScalar(2400).add(this.sun.target.position);
    this.sun.color.copy(s.sunColor);
    this.sun.intensity = 3.8 * s.sunI;
    this.hemi.intensity = 0.2 + 0.34 * (1 - dusk) * s.ambient;
    this.hemi.color.setRGB(lerp(0.62, 0.1, dusk), lerp(0.72, 0.14, dusk), lerp(0.85, 0.25, dusk));
    this.amb.intensity = 0.14 + 0.2 * (1 - dusk);

    // 雾
    this.fogU.uFogDensity.value = lerp(0.00016, 0.00038, s.storm) * lerp(1, 0.55, s.spaceMix);
    this.fogU.uHaze.value = lerp(0.3, 0.6, s.storm) * (1 - s.spaceMix * 0.8) + s.night * 0.1;
    this.fogU.uFogTint.value.set(
      lerp(1, s.sunColor.r, 0.35), lerp(1, s.sunColor.g, 0.35), lerp(1, s.sunColor.b, 0.35));

    // 云
    this.cloudU.uTime.value = this.t;
    this.cloudU.uMix.value = s.cloudMix;
    this.cloudU.uSunDir.value.copy(s.sunDir);
    this.cloudU.uSunColor.value.copy(s.sunColor);
    this.cloudU.uAmb.value = 0.3 + 0.35 * (1 - s.night);
    this.deckU.uTime.value = this.t;
    this.deckU.uMix.value = s.cloudMix * saturate((cam.position.y - 2200) / 1200 + 0.6);
    this.deckU.uSunDir.value.copy(s.sunDir);
    this.deckU.uCamY.value = cam.position.y;
    this.deck.position.set(cam.position.x, 3700, cam.position.z);
    this.cirrus.material.uniforms.uTime.value = this.t;
    this.cirrus.material.uniforms.uMix.value = s.cloudMix * s.stars * 0.9 + s.cloudMix * 0.15;
    this.cirrus.position.set(cam.position.x, 8200, cam.position.z);

    // 风雪
    this.snowU.uTime.value = this.t;
    this.snowU.uAmt.value = s.snowAmt;
    this.snowU.uWind.value.copy(s.wind);
    this.snowU.uCamPos.value.copy(cam.position);
    this.snow.visible = s.snowAmt > 0.02;

    // 极光
    this.auroraU.uTime.value = this.t;
    this.auroraU.uI.value = s.auroraI;
    this.aurora.visible = s.auroraI > 0.01;
  }

  setShadowFrustum(center, radius) {
    const c = this.sun.shadow.camera;
    const ext = radius;
    c.left = -ext; c.right = ext; c.top = ext; c.bottom = -ext;
    c.updateProjectionMatrix();
    this.sun.target.position.copy(center);
    this.sun.position.copy(this.state.sunDir).multiplyScalar(2400).add(center);
  }
}
