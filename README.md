# Vaultra

**简体中文** | [English](README.en.md)

Vaultra 是 **SZY 创新工作室** 为 Windows 和 Android 开发的离线双重验证器。它在设备上生成基于时间的一次性密码（TOTP），无需注册 Vaultra 账户，不上传密钥，不提供云同步。两端可以互相导入加密备份。

[发布说明](RELEASE_NOTES.md) | [GitHub 仓库](https://github.com/SZYInnovationStudio/Vaultra) | [GPL-3.0](LICENSE) | [第三方声明](THIRD_PARTY_NOTICES.txt)

## 安装

| 平台 | 系统要求 | 安装方式 |
| --- | --- | --- |
| Windows x64 | Windows 10 1809 及以上 | 完整解压 Windows ZIP 包，运行 `vaultra.exe`。保留同目录的 DLL 和 `data` 文件夹。 |
| Android | Android 8.0 及以上 | 在设备上打开 APK 安装。文件名以 `-android-test.apk` 结尾的包使用调试签名，仅供测试。 |

界面支持简体中文、繁体中文和英文。更换设备前，请先导出加密备份并妥善保存备份密码。

## 开始使用

1. 在网站安全设置中启用身份验证器，打开 Vaultra 并选择「添加账户」。Android 可用相机扫描设置二维码。预览就绪后 12 秒内未识别二维码，或相机出错时，应用会自动展开手动输入表单。两端都可打开本地二维码图片、输入 Base32 密钥或粘贴 `otpauth://totp` 链接。
2. 核对账户、发行方、分组与参数，保存后在网站上输入生成的验证码完成绑定。保留网站提供的恢复代码。设备时间偏差过大会导致验证码失效。
3. 点击卡片复制验证码。长按、右击或点击更多可置顶、标为常用、编辑或删除。常用区按复制次数显示最多三项。完整列表按置顶、发行方和账户名称排列。
4. 在「备份」中选定本地目录，设置至少 10 个字符的独立备份密码。首次导出成功后可以一键备份，或选择每日及每次变更后自动备份。请保留一份设备之外的副本，并单独妥善保存密码。

支持 [RFC 6238](https://www.rfc-editor.org/rfc/rfc6238) 的 SHA-1、SHA-256、SHA-512，6 或 8 位，周期为 1 至 86,400 秒。Steam 模式使用兼容的 Base32 共享密钥，生成 5 个字符、30 秒周期的令牌。此模式无法从 Steam 客户端提取密钥。暂不支持 HOTP、批量迁移二维码或推送验证。

**微软个人账户**请使用「使用其他身份验证器应用」提供的第三方兼容二维码或密钥。Vaultra 生成标准动态验证码，不提供 Microsoft Authenticator 的推送批准或数字匹配。

## 外观与导航

在「设置」中打开「主题」。顶部的预览可切换标签，使用示例数字，不读取账户密钥。窗口宽度小于 600 逻辑像素时使用底栏，否则使用侧栏。

- 选择自动、浅色或深色，深色背景还可选择纯黑。主题色提供八种预设和四种配色风格。默认使用蓝色。点加号可通过色相、明度、饱和度、RGB 滑块或十六进制色值添加颜色。长按或右键可编辑、删除，重置可恢复默认色板和风格。
- 主题色和背景色都可选择壁纸取色或从本地图片取色。背景默认跟随主题，纯黑模式优先。Windows 在本机提取静态桌面壁纸的代表色。Android 8.1 起使用系统提供的壁纸颜色。系统不提供颜色时可手动选图。只保存色值，不复制原图。
- 窄窗底栏可悬浮或贴边。贴边时背景延伸到屏幕底部，按钮避开系统手势区域。悬浮时底栏和手势条之间保留小段间距。切页可滑动或淡入淡出。液态玻璃提供关闭、标准和超清三档，默认关闭。宽窗可开启侧栏背景模糊，支持的 Windows 版本优先使用系统 Mica，其他环境使用应用内模糊。
- 可选填充列表图标、搜索系统字体、跟随系统字号或按 5% 一档在 80% 至 140% 间调整。Windows 初始窗口居中，默认 1280 × 880 逻辑像素，宽高分别限制到可用工作区的 90%，最小 380 × 400。

## 数据与安全边界

- Drift 在应用支持目录保存 `vault.db`。可搜索的发行方、账户名、分组和排序信息为明文。每个密钥使用 AES-256-GCM 加密，账户 ID 作为附加认证数据。每次安装有独立的随机密钥，交由 `flutter_secure_storage` 保管。Android 使用 Keystore，Windows 使用 [凭据管理器与本地加密文件](https://pub.dev/packages/flutter_secure_storage_windows)。单独复制 SQLite 文件不能恢复密钥。
- 进入密码默认关闭。可选 4、6、8、10 或 12 位 PIN，Android 另有九宫格图形密码。解锁时输入最后一位 PIN 或画完图形松手即可验证。输入错误后自动清空，可直接重试。连续输错五次后开始延时。设置新密码仍需再次输入确认，更换和关闭需要验证当前身份。
- 在「设置」的「安全」中可直接开启 Android 生物识别或 Windows Hello，无需先设置应用 PIN。启动、从后台恢复和手动锁定后自动发起系统验证。Windows Hello 的可用方式由 Windows 管理，可能包括设备 PIN。取消或失败会保持锁定。
- 从已有 PIN 或图形密码切换时，原密码保留作备用。旧版已启用生物识别的 Android 用户会自动迁移。直接启用生物识别且未设置应用密码时，Android 可在验证失败后使用系统锁屏凭据。请保持系统解锁方式可用，并提前保存加密备份和独立的备份密码。
- 进入密码只控制应用界面访问。恢复备份需要单独的备份密码。请保护系统账户、启用设备加密并及时更新系统。应用锁无法防御已解锁系统中的恶意程序、管理员权限滥用、键盘记录或内存读取。清除应用数据前，请先验证备份可恢复。
- Android 的「后台隐藏内容」默认开启，通过 [FLAG_SECURE](https://developer.android.com/security/fraud-prevention/activities) 限制截屏、录屏和任务预览。此开关与进入密码独立。相机仅用于扫码，不录音。文件访问经系统选择器授权。
- 默认在复制后 45 秒检查剪贴板，只清除内容仍与该验证码相同的文本。后台无法读取时，恢复应用会重试。进程退出后无法定时清除，剪贴板历史及其他设备的同步记录可能仍有副本。

## 备份互通

备份以 `.vaultra` 保存，外层为 UTF-8 JSON。版本标识为 `vaultra-1/pbkdf2-sha256-600000/aes-256-gcm`。每次使用随机的 16 字节盐、UTF-8 密码、PBKDF2-HMAC-SHA256 的 600,000 次迭代生成 32 字节密钥。密文使用 AES-256-GCM，版本标识作为附加认证数据。`salt` 和 `data` 使用 Base64，后者依次包含 12 字节随机 nonce、密文和 16 字节认证标签。

加密内容包含条目、原始密钥、分组、常用和置顶元数据。导入时先验证完整性与全部字段，再以单个事务写入，并使用目标设备的密钥重新加密。合并保留相同 ID 的本地记录，独立添加的同名账户具有不同 ID。覆盖需要二次确认。认证失败时无法区分错误密码和密文篡改，两种情况均拒绝导入。

为支持快捷与自动备份，最近一次成功导出的密码保存在当前设备的安全存储内。更换目录或密码可重新导出。自动备份在应用运行且已解锁时执行，每日策略错过后在下一次打开或解锁时补做。变更策略涵盖新增、编辑、删除和导入。每次写入新文件，不自动删除历史备份。单个文件限制 16 MiB。

## 构建和验证

两端共用 Flutter 界面、TOTP 实现、数据模型和备份格式。界面使用 Flutter widgets 与 [prism_ui](https://github.com/chen08209/prism_ui)，轻量设置使用 `shared_preferences`。项目使用 Flutter 3.50.4、Dart 3.14.4，依赖版本见 [pubspec.lock](pubspec.lock)。

| 目标 | 环境 |
| --- | --- |
| Windows x64 | 目标 Windows 10 1809 或更高版本，Visual Studio 2022 C++ 桌面工具、CMake、Windows SDK、MSVC v143 ATL |
| Android | 包名 `cn.szystudio.vaultra`，最低 API 26，目标 API 36，JDK 21、Android SDK 36、NDK 28.2.13676358 |

在项目根目录运行以下命令。最后两条构建命令可按目标平台选择，Windows 版本需在 Windows 上构建。

```sh
flutter pub get
flutter gen-l10n
dart run build_runner build --build-filter=lib/data/database.g.dart
flutter analyze
flutter test
flutter build windows --release
flutter build apk --release
```

Windows 需保留 `build/windows/x64/runner/Release` 整个目录。目标机如缺少运行库，请安装 Microsoft Visual C++ x64 运行库。APK 位于 `build/app/outputs/flutter-apk/app-release.apk`。没有发行密钥时，Release APK 使用本地 Android 调试证书签名，仅供测试。正式发布需在不纳入版本控制的 `android/key.properties` 中提供 `storeFile`、`storePassword`、`keyAlias` 和 `keyPassword`。妥善备份签名密钥。

- `lib/core` 负责密钥与 URI 校验、验证码生成。测试覆盖 RFC 附录 B 的 18 个向量、二维码文件及带行填充的相机亮度帧。
- `lib/data` 负责 Drift、设备密钥、备份加解密与本地文件。Android 的系统目录授权和安全窗口标志由 MainActivity 接入。
- `lib/providers` 通过 Riverpod 暴露 GlobalState。每秒刷新仅更新可见验证码组件。
- `lib/ui` 提供自适应壳层、账户、扫码、安全、备份、设置和关于页面。应用内小图标位于 `lib/ui/glyphs.dart`。
- `lib/ui/mark.dart` 保存关于页和启动图标共用的矢量路径。运行 `flutter test tool/launcher.dart` 生成 Android 自适应、单色和各密度图标，Windows 多尺寸 ICO、`assets/vaultra.svg`、1024 像素 PNG 和 `web/` 下的 favicon 等静态资源。
- `lib/l10n` 以 `app_en.arb` 为基准。`app_zh.arb` 用于简体中文 zh-CN，`app_zh_TW.arb` 用于繁体中文 zh-TW。新增语言时添加 ARB、填写 `languageName` 并运行 `flutter gen-l10n`。语言列表自动读取生成的语言集。

发布前应在目标系统上用测试密钥验证真实扫码、拒绝相机权限、后台恢复、任务预览、生物识别取消回退、设备重启后的文件夹授权、跨设备备份互导和同一签名的版本升级。不要使用真实账户进行开发测试。

## 开源与署名

Vaultra 以 GNU GPL-3.0 分发，完整条款见 [LICENSE](LICENSE)。界面依赖 [chen08209 及贡献者的 prism_ui 0.2.0](https://github.com/chen08209/prism_ui)，同为 GPL-3.0。已保留上游 NOTICE 和 [第三方声明](THIRD_PARTY_NOTICES.txt)。应用内「关于」提供许可证原文和 Flutter 收集的依赖许可。

分发包含该依赖的应用时，按 GPL-3.0 准备对应版本的完整源代码、构建脚本、许可证与版权声明，并核对目标渠道条款。正式发布前请检查各平台原生依赖的分发条件。贡献者名单待 SZY 创新工作室补充。

