// site.js — 地面世界总装：地形 / 道路 / 雷达站 / 竖井 / 矿区 / 车流 / 灯场
import * as THREE from '../../vendor/three.module.js';
import { makeHeights, R_WELL } from './heights.js';
import { buildTerrain, buildRoad, buildApproachRoad, buildSpiralRoad, buildApron, buildFarRidges } from './terrain.js';
import { Weather } from './weather.js';
import { Builder, LightField } from './builder.js';
import { buildMainStation, buildBaseCamp } from './station.js';
import { buildWell, buildRimStructures, buildWellTube, WellMist } from './well.js';
import { buildExcavator, buildTerraceWorks } from './mining.js';
import { Traffic } from './traffic.js';
import { glowSprite } from '../core/assets.js';
import { rng } from '../core/util.js';
import { patchAtmo } from './weather.js';

export class Site {
  constructor(scene, quality, onProgress) {
    this.scene = scene;
    this.quality = quality;
    const step = (p, msg) => onProgress && onProgress(p, msg);

    step(0.05, '正在生成山脉…');
    this.heights = makeHeights();

    step(0.15, '正在铺设地形…');
    this.weather = new Weather(scene);
    this.terrain = buildTerrain(this.heights, quality, this.weather.fogU);
    scene.add(this.terrain);
    scene.add(buildFarRidges());

    step(0.3, '正在修建道路…');
    const roadMat = new THREE.MeshStandardMaterial({ color: 0x39424b, roughness: 0.94 });
    patchAtmo(roadMat, this.weather.fogU); // 道路融入大气雾
    this.approach = buildApproachRoad(this.heights, roadMat);
    this.spiral = buildSpiralRoad(this.heights, roadMat);
    const ringPts = [];
    for (let i = 0; i <= 24; i++) {
      const a = (i / 24) * Math.PI * 2;
      ringPts.push([Math.cos(a) * 338, Math.sin(a) * 338]);
    }
    this.ring = buildRoad(this.heights, ringPts, 12, roadMat);
    scene.add(this.approach.mesh, this.spiral.mesh, this.ring.mesh);
    scene.add(buildApron(this.weather.fogU));

    step(0.45, '正在建造雷达站…');
    const mega = new Builder(64183);
    const stnGround = this.heights.heightAt(60, 660);
    buildMainStation(mega, [60, stnGround + 71, 660], 40, quality < 2 ? 0.5 : 1);
    step(0.55, '正在开挖发射井…');
    buildWell(mega, quality < 2 ? 0.5 : 1);
    buildRimStructures(mega, quality < 2 ? 0.4 : 1);
    step(0.65, '正在安装矿区机械…');
    buildTerraceWorks(mega, this.heights, quality < 2 ? 0.4 : 1);
    const campG = this.heights.heightAt(350, 1600);
    buildBaseCamp(mega, [350, campG, 1600]);
    this.siteMesh = mega.buildMesh(this.weather.fogU);
    this._nightU = mega.nightU;
    scene.add(this.siteMesh);

    step(0.75, '正在竖立井筒…');
    this.wellTube = buildWellTube(this.weather.fogU);
    scene.add(this.wellTube);
    this.wellMist = new WellMist(scene);

    // 斗轮挖掘机（吊臂动画，贴地）
    this.excavators = [];
    const ex1 = buildExcavator(this.weather.fogU, [10, this.heights.heightAt(10, -790) - 2, -790], 2.4, 1, quality < 2 ? 0.5 : 1);
    const ex2 = buildExcavator(this.weather.fogU, [46, this.heights.heightAt(46, -690) - 2, -690], 0.8, 0.9, quality < 2 ? 0.5 : 1);
    for (const ex of [ex1, ex2]) {
      scene.add(ex.base);
      for (const bm of ex.booms) { scene.add(bm); this.excavators.push(bm); }
    }

    step(0.85, '正在调度车流…');
    this.traffic = new Traffic(scene, this.weather.fogU, {
      approach: this.approach.curve, spiral: this.spiral.curve, ring: this.ring.curve,
    }, quality);

    // 作业灯场
    const lights = [...mega.lights];
    for (const ex of [ex1, ex2]) { /* 挖掘机灯光并入 */ }
    this.lightField = new LightField(lights, scene);
    this.lightField.setMap(glowSprite());
    this._exLights = [];
    step(0.95, '即将完成…');
    this.wallT = 0;
  }

  update(dt, cam, p = {}) {
    this.wallT += dt;
    const t = this.wallT;
    this.weather.update(dt, cam);
    // 挖掘机吊臂摆动（原作 f.model[29/30] 关键帧的实时版）
    for (let i = 0; i < this.excavators.length; i++) {
      const bm = this.excavators[i];
      bm.rotation.z = Math.sin(t * 0.28 + i * 1.7) * 0.22;
      bm.rotation.x = Math.sin(t * 0.17 + i * 2.3) * 0.06;
    }
    this.traffic.speedScale = p.trafficSpeed ?? 1;
    this.traffic.lightsOn = p.lightsOn ?? 1;
    this.traffic.update(dt, t);
    this.lightField.update(t, p.lightsOn ?? 1);
    this.wellMist.update(t, p.mist ?? 0.3);
    if (p.launchP !== undefined) this.traffic.setLaunch(p.launchP);
    // 夜晚暖窗（builder 材质 uniform，井内常亮）
    if (this.siteMesh && this.siteMesh.userData.timeU) {
      this.siteMesh.userData.timeU.value = t;
      const night = Math.max(0.85, this.weather.state.night ?? 0);
      if (this.siteMesh.userData.matRef) {
        // 通过 userData 直接写入 nightU
        if (this._nightU) this._nightU.value = night;
      }
    }
    // 太阳阴影范围跟随焦点
    const focus = p.focus || cam.position;
    const radius = p.shadowRadius || 520;
    this.weather.setShadowFrustum(focus, radius);
  }

  /* 天气状态直通 */
  setWeather(s) { Object.assign(this.weather.state, s); }
  get weatherState() { return this.weather.state; }
}
