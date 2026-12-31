import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultra/data/update_service.dart';

void main() {
  Map<String, Object> entry(
    String tag, {
    bool draft = false,
    bool preview = false,
  }) => {
    'tag_name': tag,
    'draft': draft,
    'prerelease': preview,
    'body': '# Vaultra\n## 简体中文\n中文内容\n## English\nEnglish notes',
    'assets': [
      for (final f in [
        'vaultra-update.json',
        'vaultra-update.json.sig',
        'Vaultra-1.10.0-android.apk',
      ])
        {
          'name': f,
          'state': 'uploaded',
          'browser_download_url': 'https://invalid.example/ignored',
        },
    ],
  };
  test('Release versions and package numbers match the build', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('version: $appVersion+$appBuild'),
    );
    expect(
      File('RELEASE_NOTES.md').readAsStringSync(),
      startsWith('# Vaultra $appVersion'),
    );
  });
  test('The download table links to this version and stays out of the app', () {
    final notes = File('RELEASE_NOTES.md').readAsStringSync();
    final release = ReleaseInfo('v$appVersion', notes, const {});
    final table = notes.split('## 简体中文').first;
    expect(table, contains('## 下载 / Downloads'));
    final links = RegExp(r'\]\(([^)]+)\)').allMatches(table).map((m) => m[1]);
    final names = [
      for (final target in UpdateTarget.values) release.fileName(target),
      'Vaultra-$appVersion-source.zip',
      'SHA256SUMS.txt',
      'vaultra-update.json',
      'vaultra-update.json.sig',
    ];
    expect(
      links,
      unorderedEquals(names.map((n) => release.asset(n).toString())),
    );
    for (final locale in ['zh_CN', 'zh_TW', 'en']) {
      expect(
        release.localizedNotes(locale),
        isNot(contains('/releases/download/')),
      );
    }
  });
  test(
    'Correctly orders semantic versions and filters prereleases and drafts',
    () {
      final list = [
        entry('v1.10.0'),
        entry('v1.9.0'),
        entry('v8.0.0', draft: true),
        entry('v2.0.0-beta.1', preview: true),
        entry('v999/..'),
      ];
      final release = ReleaseInfo.newest(list, previews: false)!;
      expect(release.tag, 'v1.10.0');
      expect(ReleaseInfo.newest(list, previews: true)!.tag, 'v2.0.0-beta.1');
      expect(
        ReleaseInfo.newest(entry('v$appVersion'), previews: false),
        isNull,
      );
      expect(ReleaseInfo.newest(entry('v1.2.0'), previews: false), isNull);
      expect(release.localizedNotes('zh_TW'), '中文内容');
      expect(release.localizedNotes('en'), 'English notes');
      expect(release.supports(UpdateTarget.android), isTrue);
      expect(release.supports(UpdateTarget.setup), isFalse);
      expect(
        release.asset(release.fileName(UpdateTarget.android)).toString(),
        'https://github.com/SZYInnovationStudio/Vaultra/releases/download/v1.10.0/Vaultra-1.10.0-android.apk',
      );
    },
  );
  test(
    'Signed metadata binds release, build, platform and exact bytes',
    () async {
      final ed = Ed25519(),
          release = ReleaseInfo.newest(entry('v1.10.0'), previews: false)!;
      final keys = await ed.newKeyPair();
      final pub = base64Encode((await keys.extractPublicKey()).bytes);
      final bytes = utf8.encode('fixture');
      final dir = await Directory.systemTemp.createTemp('vaultra-test');
      final file = File('${dir.path}/fixture.apk');
      addTearDown(() async {
        if (await file.exists()) await file.delete();
        await dir.delete();
      });
      Future<SignedPackage> verify({
        int build = 18,
        String tag = 'v1.10.0',
        bool corrupt = false,
        UpdateTarget target = UpdateTarget.android,
      }) async {
        final data = utf8.encode(
          jsonEncode({
            'tag': tag,
            'build': build,
            'assets': [
              {
                'name': release.fileName(UpdateTarget.android),
                'size': bytes.length,
                'sha256': sha256.convert(bytes).toString(),
              },
            ],
          }),
        );
        final signature = await ed.sign(data, keyPair: keys);
        return SignedPackage.verify(
          release,
          target,
          corrupt ? [...data, 32] : data,
          signature.bytes,
          publicKey: pub,
        );
      }

      final package = await verify();
      var cancel = false;
      await expectLater(
        package.receive(
          Stream.fromIterable([bytes.sublist(0, 3), bytes.sublist(3)]),
          file,
          canceled: () => cancel,
          progress: (_) => cancel = true,
        ),
        throwsA(UpdateIssue.canceled),
      );
      expect(await dir.list().isEmpty, isTrue);
      await expectLater(
        package.receive(
          Stream.value(bytes.sublist(0, 3)),
          file,
          canceled: () => false,
          progress: (_) {},
        ),
        throwsA(UpdateIssue.invalid),
      );
      expect(await dir.list().isEmpty, isTrue);
      await package.receive(
        Stream.value(bytes),
        file,
        canceled: () => false,
        progress: (v) => expect(v, 1),
      );
      await package.check(file);
      await file.writeAsString('changed');
      await expectLater(package.check(file), throwsA(UpdateIssue.invalid));
      await expectLater(verify(tag: 'v2.0.0'), throwsA(UpdateIssue.invalid));
      await expectLater(verify(build: appBuild), throwsA(UpdateIssue.invalid));
      await expectLater(verify(corrupt: true), throwsA(UpdateIssue.invalid));
      await expectLater(
        verify(target: UpdateTarget.portable),
        throwsA(UpdateIssue.invalid),
      );
    },
  );
  test('Closing a job prevents any new network activity', () async {
    final job = UpdateJob()..close();
    await expectLater(
      job.check(previews: false),
      throwsA(UpdateIssue.canceled),
    );
  });
}
