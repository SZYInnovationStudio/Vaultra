// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'strings_en.dart';
import 'strings_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Strings
/// returned by `Strings.of(context)`.
///
/// Applications need to include `Strings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Strings.localizationsDelegates,
///   supportedLocales: Strings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Strings.supportedLocales
/// property.
abstract class Strings {
  Strings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Strings of(BuildContext context) {
    return Localizations.of<Strings>(context, Strings)!;
  }

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @cut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cut;

  /// No description provided for @dialog.
  ///
  /// In en, this message translates to:
  /// **'Dialog'**
  String get dialog;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matching accounts'**
  String get noSearchResults;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search accounts, issuers or groups'**
  String get search;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Vaultra'**
  String get name;

  /// No description provided for @studio.
  ///
  /// In en, this message translates to:
  /// **'SZY Innovation Studio'**
  String get studio;

  /// No description provided for @repo.
  ///
  /// In en, this message translates to:
  /// **'https://github.com/SZYInnovationStudio/Vaultra'**
  String get repo;

  /// No description provided for @codes.
  ///
  /// In en, this message translates to:
  /// **'Codes'**
  String get codes;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get backup;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get add;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get all;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'Add your first account'**
  String get empty;

  /// No description provided for @emptyHelp.
  ///
  /// In en, this message translates to:
  /// **'Scan a setup QR code or enter the secret key from your account’s security settings.'**
  String get emptyHelp;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Stored on this device'**
  String get offline;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Code copied · clears in 45 seconds'**
  String get copied;

  /// No description provided for @manualClear.
  ///
  /// In en, this message translates to:
  /// **'Code copied. Clear your clipboard after use.'**
  String get manualClear;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{value}s'**
  String seconds(String value);

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin to top'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @unfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get unfavorite;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get delete;

  /// No description provided for @deleteHelp.
  ///
  /// In en, this message translates to:
  /// **'Make sure you have another way to sign in. Removing this code does not turn off two-factor authentication on the service.'**
  String get deleteHelp;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code'**
  String get scan;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Choose QR image'**
  String get photo;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Enter a key manually'**
  String get manual;

  /// No description provided for @cameraHelp.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access to scan the setup QR code. Images stay on your device.'**
  String get cameraHelp;

  /// No description provided for @photoHelp.
  ///
  /// In en, this message translates to:
  /// **'Open a local image of your setup QR code or enter your key below.'**
  String get photoHelp;

  /// No description provided for @microsoft.
  ///
  /// In en, this message translates to:
  /// **'For personal Microsoft accounts, choose “Use a different authenticator app”. Only timed codes are supported. Push approvals and number matching are unavailable.'**
  String get microsoft;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Review account'**
  String get preview;

  /// No description provided for @key.
  ///
  /// In en, this message translates to:
  /// **'Base32 key or otpauth:// URI'**
  String get key;

  /// No description provided for @parse.
  ///
  /// In en, this message translates to:
  /// **'Read link'**
  String get parse;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get account;

  /// No description provided for @issuer.
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get issuer;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @algorithm.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get algorithm;

  /// No description provided for @digits.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get digits;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period in seconds'**
  String get period;

  /// No description provided for @sha1.
  ///
  /// In en, this message translates to:
  /// **'SHA-1'**
  String get sha1;

  /// No description provided for @sha256.
  ///
  /// In en, this message translates to:
  /// **'SHA-256'**
  String get sha256;

  /// No description provided for @sha512.
  ///
  /// In en, this message translates to:
  /// **'SHA-512'**
  String get sha512;

  /// No description provided for @steam.
  ///
  /// In en, this message translates to:
  /// **'Steam'**
  String get steam;

  /// No description provided for @invalidKey.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Base32 key of at least 16 characters.'**
  String get invalidKey;

  /// No description provided for @invalidUri.
  ///
  /// In en, this message translates to:
  /// **'Invalid setup link or conflicting issuer.'**
  String get invalidUri;

  /// No description provided for @unsupported.
  ///
  /// In en, this message translates to:
  /// **'Use a standard otpauth://totp setup QR code or key.'**
  String get unsupported;

  /// No description provided for @invalidAccount.
  ///
  /// In en, this message translates to:
  /// **'Enter an account name.'**
  String get invalidAccount;

  /// No description provided for @invalidParams.
  ///
  /// In en, this message translates to:
  /// **'Check the account fields, algorithm, digits and period (1–86,400 seconds).'**
  String get invalidParams;

  /// No description provided for @cameraError.
  ///
  /// In en, this message translates to:
  /// **'The camera is unavailable. Check permissions or enter a key.'**
  String get cameraError;

  /// No description provided for @qrError.
  ///
  /// In en, this message translates to:
  /// **'No readable QR code found. Try another image or enter the key.'**
  String get qrError;

  /// No description provided for @storageError.
  ///
  /// In en, this message translates to:
  /// **'Cannot open secure storage. No data was reset. Check your device and restart Vaultra.'**
  String get storageError;

  /// No description provided for @fileError.
  ///
  /// In en, this message translates to:
  /// **'Could not read or write the file. Check folder access, space and the 16 MB limit.'**
  String get fileError;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Operation failed. Please try again.'**
  String get error;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @protect.
  ///
  /// In en, this message translates to:
  /// **'Protect your codes'**
  String get protect;

  /// No description provided for @protectHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN or use your device’s authentication when you open Vaultra.'**
  String get protectHelp;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get skip;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get enable;

  /// No description provided for @access.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get access;

  /// No description provided for @accessHelp.
  ///
  /// In en, this message translates to:
  /// **'Verify when opening the app or returning from the background.'**
  String get accessHelp;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide in recent apps'**
  String get hide;

  /// No description provided for @hideHelp.
  ///
  /// In en, this message translates to:
  /// **'Also blocks screenshots and screen recording.'**
  String get hideHelp;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear clipboard after 45 seconds'**
  String get clear;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change unlock method'**
  String get change;

  /// No description provided for @pinCode.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pinCode;

  /// No description provided for @pattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get pattern;

  /// No description provided for @draw.
  ///
  /// In en, this message translates to:
  /// **'Connect at least four dots'**
  String get draw;

  /// No description provided for @pinHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a {value}-digit PIN'**
  String pinHint(String value);

  /// No description provided for @again.
  ///
  /// In en, this message translates to:
  /// **'Confirm your new code'**
  String get again;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get current;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get next;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Turn off app lock'**
  String get disable;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Vaultra is locked'**
  String get locked;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @lock.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get lock;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Biometrics'**
  String get bio;

  /// No description provided for @bioPrompt.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to access Vaultra'**
  String get bioPrompt;

  /// No description provided for @bioError.
  ///
  /// In en, this message translates to:
  /// **'Verification was canceled or unavailable. Check your device settings and try again.'**
  String get bioError;

  /// No description provided for @mismatch.
  ///
  /// In en, this message translates to:
  /// **'The two entries do not match.'**
  String get mismatch;

  /// No description provided for @authError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect code. Try again.'**
  String get authError;

  /// No description provided for @wait.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get wait;

  /// No description provided for @weak.
  ///
  /// In en, this message translates to:
  /// **'Check the required length and format.'**
  String get weak;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @backupHelp.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backups can be restored on Windows or Android. Choose a local folder you control.'**
  String get backupHelp;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get lastBackup;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get never;

  /// No description provided for @folder.
  ///
  /// In en, this message translates to:
  /// **'Backup folder'**
  String get folder;

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get choose;

  /// No description provided for @auto.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get auto;

  /// No description provided for @autoHelp.
  ///
  /// In en, this message translates to:
  /// **'Daily backups run while unlocked or at the next unlock. Changes include adding, editing and removing accounts.'**
  String get autoHelp;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @changes.
  ///
  /// In en, this message translates to:
  /// **'On change'**
  String get changes;

  /// No description provided for @exportFile.
  ///
  /// In en, this message translates to:
  /// **'Export encrypted backup'**
  String get exportFile;

  /// No description provided for @importFile.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get importFile;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPassword;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters. This device stores the password securely for quick and automatic backups. You need it to restore on another device.'**
  String get passwordHint;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get saved;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Backup imported'**
  String get restored;

  /// No description provided for @damaged.
  ///
  /// In en, this message translates to:
  /// **'Unsupported or damaged backup. No accounts were changed.'**
  String get damaged;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password or modified backup. No accounts were changed.'**
  String get wrongPassword;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @mergeHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep existing accounts and add new account IDs.'**
  String get mergeHelp;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @replaceHelp.
  ///
  /// In en, this message translates to:
  /// **'All current accounts will be replaced. Back up first.'**
  String get replaceHelp;

  /// No description provided for @confirmReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace all accounts'**
  String get confirmReplace;

  /// No description provided for @working.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get working;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @style.
  ///
  /// In en, this message translates to:
  /// **'Color style'**
  String get style;

  /// No description provided for @vivid.
  ///
  /// In en, this message translates to:
  /// **'Vivid'**
  String get vivid;

  /// No description provided for @tinted.
  ///
  /// In en, this message translates to:
  /// **'Tinted'**
  String get tinted;

  /// No description provided for @soft.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get soft;

  /// No description provided for @monochrome.
  ///
  /// In en, this message translates to:
  /// **'Mono'**
  String get monochrome;

  /// No description provided for @accent.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accent;

  /// No description provided for @blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blue;

  /// No description provided for @jade.
  ///
  /// In en, this message translates to:
  /// **'Jade'**
  String get jade;

  /// No description provided for @indigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get indigo;

  /// No description provided for @rose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get rose;

  /// No description provided for @amber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get amber;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @simplified.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get simplified;

  /// No description provided for @traditional.
  ///
  /// In en, this message translates to:
  /// **'繁體中文'**
  String get traditional;

  /// No description provided for @contributors.
  ///
  /// In en, this message translates to:
  /// **'Contributors'**
  String get contributors;

  /// No description provided for @contributorNames.
  ///
  /// In en, this message translates to:
  /// **'ShiZhongyan'**
  String get contributorNames;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'Vaultra · GNU GPL-3.0'**
  String get license;

  /// No description provided for @prism.
  ///
  /// In en, this message translates to:
  /// **'prism_ui · chen08209 and contributors · GPL-3.0'**
  String get prism;

  /// No description provided for @prismUrl.
  ///
  /// In en, this message translates to:
  /// **'https://github.com/chen08209/prism_ui'**
  String get prismUrl;

  /// No description provided for @notices.
  ///
  /// In en, this message translates to:
  /// **'Third-party notices'**
  String get notices;

  /// No description provided for @openSource.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get openSource;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get source;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @accountCount.
  ///
  /// In en, this message translates to:
  /// **'{value} accounts'**
  String accountCount(String value);

  /// No description provided for @languageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// No description provided for @fileBytes.
  ///
  /// In en, this message translates to:
  /// **'{value} bytes'**
  String fileBytes(String value);

  /// No description provided for @fileKiB.
  ///
  /// In en, this message translates to:
  /// **'{value} KiB'**
  String fileKiB(String value);

  /// No description provided for @fileMiB.
  ///
  /// In en, this message translates to:
  /// **'{value} MiB'**
  String fileMiB(String value);

  /// No description provided for @allLicenses.
  ///
  /// In en, this message translates to:
  /// **'Package licenses'**
  String get allLicenses;

  /// No description provided for @pinSize.
  ///
  /// In en, this message translates to:
  /// **'PIN length'**
  String get pinSize;

  /// No description provided for @clipboardNote.
  ///
  /// In en, this message translates to:
  /// **'If the app is closed or cannot access the clipboard in the background, clear it manually.'**
  String get clipboardNote;

  /// No description provided for @scanTimeout.
  ///
  /// In en, this message translates to:
  /// **'Still waiting for a code? Enter your key below or try scanning again.'**
  String get scanTimeout;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Windows Hello'**
  String get hello;

  /// No description provided for @bioStandalone.
  ///
  /// In en, this message translates to:
  /// **'Verification starts automatically when you open Vaultra. Keep your device unlock method available or you may lose access.'**
  String get bioStandalone;

  /// No description provided for @keepFallback.
  ///
  /// In en, this message translates to:
  /// **'Verification starts automatically. Your existing app code is kept as a fallback.'**
  String get keepFallback;

  /// No description provided for @deviceCredential.
  ///
  /// In en, this message translates to:
  /// **'Use device screen lock'**
  String get deviceCredential;

  /// No description provided for @displayMode.
  ///
  /// In en, this message translates to:
  /// **'Theme mode'**
  String get displayMode;

  /// No description provided for @blackMode.
  ///
  /// In en, this message translates to:
  /// **'Dark background'**
  String get blackMode;

  /// No description provided for @black.
  ///
  /// In en, this message translates to:
  /// **'Pure black'**
  String get black;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation bar style'**
  String get navigation;

  /// No description provided for @floating.
  ///
  /// In en, this message translates to:
  /// **'Floating'**
  String get floating;

  /// No description provided for @docked.
  ///
  /// In en, this message translates to:
  /// **'Docked'**
  String get docked;

  /// No description provided for @animation.
  ///
  /// In en, this message translates to:
  /// **'Tab animation'**
  String get animation;

  /// No description provided for @slide.
  ///
  /// In en, this message translates to:
  /// **'Slide'**
  String get slide;

  /// No description provided for @fade.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get fade;

  /// No description provided for @glass.
  ///
  /// In en, this message translates to:
  /// **'Liquid Glass'**
  String get glass;

  /// No description provided for @ultra.
  ///
  /// In en, this message translates to:
  /// **'Ultra'**
  String get ultra;

  /// No description provided for @sidePanel.
  ///
  /// In en, this message translates to:
  /// **'Sidebar'**
  String get sidePanel;

  /// No description provided for @blur.
  ///
  /// In en, this message translates to:
  /// **'Blur background'**
  String get blur;

  /// No description provided for @listIcons.
  ///
  /// In en, this message translates to:
  /// **'List icons'**
  String get listIcons;

  /// No description provided for @filled.
  ///
  /// In en, this message translates to:
  /// **'Filled icons'**
  String get filled;

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font family'**
  String get font;

  /// No description provided for @fontDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get fontDefault;

  /// No description provided for @scale.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get scale;

  /// No description provided for @sample.
  ///
  /// In en, this message translates to:
  /// **'Sample account'**
  String get sample;

  /// No description provided for @themePreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get themePreview;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom color'**
  String get custom;

  /// No description provided for @hexColor.
  ///
  /// In en, this message translates to:
  /// **'Hex color'**
  String get hexColor;

  /// No description provided for @redChannel.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get redChannel;

  /// No description provided for @greenChannel.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get greenChannel;

  /// No description provided for @blueChannel.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blueChannel;

  /// No description provided for @resetColors.
  ///
  /// In en, this message translates to:
  /// **'Reset palette and color style?'**
  String get resetColors;

  /// No description provided for @paletteHelp.
  ///
  /// In en, this message translates to:
  /// **'Long press or right-click a color to edit or remove it.'**
  String get paletteHelp;

  /// No description provided for @wallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper colors'**
  String get wallpaper;

  /// No description provided for @wallpaperError.
  ///
  /// In en, this message translates to:
  /// **'No wallpaper color available. Choose a local image or try again.'**
  String get wallpaperError;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background color'**
  String get background;

  /// No description provided for @matchTheme.
  ///
  /// In en, this message translates to:
  /// **'Match theme'**
  String get matchTheme;

  /// No description provided for @fromImage.
  ///
  /// In en, this message translates to:
  /// **'Pick from image'**
  String get fromImage;

  /// No description provided for @wallpaperHelp.
  ///
  /// In en, this message translates to:
  /// **'Use the current wallpaper color. If unavailable, choose an image. Only the color is saved.'**
  String get wallpaperHelp;

  /// No description provided for @fontSearch.
  ///
  /// In en, this message translates to:
  /// **'Search fonts'**
  String get fontSearch;

  /// No description provided for @noFonts.
  ///
  /// In en, this message translates to:
  /// **'No matching fonts'**
  String get noFonts;

  /// No description provided for @hue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get hue;

  /// No description provided for @demoCode.
  ///
  /// In en, this message translates to:
  /// **'482 615'**
  String get demoCode;

  /// No description provided for @demoCodeAlt.
  ///
  /// In en, this message translates to:
  /// **'036 954'**
  String get demoCodeAlt;

  /// No description provided for @refreshColor.
  ///
  /// In en, this message translates to:
  /// **'Refresh wallpaper color'**
  String get refreshColor;

  /// No description provided for @autoTheme.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get autoTheme;

  /// No description provided for @solid.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get solid;

  /// No description provided for @photoColor.
  ///
  /// In en, this message translates to:
  /// **'Image color'**
  String get photoColor;

  /// No description provided for @typography.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get typography;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {value}'**
  String version(String value);

  /// No description provided for @setupStep.
  ///
  /// In en, this message translates to:
  /// **'Step {value} of 4'**
  String setupStep(String value);

  /// No description provided for @setupTheme.
  ///
  /// In en, this message translates to:
  /// **'Make Vaultra yours'**
  String get setupTheme;

  /// No description provided for @setupThemeHelp.
  ///
  /// In en, this message translates to:
  /// **'Preview your theme. You can change these settings at any time.'**
  String get setupThemeHelp;

  /// No description provided for @setupSecurityHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose how to unlock Vaultra. You can continue without an app lock.'**
  String get setupSecurityHelp;

  /// No description provided for @setupPreferences.
  ///
  /// In en, this message translates to:
  /// **'Your preferences'**
  String get setupPreferences;

  /// No description provided for @setupPreferencesHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose when to connect to GitHub and how to handle your data.'**
  String get setupPreferencesHelp;

  /// No description provided for @setupAccountHelp.
  ///
  /// In en, this message translates to:
  /// **'Use a setup code from your account’s security settings or restore a backup.'**
  String get setupAccountHelp;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Vaultra'**
  String get welcomeTitle;

  /// No description provided for @welcomeIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a theme, set up app lock and add your first account. You can skip this and set things up later.'**
  String get welcomeIntro;

  /// No description provided for @startSetup.
  ///
  /// In en, this message translates to:
  /// **'Start setup'**
  String get startSetup;

  /// No description provided for @skipWelcome.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipWelcome;

  /// No description provided for @skipAll.
  ///
  /// In en, this message translates to:
  /// **'Skip all'**
  String get skipAll;

  /// No description provided for @skipStep.
  ///
  /// In en, this message translates to:
  /// **'Skip step'**
  String get skipStep;

  /// No description provided for @finishSetup.
  ///
  /// In en, this message translates to:
  /// **'Open Vaultra'**
  String get finishSetup;

  /// No description provided for @moreTheme.
  ///
  /// In en, this message translates to:
  /// **'More appearance settings'**
  String get moreTheme;

  /// No description provided for @noLock.
  ///
  /// In en, this message translates to:
  /// **'Leave app lock off'**
  String get noLock;

  /// No description provided for @restoreSetup.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restoreSetup;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @checkUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkUpdate;

  /// No description provided for @autoUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check automatically'**
  String get autoUpdate;

  /// No description provided for @updateChannel.
  ///
  /// In en, this message translates to:
  /// **'Update channel'**
  String get updateChannel;

  /// No description provided for @stableChannel.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get stableChannel;

  /// No description provided for @previewChannel.
  ///
  /// In en, this message translates to:
  /// **'Include prereleases'**
  String get previewChannel;

  /// No description provided for @updatePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Checks GitHub at most once every 12 hours while unlocked. No accounts, keys or codes are sent. Downloads require your approval.'**
  String get updatePrivacy;

  /// No description provided for @checkingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Checking GitHub…'**
  String get checkingUpdate;

  /// No description provided for @noUpdate.
  ///
  /// In en, this message translates to:
  /// **'You’re up to date.'**
  String get noUpdate;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach GitHub or read this release. Try again later.'**
  String get updateFailed;

  /// No description provided for @newUpdate.
  ///
  /// In en, this message translates to:
  /// **'Vaultra {value} is available'**
  String newUpdate(String value);

  /// No description provided for @downloadUpdate.
  ///
  /// In en, this message translates to:
  /// **'Download update'**
  String get downloadUpdate;

  /// No description provided for @installUpdate.
  ///
  /// In en, this message translates to:
  /// **'Install update'**
  String get installUpdate;

  /// No description provided for @restartUpdate.
  ///
  /// In en, this message translates to:
  /// **'Install and restart'**
  String get restartUpdate;

  /// No description provided for @updateVerified.
  ///
  /// In en, this message translates to:
  /// **'Signature and SHA256 verified.'**
  String get updateVerified;

  /// No description provided for @invalidUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update verification failed. Installation stopped.'**
  String get invalidUpdate;

  /// No description provided for @updateDownloadError.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection and available space.'**
  String get updateDownloadError;

  /// No description provided for @updateInstallError.
  ///
  /// In en, this message translates to:
  /// **'The installer could not start. Try again.'**
  String get updateInstallError;

  /// No description provided for @allowInstall.
  ///
  /// In en, this message translates to:
  /// **'Allow Vaultra to install apps in system settings, then return here and tap Install update again.'**
  String get allowInstall;

  /// No description provided for @ignoreUpdate.
  ///
  /// In en, this message translates to:
  /// **'Skip this version'**
  String get ignoreUpdate;

  /// No description provided for @viewRelease.
  ///
  /// In en, this message translates to:
  /// **'View on GitHub'**
  String get viewRelease;

  /// No description provided for @portableHelp.
  ///
  /// In en, this message translates to:
  /// **'Extract the verified ZIP to a new folder, close Vaultra and run the new copy. Your vault stays in your user profile.'**
  String get portableHelp;

  /// No description provided for @savePackage.
  ///
  /// In en, this message translates to:
  /// **'Save ZIP'**
  String get savePackage;

  /// No description provided for @packageSaved.
  ///
  /// In en, this message translates to:
  /// **'Update saved.'**
  String get packageSaved;

  /// No description provided for @missingPackage.
  ///
  /// In en, this message translates to:
  /// **'There is no compatible signed update for this device.'**
  String get missingPackage;

  /// No description provided for @setupLockHelp.
  ///
  /// In en, this message translates to:
  /// **'An app lock protects access to your codes. You can change it later in Security.'**
  String get setupLockHelp;

  /// No description provided for @setupRestoreHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose a .vaultra file and enter its backup password.'**
  String get setupRestoreHelp;

  /// No description provided for @desktopFeatures.
  ///
  /// In en, this message translates to:
  /// **'Desktop enhancements'**
  String get desktopFeatures;

  /// No description provided for @trayEnabled.
  ///
  /// In en, this message translates to:
  /// **'Keep Vaultra in the system tray'**
  String get trayEnabled;

  /// No description provided for @trayHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep running when the window closes. Click the tray icon for favorites or right-click for the menu. On Windows 11, you can drag the icon out of the overflow area.'**
  String get trayHelp;

  /// No description provided for @trayMask.
  ///
  /// In en, this message translates to:
  /// **'Hide codes in the quick view'**
  String get trayMask;

  /// No description provided for @trayMaskHelp.
  ///
  /// In en, this message translates to:
  /// **'Click an account or its copy button to copy and reveal the code for 5 seconds.'**
  String get trayMaskHelp;

  /// No description provided for @autoStart.
  ///
  /// In en, this message translates to:
  /// **'Start when I sign in to Windows'**
  String get autoStart;

  /// No description provided for @silentStart.
  ///
  /// In en, this message translates to:
  /// **'Start in the system tray'**
  String get silentStart;

  /// No description provided for @silentNeeds.
  ///
  /// In en, this message translates to:
  /// **'Turn on both start at sign-in and the system tray first.'**
  String get silentNeeds;

  /// No description provided for @silentFirst.
  ///
  /// In en, this message translates to:
  /// **'The first launch after enabling this option still opens the main window. Later sign-ins start in the tray. Opening Vaultra manually always shows the main window.'**
  String get silentFirst;

  /// No description provided for @showMain.
  ///
  /// In en, this message translates to:
  /// **'Show main window'**
  String get showMain;

  /// No description provided for @hideMain.
  ///
  /// In en, this message translates to:
  /// **'Hide main window'**
  String get hideMain;

  /// No description provided for @exitApp.
  ///
  /// In en, this message translates to:
  /// **'Exit Vaultra'**
  String get exitApp;

  /// No description provided for @trayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get trayEmpty;

  /// No description provided for @trayEmptyHelp.
  ///
  /// In en, this message translates to:
  /// **'Mark an account as a favorite on the home page to copy its code here.'**
  String get trayEmptyHelp;

  /// No description provided for @desktopError.
  ///
  /// In en, this message translates to:
  /// **'Could not apply this setting. Check your Windows permissions and try again.'**
  String get desktopError;

  /// No description provided for @trayUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock favorites'**
  String get trayUnlock;

  /// No description provided for @trayWithoutAuth.
  ///
  /// In en, this message translates to:
  /// **'Skip verification in the tray'**
  String get trayWithoutAuth;

  /// No description provided for @trayAuthWarning.
  ///
  /// In en, this message translates to:
  /// **'Anyone using this PC can view and copy favorite codes while Vaultra is locked. The main window stays locked.'**
  String get trayAuthWarning;

  /// No description provided for @trayAuthNeeds.
  ///
  /// In en, this message translates to:
  /// **'Enable the system tray and app lock first.'**
  String get trayAuthNeeds;

  /// No description provided for @trayAuthScope.
  ///
  /// In en, this message translates to:
  /// **'Only this quick view will unlock. The main window stays locked.'**
  String get trayAuthScope;

  /// No description provided for @trayCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get trayCopied;

  /// No description provided for @importExternal.
  ///
  /// In en, this message translates to:
  /// **'Import from another app'**
  String get importExternal;

  /// No description provided for @chooseApp.
  ///
  /// In en, this message translates to:
  /// **'Choose an app'**
  String get chooseApp;

  /// No description provided for @chooseAppHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your authenticator and follow the steps to export and import your accounts.'**
  String get chooseAppHint;

  /// No description provided for @importFilePick.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get importFilePick;

  /// No description provided for @importImage.
  ///
  /// In en, this message translates to:
  /// **'Choose a QR code image'**
  String get importImage;

  /// No description provided for @importManual.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get importManual;

  /// No description provided for @importPreview.
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get importPreview;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm import'**
  String get importAction;

  /// No description provided for @importPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Files stay on this device. Keep exports private and delete any unencrypted copies after checking your codes.'**
  String get importPrivacy;

  /// No description provided for @importMerge.
  ///
  /// In en, this message translates to:
  /// **'Keep existing accounts. Skip matching keys with the same algorithm, digits and period.'**
  String get importMerge;

  /// No description provided for @importStatus.
  ///
  /// In en, this message translates to:
  /// **'Ready to import {count} · Skipping {skipped} duplicates'**
  String importStatus(String count, String skipped);

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} · Skipped {skipped} duplicates'**
  String importDone(String count, String skipped);

  /// No description provided for @importRowError.
  ///
  /// In en, this message translates to:
  /// **'Entry {row} — {reason}'**
  String importRowError(String row, String reason);

  /// No description provided for @importIssues.
  ///
  /// In en, this message translates to:
  /// **'Could not import {count}'**
  String importIssues(String count);

  /// No description provided for @importExisting.
  ///
  /// In en, this message translates to:
  /// **'Already in Vaultra'**
  String get importExisting;

  /// No description provided for @importEmpty.
  ///
  /// In en, this message translates to:
  /// **'No valid time-based codes found.'**
  String get importEmpty;

  /// No description provided for @importUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This token type is unsupported. Use TOTP or Steam.'**
  String get importUnsupported;

  /// No description provided for @importFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported format. Choose a file or QR code in the format shown above.'**
  String get importFormat;

  /// No description provided for @importPlainAegis.
  ///
  /// In en, this message translates to:
  /// **'Export an unencrypted JSON file from Aegis first.'**
  String get importPlainAegis;

  /// No description provided for @importPlain.
  ///
  /// In en, this message translates to:
  /// **'This encryption format is unsupported. Export unencrypted JSON, CSV or a list of OTPAuth links.'**
  String get importPlain;

  /// No description provided for @importSize.
  ///
  /// In en, this message translates to:
  /// **'Choose a file up to 16 MiB with at most 10,000 entries.'**
  String get importSize;

  /// No description provided for @importResources.
  ///
  /// In en, this message translates to:
  /// **'The decryption settings exceed the memory or work limit. Try a plaintext export.'**
  String get importResources;

  /// No description provided for @importPass.
  ///
  /// In en, this message translates to:
  /// **'Export password'**
  String get importPass;

  /// No description provided for @importPassHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the password set in the source app. It is used only to open this file.'**
  String get importPassHint;

  /// No description provided for @importUnlock.
  ///
  /// In en, this message translates to:
  /// **'Decrypt and preview'**
  String get importUnlock;

  /// No description provided for @importBatch.
  ///
  /// In en, this message translates to:
  /// **'Read {count} of {total} QR codes. Continue with the remaining codes from this export.'**
  String importBatch(String count, String total);

  /// No description provided for @importBatchOther.
  ///
  /// In en, this message translates to:
  /// **'This code is from a different export. Continue with the original set or start over.'**
  String get importBatchOther;

  /// No description provided for @importBatchRepeat.
  ///
  /// In en, this message translates to:
  /// **'Already read. Choose the next QR code.'**
  String get importBatchRepeat;

  /// No description provided for @importRestart.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get importRestart;

  /// No description provided for @importGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Authenticator'**
  String get importGoogle;

  /// No description provided for @importGoogleSummary.
  ///
  /// In en, this message translates to:
  /// **'Transfer accounts by QR code.'**
  String get importGoogleSummary;

  /// No description provided for @importGoogleGuide.
  ///
  /// In en, this message translates to:
  /// **'Open the menu and choose Transfer accounts, then Export accounts. Select the accounts to move.'**
  String get importGoogleGuide;

  /// No description provided for @importGoogleCamera.
  ///
  /// In en, this message translates to:
  /// **'Scan each code from the same export, or select each QR image on this device.'**
  String get importGoogleCamera;

  /// No description provided for @importGoogleNext.
  ///
  /// In en, this message translates to:
  /// **'Select a saved image of each QR code in the same export.'**
  String get importGoogleNext;

  /// No description provided for @importLastPass.
  ///
  /// In en, this message translates to:
  /// **'LastPass'**
  String get importLastPass;

  /// No description provided for @importLastPassSummary.
  ///
  /// In en, this message translates to:
  /// **'Read Authenticator JSON.'**
  String get importLastPassSummary;

  /// No description provided for @importLastPassGuide.
  ///
  /// In en, this message translates to:
  /// **'Use an unencrypted LastPass Authenticator JSON export if available. A password vault CSV alone does not contain your Authenticator accounts.'**
  String get importLastPassGuide;

  /// No description provided for @importOnePassword.
  ///
  /// In en, this message translates to:
  /// **'1Password'**
  String get importOnePassword;

  /// No description provided for @importOnePasswordSummary.
  ///
  /// In en, this message translates to:
  /// **'Read codes from 1PUX or CSV.'**
  String get importOnePasswordSummary;

  /// No description provided for @importOnePasswordGuide.
  ///
  /// In en, this message translates to:
  /// **'In the desktop app, choose Export for your account. Save a .1pux file or a CSV with the one-time password column.'**
  String get importOnePasswordGuide;

  /// No description provided for @importAegis.
  ///
  /// In en, this message translates to:
  /// **'Aegis'**
  String get importAegis;

  /// No description provided for @importAegisSummary.
  ///
  /// In en, this message translates to:
  /// **'Read an unencrypted vault.'**
  String get importAegisSummary;

  /// No description provided for @importAegisGuide.
  ///
  /// In en, this message translates to:
  /// **'In Settings, open Import & export and choose Export vault. Select JSON and turn off encryption for this export.'**
  String get importAegisGuide;

  /// No description provided for @importProton.
  ///
  /// In en, this message translates to:
  /// **'Proton Authenticator'**
  String get importProton;

  /// No description provided for @importProtonSummary.
  ///
  /// In en, this message translates to:
  /// **'Read exported OTPAuth links.'**
  String get importProtonSummary;

  /// No description provided for @importProtonGuide.
  ///
  /// In en, this message translates to:
  /// **'In Settings, choose Export. Save an unencrypted JSON file or a list of OTPAuth links.'**
  String get importProtonGuide;

  /// No description provided for @importBitwarden.
  ///
  /// In en, this message translates to:
  /// **'Bitwarden'**
  String get importBitwarden;

  /// No description provided for @importBitwardenSummary.
  ///
  /// In en, this message translates to:
  /// **'Read TOTP logins from a vault.'**
  String get importBitwardenSummary;

  /// No description provided for @importBitwardenGuide.
  ///
  /// In en, this message translates to:
  /// **'Choose Export vault and save unencrypted JSON or CSV. Only logins with a TOTP field are imported.'**
  String get importBitwardenGuide;

  /// No description provided for @importEnte.
  ///
  /// In en, this message translates to:
  /// **'Ente Auth'**
  String get importEnte;

  /// No description provided for @importEnteSummary.
  ///
  /// In en, this message translates to:
  /// **'Open encrypted or plain exports.'**
  String get importEnteSummary;

  /// No description provided for @importEnteGuide.
  ///
  /// In en, this message translates to:
  /// **'In Settings, open Data and choose Export codes. Save the encrypted export or a plaintext list.'**
  String get importEnteGuide;

  /// No description provided for @importStratum.
  ///
  /// In en, this message translates to:
  /// **'Stratum (Authenticator Pro)'**
  String get importStratum;

  /// No description provided for @importStratumSummary.
  ///
  /// In en, this message translates to:
  /// **'Open JSON or .authpro backups.'**
  String get importStratumSummary;

  /// No description provided for @importStratumGuide.
  ///
  /// In en, this message translates to:
  /// **'Open Backup and restore and save a local JSON or password-protected .authpro backup.'**
  String get importStratumGuide;

  /// No description provided for @importAndOtp.
  ///
  /// In en, this message translates to:
  /// **'andOTP'**
  String get importAndOtp;

  /// No description provided for @importAndOtpSummary.
  ///
  /// In en, this message translates to:
  /// **'Read JSON or AES backups.'**
  String get importAndOtpSummary;

  /// No description provided for @importAndOtpGuide.
  ///
  /// In en, this message translates to:
  /// **'Under Backup, create a plain JSON or password-encrypted .json.aes backup. For OpenPGP, export plain JSON first.'**
  String get importAndOtpGuide;

  /// No description provided for @importRaivo.
  ///
  /// In en, this message translates to:
  /// **'Raivo OTP'**
  String get importRaivo;

  /// No description provided for @importRaivoSummary.
  ///
  /// In en, this message translates to:
  /// **'Open the ZIP or JSON export.'**
  String get importRaivoSummary;

  /// No description provided for @importRaivoGuide.
  ///
  /// In en, this message translates to:
  /// **'Use Export OTPs to ZIP if available. Keep the ZIP as it is or extract raivo-otp-export.json locally.'**
  String get importRaivoGuide;

  /// No description provided for @importTwoFas.
  ///
  /// In en, this message translates to:
  /// **'2FAS'**
  String get importTwoFas;

  /// No description provided for @importTwoFasSummary.
  ///
  /// In en, this message translates to:
  /// **'Open a .2fas backup.'**
  String get importTwoFasSummary;

  /// No description provided for @importTwoFasGuide.
  ///
  /// In en, this message translates to:
  /// **'Open 2FAS Backup in Settings and export a local .2fas file. A list of OTPAuth links also works.'**
  String get importTwoFasGuide;

  /// No description provided for @importGeneric.
  ///
  /// In en, this message translates to:
  /// **'Generic OTPAuth file'**
  String get importGeneric;

  /// No description provided for @importGenericSummary.
  ///
  /// In en, this message translates to:
  /// **'Read TXT, JSON or CSV files.'**
  String get importGenericSummary;

  /// No description provided for @importGenericGuide.
  ///
  /// In en, this message translates to:
  /// **'Save one otpauth:// link per line, a JSON array of links or accounts, or a CSV with an OTP column.'**
  String get importGenericGuide;

  /// No description provided for @importNextFile.
  ///
  /// In en, this message translates to:
  /// **'Select the file below. Check the accounts in the preview before confirming.'**
  String get importNextFile;

  /// No description provided for @importNextVault.
  ///
  /// In en, this message translates to:
  /// **'Select the file or a list of OTPAuth links. Only verification codes and their account labels are imported.'**
  String get importNextVault;

  /// No description provided for @importNextEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Select the file. If it is encrypted, enter the export password to preview your accounts.'**
  String get importNextEncrypted;

  /// No description provided for @importNextGeneric.
  ///
  /// In en, this message translates to:
  /// **'Choose a file or QR image. To paste a link or enter a setup key, choose Enter manually.'**
  String get importNextGeneric;
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return StringsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return StringsEn();
    case 'zh':
      return StringsZh();
  }

  throw FlutterError(
    'Strings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
