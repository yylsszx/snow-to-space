// timeline.js — 影片时间线：章节推进 / 运镜求值 / 天气与后期关键帧 /
// 字幕 / 淡出淡入 / 白场 / 发射进度 / 互动接管
import * as THREE from '../../vendor/three.module.js';
import { CHAPTERS } from './shots.js';
import { sample1, sample4, smooth, saturate, lerp, clamp, fmtTime } from '../core/util.js';

const $ = (id) => document.getElementById(id);

export class Timeline {
  constructor(ctx) {
    this.ctx = ctx; // { site, space, engine, cinecam, ui, audio, game, app }
    this.playing = false;
    this.paused = false;
    this.chapterIdx = 0;
    this.t = 0;
    this.total = CHAPTERS.reduce((a, c) => a + c.dur, 0);
    this._lastSub = null;
    this._takeoverShown = false;
    this._fadeState = 0;
    this._finished = false;
  }

  get chapter() { return CHAPTERS[this.chapterIdx]; }

  start(idx = 0) {
    this.playing = true; this.paused = false;
    this.chapterIdx = idx; this.t = 0;
    this._finished = false;
    this._applyChapterStart();
  }
  stop() {
    this.playing = false;
    $('fade').classList.remove('on');
    $('takeover').classList.add('hidden');
    this._hideSub();
  }
  pause() { this.paused = true; }
  resume() { this.paused = false; }

  _hideSub() {
    const el = $('subtitle'), tag = $('radio-tag'), card = $('chapter-card');
    if (el) el.classList.remove('show');
    if (tag) tag.classList.remove('show');
    if (card) card.classList.remove('show');
    clearTimeout(this._cardTimer);
    this._lastSub = null;
  }

  _applyChapterStart() {
    const ch = this.chapter;
    this.t = 0;
    this._lastSub = null;
    this._takeoverShown = false;
    // 场景切换
    this.ctx.app.setScene(ch.scene);
    // 章节卡
    const card = $('chapter-card');
    $('ch-index').textContent = ch.idx;
    $('ch-title').textContent = ch.title;
    card.classList.add('show');
    clearTimeout(this._cardTimer);
    this._cardTimer = setTimeout(() => card.classList.remove('show'), 4200);
    // 淡入
    $('fade').classList.add('off');
    $('fade').classList.remove('on');
    this.ctx.audio && this.ctx.audio.chapter(ch.id);
  }

  skip() {
    if (this.chapterIdx < CHAPTERS.length - 1) {
      this.start(this.chapterIdx + 1);
    } else {
      this.finish();
    }
  }

  finish() {
    if (this._finished) return;
    this._finished = true;
    this.playing = false;
    this.ctx.app.onFilmComplete();
  }

  /* 每帧 */
  update(dt, camera) {
    if (!this.playing || this.paused) return;
    const ch = this.chapter;
    this.t += dt;
    if (this.t >= ch.dur) {
      if (this.chapterIdx < CHAPTERS.length - 1) {
        // 章间淡出 → 下一章
        $('fade').classList.add('on');
        this._nextTimer = setTimeout(() => {
          this.chapterIdx++;
          this._applyChapterStart();
        }, 1050);
        this.t = ch.dur;
        this.playing = false;
        setTimeout(() => { this.playing = true; }, 1100);
        return;
      } else {
        this.finish();
        return;
      }
    }
    const t = this.t;

    /* --- 运镜 --- */
    const cine = this.ctx.cinecam;
    if (ch.scene === 'ground') {
      cine.evaluate(ch, t, camera);
    } else if (ch.spaceCam) {
      cine.evaluate({ eye: ch.spaceCam.eye, look: ch.spaceCam.look, fov: ch.spaceCam.fov, handheld: ch.handheld ?? 0.3 }, t, camera);
    }

    /* --- 天气与后期 --- */
    const P = this.ctx.engine.post;
    const post = ch.post || {};
    if (post.exposure !== undefined) {
      P.exposure = Array.isArray(post.exposure) ? sample1(t, post.exposure) : post.exposure;
    }
    if (post.tint !== undefined) {
      let tint;
      if (Array.isArray(post.tint) && Array.isArray(post.tint[0])) {
        // 关键帧轨道 [[t, r, g, b], ...]
        const v = sample4(t, post.tint.map(k => [k[0], k[1], k[2] ?? 1, k[3] ?? 1, 0]));
        tint = [v[0], v[1], v[2]];
      } else {
        tint = post.tint; // 静态 [r, g, b]
      }
      P.tint.set(tint[0], tint[1], tint[2]);
    }
    P.grainAmp = post.grainAmp ?? 1.0;
    P.spaceMix = ch.scene === 'space' ? 1 : 0;

    if (ch.scene === 'ground') {
      const w = ch.weather || {};
      const s = this.ctx.site.weatherState;
      const apply = (key, dflt) => {
        if (w[key]) s[key] = sample1(t, w[key]);
        else if (dflt !== undefined) s[key] = dflt;
      };
      apply('snowAmt', 0.05); apply('storm', 0.1); apply('night', 0.12);
      apply('sunI', 0.85); apply('stars', 0); apply('auroraI', 0); apply('cloudMix', 1);
      this.ctx.site.weather.fogU.uFogDensity.value = w.fogDensity ? sample1(t, w.fogDensity) : 0.0002;
      // 白场（穿云）
      if (ch.whiteout && camera) {
        const [y0, y1] = ch.whiteout;
        const amt = smooth(y0 - 250, y0 + 150, camera.position.y) * (1 - smooth(y1 - 120, y1 + 260, camera.position.y));
        $('whiteout').style.opacity = (amt * 0.92).toFixed(3);
      } else if (this._hadWhiteout) {
        $('whiteout').style.opacity = '0';
      }
      if (ch.whiteout) this._hadWhiteout = true;
      // 发射
      if (ch.launch) {
        let p = smooth(ch.launch.start, ch.launch.end, t);
        if (t > ch.launch.end) p += (t - ch.launch.end) * 0.16; // 出井后继续爬升
        this.ctx.site.traffic.setLaunch(p >= 0.001 ? p : -1);
      } else if (ch.launchFollow) {
        this.ctx.site.traffic.setLaunch(2.0 + t * 0.045); // 第五章接力跟拍货舱
      } else if (this.chapterIdx >= 4) {
        this.ctx.site.traffic.setLaunch(-1);
      }
    } else {
      // 太空
      const sp = this.ctx.space;
      if (ch.sunDir && sp) {
        sp.sunDir.set(...ch.sunDir).normalize();
      }
      $('whiteout').style.opacity = '0';
    }

    /* --- 字幕 --- */
    let sub = null;
    for (const line of ch.subs || []) {
      if (t >= line[0] && t < line[0] + 5.0) { sub = line; break; }
    }
    if (sub !== this._lastSub) {
      this._lastSub = sub;
      const el = $('subtitle');
      const tag = $('radio-tag');
      if (sub) {
        if (sub[1] === 'TITLE') {
          el.innerHTML = `<span class="film-line-title">${sub[2]}</span>`;
          tag.classList.remove('show');
        } else if (sub[1]) {
          el.innerHTML = `<span class="speaker">${sub[1]}</span>${sub[2]}`;
          tag.classList.add('show');
        } else {
          el.textContent = sub[2];
          tag.classList.remove('show');
        }
        el.classList.add('show');
      } else {
        el.classList.remove('show');
        tag.classList.remove('show');
      }
    }

    /* --- 互动接管 --- */
    const tk = ch.takeover;
    if (tk && !this._takeoverShown) {
      if (t >= tk.at) {
        this._takeoverShown = true;
        this.ctx.app.offerTakeover(tk.desc, () => {
          // F 按下 → 进入飞行
          this.pause();
          this.ctx.game.beginTakeover(this._takeoverReturn.bind(this));
        }, () => { /* 超时自动继续 */ });
      }
    }

    /* --- 进度 --- */
    const before = CHAPTERS.slice(0, this.chapterIdx).reduce((a, c) => a + c.dur, 0);
    const prog = (before + t) / this.total;
    $('fp-fill').style.width = (prog * 100).toFixed(2) + '%';
    $('fp-label').textContent = fmtTime(before + t);
    this.ctx.audio && this.ctx.audio.tick(t, ch);
  }

  _takeoverReturn() {
    // 从接管飞行返回影片
    this.resume();
    $('takeover').classList.add('hidden');
    this.ctx.app.setScene(this.chapter.scene);
    this.ctx.app.setMode('film');
  }
}
