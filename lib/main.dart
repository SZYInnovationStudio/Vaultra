import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show EagerGestureRecognizer;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:intl/date_symbol_data_local.dart';
import 'package:camera/camera.dart' as camera;
import 'package:prism_ui/prism_ui.dart';
import 'package:prism_ui/icons/icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'core/service_icons.dart';
import 'core/totp.dart';
import 'data/database.dart';
import 'data/device.dart';
import 'data/external_import.dart';
import 'data/update_service.dart';
import 'data/secret_service.dart';
import 'l10n/strings.dart';
import 'providers/global_state.dart';
import 'ui/mark.dart';

part 'ui/common.dart';
part 'ui/home.dart';
part 'ui/editor.dart';
part 'ui/scanner.dart';
part 'ui/settings.dart';
part 'ui/theme.dart';
part 'ui/theme_preview.dart';
part 'ui/color_picker.dart';
part 'ui/glyphs.dart';
part 'ui/security.dart';
part 'ui/backup.dart';
part 'ui/external_import.dart';
part 'ui/setup.dart';
part 'ui/welcome.dart';
part 'ui/updates.dart';
part 'ui/desktop.dart';
part 'ui/quick_view.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Device.mobileSecurity) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
  await initializeDateFormatting();
  try {
    final (db, prefs) = await (
      VaultDb.open(),
      SharedPreferences.getInstance(),
    ).wait;
    GlobalState.instance = GlobalState(db, DeviceSafe(), prefs);
    await GlobalState.instance.init();
    const app = ProviderScope(child: Vaultra());
    if (Platform.isWindows) {
      final desktop = DesktopSession(GlobalState.instance);
      await desktop.start(login: args.contains('--vaultra-login'));
      runApp(DesktopScope(session: desktop, child: app));
    } else {
      runApp(app);
    }
  } catch (_) {
    runApp(
      WidgetsApp(
        color: const Color(0xff132342),
        localizationsDelegates: const [
          Strings.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: Strings.supportedLocales,
        builder: (c, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              Strings.of(c).storageError,
              style: const TextStyle(color: Color(0xffffffff), fontSize: 17),
            ),
          ),
        ),
      ),
    );
  }
}

class PrismStrings extends LocalizationsDelegate<UiLocalizations> {
  const PrismStrings();
  @override
  bool isSupported(Locale locale) => Strings.delegate.isSupported(locale);
  @override
  Future<UiLocalizations> load(Locale locale) async =>
      _Labels(await Strings.delegate.load(locale));
  @override
  bool shouldReload(PrismStrings old) => false;
}

class _Labels implements UiLocalizations {
  _Labels(this.s);
  final Strings s;
  @override
  String get back => s.back;
  @override
  String get cancel => s.cancel;
  @override
  String get clearSearch => s.clearSearch;
  @override
  String get close => s.close;
  @override
  String get copy => s.copy;
  @override
  String get cut => s.cut;
  @override
  String get dialog => s.dialog;
  @override
  String get hidePassword => s.hidePassword;
  @override
  String get more => s.more;
  @override
  String get noSearchResults => s.noSearchResults;
  @override
  String get paste => s.paste;
  @override
  String get reset => s.reset;
  @override
  String get select => s.select;
  @override
  String get search => s.search;
  @override
  String get selectAll => s.selectAll;
  @override
  String get showLess => s.showLess;
  @override
  String get showMore => s.showMore;
  @override
  String get showPassword => s.showPassword;
  @override
  String get sort => s.sort;
  @override
  String get submit => s.submit;
}

// The language-only Chinese ARB is the fallback for Simplified Chinese.
final languages = [
  for (final locale in Strings.supportedLocales)
    locale == const Locale('zh') ? const Locale('zh', 'CN') : locale,
];
const accents = [
  0xfff44847,
  0xff007aff,
  0xffcb30e0,
  0xffff2d55,
  0xffff8d28,
  0xffffcc00,
  0xff34c759,
  0xff8e8e93,
];
const _defaultColor = 0xff007aff;

int _color(SharedPreferences p, String key) {
  final accent = p.getInt('accent') ?? _defaultColor;
  return switch (p.getInt(key)) {
    1 => p.getInt('wallpaper') ?? accent,
    2 => p.getInt('${key}Color') ?? accent,
    _ => accent,
  };
}

typedef _ThemePaletteConfig = ({
  int seed,
  int? background,
  bool black,
  ColorStyle style,
  String font,
});

_ThemePaletteConfig _paletteFor(SharedPreferences p) {
  final seed = _color(p, 'accentSource');
  return (
    seed: seed,
    background: (p.getInt('backgroundSource') ?? 0) == 0
        ? (p.getInt('accentSource') ?? 0) > 0
              ? seed
              : null
        : _color(p, 'backgroundSource'),
    black: p.getBool('black') ?? false,
    style: ColorStyle.values[p.getInt('style') ?? 0],
    font: p.getString('font') ?? '',
  );
}

final _themes = Provider(
  (ref) => _buildThemes(
    ref.watch(globalProvider.select((g) => _paletteFor(g.prefs))),
  ),
);

({ThemeData light, ThemeData dark}) _buildThemes(_ThemePaletteConfig config) {
  ThemeData build(Brightness b) {
    final cs = ColorScheme.fromSeed(
      seedColor: Color(config.seed),
      style: config.style,
      brightness: b,
    ).toPureBlack(config.black);
    final dark = b == Brightness.dark;
    final color = dark && config.black
        ? const Color(0xff000000)
        : config.background == null
        ? null
        : Color.lerp(
            dark ? cs.surface : cs.surfaceContainer,
            Color(config.background!),
            dark ? .14 : .105,
          );
    return ThemeData(
      colorScheme: cs,
      scaffoldBackgroundColor: color,
      fontFamily: config.font.isEmpty ? null : config.font,
      fontFamilyFallback: const [
        'Microsoft YaHei UI',
        'Microsoft JhengHei UI',
        'Noto Sans CJK SC',
      ],
    );
  }

  return (light: build(Brightness.light), dark: build(Brightness.dark));
}

class Vaultra extends ConsumerWidget {
  const Vaultra({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(
      globalProvider.select((g) {
        final p = g.prefs;
        return (
          locked: g.locked,
          lang: p.getString('locale'),
          mode: p.getInt('mode') ?? 0,
          glass: p.getInt('glass') ?? 0,
          filled: p.getBool('filled') ?? false,
          scale: (p.getBool('followScale') ?? true)
              ? null
              : (p.getInt('scale') ?? 100) / 100,
        );
      }),
    );
    final themes = ref.watch(_themes);
    return PrismApp(
      title: lookupStrings(const Locale('en')).name,
      theme: themes.light,
      darkTheme: themes.dark,
      themeMode: ThemeMode.values[config.mode],
      minTextScale: .8,
      maxTextScale: 1.4,
      textScale: config.scale,
      liquidGlass: switch (config.glass) {
        1 => LiquidGlassQuality.standard,
        2 => LiquidGlassQuality.ultra,
        _ => null,
      },
      debugShowCheckedModeBanner: false,
      locale: languages
          .where((l) => l.toLanguageTag() == config.lang)
          .firstOrNull,
      supportedLocales: languages,
      localizationsDelegates: const [
        Strings.delegate,
        PrismStrings(),
        GlobalWidgetsLocalizations.delegate,
      ],
      builder: (c, child) {
        final size = MediaQuery.sizeOf(c);
        final dark = Theme.of(c).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: const Color(0x00000000),
                systemNavigationBarColor: const Color(0x00000000),
                systemNavigationBarDividerColor: const Color(0x00000000),
                systemNavigationBarContrastEnforced: false,
                systemNavigationBarIconBrightness: dark
                    ? Brightness.light
                    : Brightness.dark,
              ),
          child: ViewScope(
            size: size,
            isMobile: size.width < 600,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ExcludeFocus(
                  excluding: config.locked,
                  child: Offstage(
                    offstage: config.locked,
                    child: ListLeadingStyle(
                      toneOf: config.filled ? _tone : null,
                      child: TickerMode(enabled: !config.locked, child: child!),
                    ),
                  ),
                ),
                if (config.locked) Overlay.wrap(child: const LockView()),
              ],
            ),
          ),
        );
      },
      home: const _AppRoot(),
    );
  }
}
