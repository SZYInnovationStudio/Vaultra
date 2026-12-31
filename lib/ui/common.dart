part of '../main.dart';

// The app only uses its supported locales. All visible timers share a formatter.
final _decimalFormats = <String, NumberFormat>{};

extension Labels on BuildContext {
  Strings get l => Strings.of(this);
  String numText(num value) {
    final locale = l.localeName;
    return (_decimalFormats[locale] ??= NumberFormat.decimalPattern(
      locale,
    )).format(value);
  }

  String failure(Object error) => switch (error) {
    Issue.key => l.invalidKey,
    Issue.uri => l.invalidUri,
    Issue.unsupported => l.unsupported,
    Issue.account => l.invalidAccount,
    Issue.parameters => l.invalidParams,
    Issue.damaged => l.damaged,
    Issue.password => l.wrongPassword,
    Issue.storage => l.storageError,
    Issue.file => l.fileError,
    Issue.camera => l.cameraError,
    Issue.qr => l.qrError,
    Issue.auth => l.authError,
    Issue.wait => l.wait,
    Issue.mismatch => l.mismatch,
    Issue.weak => l.weak,
    Issue.bio => l.bioError,
    Issue.wallpaper => l.wallpaperError,
    _ => l.error,
  };
  void notify(String msg, {bool error = false}) =>
      BannerHost.maybeOf(this)
          ?.show(msg, level: error ? BannerLevel.error : BannerLevel.success);
  Future<void> attempt(Future<void> Function() run, [String? success]) async {
    try {
      await run();
      if (mounted && success != null) notify(success);
    } catch (e) {
      if (mounted) notify(failure(e), error: true);
    }
  }
}

const _gap = SizedBox(height: 16);
const _space = SizedBox(width: 10);

Widget heading(BuildContext c, String text) => Padding(
  padding: const EdgeInsetsDirectional.fromSTEB(4, 22, 4, 10),
  child: Text(text, style: AppTextStyle.headline.of(c)),
);

Widget hint(BuildContext c, String text, {bool error = false}) => Text(
  text,
  style: AppTextStyle.footnote
      .of(c)
      .copyWith(
        color: error ? c.colorScheme.error : c.colorScheme.onSurfaceVariant,
      ),
);

Widget group(List<Widget> rows) => Card(
  radius: 22,
  padding: const EdgeInsets.symmetric(vertical: 3),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, w) in rows.indexed) ...[
        if (i > 0)
          const Padding(
            padding: EdgeInsetsDirectional.only(start: 16),
            child: Divider(),
          ),
        w,
      ],
    ],
  ),
);

Widget row(
  String title, {
  String? detail,
  Widget? trailing,
  VoidCallback? onTap,
  Glyph? icon,
}) => PressRegion(
  onTap: onTap,
  child: ListRow(
    useItemIcon: true,
    leading: icon == null ? null : GlyphIcon(icon),
    title: Text(title),
    subtitle: detail == null ? null : Text(detail),
    minVerticalPadding: 12,
    trailing:
        trailing ??
        (onTap == null
            ? null
            : const GlyphIcon(Glyphs.chevronForward, size: 16)),
  ),
);

Widget field(
  BuildContext c,
  String label,
  TextEditingController ctrl, {
  bool hidden = false,
  bool numeric = false,
  ValueChanged<String>? submit,
  ValueChanged<String>? changed,
  bool autofocus = false,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      hint(c, label),
      const SizedBox(height: 6),
      TextField(
        controller: ctrl,
        decoration: InputDecoration(hintText: label),
        autofocus: autofocus,
        obscureText: hidden,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        inputFormatters: numeric
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        onSubmitted: submit,
        onChanged: changed,
      ),
    ],
  ),
);

Widget sheetBody(BuildContext c, String title, List<Widget> children) =>
    SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          22,
          18,
          22,
          22 + MediaQuery.viewInsetsOf(c).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.title2.of(c, emphasized: true),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(c).pop(),
                  tooltip: c.l.close,
                  icon: const GlyphIcon(Glyphs.close),
                ),
              ],
            ),
            _gap,
            ...children,
          ],
        ),
      ),
    );

Future<bool> confirm(BuildContext c, String title, String detail) async =>
    await showFormSheet<bool>(
      context: c,
      builder: (ctx) => sheetBody(ctx, title, [
        Text(detail),
        _gap,
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(title),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.l.cancel),
        ),
      ]),
    ) ??
    false;

Widget brand(BuildContext context, double size) => SizedBox.square(
  dimension: size,
  child: const CustomPaint(painter: VaultraMark()),
);
