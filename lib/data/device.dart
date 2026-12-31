import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data' show Int8List;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:zxing2/qrcode.dart';

import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import '../l10n/strings.dart';
import '../core/totp.dart';
import 'secret_service.dart';

class Device {
  static const channel = MethodChannel('cn.szystudio.vaultra/files');
  static bool get mobileSecurity => Platform.isAndroid;
  static bool get camera => Platform.isAndroid;

  static Future<bool> sidebarBackdrop(bool enabled) async {
    if (!Platform.isWindows) return false;
    try {
      return await channel.invokeMethod<bool>('sidebarBackdrop', enabled) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> caption(int rgb, bool dark) async {
    if (!Platform.isWindows) return;
    try {
      await channel.invokeMethod<void>(
        'caption',
        (rgb & 0xffffff) | (dark ? 0x1000000 : 0),
      );
    } on MissingPluginException {
      // A widget test has no Windows runner.
    } on PlatformException {
      // The native caption still follows the OS when customization fails.
    }
  }

  static Future<bool> authenticate(
    Strings s, {
    required bool deviceCredential,
  }) => LocalAuthentication().authenticate(
    localizedReason: s.bioPrompt,
    biometricOnly: mobileSecurity && !deviceCredential,
    authMessages: [
      AndroidAuthMessages(
        signInTitle: s.bio,
        signInHint: s.bioPrompt,
        cancelButton: s.cancel,
      ),
    ],
  );

  static Future<List<String>> fonts() async {
    final names = await channel.invokeListMethod<String>('fonts') ?? [];
    return names.where((v) => v.trim().isNotEmpty).toSet().toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  static Future<int> wallpaper() async {
    final source = await channel.invokeMethod<Object>('wallpaper');
    if (source is int) return source.toUnsigned(32);
    if (source is! String || source.isEmpty || source.startsWith(r'\\')) {
      throw Issue.wallpaper;
    }
    return Isolate.run(() {
      final file = File(source);
      if (file.lengthSync() > 32 * 1024 * 1024) throw Issue.wallpaper;
      return sampleColor(file.readAsBytesSync());
    });
  }

  static Future<int?> imageColor() async {
    final bytes = await pick(image: true);
    if (bytes == null) return null;
    return Isolate.run(() => sampleColor(bytes));
  }

  // Average the winning RGB bucket, favoring chromatic areas over borders.
  static int sampleColor(Uint8List data) {
    try {
      final decoder = img.findDecoderForData(data);
      final info = decoder?.startDecode(data);
      if (info == null || info.width * info.height > 36000000) {
        throw Issue.wallpaper;
      }
      final image = decoder!.decodeFrame(0)!;
      final buckets = <int, List<int>>{};
      final dx = (image.width ~/ 96).clamp(1, image.width);
      final dy = (image.height ~/ 96).clamp(1, image.height);
      for (int y = dy ~/ 2; y < image.height; y += dy) {
        for (int x = dx ~/ 2; x < image.width; x += dx) {
          final p = image.getPixel(x, y);
          if (p.aNormalized < .5) continue;
          final r = (p.rNormalized * 255).round(),
              g = (p.gNormalized * 255).round(),
              b = (p.bNormalized * 255).round();
          final bucket = buckets.putIfAbsent(
            ((r >> 5) << 6) | ((g >> 5) << 3) | (b >> 5),
            () => [0, 0, 0, 0, 0],
          );
          bucket[0]++;
          bucket[1] += r;
          bucket[2] += g;
          bucket[3] += b;
          bucket[4] += 24 + (r - g).abs() + (g - b).abs() + (r - b).abs();
        }
      }
      final best = buckets.values.reduce((a, b) => a[4] >= b[4] ? a : b);
      int mean(int i) => (best[i] / best.first).round();
      return 0xff000000 | (mean(1) << 16) | (mean(2) << 8) | mean(3);
    } catch (_) {
      throw Issue.wallpaper;
    }
  }

  static Future<void> hide(bool value) async {
    if (Platform.isAndroid) await channel.invokeMethod<void>('secure', value);
  }

  static Future<String?> directory() => Platform.isAndroid
      ? channel.invokeMethod<String>('directory')
      : getDirectoryPath();

  static String displayPath(String path) => path.startsWith('content://')
      ? Uri.decodeComponent(path.split('/tree/').last)
      : path;

  static Future<void> write(String dir, String name, Uint8List data) async {
    if (Platform.isAndroid) {
      await channel.invokeMethod<void>('write', [dir, name, data]);
    } else {
      final dest = p.join(dir, name);
      final tmp = File('$dest.part');
      await tmp.writeAsBytes(data, flush: true);
      await tmp.rename(dest);
    }
  }

  static Future<Uint8List?> pick({
    bool image = false,
    bool external = false,
  }) async {
    if (Platform.isAndroid) {
      return channel.invokeMethod<Uint8List>('pick', image);
    }
    final chosen = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          extensions: image
              ? ['jpg', 'jpeg', 'png', 'bmp', 'webp']
              : external
              ? [
                  'json',
                  'txt',
                  'csv',
                  'zip',
                  '2fas',
                  '1pux',
                  'authpro',
                  'aes',
                  'bin',
                  'otp',
                  'otpauth',
                  'export',
                  'backup',
                  'stratum',
                  'enc',
                ]
              : ['vaultra', 'json'],
        ),
      ],
    );
    if (chosen == null) return null;
    if (await chosen.length() > maxBackupBytes) throw Issue.file;
    return chosen.readAsBytes();
  }

  static String _decode(LuminanceSource source) =>
      QRCodeReader().decode(BinaryBitmap(HybridBinarizer(source))).text;

  /// YUV420 stores luminance in its first plane. CameraX can pad each row.
  static Future<String?> frame(
    Uint8List y,
    int width,
    int height,
    int stride,
  ) => Isolate.run(() {
    try {
      return _decode(
        RGBLuminanceSource.crop(
          Int8List.sublistView(y),
          stride,
          height,
          0,
          0,
          width,
          height,
        ),
      );
    } catch (_) {
      return null;
    }
  });

  static Future<String> scan(Uint8List bytes) => Isolate.run(() {
    try {
      final decoder = img.findDecoderForData(bytes);
      final info = decoder?.startDecode(bytes);
      if (info == null || info.width * info.height > 24000000) throw Issue.qr;
      final image = decoder!.decodeFrame(0)!;
      final source = RGBLuminanceSource(
        image.width,
        image.height,
        image
            .convert(numChannels: 4)
            .getBytes(order: img.ChannelOrder.abgr)
            .buffer
            .asInt32List(),
      );
      return _decode(source);
    } catch (_) {
      throw Issue.qr;
    }
  });
}
