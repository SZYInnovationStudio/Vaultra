# Vaultra Windows 桌面端增强

适用 Windows 10 1809 及以上版本、Windows 11。入口位于「设置」中的「桌面端增强」。默认关闭全部开关，关闭主窗口仍会退出。Android 不创建桌面会话，不显示这些选项。

## 改动范围

| 文件 | 用途 |
| --- | --- |
| `lib/main.dart` | 仅在 Windows 主入口初始化桌面会话，主窗口与小窗共用 Prism 主题构建方法 |
| `lib/providers/global_state.dart` | 从首页提取常用账户筛选方法，排序规则保持不变 |
| `lib/ui/home.dart` | 让首页和快捷小窗共用 CodeLine 和倒计时圆环 |
| `lib/ui/settings.dart`、`lib/ui/desktop.dart` | 设置分组、状态持久化、调用既有解锁与复制流程、为小窗提供数据 |
| `lib/ui/quick_view.dart` | 小窗入口、卡片、空状态、按键操作和短暂显示 |
| `lib/l10n/app_zh.arb`、`app_zh_TW.arb`、`app_en.arb` | 简体中文、繁体中文、英文文案 |
| `lib/l10n/strings.dart`、`strings_zh.dart`、`strings_en.dart` | Flutter 生成的本地化代码 |
| `windows/runner/main.cpp`、`flutter_window.cpp`、`flutter_window.h`、`CMakeLists.txt` | 启动分流、重复打开时唤回主窗口、处理消息和构建 |
| `windows/runner/desktop.cpp`、`desktop.h` | 托盘、菜单、窗口可见性、自启和系统锁屏事件 |
| `windows/runner/quick_window.cpp`、`quick_window.h`、`tray_position.h` | 小窗渲染、透明驻留、焦点、DPI 和工作区定位 |
| `windows/runner/window_pipe.cpp`、`window_pipe.h` | 父子进程之间的匿名管道 |
| `windows/vaultra.iss` | 卸载时只清除指向当前安装路径的 Vaultra 自启项 |
| `test/windows_desktop_test.dart`、`windows/tests/tray_position_test.cpp` | Flutter 交互测试和 Win32 定位测试 |
| `README.md`、`README.en.md`、`docs/windows-desktop.md` | 使用和验收说明 |

## 设置与启动

以下键使用现有的 SharedPreferences 存储，类型都是布尔值，缺省值均为 false。

| 键 | 作用 |
| --- | --- |
| `windowsTray` | 关闭主窗口后留在托盘 |
| `windowsTrayMask` | 在小窗中隐藏验证码，点击复制后显示 5 秒 |
| `windowsStartup` | 当前用户登录 Windows 时启动 |
| `windowsSilent` | 登录启动时留在托盘，要求已开启托盘和开机自动启动 |
| `windowsSilentReady` | 内部标记，启用静默后的首次启动已显示主窗口 |

自启使用 [Windows 当前用户 Run 项](https://learn.microsoft.com/en-us/windows/win32/setupapi/run-and-runonce-registry-keys) `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` 下的 `Vaultra` 字符串值，内容为带双引号的可执行文件完整路径和 `--vaultra-login`。手动启动始终显示主窗口。关闭自启或托盘会重置静默选项及首次展示标记。免安装版移动前应先关闭自启，移动后可按需再开启。Windows 的启动应用设置和组织策略也可能限制登录启动。

## 依赖、资源和安全边界

没有新增第三方包或插件，没有新增需要分发的 DLL。项目继续使用 GPL-3.0，原有组件许可见 [第三方声明](../THIRD_PARTY_NOTICES.txt)。Shell32、Advapi32、User32、Dwmapi 和 Wtsapi32 由 Windows 提供，按系统许可使用。托盘、启动项和锁屏通知调用系统 API，额外打包的第三方依赖为 0 字节。

与 v1.3.1 的 Windows x64 免安装版相比，v1.4.0 的 `vaultra.exe` 增加 45.5 KiB，`data/app.so` 增加 32 KiB，合计增加 77.5 KiB。这里统计的是两个未压缩文件的大小差异。

首次打开小窗时，应用按需从同一个可执行文件启动一个辅助进程。这将增加首次打开时间和运行内存。小窗以后在屏外透明驻留，收起时清空卡片内容，关闭托盘常驻或退出主进程时结束。进程隔离避免同一进程内两个 Flutter 引擎在 Windows 上共享图形状态造成的崩溃。

主应用持有账户库和密钥。小窗只接收主题、语言、最多三个常用账户的显示信息及按需请求的当期验证码。父子进程通过继承的匿名管道通信。锁定、关闭或更换小窗会话后，旧请求失效。复制通过 GlobalState.copy 执行，沿用原有复制计数、剪贴板开关和 45 秒内容比对。退出应用会结束剪贴板计时。TOTP 算法、数据库和备份格式都未改动。

## Windows 手动验收

请使用测试账户。首次启用和登录测试建议在独立的 Windows 测试用户下进行。

1. 在全新配置中核对四个开关均关闭。关闭主窗口，确认任务管理器中进程退出。重新打开后，单独开启自启或托盘，检查静默开关仍不可用且提示完整。
2. 开启常驻，点关闭按钮或按 Alt+F4，确认进程保留、主窗口隐藏。Windows 11 可在溢出区查找图标并拖到通知区域。右键分别测试显示、隐藏、退出，再验证设置内的退出入口。隐藏后再次双击程序应恢复同一个主窗口。
3. 没有常用账户时查看小窗空状态。添加四个测试账户并标记为常用，另加一个仅置顶的账户。改变复制次数，核对小窗最多三个账户及顺序与首页未筛选的常用区相同。对照两处的当前验证码、倒计时和过期刷新。
4. 测试左键切换、Esc、点击其他窗口。小窗打开后用方向键或 Tab 选择，回车或空格复制。分别点击整张卡片和复制胶囊。开启隐藏后，确认默认显示六个圆点，选中项复制后显示 5 秒，关闭再打开时恢复隐藏。
5. 开启剪贴板自动清除，复制后等待 45 秒，验证内容清空。再复制一次，在 45 秒内换成其他文本，验证其他文本保留。关闭自动清除后重复测试。
6. 启用 PIN，锁定或关闭到托盘。单击托盘图标，确认先显示原解锁界面。错误 PIN 不得显示任何小窗内容，正确 PIN 应自动打开小窗。打开小窗后锁定 Windows，再回来检查锁定状态。有 Windows Hello 的机器另测取消、失败与原有备用验证。
7. 在 Windows 10 分别把任务栏放到底、顶、左、右。每次检查小窗位置和边界。在多显示器、负坐标、不同 DPI、任务栏自动隐藏及溢出区中重复，观察首次打开和连续开关是否有跳动、残影或越界。
8. 开启托盘、自启、静默，完全退出。注销并重新登录两次，第一次应显示主窗口，第二次应静默。手动打开应恢复主窗口。分别关闭任一前置选项，验证静默自动关闭。卸载安装版时检查对应启动项是否清理。
9. 依次切换简体中文、繁体中文、英文，核对设置文字、依赖提示、托盘右键菜单和空状态。检查明暗主题、140% 字号及窄屏下能否滚动和操作。

## 自动化验证命令

在 Flutter 开发环境运行 `flutter analyze` 和 `flutter test`。在 Visual Studio x64 开发者命令提示符中执行以下命令检查定位计算。

```bat
cl /nologo /std:c++17 /EHsc /DNOMINMAX windows\tests\tray_position_test.cpp /Fo:build\ /Fe:build\tray_position_test.exe
build\tray_position_test.exe
```
