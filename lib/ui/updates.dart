part of '../main.dart';

/// The coordinator shares one request between startup, resume and About.
class _AppRoot extends ConsumerStatefulWidget {
  const _AppRoot();
  @override
  ConsumerState<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends ConsumerState<_AppRoot>
    with WidgetsBindingObserver {
  UpdateJob? checking;
  Timer? timer, startup;
  bool queued = false;
  bool opened = false;
  bool prompting = false, manual = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Leave the first Windows frame and its first input free of automatic
    // network initialization. Explicit checks still run immediately.
    if (Platform.isWindows) {
      startup = Timer(const Duration(seconds: 3), () {
        startup = null;
        unawaited(check());
      });
    }
    timer = Timer.periodic(const Duration(minutes: 15), (_) => check());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) schedule();
  }

  void schedule() {
    if (startup != null || queued) return;
    queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      queued = false;
      if (mounted) unawaited(check());
    });
  }

  Future<void> check({bool user = false}) async {
    if (!mounted || prompting) return;
    final g = ref.read(globalProvider), p = g.prefs;
    if (g.locked || !g.foreground || g.setupStep < GlobalState.setupComplete) {
      return;
    }
    if (!user && !(p.getBool('autoUpdates') ?? false)) return;
    if (checking != null) {
      if (user) manual = true;
      return;
    }
    final preview = p.getBool('previewChannel') ?? false;
    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = now - (p.getInt('updateCheck') ?? 0);
    if (!user &&
        elapsed >= 0 &&
        elapsed < const Duration(hours: 12).inMilliseconds) {
      return;
    }
    if (!user && !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final job = UpdateJob();
    manual = user;
    setState(() => checking = job);
    try {
      await p.setInt('updateCheck', now);
      final release = await job
          .check(previews: preview)
          .timeout(const Duration(seconds: 35));
      if (!mounted ||
          !g.foreground ||
          g.locked ||
          preview != (p.getBool('previewChannel') ?? false)) {
        return;
      }
      if (!manual &&
          (!(p.getBool('autoUpdates') ?? false) ||
              p.getString('skipRelease') == release?.tag)) {
        return;
      }
      if (release == null) {
        if (manual) context.notify(context.l.noUpdate);
        return;
      }
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      prompting = true;
      job.close();
      setState(() => checking = null);
      await showFormSheet<void>(
        context: context,
        props: const SheetProps(detents: [.82]),
        builder: (_) => _ReleaseSheet(release: release, state: g),
      );
    } catch (_) {
      if (mounted && manual && !g.locked) {
        context.notify(context.l.updateFailed, error: true);
      }
    } finally {
      job.close();
      prompting = false;
      if (mounted) setState(() => checking = null);
    }
  }

  @override
  void dispose() {
    startup?.cancel();
    timer?.cancel();
    checking?.close();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    // Don't lay out a second, invisible dashboard behind the initial lock.
    // After the first unlock keep the navigator and page state intact.
    final locked = ref.watch(globalProvider.select((g) => g.locked));
    if (!locked) opened = true;
    if (!opened) return const SizedBox.shrink();
    final enabled = ref.watch(
      globalProvider.select(
        (g) =>
            !g.locked &&
            g.setupStep == GlobalState.setupComplete &&
            (g.prefs.getBool('autoUpdates') ?? false),
      ),
    );
    if (enabled && !prompting && checking == null) schedule();
    if (!enabled && !manual && checking != null) checking!.close();
    return _UpdateScope(
      busy: checking != null,
      check: () => check(user: true),
      child: const Shell(),
    );
  }
}

class _UpdateScope extends InheritedWidget {
  const _UpdateScope({
    required this.busy,
    required this.check,
    required super.child,
  });
  final bool busy;
  final VoidCallback check;
  @override
  bool updateShouldNotify(_UpdateScope old) => busy != old.busy;
}

Widget _updateSettings(BuildContext c, GlobalState g, {bool setup = false}) {
  final s = c.l, p = g.prefs;
  final service = c.dependOnInheritedWidgetOfExactType<_UpdateScope>()!;
  final preview = p.getBool('previewChannel') ?? false;
  return group([
    if (!setup)
      row(
        service.busy ? s.checkingUpdate : s.checkUpdate,
        icon: _refresh,
        detail: s.version(appVersion),
        onTap: service.busy ? null : service.check,
      ),
    row(
      s.autoUpdate,
      icon: _clock,
      detail: s.updatePrivacy,
      trailing: Switch(
        value: p.getBool('autoUpdates') ?? false,
        onChanged: (v) => c.attempt(() => g.set('autoUpdates', v)),
      ),
    ),
    row(
      s.updateChannel,
      icon: _list,
      detail: preview ? s.previewChannel : s.stableChannel,
      onTap: () => showFormSheet<void>(
        context: c,
        builder: (ctx) => sheetBody(ctx, s.updateChannel, [
          for (final value in [false, true])
            row(
              value ? s.previewChannel : s.stableChannel,
              trailing: _check(ctx, value == preview),
              onTap: () {
                Navigator.pop(ctx);
                c.attempt(() => g.set('previewChannel', value));
              },
            ),
        ]),
      ),
    ),
  ]);
}

class _ReleaseSheet extends StatefulWidget {
  const _ReleaseSheet({required this.release, required this.state});
  final ReleaseInfo release;
  final GlobalState state;
  @override
  State<_ReleaseSheet> createState() => _ReleaseSheetState();
}

class _ReleaseSheetState extends State<_ReleaseSheet> {
  final target = UpdateTarget.current;
  UpdateJob? job;
  VerifiedDownload? ready;
  double progress = 0;
  bool installing = false;
  UpdateIssue? issue;
  bool permission = false;
  @override
  void dispose() {
    job?.close();
    super.dispose();
  }

  Future<void> download() async {
    if (job != null || installing) return;
    final request = UpdateJob();
    setState(() {
      issue = null;
      progress = 0;
      job = request;
    });
    try {
      final result = await request.download(widget.release, target, (ratio) {
        if (mounted &&
            !request.canceled &&
            (ratio - progress >= .005 || ratio == 1)) {
          setState(() => progress = ratio);
        }
      });
      if (mounted && !request.canceled) ready = result;
    } catch (e) {
      if (!request.canceled) issue = e is UpdateIssue ? e : UpdateIssue.network;
    } finally {
      request.close();
      if (mounted) setState(() => job = null);
    }
  }

  Future<void> install() async {
    if (installing ||
        ready == null ||
        widget.state.locked ||
        widget.state.busy) {
      return;
    }
    setState(() {
      installing = true;
      issue = null;
      permission = false;
    });
    try {
      final result = await ready!.install();
      if (!mounted) return;
      if (result == InstallResult.saved) {
        context.notify(context.l.packageSaved);
        Navigator.pop(context);
      } else if (result == InstallResult.permission) {
        permission = true;
      }
    } catch (e) {
      if (e == UpdateIssue.invalid) {
        issue = UpdateIssue.invalid;
        ready = null;
      } else {
        issue = UpdateIssue.installation;
      }
    } finally {
      if (mounted) setState(() => installing = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final r = widget.release, s = c.l;
    final notes = r.localizedNotes(s.localeName);
    final valid = r.supports(target);
    return sheetBody(c, s.newUpdate(r.tag), [
      Text(
        '${s.version(appVersion)}  →  ${r.tag}',
        style: AppTextStyle.headline.of(c),
      ),
      if (notes.isNotEmpty) ...[
        _gap,
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(c).height * .28,
          ),
          child: SingleChildScrollView(
            child: Text(notes, style: AppTextStyle.callout.of(c)),
          ),
        ),
      ],
      _gap,
      if (!valid)
        hint(c, s.missingPackage)
      else if (job != null) ...[
        LayoutBuilder(
          builder: (c, box) => Stack(
            children: [
              Container(
                height: 6,
                width: box.maxWidth,
                color: c.colorScheme.primaryContainer,
              ),
              Container(
                height: 6,
                width: box.maxWidth * progress,
                color: c.colorScheme.primary,
              ),
            ],
          ),
        ),
        _gap,
        Center(child: Text(_percent(c, progress))),
        TextButton(onPressed: job!.close, child: Text(s.cancel)),
      ] else ...[
        if (issue != null) ...[
          hint(c, switch (issue) {
            UpdateIssue.invalid => s.invalidUpdate,
            UpdateIssue.installation => s.updateInstallError,
            _ => s.updateDownloadError,
          }, error: true),
          _gap,
        ],
        if (ready != null) ...[
          hint(c, s.updateVerified),
          if (target == UpdateTarget.portable) hint(c, s.portableHelp),
          if (permission) hint(c, s.allowInstall),
          _gap,
        ],
        FilledButton(
          onPressed: installing
              ? null
              : ready == null
              ? download
              : install,
          child: Text(
            installing
                ? s.working
                : ready == null
                ? s.downloadUpdate
                : switch (target) {
                    UpdateTarget.android => s.installUpdate,
                    UpdateTarget.portable => s.savePackage,
                    UpdateTarget.setup => s.restartUpdate,
                  },
          ),
        ),
      ],
      if (job == null && !installing) ...[
        TextButton(
          onPressed: () => c.attempt(() async {
            if (!await launchUrl(
              r.page,
              mode: LaunchMode.externalApplication,
            )) {
              throw Issue.failed;
            }
          }),
          child: Text(s.viewRelease),
        ),
        TextButton(onPressed: () => Navigator.pop(c), child: Text(s.skip)),
        TextButton(
          onPressed: () => c.attempt(() async {
            await widget.state.set('skipRelease', r.tag);
            if (c.mounted) Navigator.pop(c);
          }),
          child: Text(s.ignoreUpdate),
        ),
      ],
    ]);
  }
}
