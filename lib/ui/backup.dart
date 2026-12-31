part of '../main.dart';

String _backupStatus(BuildContext c, GlobalState g) {
  if (g.last == 0) return c.l.never;
  final date = DateFormat.yMMMd(c.l.localeName)
      .add_jm()
      .format(DateTime.fromMillisecondsSinceEpoch(g.last));
  final format = NumberFormat.decimalPattern(c.l.localeName)
    ..maximumFractionDigits = 1;
  final bytes = switch (g.size) {
    >= 1048576 => c.l.fileMiB(format.format(g.size / 1048576)),
    >= 1024 => c.l.fileKiB(format.format(g.size / 1024)),
    _ => c.l.fileBytes(format.format(g.size)),
  };
  return '$date · $bytes\n${Device.displayPath(g.lastPath)}';
}

Future<void> _exportFile(
  BuildContext c,
  GlobalState g, {
  bool setup = false,
}) async {
  if (g.path.isEmpty || setup) {
    await showFormSheet<void>(
      context: c,
      builder: (_) => BackupForm(state: g),
    );
  } else {
    await c.attempt(() => g.backup(), c.l.saved);
  }
}

Future<void> _importFile(BuildContext c, GlobalState g) => c.attempt(() async {
  final data = await g.systemDialog(() => Device.pick());
  if (data != null && c.mounted) {
    await showFormSheet<void>(
      context: c,
      builder: (_) => BackupForm(state: g, file: data),
    );
  }
});
Widget _backupPolicies(BuildContext c, GlobalState g) {
  final s = c.l;
  return SegmentedControl<Policy>(
    segments: [
      (Policy.off, s.off),
      (Policy.daily, s.daily),
      (Policy.changes, s.changes),
    ],
    value: g.policy,
    onChanged: (v) => c.attempt(() async {
      if (g.path.isEmpty && v != Policy.off) await _exportFile(c, g);
      if (g.path.isNotEmpty) {
        await g.set('policy', v.index);
        g.checkDue();
      }
    }),
  );
}

Widget _importMode(Strings s, bool replace, ValueChanged<bool> onChanged) =>
    SegmentedControl<bool>(
      segments: [(false, s.merge), (true, s.replace)],
      value: replace,
      onChanged: onChanged,
    );

Widget _backups(BuildContext c, GlobalState g) {
  final s = c.l;
  Future<void> export({bool setup = false}) => _exportFile(c, g, setup: setup);
  return _pageList(
    key: const PageStorageKey('backups'),
    top: _pageTop(c),
    padding: EdgeInsets.only(bottom: _pageFoot(c, g)),
    children: [
      Card(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GlyphIcon(_backup, color: c.colorScheme.primary),
                _space,
                Expanded(
                  child: Text(s.lastBackup, style: AppTextStyle.headline.of(c)),
                ),
              ],
            ),
            _gap,
            Text(_backupStatus(c, g), style: AppTextStyle.callout.of(c)),
            _gap,
            if (g.backupFailed) ...[hint(c, s.fileError, error: true), _gap],
            FilledButton(
              onPressed: g.busy ? null : () => export(),
              child: Text(g.busy ? s.working : s.backupNow),
            ),
          ],
        ),
      ),
      heading(c, s.auto),
      _backupPolicies(c, g),
      _gap,
      hint(c, s.autoHelp),
      _gap,
      group([
        row(
          s.folder,
          detail: g.path.isEmpty ? s.choose : Device.displayPath(g.path),
          onTap: g.busy ? null : () => export(setup: true),
        ),
        row(
          s.exportFile,
          icon: _backup,
          onTap: g.busy ? null : () => export(setup: true),
        ),
        row(
          s.importFile,
          icon: Glyphs.paste,
          onTap: g.busy ? null : () => _importFile(c, g),
        ),
        row(
          s.importExternal,
          icon: _scan,
          onTap: g.busy ? null : () => _openImport(c, g),
        ),
      ]),
      _gap,
      hint(c, s.backupHelp),
    ],
  );
}

class BackupForm extends StatefulWidget {
  const BackupForm({super.key, required this.state, this.file});
  final GlobalState state;
  final Uint8List? file;
  @override
  State<BackupForm> createState() => _BackupFormState();
}

class _BackupFormState extends State<BackupForm> {
  late String dir = widget.state.path;
  final pass = TextEditingController(), again = TextEditingController();
  bool replace = false, busy = false;
  Object? error;
  bool get importing => widget.file != null;
  @override
  void dispose() {
    pass.dispose();
    again.dispose();
    super.dispose();
  }

  Future<void> run() async {
    if (busy) return;
    final s = context.l;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (importing) {
        if (replace &&
            !await confirm(context, s.confirmReplace, s.replaceHelp)) {
          return;
        }
        if (!mounted) return;
        await widget.state.restore(widget.file!, pass.text, replace);
      } else {
        if (dir.isEmpty) throw Issue.file;
        if (pass.text.length < 10) throw Issue.weak;
        if (pass.text != again.text) throw Issue.mismatch;
        await widget.state.backup(directory: dir, password: pass.text);
      }
      if (mounted) {
        context.notify(importing ? s.restored : s.saved);
        Navigator.pop(context);
      }
    } catch (e) {
      error = e;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context, s = c.l;
    return sheetBody(c, importing ? s.importFile : s.exportFile, [
      if (importing) ...[
        _importMode(s, replace, (v) => setState(() => replace = v)),
        _gap,
        hint(c, replace ? s.replaceHelp : s.mergeHelp, error: replace),
      ] else ...[
        group([
          row(
            s.choose,
            detail: Device.displayPath(dir),
            onTap: () => c.attempt(() async {
              final next = await widget.state.systemDialog(Device.directory);
              if (next != null && mounted) setState(() => dir = next);
            }),
          ),
        ]),
        _gap,
        hint(c, s.passwordHint),
      ],
      _gap,
      field(c, s.backupPassword, pass, hidden: true),
      if (!importing) field(c, s.confirmPassword, again, hidden: true),
      if (error != null) ...[hint(c, c.failure(error!), error: true), _gap],
      FilledButton(
        onPressed: busy ? null : run,
        child: Text(
          busy
              ? s.working
              : importing
              ? s.importFile
              : s.exportFile,
        ),
      ),
    ]);
  }
}
