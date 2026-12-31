part of '../main.dart';

class Editor extends ConsumerStatefulWidget {
  const Editor({
    super.key,
    this.item,
    this.enterKey = false,
    this.chooseImage = false,
    this.forImport = false,
  });
  final bool enterKey, chooseImage, forImport;
  final Account? item;
  @override
  ConsumerState<Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<Editor> {
  final keyInput = TextEditingController(),
      account = TextEditingController(),
      issuer = TextEditingController(),
      folder = TextEditingController(),
      period = TextEditingController(text: '30');
  var algorithm = Algorithm.sha1;
  int digits = 6;
  bool manual = false,
      favorite = false,
      pinned = false,
      busy = false,
      preview = false;
  Timer? timeout;
  Object? error;

  @override
  void initState() {
    super.initState();
    final old = widget.item;
    if (old != null) {
      manual = true;
      account.text = old.account;
      issuer.text = old.issuer;
      folder.text = old.folder;
      favorite = old.favorite;
      pinned = old.pinned;
    } else if (widget.enterKey || widget.chooseImage) {
      manual = true;
      if (widget.chooseImage) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(photo());
        });
      }
    } else if (!Device.camera) {
      armTimeout();
    }
  }

  void armTimeout() {
    timeout?.cancel();
    if (!manual && !busy) {
      timeout = Timer(const Duration(seconds: 12), reveal);
    }
  }

  @override
  void dispose() {
    timeout?.cancel();
    for (final ctrl in [keyInput, account, issuer, folder, period]) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void reveal([Object? issue]) {
    if (!mounted) return;
    timeout?.cancel();
    setState(() {
      manual = true;
      error = issue;
    });
  }

  void parse(String text) {
    if (widget.forImport) {
      timeout?.cancel();
      if (ModalRoute.isCurrentOf(context) == true) Navigator.pop(context, text);
      return;
    }
    try {
      final data = Enrollment.parse(text);
      final spec = data.spec;
      keyInput.text = data.secret;
      issuer.text = data.issuer;
      account.text = data.account;
      algorithm = spec.algorithm;
      digits = spec.digits;
      period.text = spec.period.toString();
      preview = true;
      reveal();
    } catch (e) {
      reveal(e);
    }
  }

  Future<void> photo() async {
    if (busy) return;
    timeout?.cancel();
    setState(() => busy = true);
    try {
      final bytes = await ref
          .read(globalProvider)
          .systemDialog(() => Device.pick(image: true));
      if (bytes == null) return;
      final uri = await Device.scan(bytes);
      if (mounted) parse(uri);
    } catch (e) {
      reveal(e is Issue ? e : Issue.file);
    } finally {
      if (mounted) {
        setState(() => busy = false);
        armTimeout();
      }
    }
  }

  Future<void> save() async {
    if (busy) return;
    if (keyInput.text.contains('://')) {
      parse(keyInput.text);
      return;
    }
    setState(() => busy = true);
    try {
      final g = ref.read(globalProvider);
      final old = widget.item;
      final id = old?.id ?? newId();
      final steam = algorithm == Algorithm.steam;
      final item = Account(
        id: id,
        account: account.text.trim(),
        issuer: issuer.text.trim(),
        folder: folder.text.trim(),
        favorite: favorite,
        pinned: pinned,
        uses: old?.uses ?? 0,
        algorithm: old?.algorithm ?? algorithm.name,
        digits: old?.digits ?? (steam ? 5 : digits),
        period: old?.period ?? (steam ? 30 : int.tryParse(period.text) ?? 0),
        sealedKey: old?.sealedKey ?? await g.secrets.protect(id, keyInput.text),
      );
      if (g.locked) return;
      if (widget.forImport) {
        item.validate();
        keyInput.clear();
        if (mounted) Navigator.pop(context, item);
        return;
      }
      await g.save(item);
      keyInput.clear();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      reveal(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context, s = c.l, cs = c.colorScheme;
    final edit = widget.item != null;
    return sheetBody(
      c,
      edit
          ? s.edit
          : preview
          ? s.preview
          : manual
          ? s.manual
          : s.scan,
      [
        if (!manual) ...[
          if (Device.camera)
            SizedBox(
              height: (MediaQuery.sizeOf(c).height * .53).clamp(142.0, 480.0),
              child: Surface(
                shape: AppShape.all(24),
                color: const Color(0xff10141d),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: busy
                      ? Center(
                          child: Text(
                            s.working,
                            style: const TextStyle(color: Color(0xffffffff)),
                          ),
                        )
                      : _Scanner(
                          state: ref.read(globalProvider),
                          onRead: parse,
                          onReady: armTimeout,
                          onError: () => reveal(Issue.camera),
                        ),
                ),
              ),
            )
          else
            Surface(
              shape: AppShape.all(24),
              color: cs.primaryContainer.withValues(alpha: .48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 12,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlyphIcon(_scan, size: 60, color: cs.primary),
                    _gap,
                    FilledButton.icon(
                      onPressed: busy ? null : photo,
                      icon: const GlyphIcon(_photo, size: 19),
                      label: Text(busy ? s.working : s.photo),
                    ),
                  ],
                ),
              ),
            ),
          _gap,
          hint(c, Device.camera ? s.cameraHelp : s.photoHelp),
          _gap,
          FilledButton(onPressed: busy ? null : reveal, child: Text(s.manual)),
          if (Device.camera)
            TextButton(onPressed: busy ? null : photo, child: Text(s.photo)),
          _gap,
          hint(c, s.microsoft),
        ] else ...[
          if (!edit) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton(onPressed: photo, child: Text(s.photo)),
                if (Device.camera)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        manual = false;
                        error = null;
                        preview = false;
                      });
                    },
                    child: Text(s.scan),
                  ),
              ],
            ),
            if (error != null) ...[
              hint(c, c.failure(error!), error: true),
              _gap,
            ],
            field(
              c,
              s.key,
              keyInput,
              hidden: true,
              changed: (v) {
                if (!widget.forImport &&
                    v.trim().toLowerCase().startsWith('otpauth://') &&
                    v.contains('secret=')) {
                  parse(v);
                }
              },
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => parse(keyInput.text),
                child: Text(s.parse),
              ),
            ),
          ],
          field(c, s.account, account),
          field(c, s.issuer, issuer),
          field(c, s.group, folder),
          if (!edit) ...[
            hint(c, s.algorithm),
            const SizedBox(height: 6),
            SegmentedControl<Algorithm>(
              segments: [
                (Algorithm.sha1, s.sha1),
                (Algorithm.sha256, s.sha256),
                (Algorithm.sha512, s.sha512),
                (Algorithm.steam, s.steam),
              ],
              value: algorithm,
              onChanged: (v) => setState(() {
                algorithm = v;
                if (digits == 5) digits = 6;
              }),
            ),
            if (algorithm != Algorithm.steam) ...[
              _gap,
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        hint(c, s.digits),
                        const SizedBox(height: 6),
                        SegmentedControl<int>(
                          segments: [(6, c.numText(6)), (8, c.numText(8))],
                          value: digits,
                          onChanged: (v) => setState(() => digits = v),
                        ),
                      ],
                    ),
                  ),
                  _space,
                  Expanded(child: field(c, s.period, period, numeric: true)),
                ],
              ),
            ],
          ],
          _gap,
          group([
            row(
              s.favorite,
              icon: _star,
              trailing: Switch(
                value: favorite,
                onChanged: (v) => setState(() => favorite = v),
              ),
            ),
            row(
              s.pin,
              icon: Glyphs.pin,
              trailing: Switch(
                value: pinned,
                onChanged: (v) => setState(() => pinned = v),
              ),
            ),
          ]),
          _gap,
          if (error != null) ...[hint(c, c.failure(error!), error: true), _gap],
          FilledButton(
            onPressed: busy ? null : save,
            child: Text(widget.forImport ? s.importPreview : s.save),
          ),
          if (!edit) ...[_gap, hint(c, s.microsoft)],
        ],
      ],
    );
  }
}
