// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get close => 'Close';

  @override
  String get copy => 'Copy';

  @override
  String get cut => 'Cut';

  @override
  String get dialog => 'Dialog';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get more => 'More';

  @override
  String get noSearchResults => 'No matching accounts';

  @override
  String get paste => 'Paste';

  @override
  String get reset => 'Reset';

  @override
  String get select => 'Select';

  @override
  String get search => 'Search accounts, issuers or groups';

  @override
  String get selectAll => 'Select all';

  @override
  String get showLess => 'Show less';

  @override
  String get showMore => 'Show more';

  @override
  String get showPassword => 'Show password';

  @override
  String get sort => 'Sort';

  @override
  String get submit => 'Submit';

  @override
  String get name => 'Vaultra';

  @override
  String get studio => 'SZY Innovation Studio';

  @override
  String get repo => 'https://github.com/SZYInnovationStudio/Vaultra';

  @override
  String get codes => 'Codes';

  @override
  String get backup => 'Backups';

  @override
  String get settings => 'Settings';

  @override
  String get about => 'About';

  @override
  String get add => 'Add account';

  @override
  String get favorites => 'Favorites';

  @override
  String get all => 'All accounts';

  @override
  String get empty => 'Add your first account';

  @override
  String get emptyHelp =>
      'Scan a setup QR code or enter the secret key from your account’s security settings.';

  @override
  String get offline => 'Stored on this device';

  @override
  String get copied => 'Code copied · clears in 45 seconds';

  @override
  String get manualClear => 'Code copied. Clear your clipboard after use.';

  @override
  String seconds(String value) {
    return '${value}s';
  }

  @override
  String get pin => 'Pin to top';

  @override
  String get unpin => 'Unpin';

  @override
  String get favorite => 'Favorite';

  @override
  String get unfavorite => 'Remove from favorites';

  @override
  String get edit => 'Edit account';

  @override
  String get delete => 'Delete account';

  @override
  String get deleteHelp =>
      'Make sure you have another way to sign in. Removing this code does not turn off two-factor authentication on the service.';

  @override
  String get save => 'Save';

  @override
  String get scan => 'Scan a QR code';

  @override
  String get photo => 'Choose QR image';

  @override
  String get manual => 'Enter a key manually';

  @override
  String get cameraHelp =>
      'Allow camera access to scan the setup QR code. Images stay on your device.';

  @override
  String get photoHelp =>
      'Open a local image of your setup QR code or enter your key below.';

  @override
  String get microsoft =>
      'For personal Microsoft accounts, choose “Use a different authenticator app”. Only timed codes are supported. Push approvals and number matching are unavailable.';

  @override
  String get preview => 'Review account';

  @override
  String get key => 'Base32 key or otpauth:// URI';

  @override
  String get parse => 'Read link';

  @override
  String get account => 'Account name';

  @override
  String get issuer => 'Issuer';

  @override
  String get group => 'Group';

  @override
  String get algorithm => 'Algorithm';

  @override
  String get digits => 'Digits';

  @override
  String get period => 'Period in seconds';

  @override
  String get sha1 => 'SHA-1';

  @override
  String get sha256 => 'SHA-256';

  @override
  String get sha512 => 'SHA-512';

  @override
  String get steam => 'Steam';

  @override
  String get invalidKey =>
      'Enter a valid Base32 key of at least 16 characters.';

  @override
  String get invalidUri => 'Invalid setup link or conflicting issuer.';

  @override
  String get unsupported =>
      'Use a standard otpauth://totp setup QR code or key.';

  @override
  String get invalidAccount => 'Enter an account name.';

  @override
  String get invalidParams =>
      'Check the account fields, algorithm, digits and period (1–86,400 seconds).';

  @override
  String get cameraError =>
      'The camera is unavailable. Check permissions or enter a key.';

  @override
  String get qrError =>
      'No readable QR code found. Try another image or enter the key.';

  @override
  String get storageError =>
      'Cannot open secure storage. No data was reset. Check your device and restart Vaultra.';

  @override
  String get fileError =>
      'Could not read or write the file. Check folder access, space and the 16 MB limit.';

  @override
  String get error => 'Operation failed. Please try again.';

  @override
  String get security => 'Security';

  @override
  String get protect => 'Protect your codes';

  @override
  String get protectHelp =>
      'Choose a PIN or use your device’s authentication when you open Vaultra.';

  @override
  String get skip => 'Maybe later';

  @override
  String get enable => 'Set up';

  @override
  String get access => 'App lock';

  @override
  String get accessHelp =>
      'Verify when opening the app or returning from the background.';

  @override
  String get hide => 'Hide in recent apps';

  @override
  String get hideHelp => 'Also blocks screenshots and screen recording.';

  @override
  String get clear => 'Clear clipboard after 45 seconds';

  @override
  String get change => 'Change unlock method';

  @override
  String get pinCode => 'PIN';

  @override
  String get pattern => 'Pattern';

  @override
  String get draw => 'Connect at least four dots';

  @override
  String pinHint(String value) {
    return 'Enter a $value-digit PIN';
  }

  @override
  String get again => 'Confirm your new code';

  @override
  String get current => 'Verify your identity';

  @override
  String get next => 'Continue';

  @override
  String get disable => 'Turn off app lock';

  @override
  String get locked => 'Vaultra is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String get lock => 'Lock now';

  @override
  String get bio => 'Biometrics';

  @override
  String get bioPrompt => 'Verify your identity to access Vaultra';

  @override
  String get bioError =>
      'Verification was canceled or unavailable. Check your device settings and try again.';

  @override
  String get mismatch => 'The two entries do not match.';

  @override
  String get authError => 'Incorrect code. Try again.';

  @override
  String get wait => 'Too many attempts. Wait a moment and try again.';

  @override
  String get weak => 'Check the required length and format.';

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupHelp =>
      'Encrypted backups can be restored on Windows or Android. Choose a local folder you control.';

  @override
  String get lastBackup => 'Last backup';

  @override
  String get never => 'No backup yet';

  @override
  String get folder => 'Backup folder';

  @override
  String get choose => 'Choose folder';

  @override
  String get auto => 'Automatic backups';

  @override
  String get autoHelp =>
      'Daily backups run while unlocked or at the next unlock. Changes include adding, editing and removing accounts.';

  @override
  String get off => 'Off';

  @override
  String get daily => 'Daily';

  @override
  String get changes => 'On change';

  @override
  String get exportFile => 'Export encrypted backup';

  @override
  String get importFile => 'Import backup';

  @override
  String get backupPassword => 'Backup password';

  @override
  String get passwordHint =>
      'Use at least 10 characters. This device stores the password securely for quick and automatic backups. You need it to restore on another device.';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get saved => 'Backup saved';

  @override
  String get restored => 'Backup imported';

  @override
  String get damaged =>
      'Unsupported or damaged backup. No accounts were changed.';

  @override
  String get wrongPassword =>
      'Wrong password or modified backup. No accounts were changed.';

  @override
  String get merge => 'Merge';

  @override
  String get mergeHelp => 'Keep existing accounts and add new account IDs.';

  @override
  String get replace => 'Replace';

  @override
  String get replaceHelp =>
      'All current accounts will be replaced. Back up first.';

  @override
  String get confirmReplace => 'Replace all accounts';

  @override
  String get working => 'Processing…';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get style => 'Color style';

  @override
  String get vivid => 'Vivid';

  @override
  String get tinted => 'Tinted';

  @override
  String get soft => 'Soft';

  @override
  String get monochrome => 'Mono';

  @override
  String get accent => 'Accent color';

  @override
  String get blue => 'Blue';

  @override
  String get jade => 'Jade';

  @override
  String get indigo => 'Indigo';

  @override
  String get rose => 'Rose';

  @override
  String get amber => 'Amber';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get simplified => '简体中文';

  @override
  String get traditional => '繁體中文';

  @override
  String get contributors => 'Contributors';

  @override
  String get contributorNames => 'ShiZhongyan';

  @override
  String get license => 'Vaultra · GNU GPL-3.0';

  @override
  String get prism => 'prism_ui · chen08209 and contributors · GPL-3.0';

  @override
  String get prismUrl => 'https://github.com/chen08209/prism_ui';

  @override
  String get notices => 'Third-party notices';

  @override
  String get openSource => 'Open source';

  @override
  String get source => 'Source code';

  @override
  String get retry => 'Try again';

  @override
  String accountCount(String value) {
    return '$value accounts';
  }

  @override
  String get languageName => 'English';

  @override
  String fileBytes(String value) {
    return '$value bytes';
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
  String get allLicenses => 'Package licenses';

  @override
  String get pinSize => 'PIN length';

  @override
  String get clipboardNote =>
      'If the app is closed or cannot access the clipboard in the background, clear it manually.';

  @override
  String get scanTimeout =>
      'Still waiting for a code? Enter your key below or try scanning again.';

  @override
  String get hello => 'Windows Hello';

  @override
  String get bioStandalone =>
      'Verification starts automatically when you open Vaultra. Keep your device unlock method available or you may lose access.';

  @override
  String get keepFallback =>
      'Verification starts automatically. Your existing app code is kept as a fallback.';

  @override
  String get deviceCredential => 'Use device screen lock';

  @override
  String get displayMode => 'Theme mode';

  @override
  String get blackMode => 'Dark background';

  @override
  String get black => 'Pure black';

  @override
  String get standard => 'Standard';

  @override
  String get navigation => 'Navigation bar style';

  @override
  String get floating => 'Floating';

  @override
  String get docked => 'Docked';

  @override
  String get animation => 'Tab animation';

  @override
  String get slide => 'Slide';

  @override
  String get fade => 'Fade';

  @override
  String get glass => 'Liquid Glass';

  @override
  String get ultra => 'Ultra';

  @override
  String get sidePanel => 'Sidebar';

  @override
  String get blur => 'Blur background';

  @override
  String get listIcons => 'List icons';

  @override
  String get filled => 'Filled icons';

  @override
  String get font => 'Font family';

  @override
  String get fontDefault => 'Default';

  @override
  String get scale => 'Text size';

  @override
  String get sample => 'Sample account';

  @override
  String get themePreview => 'Live preview';

  @override
  String get custom => 'Custom color';

  @override
  String get hexColor => 'Hex color';

  @override
  String get redChannel => 'Red';

  @override
  String get greenChannel => 'Green';

  @override
  String get blueChannel => 'Blue';

  @override
  String get resetColors => 'Reset palette and color style?';

  @override
  String get paletteHelp =>
      'Long press or right-click a color to edit or remove it.';

  @override
  String get wallpaper => 'Wallpaper colors';

  @override
  String get wallpaperError =>
      'No wallpaper color available. Choose a local image or try again.';

  @override
  String get background => 'Background color';

  @override
  String get matchTheme => 'Match theme';

  @override
  String get fromImage => 'Pick from image';

  @override
  String get wallpaperHelp =>
      'Use the current wallpaper color. If unavailable, choose an image. Only the color is saved.';

  @override
  String get fontSearch => 'Search fonts';

  @override
  String get noFonts => 'No matching fonts';

  @override
  String get hue => 'Hue';

  @override
  String get demoCode => '482 615';

  @override
  String get demoCodeAlt => '036 954';

  @override
  String get refreshColor => 'Refresh wallpaper color';

  @override
  String get autoTheme => 'Automatic';

  @override
  String get solid => 'Solid';

  @override
  String get photoColor => 'Image color';

  @override
  String get typography => 'Typography';

  @override
  String version(String value) {
    return 'Version $value';
  }

  @override
  String setupStep(String value) {
    return 'Step $value of 4';
  }

  @override
  String get setupTheme => 'Make Vaultra yours';

  @override
  String get setupThemeHelp =>
      'Preview your theme. You can change these settings at any time.';

  @override
  String get setupSecurityHelp =>
      'Choose how to unlock Vaultra. You can continue without an app lock.';

  @override
  String get setupPreferences => 'Your preferences';

  @override
  String get setupPreferencesHelp =>
      'Choose when to connect to GitHub and how to handle your data.';

  @override
  String get setupAccountHelp =>
      'Use a setup code from your account’s security settings or restore a backup.';

  @override
  String get welcomeTitle => 'Welcome to Vaultra';

  @override
  String get welcomeIntro =>
      'Choose a theme, set up app lock and add your first account. You can skip this and set things up later.';

  @override
  String get startSetup => 'Start setup';

  @override
  String get skipWelcome => 'Skip';

  @override
  String get skipAll => 'Skip all';

  @override
  String get skipStep => 'Skip step';

  @override
  String get finishSetup => 'Open Vaultra';

  @override
  String get moreTheme => 'More appearance settings';

  @override
  String get noLock => 'Leave app lock off';

  @override
  String get restoreSetup => 'Restore a backup';

  @override
  String get updates => 'Updates';

  @override
  String get checkUpdate => 'Check for updates';

  @override
  String get autoUpdate => 'Check automatically';

  @override
  String get updateChannel => 'Update channel';

  @override
  String get stableChannel => 'Stable';

  @override
  String get previewChannel => 'Include prereleases';

  @override
  String get updatePrivacy =>
      'Checks GitHub at most once every 12 hours while unlocked. No accounts, keys or codes are sent. Downloads require your approval.';

  @override
  String get checkingUpdate => 'Checking GitHub…';

  @override
  String get noUpdate => 'You’re up to date.';

  @override
  String get updateFailed =>
      'Cannot reach GitHub or read this release. Try again later.';

  @override
  String newUpdate(String value) {
    return 'Vaultra $value is available';
  }

  @override
  String get downloadUpdate => 'Download update';

  @override
  String get installUpdate => 'Install update';

  @override
  String get restartUpdate => 'Install and restart';

  @override
  String get updateVerified => 'Signature and SHA256 verified.';

  @override
  String get invalidUpdate =>
      'Update verification failed. Installation stopped.';

  @override
  String get updateDownloadError =>
      'Download failed. Check your connection and available space.';

  @override
  String get updateInstallError => 'The installer could not start. Try again.';

  @override
  String get allowInstall =>
      'Allow Vaultra to install apps in system settings, then return here and tap Install update again.';

  @override
  String get ignoreUpdate => 'Skip this version';

  @override
  String get viewRelease => 'View on GitHub';

  @override
  String get portableHelp =>
      'Extract the verified ZIP to a new folder, close Vaultra and run the new copy. Your vault stays in your user profile.';

  @override
  String get savePackage => 'Save ZIP';

  @override
  String get packageSaved => 'Update saved.';

  @override
  String get missingPackage =>
      'There is no compatible signed update for this device.';

  @override
  String get setupLockHelp =>
      'An app lock protects access to your codes. You can change it later in Security.';

  @override
  String get setupRestoreHelp =>
      'Choose a .vaultra file and enter its backup password.';

  @override
  String get desktopFeatures => 'Desktop enhancements';

  @override
  String get trayEnabled => 'Keep Vaultra in the system tray';

  @override
  String get trayHelp =>
      'Keep running when the window closes. Click the tray icon for favorites or right-click for the menu. On Windows 11, you can drag the icon out of the overflow area.';

  @override
  String get trayMask => 'Hide codes in the quick view';

  @override
  String get trayMaskHelp =>
      'Click an account or its copy button to copy and reveal the code for 5 seconds.';

  @override
  String get autoStart => 'Start when I sign in to Windows';

  @override
  String get silentStart => 'Start in the system tray';

  @override
  String get silentNeeds =>
      'Turn on both start at sign-in and the system tray first.';

  @override
  String get silentFirst =>
      'The first launch after enabling this option still opens the main window. Later sign-ins start in the tray. Opening Vaultra manually always shows the main window.';

  @override
  String get showMain => 'Show main window';

  @override
  String get hideMain => 'Hide main window';

  @override
  String get exitApp => 'Exit Vaultra';

  @override
  String get trayEmpty => 'No favorites yet';

  @override
  String get trayEmptyHelp =>
      'Mark an account as a favorite on the home page to copy its code here.';

  @override
  String get desktopError =>
      'Could not apply this setting. Check your Windows permissions and try again.';

  @override
  String get trayUnlock => 'Unlock favorites';

  @override
  String get trayWithoutAuth => 'Skip verification in the tray';

  @override
  String get trayAuthWarning =>
      'Anyone using this PC can view and copy favorite codes while Vaultra is locked. The main window stays locked.';

  @override
  String get trayAuthNeeds => 'Enable the system tray and app lock first.';

  @override
  String get trayAuthScope =>
      'Only this quick view will unlock. The main window stays locked.';

  @override
  String get trayCopied => 'Copied';
}
