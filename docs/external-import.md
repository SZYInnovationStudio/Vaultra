# 从外部应用导入 / Import from another app

在「备份」中选择「从外部应用导入」。选择与导出文件相符的应用，以便识别没有格式标记的二进制备份。使用从可信设备导出的文件，先保留原验证器，导入后对照两个设备上的验证码。

Choose **Backups** then **Import from another app**. Select the actual source, especially for binary formats without a file signature. Keep your original authenticator until you have checked the imported codes.

| 来源 / Source | 可读取的导出格式 / Accepted exports |
| --- | --- |
| Google Authenticator | 账号转移二维码，支持分批和乱序 / Transfer QR codes, including multi-page exports in any order |
| LastPass | Authenticator 账户 JSON 或 OTPAuth 列表 / Authenticator accounts JSON or OTPAuth links |
| [1Password](https://support.1password.com/export/) | .1pux 内的 export.data、含一次性密码列的 CSV / .1pux with export.data or CSV with a one-time password column |
| Aegis | 未加密的 JSON，保留首个分组 / Unencrypted JSON with the first group |
| Proton Authenticator | 未加密的账户 JSON 或 OTPAuth 列表 / Unencrypted entries JSON or OTPAuth links |
| [Bitwarden](https://bitwarden.com/help/export-your-data/) | 未加密的密码库 JSON 或 CSV，读取 login.totp 或 login_totp / Unencrypted vault JSON or CSV with login.totp or login_totp |
| [Ente Auth](https://github.com/ente/ente/blob/main/rust/crates/auth/src/backup.rs) | 加密 JSON、明文链接列表或含 rawData 的 JSON / Encrypted JSON, plaintext links or JSON containing rawData |
| [Stratum](https://github.com/stratumauth/app/blob/master/doc/BACKUP_FORMAT.md) | JSON、加密 .authpro 或旧版 Authenticator Pro 备份 / JSON, encrypted .authpro or legacy Authenticator Pro backups |
| andOTP | JSON 或密码加密的 .json.aes，不支持 OpenPGP / JSON or password-protected .json.aes, excluding OpenPGP |
| Raivo OTP | JSON 或包含该 JSON 的 ZIP，支持密码保护 / JSON or a ZIP containing that JSON, including password-protected ZIPs |
| [2FAS](https://2fas.com/support/2fas-auth-mobile-app/i-want-to-move-copy-transfer-tokens-codes-between-ios-and-android/) | 明文或加密 .2fas、OTPAuth 列表 / Plain or encrypted .2fas, or OTPAuth links |
| 通用 / Generic | 每行一个 OTPAuth 链接、JSON 数组或 CSV，也可手动输入 / One OTPAuth URI per line, JSON arrays, CSV or manual entry |

## 导入边界 / Import limits

- 预览以账户名和服务商标识条目。合并按密钥、算法、位数和周期去重。覆盖需要再次确认，只保留本次导入的有效去重条目。没有有效条目时不能覆盖。
- 只导入可使用现有 TOTP 或 Steam 算法的账户。HOTP、非标准参数和无效密钥会标注失败位置。多分组记录最多保留一个分组。
- 文件和解压后的单个文档各限 16 MiB，每批最多 10,000 项。压缩包仅在内存中读取，多个候选文档时可单独选择 JSON。Ente 的内存上限为 1 GiB，运算次数上限为 10，二者乘积不超过 4 GiB。资源不足时可选择明文导出。
- 密码只用于当次解密。旧版 Authenticator Pro 使用缺少完整性验证的 CBC 格式，请只使用可信备份。请勿分享二维码或导出文件。
- The preview lists accounts and issuers. Merge skips matching keys with the same algorithm, digit count and period. Replace requires another confirmation and keeps only the unique valid imports. An empty result cannot replace a vault.
- Only existing TOTP and Steam parameters are accepted. HOTP, invalid keys and unsupported parameters are reported by row. At most one group is retained.
- Files and individual decompressed documents are limited to 16 MiB each, with up to 10,000 records per batch. Archives stay in memory. Select a single JSON if several documents match. Ente uses at most 1 GiB of memory and 10 passes, with a combined limit of 4 GiB of memory times passes. Use plaintext exports if resources are limited.
- Export passwords are only used for the current decryption. Legacy Authenticator Pro CBC backups have no authentication tag. Use trusted files only. Keep QR images and backups private.

## 依赖 / Dependencies

| 包 / Package | 用途 / Purpose | 许可 / License |
| --- | --- | --- |
| [sodium](https://pub.dev/packages/sodium) 4.1.5+4 | Ente 本地解密绑定 / Local Ente decryption bindings | BSD-3-Clause |
| [libsodium](https://github.com/jedisct1/libsodium) 1.0.22 | Argon2id, XChaCha20-Poly1305 secretstream | ISC |
| [archive](https://pub.dev/packages/archive) 4.8.3 | ZIP，原有间接依赖改为直接依赖 / ZIP support, previously transitive | MIT |
| freezed_annotation | sodium 的数据类型 / Data type annotations | MIT |
| html, csslib | sodium 的间接工具依赖 / Transitive tooling used by sodium | MIT, BSD-3-Clause |

Google 迁移消息使用内置的有限长度 protobuf 读取器。其余解密复用已有的 cryptography 依赖。Windows 构建 Android 版时需要可执行的 Bash 和 GNU Make，首次构建将从包内源码编译 libsodium。请等首次构建结束后再运行其他 Flutter 构建或测试，以避免原生编译缓存锁超时。

Google migration messages use a bounded protobuf reader. Other decryption uses the existing cryptography library. Android builds on Windows require Bash and GNU Make. The first build compiles bundled libsodium sources. Let this finish before starting other Flutter builds or tests to avoid native build cache lock timeouts.
