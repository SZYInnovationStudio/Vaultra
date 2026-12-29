import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultra/ui/mark.dart';

void checkPng(Uint8List bytes, int side) {
  final data = ByteData.sublistView(bytes);
  expect(data.getUint32(0), 0x89504e47);
  expect(data.getUint32(16), side);
  expect(data.getUint32(20), side);
}

Map<int, Uint8List> readIcon(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  expect(data.getUint16(0, Endian.little), 0);
  expect(data.getUint16(2, Endian.little), 1);
  final count = data.getUint16(4, Endian.little);
  final sizes = <int, Uint8List>{};
  for (var i = 0; i < count; i++) {
    final entry = 6 + i * 16;
    final width = bytes[entry];
    expect(bytes[entry + 1], width);
    final side = width == 0 ? 256 : width;
    final size = data.getUint32(entry + 8, Endian.little);
    final start = data.getUint32(entry + 12, Endian.little);
    final png = Uint8List.sublistView(bytes, start, start + size);
    checkPng(png, side);
    sizes[side] = png;
  }
  expect(sizes.length, count);
  return sizes;
}

void main() {
  test('Windows and favicon containers embed matching square PNGs', () {
    final windows = readIcon('windows/runner/resources/app_icon.ico');
    final web = readIcon('web/favicon.ico');
    expect(windows.keys, containsAll([16, 24, 32, 48, 64, 128, 256]));
    expect(web.keys, containsAll([16, 32, 48]));
    for (final entry in web.entries) {
      expect(listEquals(windows[entry.key], entry.value), isTrue);
    }
    expect(
      listEquals(web[32], File('web/favicon.png').readAsBytesSync()),
      isTrue,
    );
    checkPng(File('assets/vaultra-1024.png').readAsBytesSync(), 1024);
  });

  test('Adaptive Android icons and SVG share the About mark', () {
    const res = 'android/app/src/main/res';
    for (final density in {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    }.entries) {
      checkPng(
        File('$res/mipmap-${density.key}/ic_launcher.png').readAsBytesSync(),
        density.value,
      );
    }
    for (final path in [
      '$res/drawable/launcher_foreground.xml',
      '$res/drawable/launcher_monochrome.xml',
      'assets/vaultra.svg',
      'web/favicon.svg',
    ]) {
      final vector = File(path).readAsStringSync();
      expect(vector, contains(VaultraMark.shield));
      expect(vector, contains(VaultraMark.keyhole));
      if (!path.contains('monochrome')) {
        expect(vector, contains(VaultraMark.wing));
      }
    }
  });
}
