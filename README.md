# ZLink (`zcode-app`)

基于 [pjpv/zremote](https://github.com/pjpv/zremote) 二次开发的 **ZLink**（ZCode 桌面端远程控制伴侣 App）：保留上游全部功能与底层通信能力，将全套界面重构为**苹果原生极简风（Apple Native Minimalist）**。

## 界面与功能特点

- **苹果原生极简风 UI**：采用 iOS 分组圆角卡片、系统语义浅色/纯黑深色色板（`#007AFF` / `#0A84FF`）、平滑滑动分段控制、原生风格列表分隔线与圆润底部弹窗。
- **保留全部现有功能**：
  - 扫码 / 剪贴板智能识别导入与多设备并行会话管理
  - 会话总览面板（按置顶与时间分组、待办徽标、一键跳转）
  - 自动化中心（闲时任务队列、定时排程与 24 小时表盘）
  - 权益中心（活动预览与一键领取票券动效）
  - 用量统计（汇总指标、30 天热力图、模型趋势图与占比分析）
  - 模型与供应商管理（配额查看、自定义模型/供应商、连通性测试）
  - 后台保活、电池优化引导、生物识别门禁与推送通知偏好

## 构建

环境要求：

- Flutter ≥ 3.38（Dart ≥ 3.10）
- JDK 17（Android 构建）
- Xcode（iOS 构建，需 macOS）

```bash
flutter pub get

# 静态检查与测试
flutter analyze
flutter test

# Android
flutter build apk --release

# iOS（未签名）
flutter build ios --release --no-codesign
```

## 开源协议与致谢

本项目基于 [pjpv/zremote](https://github.com/pjpv/zremote) 依据 **MIT License** 进行二次开发，详见 [LICENSE](LICENSE)（同时保留 `third_party/` 下各组件原始许可声明）。

ZCode 及相关名称与商标归其各自所有者；本项目为社区开源衍生项目，与 Z.ai 无官方关联。
