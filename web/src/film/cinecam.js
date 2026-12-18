// cinecam.js — 电影摄影机：关键帧轨道 + 原作插值器 + 手持微动
// 轨道数据格式：[t, x, y, z]（eye）/ [t, x, y, z]（target）/ [t, v]（标量）
import * as THREE from '../../vendor/three.module.js';
import { sample4, sample1, smooth, lerp, clamp } from '../core/util.js';

export class CineCam {
  constructor(camera) {
    this.cam = camera;
    this.shot = null;
    this.t = 0;
    this._eye = new THREE.Vector3();
    this._look = new THREE.Vector3();
    this._up = new THREE.Vector3(0, 1, 0);
    this.handheld = 0.25; // 手持噪声强度
    this._seed = Math.random() * 100;
  }

  // 应用分镜：在局部时间 t（秒）求值
  evaluate(shot, t) {
    const eye = sample4(t, shot.eye);
    const look = sample4(t, shot.look);
    const fov = shot.fov ? sample1(t, shot.fov) : 42;
    const roll = shot.roll ? sample1(t, shot.roll) : 0;
    this._eye.set(eye[0], eye[1], eye[2]);
    this._look.set(look[0], look[1], look[2]);

    // 手持微动（低频噪声叠加）
    if (this.handheld > 0.001 && shot.handheld !== 0) {
      const h = (shot.handheld ?? 1) * this.handheld;
      const s = this._seed;
      const tt = t * 0.9;
      const nx = Math.sin(tt * 1.1 + s) * 0.6 + Math.sin(tt * 2.3 + s * 2.7) * 0.4;
      const ny = Math.sin(tt * 0.9 + s * 1.3) * 0.6 + Math.sin(tt * 2.7 + s) * 0.4;
      const nz = Math.sin(tt * 1.3 + s * 0.7) * 0.5;
      this._eye.x += nx * h; this._eye.y += ny * h * 0.6; this._eye.z += nz * h;
    }

    this.cam.position.copy(this._eye);
    this.cam.up.set(Math.sin(roll), Math.cos(roll), 0);
    this.cam.lookAt(this._look);
    if (this.cam.fov !== fov) {
      this.cam.fov = fov;
      this.cam.updateProjectionMatrix();
    }
    return { eye: this._eye, look: this._look };
  }
}
