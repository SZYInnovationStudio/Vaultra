# Vaultra 1.3.0

## 简体中文

### 升级前请先备份

Android 从本版开始使用专用的长期发行签名。1.2.0 及以前的调试签名 APK 无法直接覆盖升级。请先在旧版导出加密备份，另存到应用目录外，在另一台可信设备上确认能用备份密码恢复，并保留各网站的恢复代码。确认无误后再卸载旧版，安装新版，在首次配置的最后一步选择「从备份恢复」。卸载会删除设备上的应用数据。

### 更新内容

- Windows x64 新增当前用户安装版，支持选择目录、创建桌面快捷方式、覆盖升级和卸载。免安装 ZIP 继续提供。
- 新用户可依次设置主题、应用锁、更新与隐私偏好，再添加首个账户或从备份恢复。各步骤均可跳过，已经保存的设置会保留，中断后可继续。
- 「关于」新增 GitHub 更新检查，支持正式版或包含预发布版的渠道。自动检查默认关闭，可手动检查、跳过版本或取消下载。联网不涉及账户数据，生成验证码仍可离线使用。
- 应用内更新会先验证更新清单的 Ed25519 签名，再核对文件大小与 SHA256。Android 交由系统确认安装，Windows 安装版支持安装后重启，免安装版可保存 ZIP 手动解压。

### 文件选择

Android 请选择 `Vaultra-1.3.0-android.apk`。Windows x64 可选择 `Vaultra-1.3.0-windows-amd64-setup.exe` 或 `Vaultra-1.3.0-windows-amd64-portable.zip`。Windows 安装程序尚无 Authenticode 发布者签名。下载后可使用 `SHA256SUMS.txt` 核对文件。

Android 的相机、生物识别和系统安装授权尚未在真机上验证。建议先用测试账户确认扫码、解锁和备份恢复正常，再迁移常用账户。

## English

### Back up before upgrading

Android builds now use a dedicated long-term release signing key. Debug-signed APKs from 1.2.0 and earlier cannot be updated in place. Export an encrypted backup in the old app, store it outside the app directory and verify that you can restore it on another trusted device with your backup password. Keep your service recovery codes. Only then uninstall the old app, install the new one and choose **Restore a backup** on the last setup screen. Uninstalling removes local app data.

### Changes

- Windows x64 now has a per-user installer with directory selection, an optional desktop shortcut, in-place updates and an uninstaller. The portable ZIP is still available.
- First-time setup covers appearance, app lock, updates and privacy, then account creation or backup recovery. Skip any step, keep saved choices and resume after an interruption.
- Check GitHub for stable releases or include prereleases from About. Automatic checks are off by default. Check manually, skip a version or cancel a download. Checks do not send account data. Code generation still works offline.
- In-app updates verify the Ed25519 signature on the update manifest, then the package size and SHA256. Android asks for installation through the system installer. Installed Windows copies can update and restart. Portable users can save and extract a ZIP.

### Files

Choose `Vaultra-1.3.0-android.apk` for Android. On Windows x64, use `Vaultra-1.3.0-windows-amd64-setup.exe` or `Vaultra-1.3.0-windows-amd64-portable.zip`. The Windows installer does not yet carry an Authenticode publisher signature. Check downloaded files against `SHA256SUMS.txt`.

Android camera scanning, biometrics and installation permissions still need verification on physical hardware. Try scanning, unlocking and restoring a backup with a test account before migrating your everyday accounts.
