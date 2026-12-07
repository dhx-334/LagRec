# LagRec

> 一键延时录制工具 · One-click time-lapse recorder for Windows

LagRec 把「启动抓屏 → 静默录制 → 自动合成视频 → 清理原图」串成一条流水线：**双击开始，再双击结束，视频自动出现在文件夹里。**

它不是一个从零编写的录屏软件，而是对经典开源工具 [Chronolapse](https://www.chronolapse.com/) 的自动化封装——用一份配置预设 + 一个批处理脚本，把原本需要点 6 个页面的流程压缩成两次双击，并换上更现代、更高效的 ffmpeg 编码链路。

---

## 特性

| 特性 | 说明 |
|---|---|
| **一键启停** | 双击 `record.bat` 开始录制，再双击结束并出片，无需记两个脚本 |
| **双屏拼接** | 自动把两块显示器拼成一张宽图，完整记录工作台面 |
| **静默录制** | 后台定时抓屏，不弹窗、不出声、几乎不占 CPU（实测 < 1%） |
| **自动出片** | 调用 ffmpeg 编码 H.264 MP4，比 Chronolapse 内置的 2008 版 MEncoder 快 40 倍 |
| **自动清理** | 视频生成后删除原图，只保留成品，不占存储 |
| **轻量化输出** | 2240×720 / CRF 30，1 小时录制约产出 2.5 分钟、25 MB 视频 |
| **参数可调** | 抓屏间隔、播放帧率、分辨率、画质全部可改 |

---

## 效果

一段 1 小时的工作录制，会被压缩成约 **2.5 分钟、25 MB** 的 24 倍速视频，画面保持 24 fps 流畅播放（不是幻灯片式的逐帧翻页）。

---

## 环境要求

| 项目 | 要求 |
|---|---|
| 操作系统 | Windows 10 / 11 |
| **ffmpeg** | **必须安装并加入 PATH**（[下载地址](https://ffmpeg.org/download.html)） |
| Chronolapse | 已内置在 `app/` 目录，无需单独下载 |
| 显示器 | 1~2 块（双屏自动拼接） |

> ⚠️ ffmpeg 是本项目的硬依赖。安装后请新开一个命令行窗口执行 `ffmpeg -version` 确认可用，否则 `record.bat` 会提示找不到。

---

## 快速开始

```bash
git clone https://github.com/dhx-334/LagRec.git
cd LagRec
```

1. 安装 ffmpeg，加入系统 PATH
2. 双击 `record.bat`
3. 看到 `START RECORDING` 后最小化窗口，正常工作
4. 结束时**再双击一次** `record.bat`
5. 脚本会自动停止、编码、删除原图，并弹出 `app\videos` 文件夹选中成品

### 运行流程

```
双击 record.bat
      ↓
检测 chronolapse 进程
      ├─ 不存在 → 清理残留图 → 启动抓屏（-a 参数）
      └─ 已存在 → 结束进程 → 图片排序编号 → ffmpeg 编码 → 删除原图 → 打开目录
```

---

## 配置

### 1. 抓屏间隔

编辑 `app/chronolapse.config` 中的 `frequency`（单位：秒），或在 Chronolapse 界面的 **Capture** 页设置。

| frequency | 适用场景 | 1 小时录制图片量 |
|---|---|---|
| `1` | 短时录制，动作连贯（默认） | 3600 张 / ~1.8 GB |
| `2` | 平衡 | 1800 张 / ~900 MB |
| `4` | 长时间录制（半天以上） | 900 张 / ~450 MB |

> 图片是临时文件，视频生成后会自动删除，不会长期占用磁盘。

### 2. 视频参数

编辑 `record.bat` 中的对应行：

```bat
set FPS=24
...
ffmpeg -y -framerate %FPS% -i "%TMP%\%%04d.jpg" -c:v libx264 -preset veryfast ^
  -crf 30 -pix_fmt yuv420p -vf "scale=2240:720" "%OUT%\timelapse_%STAMP%.mp4"
```

| 参数 | 作用 | 推荐值 |
|---|---|---|
| `FPS` | 播放帧率。24 = 电影级流畅，低于 20 会有 PPT 感 | `24` |
| `-crf` | 画质。数字越大文件越小、画质越低 | `28`（清晰）/ `30`（轻量）/ `32`（极小） |
| `scale=` | 输出分辨率。降分辨率是减小体积最有效的手段 | `2240:720`（轻量）/ `4480:1440`（原画质） |

**倍速换算**：`倍速 = 抓屏间隔（秒） × FPS`

| 抓屏间隔 | FPS | 倍速 | 1 小时录制出片 |
|---|---|---|---|
| 1 秒 | 24 | 24× | 2.5 分钟 |
| 1 秒 | 12 | 12× | 5 分钟 |
| 4 秒 | 24 | 96× | 37 秒 |

### 3. 单屏用户

默认配置为双屏拼接（`screenshotdualmonitor = True`）。如果你只有一块显示器，请：

- 打开 Chronolapse → **Capture** 页 → 截图配置 → 取消勾选 Dual Monitor
- 或编辑 `app/chronolapse.config`，将 `screenshotdualmonitor` 改为 `False`

---

## 目录结构

```
LagRec/
├── record.bat                  # 一键启停脚本（核心）
├── README.md
├── LICENSE
├── .gitignore
├── app/                        # Chronolapse 程序与运行时目录
│   ├── chronolapse.exe
│   ├── chronolapse.config      # 预设配置（已脱敏）
│   ├── chronolapse.ico
│   ├── license.txt             # Chronolapse 原始 MIT 协议
│   ├── manual.html             # Chronolapse 官方手册
│   ├── captures/               # 临时截图（合成后自动清空）
│   └── videos/                 # 成品视频输出
└── docs/
```

---

## 常见问题

**Q：提示 `ffmpeg was not found in PATH`？**
安装 ffmpeg 后需要**新开**命令行窗口（或重启资源管理器）让 PATH 生效，然后在 CMD 里执行 `ffmpeg -version` 验证。

**Q：视频里只有一块屏幕？**
默认开启双屏拼接。单屏用户请关闭 Dual Monitor，否则会把黑边一起录进去。

**Q：录了很久，图片占满磁盘？**
`app\captures` 是临时目录，正常流程下合成成功会自动清空。如果编码失败，图片会保留以便重试——此时可手动清理。

**Q：视频太模糊 / 文件太大？**
调整 `record.bat` 里的 `-crf` 和 `scale`。降分辨率比调 CRF 更有效。

**Q：为什么不用 Chronolapse 自带的 Video 页出片？**
内置 MEncoder 是 2008 年的版本，无法处理 4480×1440 这类双屏拼接大图（会报 `Error while encoding video`）。本项目改用 ffmpeg，速度约 40 倍，且输出兼容性更好的 H.264 MP4。

**Q：抓屏是连续录屏吗？**
不是。它是**定时截图**，两次抓屏之间的画面变化不会被记录。适合记录"工作台面的持续变化"，不适合逐帧复现操作。

---

## 已知限制

- 仅支持 Windows（Chronolapse 的摄像头模块依赖 Windows API）
- 双屏拼接最多支持 2 块显示器
- 无法锁定特定窗口，只能抓全屏或手动指定像素区域
- 抓屏瞬间的弹窗、下拉菜单可能被漏掉

---

## 致谢

本项目站在前人的肩膀上：

- **[Chronolapse](https://www.chronolapse.com/)** — 抓屏引擎，作者 Collin 'Keeyai' Green，MIT 协议
- **[FFmpeg](https://ffmpeg.org/)** — 视频编码
- **MEncoder** — Chronolapse 原始编码方案（本项目未使用）

LagRec 只负责自动化编排与编码链路替换，核心的抓屏能力全部来自 Chronolapse。

---

## License

[MIT](LICENSE)

- LagRec 封装部分：Copyright (c) 2026 dhx-334
- Chronolapse 原始代码：Copyright (c) Collin 'Keeyai' Green
