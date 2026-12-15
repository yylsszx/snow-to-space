# 雪山到太空 · Snow to Space

用 C++ 和 Metal 在 Mac 上渲染一段约 71 秒的无声长镜头。摄影机从雪山里的车队起飞，越过开挖现场和云层，最后看见整颗地球。

这是《流浪地球 3》预告片长镜头的**非官方程序化重建实验**。场景、运镜和光照已经写进源码。运行时不读取电影画面、贴图或模型文件，也不需要联网、Blender、GPT 账号或 API 密钥。程序只渲染这段已建好的场景，没有自动分析任意视频的功能。

**[下载 v1.0.0 源码包](https://github.com/Warrickchenxin/snow-to-space/releases/download/v1.0.0/snow-to-space-v1.0.0.zip)** · [查看渲染主程序](src/main.mm) · [MIT 许可证](LICENSE)

## 在 Mac 上试跑

需要支持 Metal 的 Mac。开发和验证使用 Apple M3 Pro。这一版无法直接在 Windows 或 Linux 上运行。

1. 在终端运行 `xcode-select --install` 安装 Apple 命令行工具。已安装可跳过。
2. 安装带有 libx264 编码器的 FFmpeg，确保终端能运行 `ffmpeg` 和 `ffprobe`。如果已安装 Homebrew，可以运行 `brew install ffmpeg`。
3. 解压源码包。在终端输入 `cd `，保留末尾空格，把含有 `render.sh` 的文件夹拖进终端，回车。运行下方命令。

```sh
zsh render.sh preview
```

脚本会编译程序并渲染全部 **1,696 帧**。看到「已生成 1696 帧无声画面」后，运行 `open output` 就能找到 MP4。想提高画质，再运行 `zsh render.sh full`。

| 模式 | 分辨率 | 每帧采样 | 输出 |
| --- | --- | --- | --- |
| `preview` | 960 × 504 | 1 次 | 24 fps，70.67 秒，无声 H.264 |
| `full` | 2048 × 1076 | 16 次 | 24 fps，70.67 秒，无声 H.264 |

预览模式下，细线和快速运动的边缘可能会有锯齿。若出现 `Metal device unavailable`，请在能访问 Mac 图形设备的本机终端运行。脚本中途退出时，请忽略未完成的 MP4，修复问题后重新运行。

## 想动手改一处，从哪里开始？

| 想研究的内容 | 代码入口 |
| --- | --- |
| 摄影机运动和关键帧插值 | [camera.hpp](src/camera.hpp) |
| 球形站和挖掘设备的几何结构 | [station.hpp](src/station.hpp) · [mining.hpp](src/mining.hpp) |
| 山体与风雪 | [terrain.metal](src/terrain.metal) · [snow.metal](src/snow.metal) |
| 球面上 10,000 个发光点的分布和太空视角 | [lights.hpp](src/lights.hpp) · [space.metal](src/space.metal) |
| 编译、逐帧渲染和视频编码 | [render.sh](render.sh) · [main.mm](src/main.mm) |

修改后重新运行预览命令即可。程序从第 73 帧开始计算，直到第 1768 帧。两次预览对照时，请比较相同的时间点。

## 为什么和文章里的 2.06 MB 略有不同？

文章统计的是原工程扣除原声后的体积，共 2,062,119 字节。原来的导出脚本仍然需要音轨。公开版保留全部 **75 个核心文件**（2,035,682 字节），改用独立的无声导出脚本，省去字幕和旧版配套工具，并附上使用说明与许可证。

其中 12 份 `*_profile.metal` 文件共 949,939 字节，存放从参考镜头测量或推算的山体起伏、云团位置和半径等参数。其余源码负责把这些数据变成画面。渲染器逐帧输出像素，FFmpeg 负责编码。仓库不含预渲染帧。

## 许可

本项目的原创程序和文档采用 [MIT 许可证](LICENSE)。仓库不含电影原片、录屏、原声、对白字幕或成片。软件许可不授予电影本身或其他第三方内容的权利。本项目与电影出品方无关联。
