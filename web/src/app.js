// app.js — 应用状态机：boot → menu → film / fly / mission / photo
// 场景切换 / 互动接管 / 设置持久化 / 上下文丢失恢复 / 全局错误兜底
import * as THREE from '../../vendor/three.module.js';
import { Engine } from './core/engine.js';
import { Quality } from './core/quality.js';
import { Input } from './core/input.js';
import { Site } from './world/site.js';
import { Space } from './world/space.js';
import { CineCam } from './film/cinecam.js';
import { Timeline } from './film/timeline.js';
import { CHAPTERS } from './film/shots.js';
import { Flight } from './game/flight.js';
import { Missions } from './game/missions.js';
import { PhotoMode } from './game/photo.js';
import { AudioSys } from './audio/audio.js';
import { UI } from './ui/ui.js';

const $ = (id) => document.getElementById(id);

export class App {
  constructor() {
    this.mode = 'boot'; // boot menu film fly mission photo
    this.takeoverActive = false;
    this.settings = {
      quality: localStorage.getItem('sts_quality') || 'auto',
      music: parseFloat(localStorage.getItem('sts_music') ?? '0.7'),
      sfx: parseFloat(localStorage.getItem('sts_sfx') ?? '0.8'),
      subs: localStorage.getItem('sts_subs') !== '0',
    };
    this.unlockedChapter = parseInt(localStorage.getItem('sts_chapter') || '0');
  }

  isChapterUnlocked(i) { return i <= this.unlockedChapter; }

  async boot(onProgress) {
    const canvas = $('gl');
    this.engine = new Engine(canvas);
    this.camera = new THREE.PerspectiveCamera(50, innerWidth / innerHeight, 0.5, 60000);
    this.quality = new Quality(this.engine);
    this.quality.setMode(this.settings.quality);
    this.quality.onTier((tier, t) => {
      this.engine.renderer.shadowMap.enabled = t.shadow > 0;
      if (this.site) {
        this.site.weather.sun.shadow.mapSize.setScalar(t.shadow || 512);
      }
    });

    this.groundScene = new THREE.Scene();
    onProgress(0.08, '正在生成山脉…');
    await frame();
    this.site = new Site(this.groundScene, 3, (p, m) => onProgress(0.08 + p * 0.72, m));
    onProgress(0.85, '正在校准镜头…');
    await frame();

    this.spaceScene = null; // 惰性构建
    this.activeScene = this.groundScene;
    this.activeSceneName = 'ground';

    this.input = new Input(canvas);
    this.cinecam = new CineCam(this.camera);
    this.audio = new AudioSys();
    this.ctx = { app: this, site: this.site, space: null, engine: this.engine, input: this.input, audio: this.audio, cinecam: this.cinecam, ui: null, game: null };
    this.timeline = new Timeline(this.ctx);
    this.flight = new Flight(this.ctx);
    this.missions = new Missions(this.ctx);
    this.photo = new PhotoMode(this.ctx);
    this.ctx.missions = this.missions;
    this.ctx.flight = this.flight;
    this.ctx.ui = new UI(this.ctx);
    this.ctx.game = this.flight;
    this.ctx.space = null;

    this._wireUI();
    this._wireEvents();
    this._applySettings();

    const resize = () => {
      const w = innerWidth, h = innerHeight;
      this.camera.aspect = w / h;
      this.camera.updateProjectionMatrix();
      this.engine.setSize(w, h, this.quality.tier.scale);
    };
    addEventListener('resize', resize);
    resize();

    onProgress(1, '完成');
    // 菜单背景：场址黄昏环拍
    this.mode = 'menu';
    this._menuT = 0;
    $('menu').classList.remove('hidden');
    $('boot').classList.add('hidden');
    this.audio.setVolumes(this.settings.music, this.settings.sfx);
    this._last = performance.now();
    this._loop = this._loop.bind(this);
    requestAnimationFrame(this._loop);
  }

  /* ---------- 场景 ---------- */
  getScene(name) {
    if (name === 'space' && !this.spaceScene) {
      this.spaceScene = new THREE.Scene();
      this.space = new Space(this.spaceScene, null);
      this.ctx.space = this.space;
    }
    return name === 'space' ? this.spaceScene : this.groundScene;
  }
  setScene(name) {
    if (name === 'space' && !this.spaceScene) this.getScene('space');
    this.activeSceneName = name;
    this.activeScene = name === 'space' ? this.spaceScene : this.groundScene;
    if (name === 'space') {
      this.camera.near = 2; this.camera.far = 220000;
    } else {
      this.camera.near = 0.5; this.camera.far = 60000;
    }
    this.camera.updateProjectionMatrix();
  }

  /* ---------- 模式 ---------- */
  setMode(mode) {
    this.mode = mode;
    const filmUI = $('film-ui'), gameUI = $('game-ui'), menu = $('menu');
    const letter = $('letterbox');
    menu.classList.add('hidden');
    filmUI.classList.add('hidden');
    gameUI.classList.add('hidden');
    $('touch').classList.add('hidden');
    const hdom = $('hud-domain');
    if (hdom) hdom.classList.toggle('hidden', mode !== 'fly');
    if (mode === 'film') {
      filmUI.classList.remove('hidden');
      letter.classList.add('on');
      this.input.unlock();
    } else if (mode === 'fly' || mode === 'mission') {
      gameUI.classList.remove('hidden');
      letter.classList.remove('on');
      if (!this.input.isMobile) this.input.lock();
      $('touch').classList.remove('hidden');
    } else if (mode === 'photo') {
      letter.classList.add('on');
      this.input.unlock();
    } else if (mode === 'menu') {
      letter.classList.remove('on');
      this.input.unlock();
      menu.classList.remove('hidden');
      menu.classList.remove('transparent');
    }
  }

  startFilm(chapterIdx = 0) {
    this.audio.init(); this.audio.resume();
    this.flight.end();
    this.missions.end();
    this.setMode('film');
    this.timeline.start(chapterIdx);
    $('film-progress').classList.add('show');
    // 章节刻度
    const ticks = $('fp-ticks');
    ticks.innerHTML = '';
    let acc = 0;
    CHAPTERS.forEach(() => {
      const d = document.createElement('div');
      d.className = 'fp-tick';
      d.style.left = (acc / this.timeline.total * 100) + '%';
      ticks.appendChild(d);
      acc += 0; // placeholder
    });
    // 正确刻度
    ticks.innerHTML = '';
    acc = 0;
    for (const ch of CHAPTERS) {
      acc += ch.dur;
      const d = document.createElement('div');
      d.className = 'fp-tick';
      d.style.left = (acc / this.timeline.total * 100) + '%';
      ticks.appendChild(d);
    }
  }

  onFilmComplete() {
    // 解锁
    this.unlockedChapter = CHAPTERS.length - 1;
    localStorage.setItem('sts_chapter', String(this.unlockedChapter));
    this.ctx.ui.refreshChapters();
    this.timeline.stop();
    $('fade').classList.remove('on');
    this.toMenu();
    this.ctx.ui.toast('观影完成 · 自由飞行与全部任务已解锁');
  }

  startFly(sceneName) {
    this.audio.init(); this.audio.resume();
    this.setMode('fly');
    this.setScene(sceneName || 'ground');
    this.flight.begin(sceneName === 'space' ? 'space' : 'ground');
    this.ctx.ui.hud.setObjective('自由飞行', this.input.isMobile ? '摇杆转向 · 右侧推力 · 右上角切换地面/太空' : 'W/S 推进 · 鼠标转向 · Shift 加速 · C 视角 · Tab 切换地面/太空');
    this.ctx.ui.hud.clearGate();
  }

  // 自由飞行中切换域（Tab / HUD 按钮）：地面山区 ↔ 太空
  switchFlightDomain() {
    if (this.mode !== 'fly') return;
    this.startFly(this.activeSceneName === 'ground' ? 'space' : 'ground');
    this.audio.sfx('ui');
  }

  startMission(m) {
    this.audio.init(); this.audio.resume();
    this.setMode('mission');
    this.missions.begin(m);
  }

  enterPhoto() {
    const pivot = this.mode === 'film' ? this._lastLook?.clone() : this.flight.pos.clone();
    this._photoFrom = this.mode;
    this.photo.enter(this.camera, pivot);
    this.setMode('photo');
  }
  exitPhoto() {
    this.photo.exit(this.camera);
    if (this._photoFrom === 'film') { this.setMode('film'); }
    else if (this._photoFrom === 'fly' || this._photoFrom === 'mission') { this.setMode(this._photoFrom); }
    else this.toMenu();
  }

  toMenu() {
    this.timeline.stop();
    this.flight.end();
    this.missions.end();
    this.takeoverActive = false;
    $('takeover').classList.add('hidden');
    $('results').classList.add('hidden');
    $('pause').classList.add('hidden');
    $('settings').classList.add('hidden');
    $('chapters').classList.add('hidden');
    $('missions').classList.add('hidden');
    $('about').classList.add('hidden');
    $('whiteout').style.opacity = '0';
    this.setMode('menu');
    this.setScene('ground');
    this.engine.post.fadeAmt = 0;
    this.audio.chapter('prologue');
  }

  /* ---------- 互动接管 ---------- */
  offerTakeover(desc, onAccept, onTimeout) {
    const tk = $('takeover');
    const key = this.input.isMobile ? '点按此处亲自驾驶' : '按 <b>F</b> 亲自驾驶';
    $('tk-desc').innerHTML = `${key} · 5 秒后自动继续<br><span style="opacity:.7">${desc}</span>`;
    tk.classList.remove('hidden');
    this._takeoverAccept = onAccept;
    let left = 5;
    $('tk-count').textContent = left;
    this._tkTimer = setInterval(() => {
      left--;
      $('tk-count').textContent = Math.max(0, left);
      if (left <= 0) {
        clearInterval(this._tkTimer);
        tk.classList.add('hidden');
        this._takeoverAccept = null;
        onTimeout && onTimeout();
      }
    }, 1000);
  }
  beginTakeoverFromFilm() {
    if (!this._takeoverAccept) return;
    clearInterval(this._tkTimer);
    $('takeover').classList.add('hidden');
    this.takeoverActive = true;
    this._accept = this._takeoverAccept;
    this._takeoverAccept = null;
    this._accept();
  }
  endTakeover() {
    this.takeoverActive = false;
    this.flight.end();
    this.setMode('film');
    this.setScene(this.timeline.chapter.scene);
    this.timeline._takeoverReturn();
  }

  /* ---------- UI 事件 ---------- */
  _wireUI() {
    const click = (id, fn) => $(id).addEventListener('click', () => { this.audio.init(); this.audio.resume(); this.audio.sfx('ui'); fn(); });
    click('btn-film', () => this.startFilm(0));
    click('btn-fly', () => this.startFly('ground'));
    click('btn-missions', () => { $('missions').classList.remove('hidden'); this.ctx.ui.refreshMissions(); });
    click('ms-close', () => $('missions').classList.add('hidden'));
    click('btn-photo', () => {
      // 摄影模式：从菜单进入需要先有场景 → 场址黄昏视角
      this.setScene('ground');
      this.camera.position.set(620, 380, 1750);
      this.camera.lookAt(0, 60, 200);
      this.enterPhotoFromMenu();
    });
    click('btn-chapters', () => { $('chapters').classList.remove('hidden'); this.ctx.ui.refreshChapters(); });
    click('ch-close', () => $('chapters').classList.add('hidden'));
    click('btn-settings', () => this.openSettings('menu'));
    click('set-close', () => { $('settings').classList.add('hidden'); });
    click('btn-about', () => $('about').classList.remove('hidden'));
    click('about-close', () => $('about').classList.add('hidden'));
    click('p-resume', () => this.resumeFilm());
    click('p-skip', () => { $('pause').classList.add('hidden'); this.timeline.paused = false; this.timeline.skip(); });
    click('p-settings', () => this.openSettings('pause'));
    click('p-exit', () => this.toMenu());
    click('err-recover', () => this.recoverFromError());
    // 接管提示可点按（触屏设备无 F 键）
    $('takeover').addEventListener('click', () => { if (this._takeoverAccept) { this.audio.sfx('ui'); this.beginTakeoverFromFilm(); } });
    // 自由飞行切域按钮（触屏 / 鼠标）
    $('hud-domain').addEventListener('click', () => this.switchFlightDomain());
  }
  enterPhotoFromMenu() {
    this._photoFrom = 'menu';
    this.setMode('menu');
    $('menu').classList.add('transparent');
    this.photo.enter(this.camera, new THREE.Vector3(0, 60, 200));
    this.mode = 'photo';
  }
  openSettings(from) {
    this._settingsFrom = from;
    $('settings').classList.remove('hidden');
    if (from === 'pause') $('pause').classList.add('hidden');
  }
  resumeFilm() {
    $('pause').classList.add('hidden');
    $('settings').classList.add('hidden');
    this.timeline.paused = false;
    this.mode = 'film';
  }

  _applySettings() {
    // 音量
    $('set-music').value = this.settings.music * 100;
    $('set-sfx').value = this.settings.sfx * 100;
    this.audio.setVolumes(this.settings.music, this.settings.sfx);
    // 画质
    const q = $('set-quality');
    q.querySelectorAll('button').forEach(b => b.classList.toggle('on', b.dataset.q === this.settings.quality));
    q.onclick = (e) => {
      const b = e.target.closest('button'); if (!b) return;
      this.settings.quality = b.dataset.q;
      localStorage.setItem('sts_quality', b.dataset.q);
      this.quality.setMode(b.dataset.q);
      q.querySelectorAll('button').forEach(x => x.classList.toggle('on', x === b));
      this.audio.sfx('ui');
    };
    $('set-music').oninput = (e) => {
      this.settings.music = e.target.value / 100;
      localStorage.setItem('sts_music', this.settings.music);
      this.audio.setVolumes(this.settings.music, this.settings.sfx);
    };
    $('set-sfx').oninput = (e) => {
      this.settings.sfx = e.target.value / 100;
      localStorage.setItem('sts_sfx', this.settings.sfx);
      this.audio.setVolumes(this.settings.music, this.settings.sfx);
    };
    const subs = $('set-subs');
    subs.querySelectorAll('button').forEach(b => b.classList.toggle('on', (b.dataset.s === '1') === this.settings.subs));
    subs.onclick = (e) => {
      const b = e.target.closest('button'); if (!b) return;
      this.settings.subs = b.dataset.s === '1';
      localStorage.setItem('sts_subs', this.settings.subs ? '1' : '0');
      subs.querySelectorAll('button').forEach(x => x.classList.toggle('on', x === b));
      $('subtitle').style.display = this.settings.subs ? '' : 'none';
      this.audio.sfx('ui');
    };
  }

  _wireEvents() {
    // 上下文丢失
    this.engine.onContextLost = () => this.showError('图形上下文中断（GPU 驱动或资源不足）。点击恢复。');
    this.engine.onContextRestored = () => this.hideError();
    // 全局错误（忽略指针锁定等环境性拒绝）
    const isBenign = (msg) => /pointer|gesture|lock|fullscreen|autoplay|AudioContext/i.test(msg || '');
    addEventListener('error', (e) => {
      if (this.mode !== 'boot' && !isBenign(e.message)) this.showError('发生错误：' + (e.message || '未知'));
    });
    addEventListener('unhandledrejection', (e) => {
      const msg = e.reason?.message || String(e.reason || '');
      if (this.mode !== 'boot' && !isBenign(msg)) this.showError('发生错误：' + msg);
    });
    document.addEventListener('visibilitychange', () => {
      if (document.hidden && this.mode === 'film') { this.timeline.paused = true; this.openPause(); }
    });
    // 滚轮（摄影）
    addEventListener('wheel', (e) => { if (this.mode === 'photo') this.photo.wheel(e.deltaY); }, { passive: true });
  }
  showError(msg) {
    $('err-text').textContent = msg;
    $('err').classList.remove('hidden');
  }
  hideError() { $('err').classList.add('hidden'); }
  recoverFromError() {
    this.hideError();
    try { this.toMenu(); } catch (e) { location.reload(); }
  }
  openPause() {
    if (this.mode !== 'film') return;
    $('pause').classList.remove('hidden');
    this.timeline.paused = true;
  }

  /* ---------- 主循环 ---------- */
  _loop() {
    requestAnimationFrame(this._loop);
    const now = performance.now();
    let dt = Math.min(0.05, (now - this._last) / 1000);
    this._last = now;
    if (document.hidden) return;
    const cam = this.camera;

    try {
      // 画质探针
      this.quality.update(dt, this.engine.fps);
      $('set-fps') && ($('set-fps').textContent = `当前画质 ${this.quality.tier.name} · ${Math.round(this.engine.fps)} FPS`);

      // 输入快捷键
      const inp = this.input;
      if (this.mode === 'film') {
        if (inp.hit('Space')) {
          if ($('pause').classList.contains('hidden')) this.openPause();
          else this.resumeFilm();
        }
        if (inp.hit('Enter')) this.timeline.skip();
        if (inp.hit('Escape') && $('settings').classList.contains('hidden')) {
          if (!$('pause').classList.contains('hidden')) this.resumeFilm();
          else this.openPause();
        }
        if (inp.hit('KeyF')) this.beginTakeoverFromFilm();
        if (inp.hit('KeyP')) this.enterPhoto();
        this.timeline.update(dt, cam);
        this._lastLook = this.cinecam._look?.clone();
        // 风声（章节风雪强度）
        const w = this.timeline.chapter.weather || {};
        const snow = w.snowAmt ? this.timeline.t : 0;
        this.audio.setWind(this._windAmount || 0.3);
      } else if (this.mode === 'fly' || this.mode === 'mission') {
        if (inp.hit('Escape')) {
          if (this.takeoverActive) this.endTakeover();
          else this.toMenu();
        }
        if (inp.hit('KeyF') && this.takeoverActive) this.endTakeover();
        if (inp.hit('Tab') && this.mode === 'fly' && !this.takeoverActive) this.switchFlightDomain();
        if (inp.hit('KeyC')) { this.flight.camMode = 1 - this.flight.camMode; this.flight.craft.visible = this.flight.camMode === 0; }
        if (inp.hit('KeyP')) this.enterPhoto();
        if (this.takeoverActive) {
          this.ctx.ui.hud.setObjective('已接管驾驶', 'Esc / F 返回影片 · 自由探索这一幕');
          this.ctx.ui.hud.clearGate();
        }
        this.flight.update(dt, cam);
        if (this.mode === 'mission') this.missions.update(dt, cam);
        this.audio.setWind(this.activeSceneName === 'ground' ? 0.35 + Math.min(0.5, this.flight.pos.y / 16000) : 0.08);
      } else if (this.mode === 'photo') {
        if (inp.hit('Escape')) this.exitPhoto();
        if (inp.hit('Enter')) this.photo.capture();
        this.photo.update(dt, cam);
        // 保持场景时间流动（微速）
        if (this.activeSceneName === 'ground') this.site.update(dt * 0.15, cam, { focus: { x: 0, y: 60, z: 200 }, shadowRadius: 1200 });
        else if (this.space) this.space.update(dt * 0.15, cam);
      } else if (this.mode === 'menu') {
        // 菜单背景环拍
        this._menuT += dt * 0.02;
        const a = this._menuT;
        cam.position.set(Math.cos(a) * 1450, 420 + Math.sin(a * 0.7) * 120, Math.sin(a) * 1450);
        cam.fov = 44; cam.updateProjectionMatrix();
        cam.lookAt(0, 40, 0);
        this.audio.setWind(0.22);
      }

      // 场景更新
      if (this.mode !== 'photo') {
        if (this.activeSceneName === 'ground') {
          const p = this.mode === 'film' ? this._siteParams() : { focus: cam.position, shadowRadius: 700, trafficSpeed: this.mode === 'menu' ? 0.6 : 1, lightsOn: 1 };
          this.site.update(dt, cam, p);
        } else if (this.space) {
          this.space.update(dt, cam);
        }
      }
      this.input.endFrame();
      this.engine.render(this.activeScene, cam, dt);
    } catch (err) {
      console.error(err);
      this.showError('渲染异常：' + err.message);
    }
  }
  _siteParams() {
    const ch = this.timeline.chapter;
    return {
      focus: ch.focus || { x: 0, y: 60, z: 200 },
      shadowRadius: ch.shadowRadius || 900,
      trafficSpeed: ch.traffic ?? 1,
      lightsOn: ch.lightsOn ?? 1,
      mist: ch.mist ?? 0.3,
      launchP: undefined, // 由 timeline 直接驱动
    };
  }
}

function frame() { return new Promise(r => requestAnimationFrame(r)); }
