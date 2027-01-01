# Vaultra 1.6.2

## 下载 / Downloads

| 文件 / File | 下载 / Download |
| --- | --- |
| Android | [APK](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.2/Vaultra-1.6.2-android.apk) |
| Windows x64 安装版 / Installer | [EXE](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.2/Vaultra-1.6.2-windows-amd64-setup.exe) |
| Windows x64 免安装版 / Portable | [ZIP](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.2/Vaultra-1.6.2-windows-amd64-portable.zip) |
| 源码 / Source code | [ZIP](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.2/Vaultra-1.6.2-source.zip) |
| 校验值 / Checksums | [SHA256SUMS.txt](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.2/SHA256SUMS.txt) |
| 更新清单 / Update manifest | [JSON](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.2/vaultra-update.json) · [签名 / Signature](https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.6.2/vaultra-update.json.sig) |

## 简体中文

### 验证码与标签页

- 倒计时秒数直接切换，不再每秒闪动。圆环仍平滑缩短，只有验证码在到期换码时短暂淡出、淡入。
- 修复标签页始终向左滑动的问题。选择滑动动画后，切换到后面的标签页时页面向左滑，返回前面的标签页时向右滑。主题预览也遵循相同方向。
- 账户列表、常用区和 Windows 托盘小窗可自动显示 GitHub、Google、微软、Steam、阿里云等 77 个服务的图标，其中 24 个提供深色版本。图标在本地匹配，已有账户无需重新添加。

本次更新保留现有 TOTP 算法和备份格式。

### 安装与升级

Android 沿用 1.3.0 起的发行签名，可直接覆盖升级。仍在使用 1.2.0 或更早调试签名版的用户，请先将加密备份另存到应用目录外，在另一台可信设备上验证恢复成功并保留各服务的恢复代码，再卸载旧版。卸载会清除本地账户。

Windows x64 提供安装版和免安装版。安装程序尚无 Authenticode 发布者签名。可用 `SHA256SUMS.txt` 校验下载文件。

### 贡献者

感谢 ShiZhongyan 对 Vaultra 的贡献。

## English

### Verification codes and tab navigation

- Countdown digits now change instantly without flashing every second. The ring still shrinks smoothly, and only the verification code fades briefly when it refreshes.
- Fixed tabs always sliding left. With slide transitions enabled, pages move left when you select a later tab and right when you go back. The theme preview follows the same direction.
- The account list, favorites and Windows tray popup now recognize 77 services, including GitHub, Google, Microsoft, Steam and Alibaba Cloud. Icons are matched offline, with dark variants for 24 services. Existing accounts pick up their icons automatically.

The TOTP algorithm and backup format are unchanged.

### Installation and upgrades

The Android APK uses the same release certificate as versions 1.3.0 and later and can update them in place. If you use a debug-signed build from 1.2.0 or earlier, export an encrypted backup outside the app directory, verify recovery on another trusted device and keep your services’ recovery codes before uninstalling. Uninstalling deletes local accounts.

Windows x64 downloads include an installer and a portable ZIP. The installer has no Authenticode publisher signature. Use `SHA256SUMS.txt` to verify your downloads.

### Contributors

Thank you to ShiZhongyan for contributing to Vaultra.
