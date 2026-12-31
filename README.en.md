# Vaultra

[简体中文](README.md) | **English**

Vaultra is an offline two-factor authenticator for Windows and Android by **SZY Innovation Studio**. It generates time-based one-time passwords (TOTP) on your device. You can use it without a Vaultra account. Your secrets stay on your device unless you export them. There is no cloud sync. Encrypted backups work on both platforms.

[Release notes](RELEASE_NOTES.md) | [GitHub repository](https://github.com/SZYInnovationStudio/Vaultra) | [GPL-3.0](LICENSE) | [Third-party notices](THIRD_PARTY_NOTICES.txt)

## Installation

| Platform | Requirements | Installation |
| --- | --- | --- |
| Windows x64 | Windows 10 version 1809 or later | Run the installer ending in `-windows-amd64-setup.exe` for the current user, or extract the full `-windows-amd64-portable.zip` archive and run `vaultra.exe`. |
| Android | Android 8.0 or later | Open the package ending in `-android.apk` on your device and follow the system prompts. |

**Migrating from earlier Android builds**　Version 1.3.0 introduces a dedicated release signing certificate. Debug-signed builds from 1.2.0 and earlier cannot be upgraded in place. Export an encrypted backup in the old app and store it outside the app directory. Verify that you can recover the accounts on another trusted device with your backup password. Keep the recovery codes provided by each service. Only then uninstall the old app, install the new version and restore your backup. Uninstalling removes local accounts.

The interface is available in Simplified Chinese, Traditional Chinese and English. Before switching devices, export an encrypted backup and keep its password somewhere safe.

## Windows desktop enhancements

All options under **Settings** > **Desktop enhancements** are off by default. Enable the system tray to keep Vaultra running when you close its window. Click the tray icon for favorites. Click it again, click outside the panel or press Esc to dismiss it. Right-click the icon to show or hide the main window or exit Vaultra. Windows 11 may put the icon in the overflow area. You can drag it into the notification area.

The quick view shares up to three favorites with the home page. Use the arrow keys to select an account and Enter or Space to copy its code. With codes hidden, copying reveals the selected code for five seconds. The existing clipboard clearing preference applies.

Enter your PIN in the quick view when Vaultra is locked. Closing the panel ends that access. Windows Hello uses the system verification prompt. The main window stays locked in both cases.

**Skip verification in the tray** is off by default. Enable the system tray and app lock, then verify your identity to turn it on. Anyone using your Windows session can then view and copy your favorite codes even while the main window is locked. Changing your PIN or sign-in method, disabling app lock or turning off the tray revokes this permission.

Enable both sign-in startup and the system tray to start silently. The first launch after enabling silent startup still shows the main window. Later Windows sign-ins can start in the tray. Opening Vaultra manually always shows the main window. Turn off sign-in startup before moving or deleting a portable copy.

## First-time setup and updates

On first launch, select **Skip** to open the dashboard with default settings. Select **Start setup** to choose your appearance, app lock and preferences, then add an account or restore a backup. Go back, skip a step or go straight to the dashboard. Saved choices take effect immediately. Unconfigured options keep their defaults. Interrupted setup resumes at the last step. Existing installations bypass setup on upgrade.

Open **About** to check GitHub manually or enable **Check automatically**, which is off by default. Automatic checks run at most once every 12 hours while the app is open and unlocked. The default channel offers stable releases. You can include prereleases, postpone an update, skip a version or cancel a download. Update requests expose the IP address and app version to GitHub. They contain no accounts, secrets or codes. TOTP works offline.

- Before installing, Vaultra verifies the Ed25519 signature on the update manifest, target platform, version, size and SHA256. Invalid or missing signatures prevent in-app installation. The Windows installer does not yet have an Authenticode publisher signature. Windows may display a warning on first download.
- The Windows installer defaults to `%LOCALAPPDATA%\Programs\Vaultra`. After confirmation it waits for the app to exit, upgrades it and relaunches it. Uninstalling preserves application data. Portable users can save the ZIP, exit and extract it into a new folder. Both distributions use the same app data for a given Windows user.
- On Android, confirm a download and launch the system installer. If asked to allow installations from Vaultra, grant access, return and tap **Install update** again. You can also download directly from GitHub and verify the source.

## Getting started

1. Enable an authenticator app in the security settings of the service you want to protect. In Vaultra, select **Add account**. On Android, point the camera at the setup QR code. If the camera fails or no code is recognized within 12 seconds of the preview becoming available, the manual entry form opens automatically. On either platform you can also select a local QR image, enter a Base32 secret or paste an `otpauth://totp` URI.
2. Check the account name, issuer, group and code settings. Save the account, then enter the generated code on the service’s website to finish setup. Keep the recovery codes provided by the service. If valid codes are rejected, check your device clock.
3. Select a card to copy the code. Long-press, right-click or open the card menu to pin, mark as a favorite, edit or delete an account. **Favorites** shows up to three entries ranked by copy count. The full list sorts pinned accounts first, then by issuer and account name.
4. Open **Backups** and choose a local folder. Set a separate backup password of at least 10 characters. After the first successful export, you can use **Back up now** or enable automatic backups daily or after changes. Keep a copy off the device and store the password separately.

Vaultra supports [RFC 6238](https://www.rfc-editor.org/rfc/rfc6238) with SHA-1, SHA-256 or SHA-512, 6 or 8 digits, and periods of 1 to 86,400 seconds. Steam mode takes a compatible Base32 shared secret and generates a five-character code every 30 seconds. It cannot extract a secret from the Steam client. HOTP, bulk migration QR codes and push authentication are unsupported.

For a **personal Microsoft account**, select the option to use a different authenticator app and use the compatible QR code or secret it provides. Vaultra generates standard TOTP codes. Microsoft Authenticator push approvals and number matching are unavailable.

## Appearance and navigation

Open **Theme** in **Settings**. The live preview lets you switch tabs using sample digits without reading account secrets. A window narrower than 600 logical pixels uses a bottom bar. At 600 logical pixels and above, the app uses a sidebar.

- Choose System, Light or Dark mode, with an optional pure black background in dark mode. The default accent is blue. Choose from eight presets and four color styles. Use the plus button to add a color with the hue, brightness, saturation or RGB sliders, or enter a hex value. Long-press or right-click a custom color to edit or delete it. Reset restores the default palette and style.
- You can sample both the accent and the background from your wallpaper or a local image. The background follows the theme by default. Pure black takes precedence. Windows samples a static desktop wallpaper locally. Android 8.1 and later use colors supplied by the system. Choose an image if wallpaper colors are unavailable. Vaultra saves only the color.
- In narrow layouts, **Docked** extends the bar background to the bottom edge while keeping controls above the gesture area. **Floating** leaves a small gap above the gesture bar. Choose slide or fade transitions. Liquid Glass has three levels, Off (default), Standard and Ultra. On wide layouts, sidebar blur uses system Mica where supported on Windows and in-app blur elsewhere.
- Choose filled list icons, search system fonts and follow the system text size or adjust it from 80% to 140% in 5% increments. On Windows, the initial window is centered at 921 × 537 logical pixels, capped at 90% of the available work area in each dimension. The minimum size is 380 × 400.

## Data and security

- Drift stores `vault.db` in the application support directory. Issuers, account names, groups and sort metadata are stored in plaintext. Vaultra encrypts each TOTP secret with AES-256-GCM using its account ID as additional authenticated data. Each installation has a random key managed by `flutter_secure_storage` using Android Keystore or [Windows Credential Manager and local encrypted files](https://pub.dev/packages/flutter_secure_storage_windows). Copying the SQLite file alone cannot restore secrets.
- **App lock** is off by default. Choose a 4-, 6-, 8-, 10- or 12-digit PIN, or a nine-dot pattern on Android. Entering the final digit or lifting your finger after drawing a pattern starts verification. An incorrect entry clears automatically. A retry delay starts after five consecutive failures. Setting a new credential requires entering it twice. Changing or turning off the lock requires identity verification.
- In **Settings**, open **Security** to enable Android biometrics or Windows Hello directly, without setting an app PIN first. A system prompt appears on startup, on return from the background and after manual locking. Windows controls which Hello methods are available and may offer the device PIN. Canceling or failing the prompt leaves the app locked.
- When app lock is on, sending the app to the background normally or locking manually takes effect immediately. Brief interruptions such as permission prompts do not lock the app. When Vaultra opens a system picker or requests camera access, return within 60 seconds to continue without unlocking again.
- Switching from a PIN or pattern preserves it as a fallback. Existing Android biometric settings migrate automatically. If you enable biometrics without an app PIN or pattern, Android can offer the system screen lock credential after a failed prompt. Keep your device unlock method available, along with an encrypted backup and its separate password.
- App lock restricts access to the interface. Restoring a backup requires the backup password. Protect your system account, enable device encryption and keep the system updated. App lock cannot prevent malware, privileged access, keylogging or memory inspection on an unlocked system. Verify that you can restore a backup before clearing app data.
- On Android, **Hide in recent apps** is on by default. It uses [FLAG_SECURE](https://developer.android.com/security/fraud-prevention/activities) to restrict screenshots, recordings and task previews independently of app lock. The camera is used only to scan QR codes. No audio is recorded. File access goes through the system picker.
- By default, Vaultra checks the clipboard 45 seconds after copying a code and clears it only if it still contains that code. If background access is unavailable, Vaultra retries when you return. This timer stops when the process exits. Clipboard history and synchronized devices may retain copies.

## Import from another app

Open **Backups** and choose **Import from another app**. Select your authenticator and follow the guide. Both platforms accept files and QR images. Android can also scan with the camera. For a multi-code Google Authenticator export, read every code from the same batch. Review the accounts and any failed rows before confirming.

By default, Merge skips entries with the same key, algorithm, digit count and period. Replace requires a second confirmation and keeps only valid imported accounts. Export passwords are used for this import only. Plaintext exports may include other vault data. Keep them private and delete unneeded copies after checking your codes. See the [supported formats and limits](docs/external-import.md).

## Backup compatibility

A `.vaultra` backup is a UTF-8 JSON file with the format identifier `vaultra-1/pbkdf2-sha256-600000/aes-256-gcm`. Each export derives a 32-byte key from the UTF-8 password and a random 16-byte salt using 600,000 iterations of PBKDF2-HMAC-SHA256. AES-256-GCM uses the format identifier as additional authenticated data. The `salt` and `data` fields are Base64-encoded. The decoded `data` contains a random 12-byte nonce, the ciphertext and a 16-byte authentication tag, in that order.

The encrypted payload includes accounts, original secrets, groups, favorites and pinning metadata. Import checks integrity and validates all fields, then writes in a single transaction and re-encrypts secrets with the destination device’s key. **Merge** keeps local records with the same ID. Accounts added independently can have the same name and different IDs. **Replace** requires a second confirmation. An incorrect password and altered ciphertext both fail authentication. Neither case changes your accounts.

For quick and automatic backups, the device’s secure storage retains the password from the most recent successful export. Export again to change the folder or password. Automatic backups run while Vaultra is open and unlocked. A missed daily backup runs the next time you open or unlock the app. Backups after changes cover additions, edits, deletions and imports. Each export creates a new file. Older files remain until you delete them. The size limit is 16 MiB per file.

## Build and verification

Both platforms share the Flutter interface, TOTP implementation, data model and backup format. The interface uses Flutter widgets and [prism_ui](https://github.com/chen08209/prism_ui). Lightweight settings use `shared_preferences`. The project uses Flutter 3.50.4 and Dart 3.14.4. See [pubspec.lock](pubspec.lock) for dependency versions.

| Target | Build environment |
| --- | --- |
| Windows x64 | Windows 10 version 1809 or later, Visual Studio 2022 with Desktop development with C++, CMake, Windows SDK and MSVC v143 ATL |
| Android | Package `cn.szystudio.vaultra`, minimum API 26, target API 36, JDK 21, Android SDK 36 and NDK 28.2.13676358 |

Use PowerShell 7.4 or later on Windows. Set `JAVA_HOME` and `ANDROID_HOME`, and put Flutter, the JDK and OpenSSL 3 on PATH. Building Android on Windows also needs MSYS2 Bash, GNU Make and diffutils on PATH to build the libsodium sources included with sodium. Run these commands from the project root after setting up your keys.

```powershell
flutter pub get
flutter gen-l10n
dart run build_runner build --build-filter=lib/data/database.g.dart
pwsh -File tool/release-notes.ps1
flutter analyze
flutter test
flutter build windows --release --no-pub
pwsh -File tool/signing.ps1 -Action Android
pwsh -File tool/package.ps1
```

- For each release, update the version heading and both languages in `RELEASE_NOTES.md` first. The script generates a download table below the heading. Packaging also refreshes the table. Use the complete file as the GitHub Release description to include direct links to every asset.
- Only a new distributor should run `pwsh -File tool/signing.ps1 -Action Init` once. Pin the resulting update public key in `lib/data/update_service.dart`. For an independent distribution, change the repository, package name and installer AppId as well. Existing publishers must restore their original keys. Android release builds fail without signing credentials. Use `flutter run` for development. Alternatively configure `storeFile`, `storePassword`, `keyAlias` and `keyPassword` in local `android/key.properties` and run `flutter build apk --release`.
- Private material lives outside the project in `%LOCALAPPDATA%\SZYInnovationStudio\VaultraKeys`. Access is restricted to the current user and Windows DPAPI protects the passwords. Copying this folder alone is insufficient for recovery on another computer. Run `pwsh -File tool/key-recovery.ps1 -Action Export -File X:\VaultraKeys.enc` on protected offline storage. Enter a separate long passphrase at the prompt and keep it separately. To recover into a new key directory, replace `Export` with `Restore`. Use `-Directory` to override the location. Never commit private keys or passwords.
- Keep all of `build/windows/x64/runner/Release` together. Install the Microsoft Visual C++ x64 Redistributable if the runtime is missing. Packaging uses Inno Setup 6.7.3 at `%LOCALAPPDATA%\VaultraDev\InnoSetup\ISCC.exe` by default. Pass `-Compiler` for another path. Put ChineseSimplified.isl and ChineseTraditional.isl from [Inno Setup translations](https://jrsoftware.org/files/istrans/) in the compiler’s Languages directory.
- Packaging collects source from the local Git working tree and writes installers, archives, the signed manifest and checksums under `dist/v<version>/`. It performs no uploads. Future GitHub releases need both `vaultra-update.json` and `vaultra-update.json.sig`, the original package filenames and a version tag starting with `v`. Increment the build number and update the version constants for each release.

- `lib/core` validates secrets and URIs and generates codes. Tests cover all 18 vectors in RFC 6238 Appendix B, QR image files and camera luminance frames with row padding.
- `lib/data` handles Drift, device keys, backup encryption and local files. Android’s MainActivity handles directory permissions and secure window flags.
- `lib/providers` exposes GlobalState through Riverpod. Only visible code widgets refresh every second.
- `lib/ui` contains the adaptive layout and the account, scanner, security, backup, settings and About screens. App glyphs live in `lib/ui/glyphs.dart`.
- `lib/ui/mark.dart` holds the vector paths shared by the About screen and launcher icons. Run `flutter test tool/launcher.dart` to generate Android adaptive, monochrome and density-specific icons, the Windows multi-size ICO, `assets/vaultra.svg`, a 1024-pixel PNG and the favicon assets under `web/`.
- `lib/l10n` uses `app_en.arb` as its template. `app_zh.arb` provides Simplified Chinese (zh-CN) and `app_zh_TW.arb` provides Traditional Chinese (zh-TW). To add a language, create an ARB file, fill in `languageName` and run `flutter gen-l10n`. The language picker reads the generated locales automatically.

Before distribution, use test secrets on the target systems to check camera scanning, denied camera permission, background resume, task previews, biometric cancellation and fallback, folder permissions after reboot, backup transfers in both directions and upgrades with the same signing key. Keep real accounts out of development tests.

## License and credits

Vaultra is distributed under the GNU GPL-3.0. See [LICENSE](LICENSE) for the full text. The interface uses [prism_ui 0.2.0 by chen08209 and contributors](https://github.com/chen08209/prism_ui), also licensed under GPL-3.0. The upstream NOTICE is preserved in the [third-party notices](THIRD_PARTY_NOTICES.txt). The About screen includes the license text and the dependency licenses collected by Flutter.

When distributing the app with this dependency, include the corresponding complete source, build scripts, licenses and copyright notices under GPL-3.0. Check the distribution terms of the target channel and native dependencies before release.

## Contributors

- ShiZhongyan
