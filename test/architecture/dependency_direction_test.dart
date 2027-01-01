import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/dart_dependencies.dart';
import 'support/dependency_rules.dart';

void main() {
  test('lib의 import와 export가 FE 구조 계약의 의존 방향을 지킨다', () {
    final graph = File('.dart_tool/package_graph.json').readAsStringSync();
    final rules = DependencyRules(
      flutterPackages: flutterPackagesFromGraph(graph),
    );
    final files =
        Directory('lib')
            .listSync(recursive: true, followLinks: false)
            .whereType<File>()
            .where((file) => isSourceFile(file.path))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    expect(files, isNotEmpty, reason: 'lib에서 검사할 Dart 파일을 찾지 못했습니다.');
    final violations = [
      for (final file in files)
        ...rules.violations(file.path, file.readAsStringSync()),
    ];
    if (violations.isNotEmpty) {
      fail('FE 구조 계약 위반 ${violations.length}건\n${violations.join('\n')}');
    }
  });
}
