import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const files = ['README.md', 'README.en.md', 'RELEASE_NOTES.md'];

  test('READMEs and release notes contain no emoji or GitHub shortcodes', () {
    // Plain digits, # and * are valid Markdown and version characters.
    const patterns = [
      r'\p{Extended_Pictographic}',
      r'\p{Emoji_Presentation}',
      r'\p{Emoji_Modifier}',
      r'\p{Regional_Indicator}',
      r'[\uFE0F\u20E3]',
      r':[a-zA-Z0-9_+-]+:',
    ];
    final emoji = RegExp(patterns.join('|'), unicode: true);
    expect(emoji.hasMatch('\u{1F680}'), isTrue);
    expect(emoji.hasMatch(':rocket:'), isTrue);
    expect(emoji.hasMatch('# Vaultra 1.2.0'), isFalse);
    for (final path in files) {
      for (final (i, line) in File(path).readAsLinesSync().indexed) {
        expect(emoji.hasMatch(line), isFalse, reason: '$path, line ${i + 1}');
      }
    }
  });

  test('Language links and local documentation links work in both READMEs', () {
    for (final (path, translation) in [
      ('README.md', 'README.en.md'),
      ('README.en.md', 'README.md'),
    ]) {
      final text = File(path).readAsStringSync();
      expect(text, contains(']($translation)'));
      expect(text, contains('](RELEASE_NOTES.md)'));
      for (final match in RegExp(r'\]\(([^)]+)\)').allMatches(text)) {
        final link = Uri.parse(match[1]!);
        if (link.hasScheme || link.path.isEmpty) continue;
        expect(
          File(link.path).existsSync(),
          isTrue,
          reason: '$path links to $link',
        );
      }
    }
  });
}
