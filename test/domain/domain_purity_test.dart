import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Garantit que `lib/domain` reste en Dart pur (règle d'architecture).
void main() {
  const allowedPrefixes = [
    'dart:async',
    'dart:collection',
    'dart:convert',
    'dart:core',
    'dart:math',
    'package:melodix/domain/',
    'package:melodix/core/errors/',
  ];
  final importPattern = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

  test('lib/domain n’importe ni Flutter, ni drift, ni package système', () {
    final violations = <String>[];
    final files = Directory('lib/domain')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in files) {
      for (final line in file.readAsLinesSync()) {
        final uri = importPattern.firstMatch(line)?.group(1);
        if (uri == null || uri.startsWith('.')) {
          continue;
        }
        if (!allowedPrefixes.any(uri.startsWith)) {
          violations.add('${file.path} : $uri');
        }
      }
    }

    expect(violations, isEmpty);
  });
}
