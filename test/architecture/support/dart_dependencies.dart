import 'dart:convert';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

typedef DartDependency = ({
  String source,
  int line,
  String uri,
  String? target,
});

bool isSourceFile(String path) =>
    path.endsWith('.dart') &&
    !path.endsWith('.g.dart') &&
    !path.endsWith('.freezed.dart');

Set<String> flutterPackagesFromGraph(String content) {
  final graph = jsonDecode(content) as Map<String, Object?>;
  final packages = (graph['packages'] as List).cast<Map<String, Object?>>();
  return {
    'flutter',
    for (final package in packages)
      if ((package['dependencies'] as List).contains('flutter'))
        package['name'] as String,
  };
}

Iterable<DartDependency> dartDependencies(String path, String content) sync* {
  final source = path.replaceAll(r'\', '/');
  final base = Uri(path: source);
  final result = parseString(
    path: source,
    content: content,
    throwIfDiagnostics: false,
  );
  if (result.errors.isNotEmpty) {
    final error = result.errors.first;
    final line = result.lineInfo.getLocation(error.offset).lineNumber;
    throw FormatException('$source:$line ${error.message}');
  }

  final directives = result.unit.directives.whereType<NamespaceDirective>();
  for (final directive in directives) {
    // CI를 실행하는 플랫폼에서 선택되지 않는 조건부 경로도 검사한다.
    final literals = [
      directive.uri,
      for (final config in directive.configurations) config.uri,
    ];
    for (final literal in literals) {
      final line = result.lineInfo.getLocation(literal.offset).lineNumber;
      final uri = literal.stringValue;
      if (uri == null) {
        throw FormatException('$source:$line 참조 경로를 확인할 수 없습니다.');
      }
      yield (
        source: source,
        line: line,
        uri: uri,
        target: _targetPath(base, uri),
      );
    }
  }
}

String? _targetPath(Uri base, String reference) {
  try {
    final uri = base.resolve(reference);
    final segments = uri.pathSegments.where((segment) => segment.isNotEmpty);
    if (!uri.hasScheme) return segments.join('/');
    if (!uri.isScheme('package')) return uri.toString();

    if (uri.hasAuthority ||
        uri.hasAbsolutePath ||
        uri.pathSegments.length < 2 ||
        uri.path.endsWith('/')) {
      return null;
    }
    if (segments.firstOrNull != 'meoul') return uri.toString();
    return ['lib', ...segments.skip(1)].join('/');
  } on FormatException {
    // URI 파싱과 경로 디코딩 중 발생한 오류는 해당 참조에만 보고한다.
    return null;
  }
}
