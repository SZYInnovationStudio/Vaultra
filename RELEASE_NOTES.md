# Vaultra 1.5.0

## 简体中文

### 更新内容

- Windows 托盘小窗现在可以直接输入 PIN。验证通过后，原小窗会显示最多三个常用账户，主窗口保持锁定。收起小窗后，本次授权失效。Windows Hello 仍使用系统验证提示。
- 「设置」中的「桌面端增强」新增「托盘访问免验证」，默认关闭。开启托盘常驻和应用锁后，需先验证身份才能启用。开启后，任何能操作当前 Windows 会话的人都可以查看和复制常用验证码。更换解锁方式或密码、关闭应用锁或托盘常驻都会撤销授权。
- Windows 和 Android 的验证码、备份、设置、主题和关于页采用固定标题与渐隐遮罩。滚动时内容从标题下方滑过，键盘定位会为标题预留空间。

### 安装与升级

Android 沿用 1.3.0 起的发行签名，可直接覆盖升级。仍在使用 1.2.0 或更早调试签名版的用户，请先将加密备份另存到应用目录外，在另一台可信设备上验证恢复成功并保留各服务的恢复代码，再卸载旧版。卸载会清除本地账户。

Windows x64 提供安装版和免安装版。安装程序尚无 Authenticode 发布者签名。可用 `SHA256SUMS.txt` 校验下载文件。

### 贡献者

感谢 ShiZhongyan 对 Vaultra 的贡献。

## English

### Changes

- Enter your PIN directly in the Windows tray panel to see up to three favorites. The main window stays locked. Closing the panel ends that access. Windows Hello still uses the system prompt.
- Settings now includes Skip verification in the tray under Desktop enhancements. It is off by default. Enable the system tray and app lock, then verify your identity to turn it on. Anyone using your Windows session can then view and copy favorite codes. Changing your PIN or sign-in method, disabling app lock or turning off the tray revokes this permission.
- On Windows and Android, the titles on the Codes, Backup, Settings, Theme and About pages stay in place as content fades underneath. Keyboard navigation keeps focused controls clear of the title.

### Installation and upgrades

The Android APK uses the same release certificate as versions 1.3.0 and later and can update them in place. If you use a debug-signed build from 1.2.0 or earlier, export an encrypted backup outside the app directory, verify recovery on another trusted device and keep your services’ recovery codes before uninstalling. Uninstalling deletes local accounts.

Windows x64 downloads include an installer and a portable ZIP. The installer has no Authenticode publisher signature. Use `SHA256SUMS.txt` to verify your downloads.

### Contributors

Thank you to ShiZhongyan for contributing to Vaultra.
