<div align="center">

<img src="docs/zlink-icon.png" width="96" height="96" alt="ZLink Logo" />

# ZLink

**苹果原生极简风的 ZCode 桌面端伴侣 App**  
加密远程会话接入、自动化排程、用量统计分析与原生设备安全防护。

<p>
  <a href="https://github.com/luolixmix/zcode-app/releases/latest">
    <img src="https://img.shields.io/github/v/release/luolixmix/zcode-app?style=flat-square&color=007AFF&label=Release" alt="Latest Release" />
  </a>
  <a href="https://github.com/luolixmix/zcode-app/actions/workflows/ci.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/luolixmix/zcode-app/ci.yml?branch=main&style=flat-square&label=CI" alt="CI Status" />
  </a>
  <img src="https://img.shields.io/badge/Flutter-%E2%89%A53.38-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.38+" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-1C1C1E?style=flat-square" alt="Android and iOS" />
  <a href="LICENSE">
    <img src="https://img.shields.io/github/license/luolixmix/zcode-app?style=flat-square&color=34C759" alt="MIT License" />
  </a>
</p>

[English](README.md) · **简体中文**

</div>

---

## 项目简介

**ZLink**（包名 `com.luolixmix.zlink`）是基于 [pjpv/zremote](https://github.com/pjpv/zremote) 二次开发的社区衍生版伴侣应用。  
项目完整保留上游的加密中继通信、多账号 WebView 隔离与后台能力，并将全套 Flutter 界面重构为**苹果原生极简风（Apple Native Minimalist）**——包含分组圆角卡片、语义浅色与纯黑深色色板（`#007AFF` / `#0A84FF`）、顶部状态胶囊、平滑分段控件、细线分隔与原生质感底部弹窗。

## 核心特性

| 模块 | 功能说明 |
| :--- | :--- |
| **苹果原生极简 UI** | iOS 语义浅色与 OLED 纯黑深色主题、分组圆角列表、`● 台在线` 状态胶囊、滑动分段栏与流畅底部弹层。 |
| **多主机扫码接入** | 支持二维码扫描与剪贴板链接智能识别、自定义设备别名、长按拖拽排序以及多主机隔离会话。 |
| **会话总览面板** | 按置顶与时间（今天、昨天、本周等）分组展示会话、实时状态徽标、未读审批计数与一键跳转。 |
| **自动化与 24h 表盘** | 闲时任务队列管理、定时任务控制以及 24 小时可视化调度表盘。 |
| **权益与活动中心** | 活动预览与交互式票券领取动画弹框。 |
| **用量统计与模型配置** | 五格汇总指标、30 天活跃热力图、模型趋势与占比分析、自定义供应商/模型与连通性测试。 |
| **安全、保活与更新检测** | 生物识别门禁（面容 ID / 指纹 / 设备锁）、Android 前台保活与电池白名单引导、分级推送开关与 GitHub Releases 检查更新。 |

## 下载与安装

双端构建产物通过 GitHub Actions 自动发布至 [Releases](https://github.com/luolixmix/zcode-app/releases/latest)：

| 平台 | 产物文件名 | 安装说明 |
| :--- | :--- | :--- |
| **Android** | `zlink-android.apk` | 下载后可直接安装（若未配置正式签名密钥，构建时自动回退调试签名）。 |
| **iOS** | `zlink-ios-unsigned.ipa` | 未签名包，需使用 [AltStore](https://altstore.io)、[Sideloadly](https://sideloadly.io) 或 TrollStore 用自己的 Apple ID 签名侧载。 |

> [!TIP]
> 应用内 **设置 → 版本与更新 → 检查更新** 支持直接检测 GitHub Releases 新版；首页右上角设置图标的红点也仅在检测到新版本时显示。

## 从源码构建

### 环境要求

- **Flutter** `>= 3.38`（**Dart** `>= 3.10`）
- **JDK 17**（Android 构建）
- **Xcode**（iOS 构建，需 macOS 环境）

### 构建命令

```bash
# 拉取依赖并生成多语言绑定
flutter pub get
flutter gen-l10n

# 静态检查与全量测试
flutter analyze
flutter test

# 构建 Android Release APK
flutter build apk --release

# 构建 iOS 未签名包（macOS）
flutter build ios --release --no-codesign
```

## 目录结构

```text
zcode-app/
├── lib/
│   ├── main.dart            # 应用入口、主题配置与 BiometricGate 门禁
│   ├── theme.dart           # Apple Native Minimalist 语义设计 Token (ZT)
│   ├── ui/                  # 各功能页面、底部弹层、状态胶囊与 24 小时表盘
│   ├── state/               # Riverpod 状态管理（设备池、会话、更新检测、保活）
│   ├── services/            # 加密存储、RPC 桥接、系统通知与 GitHub 更新检测
│   ├── models/              # 设备、用量统计、自动化与模型配置模型
│   └── l10n/                # 简体中文 / 英文 ARB 多语言资源
├── android/                 # Android 原生宿主与 KeepAliveService 前台保活
├── ios/                     # iOS 原生 Runner 与全尺寸 AppIcon 图标
├── test/                    # 640+ 项单元测试与组件测试
└── .github/workflows/       # CI 巡检与自动打包发版流水线
```

## 开源协议与致谢

- 本项目基于 **MIT License** 开源，完整保留上游版权声明（`ZRemote contributors`）及 `third_party/` 下组件原许可，详见 [LICENSE](LICENSE)。
- 感谢上游项目 [pjpv/zremote](https://github.com/pjpv/zremote) 提供的底层 ZCode 中继通信协议与架构基础。
- **免责声明**：*ZCode* 及相关名称与商标归其各自所有者（Z.ai / 智谱 AI）；**ZLink** 为社区开源衍生项目，与 Z.ai 无官方关联。
