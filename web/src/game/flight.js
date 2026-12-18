// flight.js — 自由飞行： arcade 飞行模型（地面山区 / 太空两域）、追踪相机、地形碰撞
import * as THREE from '../../vendor/three.module.js';
import { buildDroneGeometry } from '../world/station.js';
import { STATION_POS } from '../world/orbit.js';
import { clamp, saturate, lerp, smooth } from '../core/util.js';

const _v1 = new THREE.Vector3(), _v2 = new THREE.Vector3(), _v3 = new THREE.Vector3(), _v4 = new THREE.Vector3();

export class Flight {
  constructor(ctx) {
    this.ctx = ctx; // {app, site, space, engine, input, audio}
    this.active = false;
    this.mode = 'ground'; // ground | space
    this.pos = new THREE.Vector3();
    this.quat = new THREE.Quaternion();
    this.vel = new THREE.Vector3();
    this.throttle = 0.4;
    this.speed = 0;
    this.camMode = 0; // 0 追踪 1 座舱
    this._camPos = new THREE.Vector3();
    this._camLook = new THREE.Vector3();
    this._fwd = new THREE.Vector3();
    this._up = new THREE.Vector3();
    this._right = new THREE.Vector3();
    this._tmp = new THREE.Vector3();
    this._pitchV = 0; this._yawV = 0; this._rollV = 0;

    // 座驾网格（放大版货运无人机）
    const b = buildDroneGeometry(1.7);
    this.craft = b.buildMesh(null);
    this.craft.visible = false;
    this.craft.castShadow = true;
    ctx.site && ctx.site.scene && ctx.site.scene.add(this.craft);
  }

  begin(mode, fromPos, fromQuat) {
    this.active = true;
    this.mode = mode;
    this.vel.set(0, 0, 0);
    this.throttle = 0.35;
    if (fromPos) this.pos.copy(fromPos); else {
      if (mode === 'ground') this.pos.set(300, 240, 1500);
      else {
        // 太空：出生在环站外侧高轨，机头朝向地球（环站作前景，避免面向空域黑屏）
        const sHat = _v1.copy(STATION_POS).normalize(); // 站方向单位向量，|STATION_POS|≈11820
        this.pos.copy(sHat).multiplyScalar(20000);
        // 垂直侧移，让环站不遮挡地球正中
        _v2.set(-sHat.z, 0, sHat.x).normalize();
        this.pos.addScaledVector(_v2, 2500);
      }
    }
    if (fromQuat) this.quat.copy(fromQuat);
    else if (mode === 'space' && !fromPos) {
      // 机头指向地心
      const dir = _v3.copy(this.pos).multiplyScalar(-1).normalize();
      this.quat.setFromUnitVectors(_v4.set(0, 0, 1), dir);
    }
    else this.quat.identity();
    this.craft.visible = this.camMode === 0;
    // 挂到正确的场景
    const scene = this.ctx.app.getScene(mode);
    if (this.craft.parent !== scene) {
      this.craft.removeFromParent();
      scene.add(this.craft);
    }
    // 初始化追尾相机基准（避免切場第一帧跳切）
    this._fwd.set(0, 0, 1).applyQuaternion(this.quat);
    this._camPos.copy(this.pos).addScaledVector(this._fwd, -14);
    this._camPos.y += 5;
    this.ctx.audio && this.ctx.audio.chapter('fly');
    this._showHUD(true);
  }

  end() {
    this.active = false;
    this.craft.visible = false;
    this._onReturn = null;
    this._showHUD(false);
    this.ctx.audio && this.ctx.audio.setEngine(0, 0);
  }

  // 接管（观影中按 F）：从当前影片相机姿态无缝切入自由飞行
  // onReturn 由 app.endTakeover() 经 timeline._takeoverReturn() 负责回调
  beginTakeover(onReturn) {
    const app = this.ctx.app;
    const ch = app.timeline && app.timeline.chapter;
    const sceneName = (ch && ch.scene) || app.activeSceneName || 'ground';
    const mode = sceneName === 'space' ? 'space' : 'ground';
    this._onReturn = onReturn || null;
    // 继承影片相机位置与朝向，做到无跳切接管
    this.begin(mode, app.camera.position.clone(), app.camera.quaternion.clone());
    app.setMode('fly'); // 亮 HUD 并请求指针锁
  }

  _showHUD(on) {
    document.getElementById('game-ui').classList.toggle('hidden', !on);
    document.getElementById('touch').classList.toggle('hidden', !(on && this.ctx.input.isMobile));
  }

  maxSpeed() {
    if (this.mode === 'space') return 2600;
    const alt = Math.max(0, this.pos.y);
    return lerp(70, 420, saturate(alt / 9000));
  }

  update(dt, camera) {
    if (!this.active) return;
    const inp = this.ctx.input;
    const pad = inp.pad();
    // --- 输入 ---
    let pitchIn = 0, yawIn = 0, rollIn = 0, thrIn = 0, boost = false;
    if (pad) {
      pitchIn = -pad.axes[1] || 0;
      yawIn = -pad.axes[0] || 0;
      rollIn = (pad.buttons[4]?.pressed ? 1 : 0) - (pad.buttons[5]?.pressed ? 1 : 0);
      thrIn = (pad.buttons[7]?.value || 0) - (pad.buttons[6]?.value || 0);
      boost = pad.buttons[1]?.pressed;
    }
    if (inp.locked) {
      pitchIn += clamp(inp.mouse.dy * 0.0032, -1, 1);
      yawIn += clamp(inp.mouse.dx * 0.0028, -1, 1) * 0.7;
    }
    if (inp.touch.active) {
      pitchIn = -inp.touch.vy;
      yawIn = inp.touch.vx * 0.8;
      thrIn = inp.touch.throttle * 2 - 1;
    }
    if (inp.key('ArrowUp')) pitchIn -= 1;
    if (inp.key('ArrowDown')) pitchIn += 1;
    if (inp.key('ArrowLeft')) yawIn -= 1;
    if (inp.key('ArrowRight')) yawIn += 1;
    if (inp.key('KeyW')) thrIn += 1;
    if (inp.key('KeyS')) thrIn -= 1;
    if (inp.key('KeyA')) rollIn -= 1;
    if (inp.key('KeyD')) rollIn += 1;
    boost = boost || inp.key('ShiftLeft') || inp.key('ShiftRight') || inp.touch.boost;

    // 平滑角速度
    this._pitchV = lerp(this._pitchV, clamp(pitchIn, -1, 1) * 1.6, 1 - Math.exp(-8 * dt));
    this._yawV = lerp(this._yawV, clamp(yawIn, -1, 1) * 1.1, 1 - Math.exp(-8 * dt));
    this._rollV = lerp(this._rollV, clamp(rollIn, -1, 1) * 1.8, 1 - Math.exp(-8 * dt));

    // 姿态积分
    const qd = new THREE.Quaternion();
    qd.setFromEuler(new THREE.Euler(this._pitchV * dt, -this._yawV * dt, -this._rollV * dt, 'YXZ'));
    this.quat.multiply(qd).normalize();

    // 油门
    this.throttle = saturate(this.throttle + thrIn * dt * 0.8);
    const maxS = this.maxSpeed() * (boost ? 1.7 : 1);

    // 推力沿机头
    this._fwd.set(0, 0, 1).applyQuaternion(this.quat);
    const accel = 26 + this.throttle * 60 * (boost ? 2.2 : 1);
    this.vel.addScaledVector(this._fwd, accel * this.throttle * dt);
    // 阻力
    const drag = this.mode === 'space' ? 0.15 : 0.6;
    this.vel.multiplyScalar(Math.max(0, 1 - drag * dt));
    // 地面模式轻微重力补偿（悬浮）
    if (this.mode === 'ground') this.vel.y += 2.2 * dt;
    // 限速
    const sp = this.vel.length();
    if (sp > maxS) this.vel.multiplyScalar(maxS / sp);
    this.speed = this.vel.length();
    this.pos.addScaledVector(this.vel, dt);

    // --- 碰撞（地面域） ---
    if (this.mode === 'ground') {
      const h = this.ctx.site.heights.heightAt(this.pos.x, this.pos.z);
      const minY = h + 4;
      if (this.pos.y < minY) {
        this.pos.y = minY;
        if (this.vel.y < 0) this.vel.y *= -0.15;
      }
      // 场区结构简易包围盒（井筒）
      const r = Math.hypot(this.pos.x, this.pos.z);
      if (r < 310 && this.pos.y > -900 && this.pos.y < 6) {
        // 推出井壁（除非从井口正上方进入下井：允许 r<290 时下落穿越井口区域）
        if (this.pos.y > 2) {
          const push = (310 - r) / Math.max(r, 1);
          this.pos.x += this.pos.x * push; this.pos.z += this.pos.z * push;
        } else if (r < 292) {
          // 井内：贴壁反弹
          const a = Math.atan2(this.pos.z, this.pos.x);
          this.pos.x = Math.cos(a) * 292; this.pos.z = Math.sin(a) * 292;
        }
      }
      if (this.pos.y > 12500) { this.pos.y = 12500; if (this.vel.y > 0) this.vel.y = 0; }
    } else {
      // 太空域：不撞地球（保持在地表外）
      const r = this.pos.length();
      if (r < 8300) {
        this.pos.multiplyScalar(8300 / r);
        const n = this.pos.clone().normalize();
        const vn = this.vel.dot(n);
        if (vn < 0) this.vel.addScaledVector(n, -vn * 1.6);
      }
    }

    // --- 座驾与相机 ---
    this.craft.position.copy(this.pos);
    this.craft.quaternion.copy(this.quat);
    const targetFov = lerp(58, 74, saturate(this.speed / (this.maxSpeed() * 1.4)));
    if (this.camMode === 0) {
      this._up.set(0, 1, 0).applyQuaternion(this.quat);
      this._tmp.copy(this.pos).addScaledVector(this._fwd, -14).addScaledVector(this._up, 5);
      const k = 1 - Math.exp(-6.5 * dt);
      this._camPos.lerp(this._tmp, k);
      this._camLook.copy(this.pos).addScaledVector(this._fwd, 26);
      camera.position.copy(this._camPos);
      camera.up.copy(this._up).lerp(new THREE.Vector3(0, 1, 0), 0.35).normalize();
      camera.lookAt(this._camLook);
    } else {
      this._up.set(0, 1, 0).applyQuaternion(this.quat);
      camera.position.copy(this.pos).addScaledVector(this._fwd, 3.2).addScaledVector(this._up, 1.1);
      camera.up.copy(this._up);
      camera.lookAt(this._tmp.copy(this.pos).addScaledVector(this._fwd, 100));
    }
    if (Math.abs(camera.fov - targetFov) > 0.3) { camera.fov = lerp(camera.fov, targetFov, 0.1); camera.updateProjectionMatrix(); }

    // --- 音频/HUD ---
    this.ctx.audio && this.ctx.audio.setEngine(this.throttle, this.speed);
    // HUD
    const hud = this.ctx.ui.hud;
    if (hud) {
      const alt = this.mode === 'space' ? (this.pos.length() - 8000) : this.pos.y;
      hud.update(this.speed, Math.max(0, alt), this.throttle, this._heading());
    }
  }

  _heading() {
    this._fwd.set(0, 0, 1).applyQuaternion(this.quat);
    let a = Math.atan2(this._fwd.x, this._fwd.z) * 180 / Math.PI;
    return (a + 360) % 360;
  }
}
