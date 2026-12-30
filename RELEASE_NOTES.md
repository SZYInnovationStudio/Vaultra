# Vaultra 1.3.1

## 简体中文

### 更新内容

- 开启应用锁后，短暂的权限弹窗不会触发上锁。通过 Vaultra 打开系统文件选择器或相机授权界面时，60 秒内返回可继续操作。正常切到后台或手动上锁仍会立即锁定。
- Windows 默认窗口缩小至 921 × 537 逻辑像素。小屏幕上仍会按可用工作区缩小并居中。
- 新安装首次打开时会显示欢迎页。选择「开始配置」进入向导，或选择「跳过」直接使用默认设置进入首页。升级后会保留原有配置和向导进度。

### 安装与升级

Android 使用与 1.3.0 相同的发行签名，可直接覆盖 1.3.0。使用 1.2.0 或更早调试签名版时，请先将加密备份另存到应用目录外，在另一台可信设备上验证恢复成功并保留各服务的恢复代码，再卸载旧版。卸载会清除本地账户。

Windows x64 同时提供安装版和免安装版。安装程序尚无 Authenticode 发布者签名，可通过 `SHA256SUMS.txt` 校验下载文件。

## English

### Changes

- A brief permission prompt no longer triggers app lock. When Vaultra opens the system picker or requests camera access, return within 60 seconds to continue. Switching to the background normally or locking manually still locks the app immediately.
- The Windows window now opens at 921 × 537 logical pixels. It stays centered and scales down to fit smaller work areas.
- A welcome screen offers **Start setup** and **Skip** on first launch. Skip opens the dashboard with default settings. Upgrading preserves your preferences and setup progress.

### Installation and upgrades

The Android APK uses the same release certificate as 1.3.0 and can update it in place. If you use a debug-signed build from 1.2.0 or earlier, export an encrypted backup outside the app directory, verify recovery on another trusted device and keep your services’ recovery codes before uninstalling. Uninstalling deletes local accounts.

Windows x64 downloads include an installer and a portable ZIP. The installer has no Authenticode publisher signature. Use `SHA256SUMS.txt` to verify your downloads.
