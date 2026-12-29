import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultra/ui/mark.dart';

// flutter test tool/launcher.dart
const res = 'android/app/src/main/res';
String hex(ui.Color c) =>
    '#${(c.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
final top = hex(VaultraMark.top),
    bottom = hex(VaultraMark.bottom),
    ice = hex(VaultraMark.ice);

void save(String name, List<int> bytes) {
  final file = File(name);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes);
}

void xml(String name, String data) {
  final file = File(name);
  file.parent.createSync(recursive: true);
  file.writeAsStringSync('${data.trim()}\n');
}

String svg() =>
    '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="1024" height="1024" role="img" aria-label="Vaultra">
  <defs>
    <linearGradient id="blue" x2="1" y2="1">
      <stop stop-color="$top"/>
      <stop offset="1" stop-color="$bottom"/>
    </linearGradient>
  </defs>
  <path fill="url(#blue)" d="${VaultraMark.tile}"/>
  <path fill="#fff" d="${VaultraMark.shield}"/>
  <path fill="$ice" d="${VaultraMark.wing}"/>
  <path fill="#fff" d="${VaultraMark.keyhole}"/>
</svg>
''';

void adaptiveIcons() {
  xml('$res/drawable/launcher_background.xml', '''
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <gradient android:angle="315" android:startColor="$top" android:endColor="$bottom"/>
</shape>
''');
  for (final mono in [false, true]) {
    final name = mono ? 'monochrome' : 'foreground';
    final wing = mono
        ? ''
        : '<path android:fillColor="$ice" android:pathData="${VaultraMark.wing}"/>';
    xml('$res/drawable/launcher_$name.xml', '''
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="100" android:viewportHeight="100">
    <group android:pivotX="50" android:pivotY="50" android:scaleX="0.71" android:scaleY="0.71">
        <path android:fillColor="#ffffff" android:pathData="${VaultraMark.shield}"/>
        $wing
        <path android:fillColor="#ffffff" android:pathData="${VaultraMark.keyhole}"/>
    </group>
</vector>
''');
    final api = mono ? 33 : 26;
    final mask = mono
        ? '<monochrome android:drawable="@drawable/launcher_monochrome"/>'
        : '';
    xml('$res/mipmap-anydpi-v$api/ic_launcher.xml', '''
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/launcher_background"/>
    <foreground android:drawable="@drawable/launcher_foreground"/>
    $mask
</adaptive-icon>
''');
  }
}

Future<Uint8List> png(int side) async {
  final recorder = ui.PictureRecorder();
  VaultraMark(small: side <= 24)
      .paint(ui.Canvas(recorder), ui.Size.square(side.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(side, side);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return bytes!.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
}

Uint8List ico(List<int> sizes, Map<int, Uint8List> images) {
  final header = ByteData(6 + sizes.length * 16)
    ..setUint16(2, 1, Endian.little)
    ..setUint16(4, sizes.length, Endian.little);
  final buffer = BytesBuilder();
  for (final (i, side) in sizes.indexed) {
    final data = images[side]!;
    final pos = 6 + 16 * i;
    header
      ..setUint8(pos, side % 256)
      ..setUint8(pos + 1, side % 256)
      ..setUint16(pos + 4, 1, Endian.little)
      ..setUint16(pos + 6, 32, Endian.little)
      ..setUint32(pos + 8, data.length, Endian.little)
      ..setUint32(
        pos + 12,
        header.lengthInBytes + buffer.length,
        Endian.little,
      );
    buffer.add(data);
  }
  return (BytesBuilder()
        ..add(header.buffer.asUint8List())
        ..add(buffer.takeBytes()))
      .takeBytes();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('generate all Vaultra icons from a single vector', () async {
    const android = {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };
    const windows = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256];
    final images = {
      for (final side in {...android.values, ...windows, 180, 512, 1024})
        side: await png(side),
    };
    for (final entry in android.entries) {
      save('$res/mipmap-${entry.key}/ic_launcher.png', images[entry.value]!);
    }
    adaptiveIcons();
    save('windows/runner/resources/app_icon.ico', ico(windows, images));
    save('assets/vaultra-1024.png', images[1024]!);
    xml('assets/vaultra.svg', svg());
    xml('web/favicon.svg', svg());
    save('web/favicon.png', images[32]!);
    save('web/favicon.ico', ico([16, 32, 48], images));
    save('web/apple-touch-icon.png', images[180]!);
    for (final side in [192, 512]) {
      save('web/icons/Icon-$side.png', images[side]!);
    }
  });
}
