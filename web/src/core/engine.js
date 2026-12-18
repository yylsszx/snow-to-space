// engine.js — 渲染器与后处理链
// 后处理移植自原作 film.metal：6 级 tent 金字塔 bloom（.19/.16/.16/.17/.18/.14 权重）、
// 软肩调色、暗角、动态胶片颗粒、太空段降饱和。
import * as THREE from '../../vendor/three.module.js';

const VERT = /* glsl */`
varying vec2 vUv;
void main(){ vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }`;

const BRIGHT_FRAG = /* glsl */`
uniform sampler2D tex; uniform float threshold, knee;
varying vec2 vUv;
void main(){
  vec3 c = texture2D(tex, vUv).rgb;
  float l = max(c.r, max(c.g, c.b));
  float w = smoothstep(threshold - knee, threshold + knee, l);
  gl_FragColor = vec4(c * w, 1.0);
}`;

const TENT_FRAG = /* glsl */`
uniform sampler2D tex; uniform vec2 texel;
varying vec2 vUv;
void main(){
  vec2 tx = texel, txy = texel;
  vec3 s = texture2D(tex, vUv).rgb * 0.25;
  s += texture2D(tex, vUv + vec2(tx.x, 0.)).rgb * 0.125;
  s += texture2D(tex, vUv - vec2(tx.x, 0.)).rgb * 0.125;
  s += texture2D(tex, vUv + vec2(0., txy.y)).rgb * 0.125;
  s += texture2D(tex, vUv - vec2(0., txy.y)).rgb * 0.125;
  s += texture2D(tex, vUv + txy).rgb * 0.0625;
  s += texture2D(tex, vUv - txy).rgb * 0.0625;
  s += texture2D(tex, vUv + vec2(tx.x, -txy.y)).rgb * 0.0625;
  s += texture2D(tex, vUv + vec2(-tx.x, txy.y)).rgb * 0.0625;
  gl_FragColor = vec4(s, 1.0);
}`;

const COMPOSITE_FRAG = /* glsl */`
uniform sampler2D scene, b0, b1, b2, b3, b4, b5;
uniform float spaceMix, bloomGain;
varying vec2 vUv;
void main(){
  vec3 c = texture2D(scene, vUv).rgb;
  vec3 bloom = texture2D(b0, vUv).rgb * 0.19 + texture2D(b1, vUv).rgb * 0.16
             + texture2D(b2, vUv).rgb * 0.16 + texture2D(b3, vUv).rgb * 0.17
             + texture2D(b4, vUv).rgb * 0.18 + texture2D(b5, vUv).rgb * 0.14;
  bloom *= bloomGain;
  // 原作 film.metal：整体扩散 + 阈值溢光
  c = mix(c, bloom, 0.046 + 0.11 * spaceMix);
  c += max(bloom - (0.66 - 0.625 * spaceMix), 0.0) * (0.33 + 0.35 * spaceMix);
  gl_FragColor = vec4(c, 1.0);
}`;

const FINAL_FRAG = /* glsl */`
uniform sampler2D tex;
uniform vec2 res;
uniform float time, exposure, grainAmp, vignetteAmt, saturation, aaMix, spaceMix, fadeAmt;
uniform vec3 tint;
varying vec2 vUv;
float hash(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
vec3 fetch(vec2 uv){
  if (aaMix > 0.5){
    vec2 px = 1.0 / res;
    vec3 c = texture2D(tex, uv + px * vec2( .35, .15)).rgb
           + texture2D(tex, uv + px * vec2(-.15, .35)).rgb
           + texture2D(tex, uv + px * vec2(-.35,-.15)).rgb
           + texture2D(tex, uv + px * vec2( .15,-.35)).rgb;
    return c * 0.25;
  }
  return texture2D(tex, uv).rgb;
}
void main(){
  vec3 c = fetch(vUv) * exposure * tint;
  // 太空段轻微降饱和（原作）
  float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
  c = mix(vec3(l), c, mix(saturation, saturation * 0.82, spaceMix));
  // 软肩调色（film.metal）
  c = min(c, vec3(0.8)) + 0.207 * (1.0 - exp(-max(c - 0.8, 0.0) / 0.207));
  // 暗角
  vec2 d = vUv - 0.5;
  c *= 1.0 - vignetteAmt * 0.105 * dot(d, d) * 4.0;
  // 动态颗粒（原作公式结构）
  float frame = floor(time * 24.0);
  float g = hash(gl_FragCoord.xy + mod(frame, 37.0) * 17.0) - 0.5;
  c += g * grainAmp * (0.005 + 0.016 * min(c.g, 0.45));
  // 淡出
  c *= (1.0 - fadeAmt);
  // sRGB
  vec3 s = mix(c * 12.92, 1.055 * pow(max(c, 0.0), vec3(1.0/2.4)) - 0.055, step(0.0031308, c));
  gl_FragColor = vec4(s, 1.0);
}`;

class Pass {
  constructor(material) {
    this.geo = new THREE.BufferGeometry();
    this.geo.setAttribute('position', new THREE.BufferAttribute(new Float32Array([-1, -1, 0, 3, -1, 0, -1, 3, 0]), 3));
    this.geo.setAttribute('uv', new THREE.BufferAttribute(new Float32Array([0, 0, 2, 0, 0, 2]), 2));
    this.mat = material;
    this.mesh = new THREE.Mesh(this.geo, this.mat);
    this.mesh.frustumCulled = false;
    this.cam = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
    this.scene = new THREE.Scene();
    this.scene.add(this.mesh);
  }
  run(renderer, target) { renderer.setRenderTarget(target || null); renderer.render(this.scene, this.cam); }
}

function makeRT(w, h) {
  const rt = new THREE.WebGLRenderTarget(w, h, {
    type: THREE.HalfFloatType, format: THREE.RGBAFormat,
    minFilter: THREE.LinearFilter, magFilter: THREE.LinearFilter,
    depthBuffer: true, stencilBuffer: false,
  });
  rt.texture.colorSpace = THREE.LinearSRGBColorSpace;
  return rt;
}

export class Engine {
  constructor(canvas) {
    this.canvas = canvas;
    this.renderer = new THREE.WebGLRenderer({
      canvas, antialias: false, alpha: false, stencil: false,
      powerPreference: 'high-performance', failIfMajorPerformanceCaveat: false,
    });
    this.renderer.outputColorSpace = THREE.SRGBColorSpace; // 仅对内置材质；后期链自行编码
    this.renderer.toneMapping = THREE.NoToneMapping;
    this.renderer.shadowMap.enabled = true;
    this.renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    this.renderer.autoClear = true;
    this.renderer.debug.checkShaderErrors = true;

    this.scale = 1; this.renderScale = 1;
    this.W = 2; this.H = 2; this.sw = 2; this.sh = 2;
    this.post = {
      exposure: 1.12, tint: new THREE.Vector3(1, 1, 1), grainAmp: 1.0,
      vignetteAmt: 1.0, saturation: 1.1, spaceMix: 0, fadeAmt: 0, aaMix: 0, bloomGain: 1.0,
    };
    this._buildPasses();
    this._allocTargets();
    this._bindEvents();
    this.fps = 60; this._frames = 0; this._fpsT = performance.now();
  }

  _buildPasses() {
    const uni = () => ({});
    this.brightMat = new THREE.ShaderMaterial({
      vertexShader: VERT, fragmentShader: BRIGHT_FRAG, depthTest: false, depthWrite: false,
      uniforms: { tex: { value: null }, threshold: { value: 1.02 }, knee: { value: 0.6 } },
    });
    this.tentMat = new THREE.ShaderMaterial({
      vertexShader: VERT, fragmentShader: TENT_FRAG, depthTest: false, depthWrite: false,
      uniforms: { tex: { value: null }, texel: { value: new THREE.Vector2() } },
    });
    this.compositeMat = new THREE.ShaderMaterial({
      vertexShader: VERT, fragmentShader: COMPOSITE_FRAG, depthTest: false, depthWrite: false,
      uniforms: {
        scene: { value: null }, b0: { value: null }, b1: { value: null }, b2: { value: null },
        b3: { value: null }, b4: { value: null }, b5: { value: null },
        spaceMix: { value: 0 }, bloomGain: { value: 1 },
      },
    });
    this.finalMat = new THREE.ShaderMaterial({
      vertexShader: VERT, fragmentShader: FINAL_FRAG, depthTest: false, depthWrite: false,
      uniforms: {
        tex: { value: null }, res: { value: new THREE.Vector2(2, 2) }, time: { value: 0 },
        exposure: { value: 1 }, grainAmp: { value: 1 }, vignetteAmt: { value: 1 },
        saturation: { value: 1.05 }, aaMix: { value: 0 }, spaceMix: { value: 0 },
        fadeAmt: { value: 0 }, tint: { value: new THREE.Vector3(1, 1, 1) },
      },
    });
    this.pBright = new Pass(this.brightMat);
    this.pTent = new Pass(this.tentMat);
    this.pComp = new Pass(this.compositeMat);
    this.pFinal = new Pass(this.finalMat);
    this.blurLevels = 6;
  }

  _allocTargets() {
    const w = Math.max(2, this.sw), h = Math.max(2, this.sh);
    if (this.sceneRT) this.sceneRT.setSize(w, h);
    else this.sceneRT = makeRT(w, h);
    if (!this.bloomRTs) this.bloomRTs = [];
    let bw = Math.max(2, w >> 1), bh = Math.max(2, h >> 1);
    for (let i = 0; i < this.blurLevels; i++) {
      if (this.bloomRTs[i]) this.bloomRTs[i].setSize(bw, bh);
      else { this.bloomRTs[i] = makeRT(bw, bh); this.bloomRTs[i].texture.depthBuffer = false; }
      bw = Math.max(2, bw >> 1); bh = Math.max(2, bh >> 1);
    }
  }

  _bindEvents() {
    this.canvas.addEventListener('webglcontextlost', (e) => {
      e.preventDefault();
      this.onContextLost && this.onContextLost();
    }, false);
    this.canvas.addEventListener('webglcontextrestored', () => {
      this._allocTargets();
      this.onContextRestored && this.onContextRestored();
    }, false);
  }

  // scale: 相对 CSS 像素的渲染倍率（含超采样）
  setSize(cssW, cssH, scale) {
    this.W = Math.max(2, Math.floor(cssW)); this.H = Math.max(2, Math.floor(cssH));
    this.scale = scale;
    this.renderScale = scale;
    const sw = Math.max(2, Math.floor(this.W * scale)), sh = Math.max(2, Math.floor(this.H * scale));
    if (sw !== this.sw || sh !== this.sh || !this.sceneRT) { this.sw = sw; this.sh = sh; this._allocTargets(); }
    this.renderer.setSize(this.W, this.H, false);
    this.renderer.setPixelRatio(1); // 尺寸由 RT 与 canvas style 控制
    this.canvas.style.width = this.W + 'px'; this.canvas.style.height = this.H + 'px';
    this.post.aaMix = scale < 1.01 ? 1 : 0;
  }

  render(scene, camera, dt) {
    const r = this.renderer;
    // 帧率统计
    this._frames++;
    const now = performance.now();
    if (now - this._fpsT > 500) {
      this.fps = this._frames * 1000 / (now - this._fpsT);
      this._frames = 0; this._fpsT = now;
    }
    const P = this.post;
    // 后期参数 NaN 防护（任一关键帧数据异常时不至于白屏）
    if (!isFinite(P.exposure)) P.exposure = 1.0;
    if (!isFinite(P.grainAmp)) P.grainAmp = 1.0;
    if (!isFinite(P.vignetteAmt)) P.vignetteAmt = 1.0;
    if (!isFinite(P.saturation)) P.saturation = 1.05;
    if (!isFinite(P.spaceMix)) P.spaceMix = 0;
    if (!isFinite(P.fadeAmt)) P.fadeAmt = 0;
    if (!isFinite(P.bloomGain)) P.bloomGain = 1.0;
    if (!isFinite(P.tint.x) || !isFinite(P.tint.y) || !isFinite(P.tint.z)) P.tint.set(1, 1, 1);
    // 1. 场景
    r.setRenderTarget(this.sceneRT);
    r.clear();
    r.render(scene, camera);
    // 2. 提亮
    this.brightMat.uniforms.tex.value = this.sceneRT.texture;
    this.pBright.run(r, this.bloomRTs[0]);
    // 3. 金字塔
    for (let i = 1; i < this.blurLevels; i++) {
      this.tentMat.uniforms.tex.value = this.bloomRTs[i - 1].texture;
      this.tentMat.uniforms.texel.value.set(1 / this.bloomRTs[i - 1].width, 1 / this.bloomRTs[i - 1].height);
      this.pTent.run(r, this.bloomRTs[i]);
    }
    // 4. 合成 bloom（写回 bloom0 复用？不行——需要独立 RT）
    const cu = this.compositeMat.uniforms;
    cu.scene.value = this.sceneRT.texture;
    for (let i = 0; i < this.blurLevels; i++) cu['b' + i].value = this.bloomRTs[i].texture;
    cu.spaceMix.value = P.spaceMix; cu.bloomGain.value = P.bloomGain;
    this.pComp.run(r, this.compRT());
    // 5. 显影输出
    const fu = this.finalMat.uniforms;
    fu.tex.value = this.compRT().texture;
    fu.res.value.set(this.W, this.H);
    fu.time.value = performance.now() / 1000;
    fu.exposure.value = P.exposure;
    fu.grainAmp.value = P.grainAmp;
    fu.vignetteAmt.value = P.vignetteAmt;
    fu.saturation.value = P.saturation;
    fu.aaMix.value = P.aaMix;
    fu.spaceMix.value = P.spaceMix;
    fu.fadeAmt.value = P.fadeAmt;
    fu.tint.value.copy(P.tint);
    r.setRenderTarget(null);
    r.render(this.pFinal.scene, this.pFinal.cam);
  }
  _compRT = null;
  compRT() {
    if (!this._compRT) {
      this._compRT = makeRT(this.sw, this.sh);
      this._compRT.texture.depthBuffer = false;
    } else if (this._compRT.width !== this.sw || this._compRT.height !== this.sh) {
      this._compRT.setSize(this.sw, this.sh);
    }
    return this._compRT;
  }
  dispose() {
    this.sceneRT?.dispose(); this._compRT?.dispose();
    for (const rt of this.bloomRTs || []) rt.dispose();
    this.renderer.dispose();
  }
}
