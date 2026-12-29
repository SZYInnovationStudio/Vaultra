# Vaultra 1.2.0

## 简体中文

本版优化了二维码扫描、移动端导航和解锁操作。TOTP 算法、账户数据模型和加密备份格式保持不变。

### 更新内容

- 扫码预览按原比例完整居中显示。旋转设备时，取景框和遮罩跟随预览调整，框内保持清晰。相机就绪后才开始计算 12 秒的识别时间。
- 移动端底栏选择「贴边」时，背景延伸到屏幕底部，按钮避开系统手势区域。「悬浮」模式缩小了底部间距。
- PIN 输满或画完图形松手后自动验证，解锁页移除了「重置」和「解锁」按钮。输错后会提示错误并清空输入。支持的 Android 设备还会轻震反馈。
- 统一了关于页、设置页、调色盘等位置的 21 个小图标。新版应用图标将字母 V、盾牌和锁孔融为一体，已同步到 Android、Windows 和 favicon。

### 安装与升级

- Windows x64 用户请完整解压 `Vaultra-1.2.0-windows-x64.zip`，再运行 `vaultra.exe`。
- Android 8.0 及以上可使用 `Vaultra-1.2.0-android-test.apk`。此包与 1.1.0 测试包使用同一调试证书签名，仅供测试。
- 升级前请导出加密备份，单独保存备份密码。源码包为 `Vaultra-1.2.0-source.zip`，文件校验值见 `SHA256SUMS.txt`。

扫码布局和手势区域已通过模拟测试。本版尚未在 Android 真机上验证相机取景、手势条和震动反馈。

## English

This release improves QR scanning, mobile navigation and unlocking. The TOTP implementation, account data model and encrypted backup format are unchanged.

### Changes

- The scanner centers the full camera preview and preserves its aspect ratio. The frame and mask follow device rotation, leaving the center clear. The 12-second scan timer starts when the preview is ready.
- In Docked mode, the mobile navigation background reaches the bottom edge while controls stay clear of system gestures. Floating mode leaves a smaller gap at the bottom.
- Enter the final PIN digit or lift your finger after drawing a pattern to verify automatically. The lock screen no longer shows Reset or Unlock buttons. An incorrect entry shows an error and clears automatically. Supported Android devices also give light haptic feedback.
- Updated 21 interface icons, including those in About, Settings and the color palette. The new Android, Windows and favicon artwork combines a V, a shield and a keyhole.

### Installation and upgrades

- On Windows x64, extract the entire `Vaultra-1.2.0-windows-x64.zip` archive and run `vaultra.exe`.
- On Android 8.0 or later, use `Vaultra-1.2.0-android-test.apk`. This test-only APK uses the same debug signing certificate as the 1.1.0 test build.
- Before upgrading, export an encrypted backup and store its password separately. The source archive is `Vaultra-1.2.0-source.zip`. File checksums are in `SHA256SUMS.txt`.

Simulated tests covered the scanner layout and gesture insets. Camera framing, the gesture bar and haptic feedback still need verification on a physical Android device.
