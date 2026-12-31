// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class StringsZh extends Strings {
  StringsZh([String locale = 'zh']) : super(locale);

  @override
  String get back => '返回';

  @override
  String get cancel => '取消';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get close => '关闭';

  @override
  String get copy => '复制';

  @override
  String get cut => '剪切';

  @override
  String get dialog => '对话框';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get more => '更多';

  @override
  String get noSearchResults => '没有找到匹配的账户';

  @override
  String get paste => '粘贴';

  @override
  String get reset => '重置';

  @override
  String get select => '选择';

  @override
  String get search => '搜索账户、发行方或分组';

  @override
  String get selectAll => '全选';

  @override
  String get showLess => '收起';

  @override
  String get showMore => '展开';

  @override
  String get showPassword => '显示密码';

  @override
  String get sort => '排序';

  @override
  String get submit => '提交';

  @override
  String get name => 'Vaultra';

  @override
  String get studio => 'SZY 创新工作室';

  @override
  String get repo => 'https://github.com/SZYInnovationStudio/Vaultra';

  @override
  String get codes => '验证码';

  @override
  String get backup => '备份';

  @override
  String get settings => '设置';

  @override
  String get about => '关于';

  @override
  String get add => '添加账户';

  @override
  String get favorites => '常用账户';

  @override
  String get all => '全部账户';

  @override
  String get empty => '添加第一个账户';

  @override
  String get emptyHelp => '从账户的安全设置中获取二维码或密钥，即可在本机生成验证码。';

  @override
  String get offline => '仅保存在本机';

  @override
  String get copied => '验证码已复制，45 秒后自动清除';

  @override
  String get manualClear => '已复制验证码，请在使用后清除剪贴板。';

  @override
  String seconds(String value) {
    return '$value 秒';
  }

  @override
  String get pin => '置顶';

  @override
  String get unpin => '取消置顶';

  @override
  String get favorite => '设为常用';

  @override
  String get unfavorite => '取消常用';

  @override
  String get edit => '编辑账户';

  @override
  String get delete => '删除账户';

  @override
  String get deleteHelp => '请先确认仍有其他登录方式。删除验证码后，网站的双重验证仍然有效。';

  @override
  String get save => '保存';

  @override
  String get scan => '扫描二维码';

  @override
  String get photo => '从图片识别';

  @override
  String get manual => '手动输入密钥';

  @override
  String get cameraHelp => '允许使用相机以扫描设置二维码，图像仅在本机处理。';

  @override
  String get photoHelp => '选择本地二维码图片，或在下方输入密钥。';

  @override
  String get microsoft => '微软个人账户请选择“使用其他身份验证器应用”。仅支持动态验证码，不支持推送批准或数字匹配。';

  @override
  String get preview => '确认账户信息';

  @override
  String get key => 'Base32 密钥或 otpauth:// 链接';

  @override
  String get parse => '解析链接';

  @override
  String get account => '账户名称';

  @override
  String get issuer => '发行方';

  @override
  String get group => '分组';

  @override
  String get algorithm => '算法';

  @override
  String get digits => '位数';

  @override
  String get period => '周期（秒）';

  @override
  String get sha1 => 'SHA-1';

  @override
  String get sha256 => 'SHA-256';

  @override
  String get sha512 => 'SHA-512';

  @override
  String get steam => 'Steam';

  @override
  String get invalidKey => '请输入至少 16 个字符的有效 Base32 密钥。';

  @override
  String get invalidUri => '设置链接无效或发行方不一致。';

  @override
  String get unsupported => '请使用标准 otpauth://totp 设置二维码或密钥。';

  @override
  String get invalidAccount => '请填写账户名称。';

  @override
  String get invalidParams => '请检查账户信息、算法、位数与周期（1 至 86,400 秒）。';

  @override
  String get cameraError => '无法使用相机，请检查权限或手动输入。';

  @override
  String get qrError => '未识别到二维码，请换一张图片或手动输入。';

  @override
  String get storageError => '无法打开安全存储，未重置数据。请检查设备后重启 Vaultra。';

  @override
  String get fileError => '无法读写文件，请检查目录权限、剩余空间及 16 MB 大小限制。';

  @override
  String get error => '操作失败，请重试。';

  @override
  String get security => '安全';

  @override
  String get protect => '保护你的验证码';

  @override
  String get protectHelp => '可使用 PIN 或设备身份验证保护 Vaultra。';

  @override
  String get skip => '暂时跳过';

  @override
  String get enable => '立即设置';

  @override
  String get access => '进入密码';

  @override
  String get accessHelp => '打开应用或从后台恢复时验证身份。';

  @override
  String get hide => '后台隐藏内容';

  @override
  String get hideHelp => '同时阻止截屏与录屏。';

  @override
  String get clear => '45 秒后清除剪贴板';

  @override
  String get change => '更改解锁方式';

  @override
  String get pinCode => '数字 PIN';

  @override
  String get pattern => '图形密码';

  @override
  String get draw => '请连接至少四个点';

  @override
  String pinHint(String value) {
    return '请输入 $value 位 PIN';
  }

  @override
  String get again => '再次输入新密码';

  @override
  String get current => '请验证当前解锁方式';

  @override
  String get next => '继续';

  @override
  String get disable => '关闭进入密码';

  @override
  String get locked => 'Vaultra 已锁定';

  @override
  String get unlock => '解锁';

  @override
  String get lock => '立即锁定';

  @override
  String get bio => '生物识别';

  @override
  String get bioPrompt => '请验证身份以访问 Vaultra';

  @override
  String get bioError => '验证已取消或不可用，请检查设备解锁设置后重试。';

  @override
  String get mismatch => '两次输入不一致。';

  @override
  String get authError => '密码错误，请重试。';

  @override
  String get wait => '尝试次数过多，请稍后重试。';

  @override
  String get weak => '请检查密码长度和格式。';

  @override
  String get backupNow => '立即备份';

  @override
  String get backupHelp => '加密备份可在 Windows 和 Android 之间恢复。请选择你能管理的本地目录。';

  @override
  String get lastBackup => '上次备份';

  @override
  String get never => '尚未备份';

  @override
  String get folder => '备份目录';

  @override
  String get choose => '选择目录';

  @override
  String get auto => '自动备份';

  @override
  String get autoHelp => '每日备份在解锁时执行，错过则下次解锁补做。新增、编辑或删除账户均算变更。';

  @override
  String get off => '关闭';

  @override
  String get daily => '每日';

  @override
  String get changes => '每次变更';

  @override
  String get exportFile => '导出加密备份';

  @override
  String get importFile => '导入备份';

  @override
  String get backupPassword => '备份密码';

  @override
  String get passwordHint =>
      '至少 10 个字符。本机会安全保存此密码，用于快捷和自动备份。请记好密码，在其他设备恢复时需要使用。';

  @override
  String get confirmPassword => '确认密码';

  @override
  String get saved => '备份已保存';

  @override
  String get restored => '备份已导入';

  @override
  String get damaged => '备份损坏或版本不受支持，现有账户未更改。';

  @override
  String get wrongPassword => '密码错误或备份已被篡改，现有账户未更改。';

  @override
  String get merge => '合并';

  @override
  String get mergeHelp => '保留现有账户，只添加 ID 不同的条目。';

  @override
  String get replace => '覆盖';

  @override
  String get replaceHelp => '将替换全部现有账户，请先备份。';

  @override
  String get confirmReplace => '确认覆盖所有账户';

  @override
  String get working => '处理中…';

  @override
  String get appearance => '外观';

  @override
  String get theme => '主题';

  @override
  String get system => '跟随系统';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get style => '配色风格';

  @override
  String get vivid => '鲜明';

  @override
  String get tinted => '染色';

  @override
  String get soft => '柔和';

  @override
  String get monochrome => '单色';

  @override
  String get accent => '主题色';

  @override
  String get blue => '蓝色';

  @override
  String get jade => '青绿';

  @override
  String get indigo => '靛紫';

  @override
  String get rose => '玫红';

  @override
  String get amber => '琥珀';

  @override
  String get language => '语言';

  @override
  String get english => 'English';

  @override
  String get simplified => '简体中文';

  @override
  String get traditional => '繁體中文';

  @override
  String get contributors => '贡献者';

  @override
  String get contributorNames => 'ShiZhongyan';

  @override
  String get license => 'Vaultra · GNU GPL-3.0';

  @override
  String get prism => 'prism_ui · chen08209 及贡献者 · GPL-3.0';

  @override
  String get prismUrl => 'https://github.com/chen08209/prism_ui';

  @override
  String get notices => '第三方声明';

  @override
  String get openSource => '开源许可';

  @override
  String get source => '源代码';

  @override
  String get retry => '重试';

  @override
  String accountCount(String value) {
    return '$value 个账户';
  }

  @override
  String get languageName => '简体中文';

  @override
  String fileBytes(String value) {
    return '$value 字节';
  }

  @override
  String fileKiB(String value) {
    return '$value KiB';
  }

  @override
  String fileMiB(String value) {
    return '$value MiB';
  }

  @override
  String get allLicenses => '依赖许可证';

  @override
  String get pinSize => 'PIN 长度';

  @override
  String get clipboardNote => '若应用已退出或后台无法访问剪贴板，请手动清除。';

  @override
  String get scanTimeout => '尚未识别到二维码。可在下方输入密钥或重新扫描。';

  @override
  String get hello => 'Windows Hello';

  @override
  String get bioStandalone => '打开 Vaultra 时将自动验证。请保留设备解锁方式，以免无法进入。';

  @override
  String get keepFallback => '打开时自动验证，原来的进入密码会保留为备用方式。';

  @override
  String get deviceCredential => '使用设备锁屏凭据';

  @override
  String get displayMode => '主题模式';

  @override
  String get blackMode => '深色背景';

  @override
  String get black => '纯黑';

  @override
  String get standard => '标准';

  @override
  String get navigation => '导航栏样式';

  @override
  String get floating => '悬浮';

  @override
  String get docked => '贴边';

  @override
  String get animation => '标签页切换动画';

  @override
  String get slide => '滑动';

  @override
  String get fade => '淡入淡出';

  @override
  String get glass => '液态玻璃';

  @override
  String get ultra => '超清';

  @override
  String get sidePanel => '侧边栏';

  @override
  String get blur => '背景模糊';

  @override
  String get listIcons => '列表图标';

  @override
  String get filled => '填充图标';

  @override
  String get font => '字体';

  @override
  String get fontDefault => '默认';

  @override
  String get scale => '文本缩放';

  @override
  String get sample => '示例账户';

  @override
  String get themePreview => '实时预览';

  @override
  String get custom => '自定义颜色';

  @override
  String get hexColor => '十六进制色值';

  @override
  String get redChannel => '红';

  @override
  String get greenChannel => '绿';

  @override
  String get blueChannel => '蓝';

  @override
  String get resetColors => '恢复默认色板与配色风格？';

  @override
  String get paletteHelp => '长按或右键点击颜色可编辑或删除。';

  @override
  String get wallpaper => '壁纸取色';

  @override
  String get wallpaperError => '暂时无法获取壁纸颜色，请选择本地图片或重试。';

  @override
  String get background => '背景色';

  @override
  String get matchTheme => '跟随主题';

  @override
  String get fromImage => '从图片取色';

  @override
  String get wallpaperHelp => '跟随系统壁纸配色。无法获取时可从本地图片取色，仅保存色值。';

  @override
  String get fontSearch => '搜索字体';

  @override
  String get noFonts => '没有匹配的字体';

  @override
  String get hue => '色相';

  @override
  String get demoCode => '482 615';

  @override
  String get demoCodeAlt => '036 954';

  @override
  String get refreshColor => '刷新壁纸颜色';

  @override
  String get autoTheme => '自动';

  @override
  String get solid => '纯色';

  @override
  String get photoColor => '图片颜色';

  @override
  String get typography => '字体与字号';

  @override
  String version(String value) {
    return '版本 $value';
  }

  @override
  String setupStep(String value) {
    return '第 $value 步，共 4 步';
  }

  @override
  String get setupTheme => '选择你的外观';

  @override
  String get setupThemeHelp => '预览喜欢的配色与显示效果，之后可随时在设置中调整。';

  @override
  String get setupSecurityHelp => '选择打开 Vaultra 时的验证方式，也可以暂不设置。';

  @override
  String get setupPreferences => '使用偏好';

  @override
  String get setupPreferencesHelp => '选择是否连接 GitHub 检查更新，并设置隐私与备份偏好。';

  @override
  String get setupAccountHelp => '使用网站安全设置中的验证密钥或二维码，也可以从备份恢复。';

  @override
  String get welcomeTitle => '欢迎使用 Vaultra';

  @override
  String get welcomeIntro => '设置主题和应用锁，添加第一个账户。\n也可以先跳过，稍后再设置。';

  @override
  String get startSetup => '开始配置';

  @override
  String get skipWelcome => '跳过';

  @override
  String get skipAll => '跳过全部';

  @override
  String get skipStep => '跳过此步';

  @override
  String get finishSetup => '进入首页';

  @override
  String get moreTheme => '更多外观设置';

  @override
  String get noLock => '暂不开启应用锁';

  @override
  String get restoreSetup => '从备份恢复';

  @override
  String get updates => '应用更新';

  @override
  String get checkUpdate => '检查更新';

  @override
  String get autoUpdate => '自动检查更新';

  @override
  String get updateChannel => '更新渠道';

  @override
  String get stableChannel => '正式版';

  @override
  String get previewChannel => '包含预发布版';

  @override
  String get updatePrivacy =>
      '开启后仅在解锁时连接 GitHub，每 12 小时最多自动检查一次。不发送账户、密钥或验证码，下载前会征得你的同意。';

  @override
  String get checkingUpdate => '正在检查 GitHub…';

  @override
  String get noUpdate => '已是最新版本。';

  @override
  String get updateFailed => '无法连接 GitHub 或读取版本信息，请稍后重试。';

  @override
  String newUpdate(String value) {
    return '发现新版本 $value';
  }

  @override
  String get downloadUpdate => '下载更新';

  @override
  String get installUpdate => '安装更新';

  @override
  String get restartUpdate => '安装并重启';

  @override
  String get updateVerified => '已验证签名和 SHA256。';

  @override
  String get invalidUpdate => '更新文件验证失败，已停止安装。';

  @override
  String get updateDownloadError => '下载失败，请检查网络连接和可用空间。';

  @override
  String get updateInstallError => '无法启动安装程序，请重试。';

  @override
  String get allowInstall => '请在系统设置中允许 Vaultra 安装应用，返回后再次点击「安装更新」。';

  @override
  String get ignoreUpdate => '跳过此版本';

  @override
  String get viewRelease => '在 GitHub 查看';

  @override
  String get portableHelp => '将验证过的 ZIP 解压到新目录，退出 Vaultra 后运行新版。账户数据保存在用户目录中。';

  @override
  String get savePackage => '保存 ZIP';

  @override
  String get packageSaved => '更新文件已保存。';

  @override
  String get missingPackage => '此版本没有适用于当前设备的签名更新包。';

  @override
  String get setupLockHelp => '启用应用锁后，启动应用或从后台返回时需要验证身份。之后可在「安全」中更改。';

  @override
  String get setupRestoreHelp => '选择 .vaultra 文件，输入备份密码。';

  @override
  String get desktopFeatures => '桌面端增强';

  @override
  String get trayEnabled => '启用系统托盘常驻';

  @override
  String get trayHelp =>
      '关闭窗口后继续运行。左键点击托盘图标查看常用账户，右键打开菜单。Windows 11 可将图标从溢出区拖到任务栏通知区域。';

  @override
  String get trayMask => '小窗内隐藏验证码，点击后显示';

  @override
  String get trayMaskHelp => '点击账户或复制按钮时复制验证码，并显示 5 秒。';

  @override
  String get autoStart => '开机自动启动';

  @override
  String get silentStart => '静默启动到托盘';

  @override
  String get silentNeeds => '请先开启开机自动启动和系统托盘常驻。';

  @override
  String get silentFirst =>
      '启用后的第一次启动仍会显示主窗口。之后登录 Windows 时只显示托盘图标，手动启动仍会打开主窗口。';

  @override
  String get showMain => '显示主窗口';

  @override
  String get hideMain => '隐藏主窗口';

  @override
  String get exitApp => '退出 Vaultra';

  @override
  String get trayEmpty => '还没有常用账户';

  @override
  String get trayEmptyHelp => '在首页将账户设为常用，即可在这里快速复制验证码。';

  @override
  String get desktopError => '无法应用此桌面设置，请检查 Windows 权限后重试。';

  @override
  String get trayUnlock => '解锁常用账户';

  @override
  String get trayWithoutAuth => '托盘访问免验证';

  @override
  String get trayAuthWarning => '应用锁定时，任何使用此电脑的人都能从托盘查看和复制常用验证码。主窗口仍需解锁。';

  @override
  String get trayAuthNeeds => '请先开启系统托盘常驻和应用锁。';

  @override
  String get trayAuthScope => '仅解锁本次小窗，主窗口保持锁定。';

  @override
  String get trayCopied => '已复制';

  @override
  String get importExternal => '从外部应用导入';

  @override
  String get chooseApp => '选择应用';

  @override
  String get chooseAppHint => '选择你正在使用的验证器，按指引导出并导入。';

  @override
  String get importFilePick => '选择备份文件';

  @override
  String get importImage => '选择二维码图片';

  @override
  String get importManual => '手动输入';

  @override
  String get importPreview => '导入预览';

  @override
  String get importAction => '确认导入';

  @override
  String get importPrivacy => '文件仅在本机读取。请妥善保管导出文件，核对验证码后删除未加密的副本。';

  @override
  String get importMerge => '保留现有账户。密钥、算法、位数和周期均相同的条目将跳过。';

  @override
  String importStatus(String count, String skipped) {
    return '将导入 $count 个账户，跳过 $skipped 个重复项';
  }

  @override
  String importDone(String count, String skipped) {
    return '已导入 $count 个账户，已跳过 $skipped 个重复项';
  }

  @override
  String importRowError(String row, String reason) {
    return '第 $row 项 · $reason';
  }

  @override
  String importIssues(String count) {
    return '无法导入 $count 项';
  }

  @override
  String get importExisting => '已在 Vaultra 中';

  @override
  String get importEmpty => '没有找到有效的时间型验证码账户。';

  @override
  String get importUnsupported => '不支持此验证码类型。请选择 TOTP 或 Steam 账户。';

  @override
  String get importFormat => '格式不支持，请选择指引中的文件或二维码。';

  @override
  String get importPlainAegis => '请先在 Aegis 中导出未加密的 JSON 文件。';

  @override
  String get importPlain => '暂不支持这种加密格式，请先导出未加密的 JSON、CSV 或 OTPAuth 链接列表。';

  @override
  String get importSize => '请选择不超过 16 MiB 且最多含 10,000 个条目的文件。';

  @override
  String get importResources => '解密所需的内存或计算量超出限制，请改用未加密导出。';

  @override
  String get importPass => '导出密码';

  @override
  String get importPassHint => '请输入在源应用中设置的导出密码。密码仅用于本次解密，不会保存。';

  @override
  String get importUnlock => '解密并预览';

  @override
  String importBatch(String count, String total) {
    return '已读取 $count / $total 张二维码，请继续读取同一批次的剩余二维码。';
  }

  @override
  String get importBatchOther => '这张二维码不属于当前批次，请继续读取原批次或重新开始。';

  @override
  String get importBatchRepeat => '已读取过这张二维码，请选择下一张。';

  @override
  String get importRestart => '重新开始';

  @override
  String get importGoogle => 'Google Authenticator';

  @override
  String get importGoogleSummary => '用迁移二维码转移账户。';

  @override
  String get importGoogleGuide => '打开菜单中的“转移账号”，选择“导出账号”，勾选要迁移的账户。';

  @override
  String get importGoogleCamera => '扫描同一批次的所有二维码，或依次选择本机保存的二维码图片。';

  @override
  String get importGoogleNext => '依次选择同一批次的所有二维码图片，每次选择一张。';

  @override
  String get importLastPass => 'LastPass';

  @override
  String get importLastPassSummary => '导入验证器的 JSON 文件。';

  @override
  String get importLastPassGuide =>
      '如有 LastPass Authenticator 的未加密 JSON 导出，请使用该文件。密码库 CSV 不包含独立验证器中的账户。';

  @override
  String get importOnePassword => '1Password';

  @override
  String get importOnePasswordSummary => '从 1PUX 或 CSV 读取验证码。';

  @override
  String get importOnePasswordGuide =>
      '在桌面应用中为账户选择“导出”，保存为 .1pux 或含一次性密码列的 CSV 文件。';

  @override
  String get importAegis => 'Aegis';

  @override
  String get importAegisSummary => '从明文 JSON 读取账户和分组。';

  @override
  String get importAegisGuide =>
      '在设置中打开“导入与导出”，选择“导出保险库”。选择 JSON 格式并关闭本次导出的加密选项。';

  @override
  String get importProton => 'Proton Authenticator';

  @override
  String get importProtonSummary => '读取导出的 OTPAuth 链接。';

  @override
  String get importProtonGuide => '在设置中选择“导出”，保存未加密的 JSON 文件或 OTPAuth 链接列表。';

  @override
  String get importBitwarden => 'Bitwarden';

  @override
  String get importBitwardenSummary => '从密码库读取登录验证码。';

  @override
  String get importBitwardenGuide =>
      '选择“导出密码库”，保存未加密的 JSON 或 CSV。只导入带 TOTP 字段的登录条目。';

  @override
  String get importEnte => 'Ente Auth';

  @override
  String get importEnteSummary => '读取加密或明文导出文件。';

  @override
  String get importEnteGuide => '在“设置”的“数据”中选择“导出验证码”，保存加密导出文件或明文列表。';

  @override
  String get importStratum => 'Stratum (Authenticator Pro)';

  @override
  String get importStratumSummary => '读取 JSON 或 .authpro 备份。';

  @override
  String get importStratumGuide =>
      '打开“备份与恢复”，在本地保存 JSON 文件或使用密码保护的 .authpro 备份。';

  @override
  String get importAndOtp => 'andOTP';

  @override
  String get importAndOtpSummary => '读取 JSON 或 AES 备份。';

  @override
  String get importAndOtpGuide =>
      '在“备份”中创建明文 JSON 或密码加密的 .json.aes 备份。OpenPGP 文件请先转为明文 JSON。';

  @override
  String get importRaivo => 'Raivo OTP';

  @override
  String get importRaivoSummary => '读取 ZIP 或 JSON 导出文件。';

  @override
  String get importRaivoGuide =>
      '如有“导出 OTP 到 ZIP”选项，请保存压缩包，也可在本地解压出 raivo-otp-export.json。';

  @override
  String get importTwoFas => '2FAS';

  @override
  String get importTwoFasSummary => '读取加密或明文 .2fas 备份。';

  @override
  String get importTwoFasGuide =>
      '在设置中打开“2FAS 备份”，导出本地 .2fas 文件。也可使用 OTPAuth 链接列表。';

  @override
  String get importGeneric => '通用 OTPAuth 文件';

  @override
  String get importGenericSummary => '读取 TXT、JSON 或 CSV 文件。';

  @override
  String get importGenericGuide =>
      '每行保存一个 otpauth:// 链接，也可使用链接或账户组成的 JSON 数组，或带 OTP 列的 CSV。';

  @override
  String get importNextFile => '在下方选择文件，在预览中核对账户后再确认导入。';

  @override
  String get importNextVault => '选择该文件或 OTPAuth 链接列表。仅导入验证码和相应的账户信息。';

  @override
  String get importNextEncrypted => '选择文件。如已加密，输入导出时设置的密码即可预览账户。';

  @override
  String get importNextGeneric => '选择文件或二维码图片。如需粘贴链接或填写密钥，请选择“手动输入”。';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class StringsZhTw extends StringsZh {
  StringsZhTw() : super('zh_TW');

  @override
  String get back => '返回';

  @override
  String get cancel => '取消';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get close => '關閉';

  @override
  String get copy => '複製';

  @override
  String get cut => '剪下';

  @override
  String get dialog => '對話框';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get more => '更多';

  @override
  String get noSearchResults => '找不到相符的帳戶';

  @override
  String get paste => '貼上';

  @override
  String get reset => '重設';

  @override
  String get select => '選取';

  @override
  String get search => '搜尋帳戶、發行者或群組';

  @override
  String get selectAll => '全選';

  @override
  String get showLess => '收合';

  @override
  String get showMore => '展開';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get sort => '排序';

  @override
  String get submit => '送出';

  @override
  String get name => 'Vaultra';

  @override
  String get studio => 'SZY 創新工作室';

  @override
  String get repo => 'https://github.com/SZYInnovationStudio/Vaultra';

  @override
  String get codes => '驗證碼';

  @override
  String get backup => '備份';

  @override
  String get settings => '設定';

  @override
  String get about => '關於';

  @override
  String get add => '新增帳戶';

  @override
  String get favorites => '常用帳戶';

  @override
  String get all => '全部帳戶';

  @override
  String get empty => '新增第一個帳戶';

  @override
  String get emptyHelp => '從帳戶的安全設定取得 QR Code 或密鑰，即可在本機產生驗證碼。';

  @override
  String get offline => '僅儲存於本機';

  @override
  String get copied => '已複製驗證碼，45 秒後自動清除';

  @override
  String get manualClear => '已複製驗證碼，使用後請清除剪貼簿。';

  @override
  String seconds(String value) {
    return '$value 秒';
  }

  @override
  String get pin => '置頂';

  @override
  String get unpin => '取消置頂';

  @override
  String get favorite => '設為常用';

  @override
  String get unfavorite => '取消常用';

  @override
  String get edit => '編輯帳戶';

  @override
  String get delete => '刪除帳戶';

  @override
  String get deleteHelp => '請先確認仍有其他登入方式。刪除驗證碼後，網站的雙重驗證仍然有效。';

  @override
  String get save => '儲存';

  @override
  String get scan => '掃描 QR Code';

  @override
  String get photo => '從圖片辨識';

  @override
  String get manual => '手動輸入密鑰';

  @override
  String get cameraHelp => '允許使用相機掃描設定用的 QR Code，影像僅在本機處理。';

  @override
  String get photoHelp => '選擇本機 QR Code 圖片，或在下方輸入密鑰。';

  @override
  String get microsoft =>
      'Microsoft 個人帳戶請選「使用其他驗證器應用程式」。僅支援動態驗證碼，不支援推播核准或數字比對。';

  @override
  String get preview => '確認帳戶資訊';

  @override
  String get key => 'Base32 密鑰或 otpauth:// 連結';

  @override
  String get parse => '解析連結';

  @override
  String get account => '帳戶名稱';

  @override
  String get issuer => '發行者';

  @override
  String get group => '群組';

  @override
  String get algorithm => '演算法';

  @override
  String get digits => '位數';

  @override
  String get period => '週期（秒）';

  @override
  String get sha1 => 'SHA-1';

  @override
  String get sha256 => 'SHA-256';

  @override
  String get sha512 => 'SHA-512';

  @override
  String get steam => 'Steam';

  @override
  String get invalidKey => '請輸入至少 16 個字元的有效 Base32 密鑰。';

  @override
  String get invalidUri => '設定連結無效或發行者不一致。';

  @override
  String get unsupported => '請使用標準 otpauth://totp 設定 QR Code 或密鑰。';

  @override
  String get invalidAccount => '請填寫帳戶名稱。';

  @override
  String get invalidParams => '請檢查帳戶資訊、演算法、位數及週期（1 至 86,400 秒）。';

  @override
  String get cameraError => '無法使用相機，請檢查權限或手動輸入。';

  @override
  String get qrError => '未辨識出 QR Code，請更換圖片或手動輸入。';

  @override
  String get storageError => '無法開啟安全儲存空間，資料未重設。請檢查裝置後重新啟動 Vaultra。';

  @override
  String get fileError => '無法讀寫檔案，請檢查資料夾權限、剩餘空間及 16 MB 大小限制。';

  @override
  String get error => '操作失敗，請再試一次。';

  @override
  String get security => '安全性';

  @override
  String get protect => '保護你的驗證碼';

  @override
  String get protectHelp => '可使用 PIN 或裝置身分驗證保護 Vaultra。';

  @override
  String get skip => '稍後再說';

  @override
  String get enable => '立即設定';

  @override
  String get access => '進入密碼';

  @override
  String get accessHelp => '開啟應用程式或從背景返回時驗證身分。';

  @override
  String get hide => '在背景隱藏內容';

  @override
  String get hideHelp => '同時禁止螢幕截圖和錄影。';

  @override
  String get clear => '45 秒後清除剪貼簿';

  @override
  String get change => '變更解鎖方式';

  @override
  String get pinCode => '數字 PIN';

  @override
  String get pattern => '圖形密碼';

  @override
  String get draw => '請連接至少四個點';

  @override
  String pinHint(String value) {
    return '請輸入 $value 位 PIN';
  }

  @override
  String get again => '再次輸入新密碼';

  @override
  String get current => '請驗證目前的解鎖方式';

  @override
  String get next => '繼續';

  @override
  String get disable => '關閉進入密碼';

  @override
  String get locked => 'Vaultra 已鎖定';

  @override
  String get unlock => '解鎖';

  @override
  String get lock => '立即鎖定';

  @override
  String get bio => '生物辨識';

  @override
  String get bioPrompt => '請驗證身分以存取 Vaultra';

  @override
  String get bioError => '驗證已取消或無法使用，請檢查裝置解鎖設定後重試。';

  @override
  String get mismatch => '兩次輸入不一致。';

  @override
  String get authError => '密碼錯誤，請再試一次。';

  @override
  String get wait => '嘗試次數過多，請稍後再試。';

  @override
  String get weak => '請檢查密碼長度和格式。';

  @override
  String get backupNow => '立即備份';

  @override
  String get backupHelp => '加密備份可在 Windows 和 Android 之間還原。請選擇你能管理的本機資料夾。';

  @override
  String get lastBackup => '上次備份';

  @override
  String get never => '尚未備份';

  @override
  String get folder => '備份資料夾';

  @override
  String get choose => '選擇資料夾';

  @override
  String get auto => '自動備份';

  @override
  String get autoHelp => '每日備份於解鎖時執行，錯過則於下次解鎖補做。新增、編輯或刪除帳戶都算變更。';

  @override
  String get off => '關閉';

  @override
  String get daily => '每日';

  @override
  String get changes => '每次變更';

  @override
  String get exportFile => '匯出加密備份';

  @override
  String get importFile => '匯入備份';

  @override
  String get backupPassword => '備份密碼';

  @override
  String get passwordHint =>
      '至少 10 個字元。本機會安全儲存此密碼，用於快速和自動備份。請記好密碼，在其他裝置還原時需要使用。';

  @override
  String get confirmPassword => '確認密碼';

  @override
  String get saved => '備份已儲存';

  @override
  String get restored => '備份已匯入';

  @override
  String get damaged => '備份損壞或版本不受支援，現有帳戶未變更。';

  @override
  String get wrongPassword => '密碼錯誤或備份已遭修改，現有帳戶未變更。';

  @override
  String get merge => '合併';

  @override
  String get mergeHelp => '保留現有帳戶，只新增 ID 不同的項目。';

  @override
  String get replace => '覆寫';

  @override
  String get replaceHelp => '將取代所有現有帳戶，請先備份。';

  @override
  String get confirmReplace => '確認覆寫所有帳戶';

  @override
  String get working => '處理中…';

  @override
  String get appearance => '外觀';

  @override
  String get theme => '主題';

  @override
  String get system => '跟隨系統';

  @override
  String get light => '淺色';

  @override
  String get dark => '深色';

  @override
  String get style => '配色風格';

  @override
  String get vivid => '鮮明';

  @override
  String get tinted => '著色';

  @override
  String get soft => '柔和';

  @override
  String get monochrome => '單色';

  @override
  String get accent => '主題色';

  @override
  String get blue => '藍色';

  @override
  String get jade => '青綠';

  @override
  String get indigo => '靛紫';

  @override
  String get rose => '玫紅';

  @override
  String get amber => '琥珀';

  @override
  String get language => '語言';

  @override
  String get english => 'English';

  @override
  String get simplified => '简体中文';

  @override
  String get traditional => '繁體中文';

  @override
  String get contributors => '貢獻者';

  @override
  String get contributorNames => 'ShiZhongyan';

  @override
  String get license => 'Vaultra · GNU GPL-3.0';

  @override
  String get prism => 'prism_ui · chen08209 及貢獻者 · GPL-3.0';

  @override
  String get prismUrl => 'https://github.com/chen08209/prism_ui';

  @override
  String get notices => '第三方聲明';

  @override
  String get openSource => '開源授權';

  @override
  String get source => '原始碼';

  @override
  String get retry => '再試一次';

  @override
  String accountCount(String value) {
    return '$value 個帳戶';
  }

  @override
  String get languageName => '繁體中文';

  @override
  String fileBytes(String value) {
    return '$value 位元組';
  }

  @override
  String fileKiB(String value) {
    return '$value KiB';
  }

  @override
  String fileMiB(String value) {
    return '$value MiB';
  }

  @override
  String get allLicenses => '相依套件授權';

  @override
  String get pinSize => 'PIN 長度';

  @override
  String get clipboardNote => '若應用程式已關閉或在背景無法存取剪貼簿，請手動清除。';

  @override
  String get scanTimeout => '尚未辨識到 QR Code。可於下方輸入密鑰或重新掃描。';

  @override
  String get hello => 'Windows Hello';

  @override
  String get bioStandalone => '開啟 Vaultra 時將自動驗證。請保留裝置解鎖方式，以免無法存取。';

  @override
  String get keepFallback => '開啟時自動驗證，原本的進入密碼會保留為備用方式。';

  @override
  String get deviceCredential => '使用裝置螢幕鎖定';

  @override
  String get displayMode => '主題模式';

  @override
  String get blackMode => '深色背景';

  @override
  String get black => '純黑';

  @override
  String get standard => '標準';

  @override
  String get navigation => '導覽列樣式';

  @override
  String get floating => '浮動';

  @override
  String get docked => '固定';

  @override
  String get animation => '標籤頁切換動畫';

  @override
  String get slide => '滑動';

  @override
  String get fade => '淡入淡出';

  @override
  String get glass => '液態玻璃';

  @override
  String get ultra => '超清';

  @override
  String get sidePanel => '側邊欄';

  @override
  String get blur => '背景模糊';

  @override
  String get listIcons => '列表圖示';

  @override
  String get filled => '填滿圖示';

  @override
  String get font => '字型';

  @override
  String get fontDefault => '預設';

  @override
  String get scale => '文字縮放';

  @override
  String get sample => '範例帳戶';

  @override
  String get themePreview => '即時預覽';

  @override
  String get custom => '自訂顏色';

  @override
  String get hexColor => '十六進位色碼';

  @override
  String get redChannel => '紅';

  @override
  String get greenChannel => '綠';

  @override
  String get blueChannel => '藍';

  @override
  String get resetColors => '恢復預設色盤與配色風格？';

  @override
  String get paletteHelp => '長按或按右鍵可編輯或刪除顏色。';

  @override
  String get wallpaper => '桌布取色';

  @override
  String get wallpaperError => '暫時無法取得桌布色彩，請選擇本機圖片或重試。';

  @override
  String get background => '背景色';

  @override
  String get matchTheme => '跟隨主題';

  @override
  String get fromImage => '從圖片取色';

  @override
  String get wallpaperHelp => '跟隨系統桌布配色。無法取得時可從本機圖片取色，僅儲存色值。';

  @override
  String get fontSearch => '搜尋字型';

  @override
  String get noFonts => '沒有符合的字型';

  @override
  String get hue => '色相';

  @override
  String get demoCode => '482 615';

  @override
  String get demoCodeAlt => '036 954';

  @override
  String get refreshColor => '重新取得桌布色彩';

  @override
  String get autoTheme => '自動';

  @override
  String get solid => '純色';

  @override
  String get photoColor => '圖片顏色';

  @override
  String get typography => '字型與大小';

  @override
  String version(String value) {
    return '版本 $value';
  }

  @override
  String setupStep(String value) {
    return '第 $value 步，共 4 步';
  }

  @override
  String get setupTheme => '選擇你的外觀';

  @override
  String get setupThemeHelp => '預覽喜歡的配色與顯示效果，之後可隨時在設定中調整。';

  @override
  String get setupSecurityHelp => '選擇開啟 Vaultra 時的驗證方式，也可以暫不設定。';

  @override
  String get setupPreferences => '使用偏好';

  @override
  String get setupPreferencesHelp => '選擇是否連線至 GitHub 檢查更新，並設定隱私與備份偏好。';

  @override
  String get setupAccountHelp => '使用網站安全性設定中的驗證密鑰或 QR 碼，也可以從備份還原。';

  @override
  String get welcomeTitle => '歡迎使用 Vaultra';

  @override
  String get welcomeIntro => '設定主題和應用程式鎖，加入第一個帳戶。\n也可以先略過，稍後再設定。';

  @override
  String get startSetup => '開始設定';

  @override
  String get skipWelcome => '略過';

  @override
  String get skipAll => '略過全部';

  @override
  String get skipStep => '略過此步';

  @override
  String get finishSetup => '進入首頁';

  @override
  String get moreTheme => '更多外觀設定';

  @override
  String get noLock => '暫不啟用應用程式鎖';

  @override
  String get restoreSetup => '從備份還原';

  @override
  String get updates => '應用程式更新';

  @override
  String get checkUpdate => '檢查更新';

  @override
  String get autoUpdate => '自動檢查更新';

  @override
  String get updateChannel => '更新管道';

  @override
  String get stableChannel => '正式版';

  @override
  String get previewChannel => '包含預發佈版';

  @override
  String get updatePrivacy =>
      '開啟後僅在解鎖時連線至 GitHub，每 12 小時最多自動檢查一次。不傳送帳戶、密鑰或驗證碼，下載前會徵得你的同意。';

  @override
  String get checkingUpdate => '正在檢查 GitHub…';

  @override
  String get noUpdate => '已是最新版本。';

  @override
  String get updateFailed => '無法連線至 GitHub 或讀取版本資訊，請稍後再試。';

  @override
  String newUpdate(String value) {
    return '發現新版本 $value';
  }

  @override
  String get downloadUpdate => '下載更新';

  @override
  String get installUpdate => '安裝更新';

  @override
  String get restartUpdate => '安裝並重新啟動';

  @override
  String get updateVerified => '已驗證簽章和 SHA256。';

  @override
  String get invalidUpdate => '更新檔案驗證失敗，已停止安裝。';

  @override
  String get updateDownloadError => '下載失敗，請檢查網路連線和可用空間。';

  @override
  String get updateInstallError => '無法啟動安裝程式，請重試。';

  @override
  String get allowInstall => '請在系統設定中允許 Vaultra 安裝應用程式，返回後再次點選「安裝更新」。';

  @override
  String get ignoreUpdate => '略過此版本';

  @override
  String get viewRelease => '在 GitHub 檢視';

  @override
  String get portableHelp =>
      '將驗證過的 ZIP 解壓縮到新目錄，結束 Vaultra 後執行新版。帳戶資料儲存在使用者目錄中。';

  @override
  String get savePackage => '儲存 ZIP';

  @override
  String get packageSaved => '更新檔案已儲存。';

  @override
  String get missingPackage => '此版本沒有適用於目前裝置的簽章更新套件。';

  @override
  String get setupLockHelp => '啟用應用程式鎖後，開啟應用程式或從背景返回時需要驗證身分。之後可在「安全性」中變更。';

  @override
  String get setupRestoreHelp => '選擇 .vaultra 檔案，輸入備份密碼。';

  @override
  String get desktopFeatures => '桌面端增強';

  @override
  String get trayEnabled => '啟用系統匣常駐';

  @override
  String get trayHelp =>
      '關閉視窗後繼續執行。左鍵點選系統匣圖示查看常用帳戶，右鍵開啟選單。Windows 11 可將圖示從溢位區拖到工作列通知區域。';

  @override
  String get trayMask => '在小視窗隱藏驗證碼，點選後顯示';

  @override
  String get trayMaskHelp => '點選帳戶或複製按鈕時複製驗證碼，並顯示 5 秒。';

  @override
  String get autoStart => '開機自動啟動';

  @override
  String get silentStart => '靜默啟動至系統匣';

  @override
  String get silentNeeds => '請先開啟開機自動啟動和系統匣常駐。';

  @override
  String get silentFirst =>
      '啟用後第一次啟動仍會顯示主視窗。之後登入 Windows 時只顯示系統匣圖示，手動啟動仍會開啟主視窗。';

  @override
  String get showMain => '顯示主視窗';

  @override
  String get hideMain => '隱藏主視窗';

  @override
  String get exitApp => '結束 Vaultra';

  @override
  String get trayEmpty => '尚無常用帳戶';

  @override
  String get trayEmptyHelp => '在首頁將帳戶設為常用，即可在這裡快速複製驗證碼。';

  @override
  String get desktopError => '無法套用此桌面設定，請檢查 Windows 權限後重試。';

  @override
  String get trayUnlock => '解鎖常用帳戶';

  @override
  String get trayWithoutAuth => '存取系統匣免驗證';

  @override
  String get trayAuthWarning => '應用程式鎖定時，任何使用此電腦的人都能從系統匣查看和複製常用驗證碼。主視窗仍需解鎖。';

  @override
  String get trayAuthNeeds => '請先啟用系統匣常駐和應用程式鎖。';

  @override
  String get trayAuthScope => '僅解鎖本次小視窗，主視窗保持鎖定。';

  @override
  String get trayCopied => '已複製';

  @override
  String get importExternal => '從外部應用匯入';

  @override
  String get chooseApp => '選擇應用';

  @override
  String get chooseAppHint => '選擇你正在使用的驗證器，依照指引匯出並匯入。';

  @override
  String get importFilePick => '選擇備份檔案';

  @override
  String get importImage => '選擇 QR 碼圖片';

  @override
  String get importManual => '手動輸入';

  @override
  String get importPreview => '匯入預覽';

  @override
  String get importAction => '確認匯入';

  @override
  String get importPrivacy => '檔案僅在本機讀取。請妥善保管匯出檔案，核對驗證碼後刪除未加密的副本。';

  @override
  String get importMerge => '保留現有帳戶。密鑰、演算法、位數和週期均相同的項目將略過。';

  @override
  String importStatus(String count, String skipped) {
    return '將匯入 $count 個帳戶，略過 $skipped 個重複項目';
  }

  @override
  String importDone(String count, String skipped) {
    return '已匯入 $count 個帳戶，已略過 $skipped 個重複項目';
  }

  @override
  String importRowError(String row, String reason) {
    return '第 $row 項 · $reason';
  }

  @override
  String importIssues(String count) {
    return '無法匯入 $count 項';
  }

  @override
  String get importExisting => '已在 Vaultra 中';

  @override
  String get importEmpty => '找不到有效的時間型驗證碼帳戶。';

  @override
  String get importUnsupported => '不支援此驗證碼類型。請選擇 TOTP 或 Steam 帳戶。';

  @override
  String get importFormat => '格式不支援，請選擇指引中的檔案或 QR 碼。';

  @override
  String get importPlainAegis => '請先在 Aegis 中匯出未加密的 JSON 檔案。';

  @override
  String get importPlain => '暫不支援這種加密格式，請先匯出未加密的 JSON、CSV 或 OTPAuth 連結清單。';

  @override
  String get importSize => '請選擇不超過 16 MiB 且最多含 10,000 個項目的檔案。';

  @override
  String get importResources => '解密所需的記憶體或計算量超出限制，請改用未加密匯出。';

  @override
  String get importPass => '匯出密碼';

  @override
  String get importPassHint => '請輸入在來源應用中設定的匯出密碼。密碼僅用於本次解密，不會儲存。';

  @override
  String get importUnlock => '解密並預覽';

  @override
  String importBatch(String count, String total) {
    return '已讀取 $count / $total 張 QR 碼，請繼續讀取同一批次的其餘 QR 碼。';
  }

  @override
  String get importBatchOther => '這張 QR 碼不屬於目前批次，請繼續讀取原批次或重新開始。';

  @override
  String get importBatchRepeat => '已讀取過這張 QR 碼，請選擇下一張。';

  @override
  String get importRestart => '重新開始';

  @override
  String get importGoogle => 'Google Authenticator';

  @override
  String get importGoogleSummary => '用遷移 QR 碼轉移帳戶。';

  @override
  String get importGoogleGuide => '開啟選單中的「轉移帳戶」，選擇「匯出帳戶」，勾選要遷移的帳戶。';

  @override
  String get importGoogleCamera => '掃描同一批次的所有 QR 碼，或依序選擇本機儲存的 QR 碼圖片。';

  @override
  String get importGoogleNext => '依序選擇同一批次的所有 QR 碼圖片，每次選擇一張。';

  @override
  String get importLastPass => 'LastPass';

  @override
  String get importLastPassSummary => '匯入驗證器的 JSON 檔案。';

  @override
  String get importLastPassGuide =>
      '如有 LastPass Authenticator 的未加密 JSON 匯出，請使用該檔案。密碼庫 CSV 不含獨立驗證器中的帳戶。';

  @override
  String get importOnePassword => '1Password';

  @override
  String get importOnePasswordSummary => '從 1PUX 或 CSV 讀取驗證碼。';

  @override
  String get importOnePasswordGuide =>
      '在桌面應用中為帳戶選擇「匯出」，儲存為 .1pux 或含一次性密碼欄的 CSV 檔案。';

  @override
  String get importAegis => 'Aegis';

  @override
  String get importAegisSummary => '從明文 JSON 讀取帳戶和群組。';

  @override
  String get importAegisGuide =>
      '在設定中開啟「匯入與匯出」，選擇「匯出保險庫」。選擇 JSON 格式並關閉本次匯出的加密選項。';

  @override
  String get importProton => 'Proton Authenticator';

  @override
  String get importProtonSummary => '讀取匯出的 OTPAuth 連結。';

  @override
  String get importProtonGuide => '在設定中選擇「匯出」，儲存未加密的 JSON 檔案或 OTPAuth 連結清單。';

  @override
  String get importBitwarden => 'Bitwarden';

  @override
  String get importBitwardenSummary => '從密碼庫讀取登入驗證碼。';

  @override
  String get importBitwardenGuide =>
      '選擇「匯出密碼庫」，儲存未加密的 JSON 或 CSV。僅匯入含 TOTP 欄位的登入項目。';

  @override
  String get importEnte => 'Ente Auth';

  @override
  String get importEnteSummary => '讀取加密或明文匯出檔案。';

  @override
  String get importEnteGuide => '在「設定」的「資料」中選擇「匯出驗證碼」，儲存加密匯出檔案或明文清單。';

  @override
  String get importStratum => 'Stratum (Authenticator Pro)';

  @override
  String get importStratumSummary => '讀取 JSON 或 .authpro 備份。';

  @override
  String get importStratumGuide =>
      '開啟「備份與還原」，在本機儲存 JSON 檔案或受密碼保護的 .authpro 備份。';

  @override
  String get importAndOtp => 'andOTP';

  @override
  String get importAndOtpSummary => '讀取 JSON 或 AES 備份。';

  @override
  String get importAndOtpGuide =>
      '在「備份」中建立明文 JSON 或密碼加密的 .json.aes 備份。OpenPGP 檔案請先轉為明文 JSON。';

  @override
  String get importRaivo => 'Raivo OTP';

  @override
  String get importRaivoSummary => '讀取 ZIP 或 JSON 匯出檔案。';

  @override
  String get importRaivoGuide =>
      '如有「匯出 OTP 到 ZIP」選項，請儲存壓縮檔，也可在本機解壓縮取得 raivo-otp-export.json。';

  @override
  String get importTwoFas => '2FAS';

  @override
  String get importTwoFasSummary => '讀取加密或明文 .2fas 備份。';

  @override
  String get importTwoFasGuide =>
      '在設定中開啟「2FAS 備份」，匯出本機 .2fas 檔案。也可使用 OTPAuth 連結清單。';

  @override
  String get importGeneric => '通用 OTPAuth 檔案';

  @override
  String get importGenericSummary => '讀取 TXT、JSON 或 CSV 檔案。';

  @override
  String get importGenericGuide =>
      '每行儲存一個 otpauth:// 連結，也可使用連結或帳戶組成的 JSON 陣列，或含 OTP 欄的 CSV。';

  @override
  String get importNextFile => '在下方選擇檔案，在預覽中核對帳戶後再確認匯入。';

  @override
  String get importNextVault => '選擇該檔案或 OTPAuth 連結清單。僅匯入驗證碼和對應的帳戶資訊。';

  @override
  String get importNextEncrypted => '選擇檔案。如已加密，輸入匯出時設定的密碼即可預覽帳戶。';

  @override
  String get importNextGeneric => '選擇檔案或 QR 碼圖片。如需貼上連結或填寫密鑰，請選擇「手動輸入」。';
}
