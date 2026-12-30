part of '../main.dart';

class _Scanner extends StatefulWidget {
  const _Scanner({
    required this.state,
    required this.onRead,
    required this.onError,
    required this.onReady,
  });
  final GlobalState state;
  final VoidCallback onReady;
  final ValueChanged<String> onRead;
  final VoidCallback onError;
  @override
  State<_Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<_Scanner> with WidgetsBindingObserver {
  camera.CameraController? controller;
  bool decoding = false;
  final clock = Stopwatch()..start();
  int lastScan = -500, generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    start();
  }

  Future<void> start() async {
    final session = ++generation;
    try {
      final cameras = await camera.availableCameras();
      if (!mounted || session != generation) return;
      final selected = cameras.firstWhere(
        (c) => c.lensDirection == camera.CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final next = camera.CameraController(
        selected,
        camera.ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: camera.ImageFormatGroup.yuv420,
      );
      controller = next;
      await widget.state.systemDialog(next.initialize);
      if (!mounted || session != generation) return;
      await next.startImageStream((image) => analyze(image, session));
      if (mounted && session == generation) {
        setState(() {});
        widget.onReady();
      }
    } catch (_) {
      if (mounted && session == generation) widget.onError();
    }
  }

  Future<void> analyze(camera.CameraImage frame, int session) async {
    if (decoding ||
        session != generation ||
        clock.elapsedMilliseconds - lastScan < 240) {
      return;
    }
    decoding = true;
    lastScan = clock.elapsedMilliseconds;
    try {
      final plane = frame.planes.first;
      final result = await Device.frame(
        plane.bytes,
        frame.width,
        frame.height,
        plane.bytesPerRow,
      );
      if (result != null && mounted && session == generation) {
        generation++;
        widget.onRead(result);
      }
    } catch (_) {
      if (mounted && session == generation) widget.onError();
    } finally {
      decoding = false;
    }
  }

  void stop() {
    generation++;
    final current = controller;
    controller = null;
    unawaited(current?.dispose());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      stop();
      setState(() {});
    } else if (state == AppLifecycleState.resumed && controller == null) {
      start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = controller;
    if (current == null || !current.value.isInitialized) {
      return Surface(
        color: context.colorScheme.primaryContainer,
        child: Center(child: Text(context.l.working)),
      );
    }
    return ValueListenableBuilder<camera.CameraValue>(
      valueListenable: current,
      builder: (c, value, _) {
        final orientation =
            value.previewPauseOrientation ??
            value.lockedCaptureOrientation ??
            value.deviceOrientation;
        final landscape =
            orientation == DeviceOrientation.landscapeLeft ||
            orientation == DeviceOrientation.landscapeRight;
        final ratio = landscape ? value.aspectRatio : 1 / value.aspectRatio;
        // CameraPreview applies the camera plugin's orientation transform.
        // The foreground mask and the complete texture share one rectangle.
        return ScanViewport(
          aspectRatio: ratio,
          preview: camera.CameraPreview(current),
        );
      },
    );
  }
}

/// Fits the entire rotated camera image, including both short edges.
class ScanViewport extends StatelessWidget {
  const ScanViewport({
    super.key,
    required this.aspectRatio,
    required this.preview,
  });
  final double aspectRatio;
  final Widget preview;

  static Rect finder(Size size) => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: size.shortestSide * .76,
    height: size.shortestSide * .76,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, box) {
      final size = applyBoxFit(
        BoxFit.contain,
        Size(aspectRatio, 1),
        box.biggest,
      ).destination;
      return Center(
        child: SizedBox.fromSize(
          size: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              preview,
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    key: ValueKey('scanMask'),
                    painter: _ViewfinderPaint(),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ViewfinderPaint extends CustomPainter {
  const _ViewfinderPaint();
  @override
  void paint(Canvas canvas, Size size) {
    final frame = ScanViewport.finder(size);
    final radius = math.min(16.0, frame.width * .085);
    final window = RRect.fromRectAndRadius(frame, Radius.circular(radius));
    final mask = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(window);
    canvas.drawPath(mask, Paint()..color = const Color(0x88060c1a));
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1
      ..color = const Color(0xafffffff);
    canvas.drawRRect(window, outline);
    final arm = frame.width * .19;
    final corner = Path()
      ..moveTo(0, arm)
      ..lineTo(0, radius)
      ..arcToPoint(Offset(radius, 0), radius: Radius.circular(radius))
      ..lineTo(arm, 0);
    canvas.save();
    canvas.translate(frame.center.dx, frame.center.dy);
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(-frame.width / 2, -frame.height / 2);
      canvas.drawPath(
        corner,
        outline
          ..strokeWidth = 5
          ..color = const Color(0x45000000),
      );
      canvas.drawPath(
        corner,
        outline
          ..strokeWidth = 3
          ..color = const Color(0xffffffff),
      );
      canvas.restore();
      canvas.rotate(math.pi / 2);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ViewfinderPaint oldDelegate) => false;
}
