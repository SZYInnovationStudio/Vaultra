import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:vaultra/core/service_icons.dart';

import 'ui_test.dart' show boot;

void main() {
  test(
    'Brand names, domains, localized aliases and account labels match locally',
    () {
      const examples = {
        ' GitHub ': 'github',
        'gitHub:alice@example.org': 'github',
        'GitHub (Personal)': 'github',
        'GitHub（工作）': 'github',
        'github.com': 'github',
        'https://github.com/settings/security': 'github',
        'accounts.google.com': 'google',
        'GitLab.com': 'gitlab',
        'Microsoft Account': 'microsoft',
        'ChatGPT': 'openai',
        '腾讯云': 'tencentcloud',
        '阿里云': 'alibabacloud',
        'console.aws.amazon.com': 'aws',
        'www.amazon.com': 'amazon',
        'Twitter': 'x',
      };
      for (final e in examples.entries) {
        expect(
          serviceIconFor(e.key, dark: false),
          'assets/services/${e.value}.png',
          reason: e.key,
        );
      }
      for (final name in [
        '',
        'NotGitHub',
        'github.com.evil.test',
        'github@other.org',
        'alice@gmail.com',
        'https://github.com@elsewhere.org',
        'my-github.com',
        'unrelated:github',
        'https://example.com/github.com',
        '../github',
      ]) {
        expect(serviceIconFor(name, dark: false), isNull, reason: name);
      }
    },
  );

  test(
    'All service artwork is readable and reachable in the correct theme',
    () {
      final files = Directory('assets/services').listSync().whereType<File>();
      final names = files.map((file) => file.uri.pathSegments.last).toSet();
      expect(names, contains('github_dark.png'));
      for (final file in files) {
        final name = file.uri.pathSegments.last;
        final id = name.replaceFirst(RegExp(r'(_dark)?\.png$'), '');
        final variant = names.contains('${id}_dark.png') ? '${id}_dark' : id;
        expect(serviceIconFor(id, dark: true), 'assets/services/$variant.png');
        expect(serviceIconFor(id, dark: false), 'assets/services/$id.png');
        expect(names, contains('$id.png'));
        expect(img.decodePng(file.readAsBytesSync()), isNotNull, reason: name);
      }
    },
  );

  testWidgets(
    'Editing an issuer refreshes the list and favorites, including dark mode',
    (t) async {
      final g = await boot(t);
      final item = g.favorites().first;
      await g.set('mode', 1);
      await g.save(item.copyWith(issuer: 'GitHub'));
      await t.pumpAndSettle();
      final light = find.image(const AssetImage('assets/services/github.png'));
      final dark = find.image(
        const AssetImage('assets/services/github_dark.png'),
      );
      expect(light, findsNWidgets(2));
      await g.set('mode', 2);
      await t.pumpAndSettle();
      expect(light, findsNothing);
      expect(dark, findsNWidgets(2));
      await g.save(
        item.copyWith(issuer: 'Unlisted', account: 'alice@gmail.com'),
      );
      await t.pumpAndSettle();
      expect(dark, findsNothing);
      expect(find.text('U'), findsOneWidget);
      expect(
        find.image(const AssetImage('assets/services/google.png')),
        findsNothing,
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
