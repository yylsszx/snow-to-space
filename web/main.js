// main.js — 启动入口
import { App } from './src/app.js';

const bootStatus = document.getElementById('boot-status');
const bootFill = document.getElementById('boot-fill');
const bootTip = document.getElementById('boot-tip');
const tips = [
  '全部场景由程序实时生成，不读取任何模型或贴图文件',
  '配乐与音效由 WebAudio 即时合成',
  '观影途中按 F 可亲自驾驶关键镜头',
  '原作 snow-to-space 用 C++ 与 Metal 重建了 71 秒电影长镜头',
  '按 P 随时进入摄影模式，导出壁纸级截图',
];
bootTip.textContent = tips[(Math.random() * tips.length) | 0];

const app = new App();
window.__app = app; // 调试
app.boot((p, msg) => {
  bootStatus.textContent = msg;
  bootFill.style.width = (p * 100).toFixed(0) + '%';
}).catch(err => {
  bootStatus.textContent = '启动失败：' + err.message;
  console.error(err);
});
