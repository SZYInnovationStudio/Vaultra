# Vaultra 1.4.0

## 简体中文

### 更新内容

Windows 新增「设置」中的「桌面端增强」。所有开关默认关闭，未开启托盘常驻时，关闭主窗口仍会退出 Vaultra。

- 开启系统托盘常驻后，关闭主窗口即可留在托盘。右键点击图标可显示或隐藏主窗口，也可退出 Vaultra。Windows 11 用户可从溢出区拖出图标。
- 左键点击托盘图标可查看首页最多三个常用账户的验证码和倒计时。点击账户或复制按钮即可复制，也可以用方向键选择并按回车键复制。再次点击图标、点击外部或按 Esc 可收起小窗。
- 应用锁定时，先在主窗口解锁再打开小窗。开启「小窗内隐藏验证码，点击后显示」后，复制时只显示所选账户的验证码 5 秒。沿用原有剪贴板自动清除设置。
- 同时开启开机自启和托盘常驻后，可选择静默启动。启用后的第一次启动仍显示主窗口，后续登录 Windows 时可直接进入托盘。手动打开始终显示主窗口。

### 安装与升级

Windows x64 提供安装版和免安装版。安装程序尚无 Authenticode 发布者签名。可用 `SHA256SUMS.txt` 校验下载文件。

Android 沿用 1.3.0 和 1.3.1 的发行签名，可直接覆盖升级。Android 功能、验证码算法和备份格式保持不变。仍在使用 1.2.0 或更早调试签名版的用户，请先将加密备份另存到应用目录外，在另一台可信设备上验证恢复成功并保留各服务的恢复代码，再卸载旧版。卸载会清除本地账户。

## English

### Changes

Windows now has a Desktop enhancements section in Settings. All options are off by default. Closing the main window still exits Vaultra unless you enable the system tray.

- Keep Vaultra running in the tray when you close the window. Right-click the icon to show or hide the main window or exit Vaultra. On Windows 11, you can drag the icon out of the overflow area.
- Click the tray icon to see codes and countdowns for up to three favorites from the home page. Click an account or its copy button, or use the arrow keys and press Enter to copy. Click the icon again, click outside the panel or press Esc to close it.
- When Vaultra is locked, unlock it in the main window first. If you hide codes in the quick view, copying reveals only the selected code for five seconds. Your existing clipboard clearing preference applies.
- Enable both startup at sign-in and the system tray to start silently. The first launch after enabling silent startup still opens the main window. Later Windows sign-ins can start in the tray. Opening Vaultra manually always shows the main window.

### Installation and upgrades

Windows x64 downloads include an installer and a portable ZIP. The installer has no Authenticode publisher signature. Use `SHA256SUMS.txt` to verify your downloads.

The Android APK uses the same release certificate as 1.3.0 and 1.3.1 and can update both in place. Android features, TOTP generation and backup formats are unchanged. If you use a debug-signed build from 1.2.0 or earlier, export an encrypted backup outside the app directory, verify recovery on another trusted device and keep your services’ recovery codes before uninstalling. Uninstalling deletes local accounts.
