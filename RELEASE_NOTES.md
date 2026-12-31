# Vaultra 1.6.1

## 下载 / Downloads

| 文件 / File | 下载 / Download |
| --- | --- |
| Android | [APK](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.1/Vaultra-1.6.1-android.apk) |
| Windows x64 安装版 / Installer | [EXE](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.1/Vaultra-1.6.1-windows-amd64-setup.exe) |
| Windows x64 免安装版 / Portable | [ZIP](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.1/Vaultra-1.6.1-windows-amd64-portable.zip) |
| 源码 / Source code | [ZIP](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.1/Vaultra-1.6.1-source.zip) |
| 校验值 / Checksums | [SHA256SUMS.txt](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.1/SHA256SUMS.txt) |
| 更新清单 / Update manifest | [JSON](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.1/vaultra-update.json) · [签名 / Signature](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.1/vaultra-update.json.sig) |

## 简体中文

### 启动与界面优化

- Windows 启动后可以更快地切换页面。启用应用锁时，首次解锁后再加载验证码列表。开启液态玻璃时，顶栏按钮改用轻量高光，减少首次点击时的卡顿。
- 验证码和倒计时秒数在原位快速淡出、淡入，圆环平滑缩短。旧验证码到期即移除。Windows 托盘小窗同步采用新动效，并遵循系统减少动画设置。
- Android 浮动导航栏根据屏幕高度和底部手势区调整间距。贴边模式仍保持背景贴底。
- 常用账户卡片自动适配窗口宽度，默认桌面窗口可以完整显示三张卡片。外部导入列表和指引页采用 11 款验证器的品牌图标，离线可用。

本次更新保留现有 TOTP 算法和备份格式。

### 安装与升级

Android 沿用 1.3.0 起的发行签名，可直接覆盖升级。仍在使用 1.2.0 或更早调试签名版的用户，请先将加密备份另存到应用目录外，在另一台可信设备上验证恢复成功并保留各服务的恢复代码，再卸载旧版。卸载会清除本地账户。

Windows x64 提供安装版和免安装版。安装程序尚无 Authenticode 发布者签名。可用 `SHA256SUMS.txt` 校验下载文件。

### 贡献者

感谢 ShiZhongyan 对 Vaultra 的贡献。

## English

### Startup and interface improvements

- Switch pages sooner after launching Vaultra on Windows. When app lock is enabled, the code list loads after the first unlock. With Liquid Glass enabled, header buttons use lightweight highlights to reduce delays on the first click.
- Codes and countdown digits fade out and back in without moving. The countdown ring shrinks smoothly, and expired codes disappear immediately. The Windows tray popup uses the same transitions. Both views respect the system setting for reduced motion.
- The floating navigation bar on Android adjusts to screen height and the bottom gesture area. In edge mode, its background still extends to the bottom of the screen.
- Favorite cards adapt to the available width so all three fit in the default desktop window. The import list and guides now show locally bundled brand icons for 11 authenticators.

The TOTP algorithm and backup format are unchanged.

### Installation and upgrades

The Android APK uses the same release certificate as versions 1.3.0 and later and can update them in place. If you use a debug-signed build from 1.2.0 or earlier, export an encrypted backup outside the app directory, verify recovery on another trusted device and keep your services’ recovery codes before uninstalling. Uninstalling deletes local accounts.

Windows x64 downloads include an installer and a portable ZIP. The installer has no Authenticode publisher signature. Use `SHA256SUMS.txt` to verify your downloads.

### Contributors

Thank you to ShiZhongyan for contributing to Vaultra.
