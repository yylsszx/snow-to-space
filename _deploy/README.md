# 雪山到太空 · WebGL 交互应用（Cloudflare Pages 部署源码）

本目录是站点 `snow-to-space.pages.dev` 的部署源码。站点主体不再是静态介绍页，而是一个**在浏览器里交互重现长镜头**的 Web 应用。

## 目录内容

- `index.html`：WebGL 交互播放器（自包含，无外部依赖，可离线运行）。
  - 用一个连续的程序化片元着色器重现四个视觉阶段：雪山车队 → 开挖现场 → 极光大气 → 地球弧面 → 太空全景，对应源码 `camera.hpp` 中 `t=0…73.75s` 的关键帧时间轴。
  - 完整播放器：播放/暂停、时间轴拖动、0.5/1/2/4× 变速、章节跳转、键盘控制（空格 / ←→ / Home / End）。
  - **Canvas 2D 兼容降级**：设备不支持 WebGL 时自动切换到程序化 2D 动画，不会出现空白或报错页。
- `about.html`：项目介绍镜像（渲染规格、Mac 试跑步骤、代码地图、许可声明）。
- `deploy.sh`：一键部署脚本。

> 原 C++ + Metal 渲染器（`src/`）需要 macOS + Metal GPU，无法在浏览器/Linux 运行；本应用是同一镜头叙事的 WebGL 交互重现，不读取任何电影画面或贴图。

## 重新部署

```bash
export CLOUDFLARE_API_TOKEN='<your token>'
export CLOUDFLARE_ACCOUNT_ID='<your account id>'
bash _deploy/deploy.sh
```

脚本使用 Wrangler 将本目录作为站点根目录上传到 Cloudflare Pages 项目 `snow-to-space`（生产分支 `main`）。

## 技术说明

- 顶点/片元着色器为 GLSL ES 1.00，已通过 `glslangValidator` 离线语法校验。
- 着色器全部为程序化生成：噪声地形、落雪、极光褶皱、大气散射、球面万点灯光、晨昏线，无纹理资源。
- 渲染器可插拔：优先 WebGL（`webgl`/`experimental-webgl`），初始化失败时回退到 Canvas 2D（`<html data-gl>` 记录实际使用的渲染器，便于诊断）。
