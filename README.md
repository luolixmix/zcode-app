<div align="center">

<img src="docs/zlink-icon.png" width="96" height="96" alt="ZLink Logo" />

# ZLink

**Apple-minimalist mobile companion for ZCode desktop**  
Encrypted remote sessions, automation schedules, usage telemetry, and native device security.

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

**English** · [简体中文](README.zh-CN.md)

</div>

---

## Overview

**ZLink** (`com.luolixmix.zlink`) is a community fork and UI redesign of [pjpv/zremote](https://github.com/pjpv/zremote).  
It preserves every upstream protocol, isolated WebView session engine, and background capability while rebuilding the entire Flutter interface in an **Apple Native Minimalist** design system — rounded grouped cards, semantic light & pure-black dark palettes (`#007AFF` / `#0A84FF`), tabular telemetry pills, sliding segmented controls, hairline dividers, and smooth bottom sheets.

## Features

| Area | Capabilities |
| :--- | :--- |
| **Apple-Minimalist UI** | Semantic iOS light & OLED dark themes, grouped inset cards, `● Online` status pills, sliding segmented tabs, and native-feeling sheets. |
| **Multi-Host Pairing** | QR code scanner & smart clipboard URL import, custom device aliases, drag-to-reorder hosts, and isolated WebView sessions per host. |
| **Session Overview** | Quick session panel grouped by pinned items & recency, live running/done/failed badges, unread counters, and one-tap session jump. |
| **Automation & Schedule Dial** | Off-peak task queue management, scheduled task controls, and a 24-hour interactive schedule dial. |
| **Claims & Benefits** | Campaign previews and interactive ticket-claim animation dialogs. |
| **Usage & Models** | Five-metric telemetry summary, 30-day activity heatmap, model usage breakdown, custom providers & models, and connectivity checks. |
| **Security, Keep-Alive & Updates** | Biometric app lock (`Face ID` / fingerprint), Android foreground keep-alive service & battery whitelist guidance, granular notifications, and built-in GitHub Releases update checking. |

## Download & Install

Prebuilt packages are published automatically via GitHub Actions on [Releases](https://github.com/luolixmix/zcode-app/releases/latest):

| Platform | Artifact | Installation Notes |
| :--- | :--- | :--- |
| **Android** | `zlink-android.apk` | Direct APK install (signed with release keystore if configured, otherwise debug fallback signing). |
| **iOS** | `zlink-ios-unsigned.ipa` | Unsigned IPA package — sideload with [AltStore](https://altstore.io), [Sideloadly](https://sideloadly.io), or TrollStore using your Apple ID. |

> [!TIP]
> ZLink includes an in-app **Check for updates** entry in **Settings → About & Updates**. The settings gear badge on the home screen only lights up when a newer GitHub Release is available.

## Build from Source

### Prerequisites

- **Flutter** `>= 3.38` (**Dart** `>= 3.10`)
- **JDK 17** (for Android builds)
- **Xcode** on macOS (for iOS builds)

### Commands

```bash
# Install packages and generate l10n bindings
flutter pub get
flutter gen-l10n

# Static analysis & unit/widget test suite
flutter analyze
flutter test

# Build Android APK
flutter build apk --release

# Build unsigned iOS bundle (macOS)
flutter build ios --release --no-codesign
```

## Project Structure

```text
zcode-app/
├── lib/
│   ├── main.dart            # App entry, theme wiring & BiometricGate
│   ├── theme.dart           # Apple Native Minimalist design tokens (ZT)
│   ├── ui/                  # Pages, sheets, telemetry pills & schedule dial
│   ├── state/               # Riverpod notifiers (devices, sessions, updates, keep-alive)
│   ├── services/            # Encrypted storage, RPC bridge, notifications & update checker
│   ├── models/              # Device, usage, automation & provider data models
│   └── l10n/                # English & Simplified Chinese ARB localizations
├── android/                 # Native Android host & KeepAliveService
├── ios/                     # Native iOS Runner & AppIcon assets
├── test/                    # 640+ unit & widget tests
└── .github/workflows/       # CI checks and automated APK/IPA release pipeline
```

## License & Acknowledgments

- Licensed under the [MIT License](LICENSE), retaining upstream copyright (`ZRemote contributors`) and third-party notices in `third_party/`.
- Built upon [pjpv/zremote](https://github.com/pjpv/zremote). Thanks to the upstream maintainers for the underlying ZCode relay protocol and RPC architecture.
- **Disclaimer**: *ZCode* and related trademarks belong to their respective owners (Z.ai / Zhipu AI). ZLink is an independent community open-source project and has no official affiliation with Z.ai.
