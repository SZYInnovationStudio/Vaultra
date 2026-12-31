part of '../main.dart';

Future<void> _openImport(BuildContext c, GlobalState state) async {
  final result = await Navigator.of(c).push<(int, int)>(
    PageRouteBuilder(
      pageBuilder: (_, _, _) => _ExternalImport(state),
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(.05, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
          child: child,
        ),
      ),
    ),
  );
  if (result != null && c.mounted) {
    c.notify(c.l.importDone(c.numText(result.$1), c.numText(result.$2)));
  }
}

extension _SourceGuide on ImportSource {
  ({String title, String detail, String step}) describe(Strings l) {
    final (title, detail, step) = switch (this) {
      ImportSource.google => (
        l.importGoogle,
        l.importGoogleSummary,
        l.importGoogleGuide,
      ),
      ImportSource.lastPass => (
        l.importLastPass,
        l.importLastPassSummary,
        l.importLastPassGuide,
      ),
      ImportSource.onePassword => (
        l.importOnePassword,
        l.importOnePasswordSummary,
        l.importOnePasswordGuide,
      ),
      ImportSource.aegis => (
        l.importAegis,
        l.importAegisSummary,
        l.importAegisGuide,
      ),
      ImportSource.proton => (
        l.importProton,
        l.importProtonSummary,
        l.importProtonGuide,
      ),
      ImportSource.bitwarden => (
        l.importBitwarden,
        l.importBitwardenSummary,
        l.importBitwardenGuide,
      ),
      ImportSource.ente => (
        l.importEnte,
        l.importEnteSummary,
        l.importEnteGuide,
      ),
      ImportSource.stratum => (
        l.importStratum,
        l.importStratumSummary,
        l.importStratumGuide,
      ),
      ImportSource.andOtp => (
        l.importAndOtp,
        l.importAndOtpSummary,
        l.importAndOtpGuide,
      ),
      ImportSource.raivo => (
        l.importRaivo,
        l.importRaivoSummary,
        l.importRaivoGuide,
      ),
      ImportSource.twoFas => (
        l.importTwoFas,
        l.importTwoFasSummary,
        l.importTwoFasGuide,
      ),
      ImportSource.generic => (
        l.importGeneric,
        l.importGenericSummary,
        l.importGenericGuide,
      ),
    };
    return (title: title, detail: detail, step: step);
  }

  String next(Strings l) => switch (this) {
    ImportSource.google =>
      Device.camera ? l.importGoogleCamera : l.importGoogleNext,
    ImportSource.ente ||
    ImportSource.stratum ||
    ImportSource.andOtp ||
    ImportSource.raivo ||
    ImportSource.twoFas => l.importNextEncrypted,
    ImportSource.lastPass ||
    ImportSource.onePassword ||
    ImportSource.bitwarden => l.importNextVault,
    ImportSource.generic => l.importNextGeneric,
    _ => l.importNextFile,
  };

  Widget badge(BuildContext c, double size) {
    final logo = switch (this) {
      ImportSource.google => 'google_authenticator.png',
      ImportSource.lastPass => 'lastpass.png',
      ImportSource.onePassword => 'onepassword.webp',
      ImportSource.aegis => 'aegis.webp',
      ImportSource.proton => 'proton_authenticator.webp',
      ImportSource.bitwarden => 'bitwarden.webp',
      ImportSource.ente => 'ente.webp',
      ImportSource.stratum => 'authenticatorpro.webp',
      ImportSource.andOtp => 'andotp.webp',
      ImportSource.raivo => 'raivo.webp',
      ImportSource.twoFas => 'auth.png',
      ImportSource.generic => null,
    };
    return SizedBox.square(
      dimension: size,
      child: logo == null
          ? GlyphIcon(
              const Glyph([
                GlyphPath(
                  'M6 2.5H14L19.5 8V20Q19.5 21.5 18 21.5H6Q4.5 21.5 4.5 20V4Q4.5 2.5 6 2.5Z',
                ),
                GlyphPath('M14 3V8H19 M8.5 12H15.5 M8.5 16H13', role: _line),
              ]),
              size: size,
              color: c.colorScheme.primary,
            )
          : Padding(
              padding: EdgeInsets.all(size * .05),
              child: Image.asset(
                'assets/import/logo_$logo',
                excludeFromSemantics: true,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
    );
  }
}

String _importError(BuildContext c, Object issue) {
  final s = c.l;
  return switch (issue) {
    ImportProblem.format => s.importFormat,
    ImportProblem.damaged => s.damaged,
    ImportProblem.empty => s.importEmpty,
    ImportProblem.passwordRequired => s.importPassHint,
    ImportProblem.password => s.wrongPassword,
    ImportProblem.plainAegis => s.importPlainAegis,
    ImportProblem.plainOnly => s.importPlain,
    ImportProblem.tooLarge => s.importSize,
    ImportProblem.differentBatch => s.importBatchOther,
    ImportProblem.repeatedPage => s.importBatchRepeat,
    ImportProblem.unsupported => s.importUnsupported,
    ImportProblem.key => s.invalidKey,
    ImportProblem.parameters => s.invalidParams,
    ImportProblem.account => s.invalidAccount,
    ImportProblem.uri => s.invalidUri,
    ImportProblem.resources => s.importResources,
    _ => c.failure(issue),
  };
}

enum _Input { file, image, camera, manual, password }

class _ExternalImport extends StatefulWidget {
  const _ExternalImport(this.state);
  final GlobalState state;

  @override
  State<_ExternalImport> createState() => _ExternalImportState();
}

class _ExternalImportState extends State<_ExternalImport> {
  final _password = TextEditingController();
  GlobalState get g => widget.state;
  ImportSource? source;
  ImportPreview? preview;
  ImportBatch batch = ImportBatch();
  Uint8List? encrypted;
  Object? error;
  bool busy = false, replace = false, closed = false;

  @override
  void initState() {
    super.initState();
    g.addListener(_checkLock);
  }

  void _checkLock() {
    if (!g.locked || closed || !mounted) return;
    closed = true;
    _password.clear();
    encrypted = null;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final navigator = Navigator.of(context);
    navigator.popUntil((r) => r == route || r.isFirst);
    if (route.isCurrent) navigator.pop();
  }

  @override
  void dispose() {
    g.removeListener(_checkLock);
    _password.dispose();
    encrypted = null;
    super.dispose();
  }

  bool get active => mounted && !closed && !g.locked;

  void _reset(ImportSource? next) {
    if (busy) return;
    _password.clear();
    setState(() {
      error = null;
      source = next;
      replace = false;
      batch = ImportBatch();
      preview = null;
      encrypted = null;
    });
  }

  void _back() {
    if (busy) return;
    if (source == null) {
      Navigator.pop(context);
    } else {
      _reset(preview == null && encrypted == null ? null : source);
    }
  }

  Future<void> _read(_Input input) async {
    if (busy || !active) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      Uint8List? bytes;
      String? password;
      switch (input) {
        case _Input.file:
          bytes = await g.systemDialog(() => Device.pick(external: true));
        case _Input.image:
          final image = await g.systemDialog(() => Device.pick(image: true));
          if (image == null || !active) return;
          bytes = utf8.encode(await Device.scan(image));
        case _Input.camera:
        case _Input.manual:
          final value = await showFormSheet<Object>(
            context: context,
            props: const SheetProps(detents: [.96]),
            builder: (_) =>
                Editor(forImport: true, enterKey: input == _Input.manual),
          );
          if (!active || value == null) return;
          if (value is Account) {
            final prepared = await ImportPreview.prepare(g.secrets, g.items, [
              value,
            ]);
            if (active) preview = prepared;
            return;
          }
          bytes = utf8.encode(value as String);
        case _Input.password:
          bytes = encrypted;
          password = _password.text;
          _password.clear();
          FocusManager.instance.primaryFocus?.unfocus();
      }
      if (!active || bytes == null) return;
      try {
        final page = await ImportPage.read(
          g.secrets,
          source!,
          bytes,
          password: password,
        );
        if (!active) return;
        batch.add(page);
      } on ImportProblem catch (problem) {
        if (problem != ImportProblem.passwordRequired) rethrow;
        if (active) encrypted = bytes;
        return;
      }
      if (batch.complete) {
        final prepared = await batch.preview(g.secrets, g.items);
        if (!active) return;
        encrypted = null;
        preview = prepared;
      }
    } catch (e) {
      if (active) {
        error = e is ImportProblem || e is Issue ? e : Issue.file;
        if (e != ImportProblem.password) encrypted = null;
        if (batch.complete) batch = ImportBatch();
      }
    } finally {
      if (active) setState(() => busy = false);
    }
  }

  Future<void> _commit() async {
    if (busy || !active || preview == null) return;
    final accounts = preview!.selected(replace);
    if (accounts.isEmpty) return;
    final s = context.l;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (replace && !await confirm(context, s.confirmReplace, s.replaceHelp)) {
        return;
      }
      if (!active) return;
      await g.importAccounts(accounts, replace: replace);
      if (!mounted || !active) return;
      closed = true;
      Navigator.pop(context, (accounts.length, preview!.skipped(replace)));
    } catch (e) {
      if (active) error = e is Issue ? e : Issue.storage;
    } finally {
      if (active) setState(() => busy = false);
    }
  }

  Widget _sourceList(BuildContext c) => _pageList(
    key: const ValueKey('importSources'),
    top: _pageTop(c),
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
    children: [
      hint(c, c.l.chooseAppHint),
      _gap,
      group([
        for (final source in ImportSource.values)
          PressRegion(
            onTap: () => _reset(source),
            child: ListRow(
              leading: source.badge(c, 40),
              title: Text(source.describe(c.l).title),
              subtitle: Text(source.describe(c.l).detail),
              minVerticalPadding: 13,
              trailing: const GlyphIcon(Glyphs.chevronForward, size: 16),
            ),
          ),
      ]),
    ],
  );

  Widget _step(BuildContext c, int number, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Surface(
        shape: AppShape.all(14),
        color: c.colorScheme.primaryContainer,
        child: SizedBox.square(
          dimension: 26,
          child: Center(
            child: Text(
              c.numText(number),
              style: AppTextStyle.footnote
                  .of(c, emphasized: true)
                  .copyWith(color: c.colorScheme.onPrimaryContainer),
            ),
          ),
        ),
      ),
      _space,
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            text,
            style: AppTextStyle.callout.of(c).copyWith(height: 1.45),
          ),
        ),
      ),
    ],
  );

  Widget _guide(BuildContext c, ImportSource app) {
    final s = c.l;
    final google = app == ImportSource.google;
    final qr = google || app == ImportSource.generic;
    final buttons = <(_Input, Glyph, String)>[
      if (!google) (_Input.file, _backup, s.importFilePick),
      if (qr && Device.camera) (_Input.camera, _scan, s.scan),
      if (qr) (_Input.image, _photo, s.importImage),
      if (batch.received == 0 &&
          (app == ImportSource.generic || app == ImportSource.lastPass))
        (_Input.manual, _edit, s.importManual),
    ];
    return LayoutBuilder(
      builder: (c, constraints) {
        final top = _pageTop(c);
        final inset = MediaQuery.viewInsetsOf(c).bottom;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, top + 8, 22, 18 + inset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, constraints.maxHeight - top - 26 - inset),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: constraints.maxHeight < 560
                            ? 12
                            : (constraints.maxHeight * .06).clamp(14, 52),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          app.badge(c, 64),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: GlyphIcon(
                              _migrationArrow,
                              size: 28,
                              color: c.colorScheme.primary,
                            ),
                          ),
                          brand(c, 64),
                        ],
                      ),
                    ),
                    Card(
                      radius: 22,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (encrypted != null) ...[
                            hint(c, s.importPassHint),
                            _gap,
                            field(
                              c,
                              s.importPass,
                              _password,
                              hidden: true,
                              autofocus: true,
                              submit: (_) => _read(_Input.password),
                            ),
                          ] else ...[
                            _step(c, 1, app.describe(s).step),
                            _gap,
                            _step(c, 2, app.next(s)),
                          ],
                        ],
                      ),
                    ),
                    _gap,
                    if (batch.received > 0)
                      Text(
                        s.importBatch(
                          c.numText(batch.received),
                          c.numText(batch.total),
                        ),
                        style: AppTextStyle.callout
                            .of(c)
                            .copyWith(color: c.colorScheme.primary),
                      )
                    else
                      hint(c, s.importPrivacy),
                    _gap,
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (error != null) ...[
                      hint(c, _importError(c, error!), error: true),
                      _gap,
                    ],
                    if (encrypted != null)
                      FilledButton(
                        key: ValueKey(busy),
                        onPressed: busy ? null : () => _read(_Input.password),
                        child: Text(busy ? s.working : s.importUnlock),
                      )
                    else ...[
                      FilledButton.icon(
                        key: ValueKey(busy),
                        onPressed: busy ? null : () => _read(buttons.first.$1),
                        icon: GlyphIcon(buttons.first.$2, size: 19),
                        label: Text(busy ? s.working : buttons.first.$3),
                      ),
                      if (buttons.length > 1)
                        Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            for (final (action, _, label) in buttons.skip(1))
                              TextButton(
                                key: ValueKey((action, busy)),
                                onPressed: busy ? null : () => _read(action),
                                child: Text(label),
                              ),
                          ],
                        ),
                    ],
                    if (batch.received > 0)
                      TextButton(
                        onPressed: busy ? null : () => _reset(app),
                        child: Text(s.importRestart),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _preview(BuildContext c, ImportPreview data) {
    final s = c.l;
    final count = data.unique.length - (replace ? 0 : data.existing.length);
    const inset = EdgeInsets.symmetric(horizontal: 18);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _BarClearance(_pageTop(c)),
              ),
              SliverPadding(
                padding: inset,
                sliver: SliverList.list(
                  children: [
                    if (data.unique.isNotEmpty) ...[
                      _importMode(s, replace, (v) {
                        if (!busy) setState(() => replace = v);
                      }),
                      const SizedBox(height: 10),
                      hint(
                        c,
                        replace ? s.replaceHelp : s.importMerge,
                        error: replace,
                      ),
                      heading(
                        c,
                        s.importStatus(
                          c.numText(count),
                          c.numText(data.skipped(replace)),
                        ),
                      ),
                    ] else
                      heading(c, s.importEmpty),
                    if (data.failures.isNotEmpty)
                      hint(
                        c,
                        s.importIssues(c.numText(data.failures.length)),
                        error: true,
                      ),
                  ],
                ),
              ),
              SliverPadding(
                padding: inset,
                sliver: SliverList.builder(
                  itemCount: data.failures.length,
                  itemBuilder: (c, i) {
                    final failure = data.failures[i];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: hint(
                        c,
                        s.importRowError(
                          c.numText(failure.row),
                          _importError(c, failure.problem),
                        ),
                        error: true,
                      ),
                    );
                  },
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                sliver: SliverList.builder(
                  itemCount: data.unique.length,
                  itemBuilder: (c, i) {
                    final account = data.unique[i];
                    final skipped =
                        !replace && data.existing.contains(account.id);
                    final detail = [
                      if (account.issuer.isNotEmpty &&
                          account.issuer != account.account)
                        account.account,
                      if (account.folder.isNotEmpty) account.folder,
                      if (skipped) s.importExisting,
                    ].join(' · ');
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        radius: 18,
                        padding: EdgeInsets.zero,
                        child: ListRow(
                          leading: GlyphIcon(
                            skipped ? _list : _shield,
                            color: skipped
                                ? c.colorScheme.onSurfaceVariant
                                : c.colorScheme.primary,
                          ),
                          title: Text(
                            account.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: detail.isEmpty
                              ? null
                              : Text(
                                  detail,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                          minVerticalPadding: 12,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (error != null) ...[
                hint(c, _importError(c, error!), error: true),
                _gap,
              ],
              if (data.unique.isEmpty)
                FilledButton(onPressed: _back, child: Text(s.back))
              else
                FilledButton(
                  key: ValueKey(busy || count == 0),
                  onPressed: busy || count == 0 ? null : _commit,
                  child: Text(busy ? s.working : s.importAction),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context, s = c.l;
    final title = preview != null
        ? s.importPreview
        : source?.describe(s).title ?? s.chooseApp;
    return PopScope(
      canPop: source == null && !busy,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: Surface(
        color: Theme.of(c).scaffoldBackgroundColor,
        child: SafeArea(
          top: !ViewScope.isMobileOf(c),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 688),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 190),
                    layoutBuilder: (child, previous) => Stack(
                      fit: StackFit.expand,
                      children: [
                        for (final old in previous) IgnorePointer(child: old),
                        ?child,
                      ],
                    ),
                    child: KeyedSubtree(
                      key: ValueKey((
                        source,
                        preview != null,
                        encrypted != null,
                      )),
                      child: preview != null
                          ? _preview(c, preview!)
                          : source == null
                          ? _sourceList(c)
                          : _guide(c, source!),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: _PageBar(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: SizedBox(
                          height: 54,
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: s.back,
                                onPressed: busy ? null : _back,
                                icon: const GlyphIcon(Glyphs.chevronBack),
                              ),
                              _space,
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.title1.of(
                                    c,
                                    emphasized: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _migrationArrow = Glyph([
  GlyphPath('M3 12H21 M14 5L21 12L14 19', role: _line),
]);
