# Vaultra 1.6.0

## 简体中文

### 从其他验证器迁移账户

Windows 和 Android 的「备份」页新增「从外部应用导入」。选择正在使用的应用，按指引导出文件或二维码，再在 Vaultra 中核对账户。

- 提供 12 个导入来源，包括 Google Authenticator、LastPass、1Password、Aegis、Proton Authenticator、Bitwarden、Ente Auth、Stratum（Authenticator Pro）、andOTP、Raivo OTP、2FAS 和通用 OTPAuth 文件。
- 支持 Google Authenticator 批量迁移二维码。两端都能读取二维码图片，Android 还可以使用相机扫描。若导出包含多张二维码，可按任意顺序读取同一批次的全部图片。
- 支持在本机解密 Ente Auth、2FAS、Stratum、andOTP 和 Raivo OTP 的受支持备份。导出密码只用于本次解密。Aegis 请使用未加密的 JSON 文件。
- 导入前可预览账户、重复项数量和逐条失败原因。默认合并，密钥、算法、位数和周期均相同的条目会跳过。覆盖需再次确认，并且只保留本次成功解析的唯一条目。

现有 Vaultra 备份格式和 TOTP 算法保持不变。请在核对验证码前保留原验证器，确认迁移成功后妥善清理明文导出文件。详见[支持的导入格式和限制](https://github.com/SZYInnovationStudio/Vaultra/blob/v1.6.0/docs/external-import.md)。

### 安装与升级

Android 沿用 1.3.0 起的发行签名，可直接覆盖升级。仍在使用 1.2.0 或更早调试签名版的用户，请先将加密备份另存到应用目录外，在另一台可信设备上验证恢复成功并保留各服务的恢复代码，再卸载旧版。卸载会清除本地账户。

Windows x64 提供安装版和免安装版。安装程序尚无 Authenticode 发布者签名。可用 `SHA256SUMS.txt` 校验下载文件。

### 贡献者

感谢 ShiZhongyan 对 Vaultra 的贡献。

## English

### Move accounts from another authenticator

Open **Backups** and select **Import from another app** on Windows or Android. Choose your current app, follow its export guide, then review the accounts in Vaultra.

- Choose from 12 sources including Google Authenticator, LastPass, 1Password, Aegis, Proton Authenticator, Bitwarden, Ente Auth, Stratum (Authenticator Pro), andOTP, Raivo OTP, 2FAS and generic OTPAuth files.
- Transfer multiple accounts with Google Authenticator migration QR codes. Both platforms can read saved QR images. Android can also scan with the camera. For multi-image exports, read all codes in the same batch in any order.
- Open supported encrypted backups from Ente Auth, 2FAS, Stratum, andOTP and Raivo OTP locally. Vaultra uses the export password only for that import. For Aegis, export unencrypted JSON.
- Preview accounts, duplicate counts and individual errors before importing. Merge is the default and skips entries with the same key, algorithm, digit count and period. Replace requires a second confirmation and keeps only the unique, valid entries from the import.

The Vaultra backup format and TOTP algorithm are unchanged. Keep the original authenticator until you have checked the codes, then remove any plaintext exports you no longer need. See [supported formats and limits](https://github.com/SZYInnovationStudio/Vaultra/blob/v1.6.0/docs/external-import.md).

### Installation and upgrades

The Android APK uses the same release certificate as versions 1.3.0 and later and can update them in place. If you use a debug-signed build from 1.2.0 or earlier, export an encrypted backup outside the app directory, verify recovery on another trusted device and keep your services’ recovery codes before uninstalling. Uninstalling deletes local accounts.

Windows x64 downloads include an installer and a portable ZIP. The installer has no Authenticode publisher signature. Use `SHA256SUMS.txt` to verify your downloads.

### Contributors

Thank you to ShiZhongyan for contributing to Vaultra.
