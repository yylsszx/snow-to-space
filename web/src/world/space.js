// space.js — 太空场景总装：地球 / 环站 / 星空 / 光照
import * as THREE from '../../vendor/three.module.js';
import { buildEarth, buildSpaceSky } from './earth.js';
import { buildStation, buildStationLights, buildStationProps, STATION_POS } from './orbit.js';

export class Space {
  constructor(scene, onProgress) {
    this.scene = scene;
    const step = (p, m) => onProgress && onProgress(p, m);

    step(0.2, '正在铺展星空…');
    const sky = buildSpaceSky(scene);
    this.stars = sky.stars; this.starU = sky.starU; this.sun = sky.sun; this.sunU = sky.sunU;

    step(0.45, '正在绘制地球…');
    const e = buildEarth(scene);
    this.earth = e.group; this.earthU = e.earthU; this.cloudU = e.cloudU;
    scene.add(this.earth);

    step(0.7, '正在搭建轨道环站…');
    const st = buildStation();
    this.station = st.mesh;
    scene.add(this.station);
    this.stationLights = buildStationLights(scene);
    this.props = buildStationProps(scene);

    step(0.9, '太空场景就绪');
    // 光照
    this.sunLight = new THREE.DirectionalLight(0xfff4e6, 3.2);
    this.sunLight.position.set(60, 12, 30);
    scene.add(this.sunLight);
    this.amb = new THREE.AmbientLight(0x223344, 0.35);
    scene.add(this.amb);
    this.hemi = new THREE.HemisphereLight(0x3a5a8a, 0x0a0c10, 0.25); // 地照
    scene.add(this.hemi);

    this.t = 0;
    this.sunDir = new THREE.Vector3(0.8, 0.25, 0.45).normalize();
    this._droneT = [];
    const r = { a: 0 };
    for (let i = 0; i < this.props.drones.count; i++) {
      this._droneT.push({ a: Math.random() * Math.PI * 2, rr: RING_INNER() * (0.9 + Math.random() * 0.25), h: (Math.random() - 0.5) * 900, spd: (0.05 + Math.random() * 0.1) * (Math.random() < 0.5 ? 1 : -1) });
    }
  }
  update(dt, cam) {
    this.t += dt;
    const t = this.t;
    this.earthU.uTime.value = t;
    this.cloudU.uTime.value = t;
    this.earthU.uSunDir.value.copy(this.sunDir);
    this.cloudU.uSunDir.value = this.sunDir;
    this.starU.uTime.value = t;
    this.sunLight.position.copy(this.sunDir).multiplyScalar(50000);
    this.sunLight.target.position.set(0, 0, 0);
    this.sunLight.target.updateMatrixWorld();
    // 太阳 sprite 尺寸按距离
    const sunDist = cam.position.distanceTo(this.sun.position);
    const s = sunDist * 0.16;
    this.sun.scale.set(s, s, 1);
    this.sun.material.opacity = 1;
    // 环站缓慢自转
    this.station.rotation.y = t * 0.004;
    this.stationLights.points.rotation.y = t * 0.004;
    this.props.pods.rotation.y = t * 0.004;
    // 施工无人机
    const m = new THREE.Matrix4(), q = new THREE.Quaternion(), up = new THREE.Vector3(0, 1, 0);
    const P = STATION_POS;
    for (let i = 0; i < this.props.drones.count; i++) {
      const d = this._droneT[i];
      const a = d.a + t * d.spd;
      const p = new THREE.Vector3(P.x + Math.cos(a) * d.rr, P.y + d.h + Math.sin(t * 0.4 + i) * 30, P.z + Math.sin(a) * d.rr);
      q.setFromAxisAngle(up, -a);
      m.compose(p, q, new THREE.Vector3(1, 1, 1));
      this.props.drones.setMatrixAt(i, m);
    }
    this.props.drones.instanceMatrix.needsUpdate = true;
    this.stationLights.uni.uTime.value = t;
  }
}
function RING_INNER() { return 1500; }
