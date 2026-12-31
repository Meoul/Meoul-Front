import 'dart_dependencies.dart';

final class DependencyRules {
  const DependencyRules({required this.flutterPackages});

  final Set<String> flutterPackages;

  Iterable<String> violations(String path, String content) sync* {
    for (final dependency in dartDependencies(path, content)) {
      final rule = _violation(dependency.source, dependency.target);
      if (rule == null) continue;
      yield '${dependency.source}:${dependency.line} → ${dependency.uri}\n  $rule';
    }
  }

  String? _violation(String source, String? target) {
    if (target == null) return '올바르지 않은 참조 경로입니다.';

    final from = source.toLowerCase().split('/');
    final isDomain = switch (from) {
      ['lib', 'features', _, 'domain', ...] => true,
      ['lib', 'shared', 'entity' || 'repository' || 'domain', ...] => true,
      _ => false,
    };
    if (isDomain && _usesFlutter(target)) {
      return '도메인 코드는 순수 Dart로 유지해야 합니다. Flutter를 참조할 수 없습니다.';
    }
    final path = target.toLowerCase();
    if (!path.startsWith('lib/')) return null;

    final to = path.split('/');
    final area = to[1];
    final isSharedData = path.startsWith('lib/shared/data/');
    switch (from) {
      case ['lib', 'core', ...]:
        if (area != 'core') {
          return 'core는 다른 앱 계층을 참조할 수 없습니다.';
        }
      case ['lib', 'shared', ...]:
        if (area != 'shared' && area != 'core') {
          return 'shared는 다른 앱 계층 중 core만 참조할 수 있습니다.';
        }
        if (isDomain && isSharedData) {
          return '공용 도메인에서 shared/data를 직접 참조할 수 없습니다.';
        }
      case ['lib', 'design_system', ...]:
        if (area != 'design_system' && !path.startsWith('lib/core/util/')) {
          return 'design_system은 다른 앱 계층 중 core/util만 참조할 수 있습니다.';
        }
      case ['lib', 'features', final feature, final layer, ...]:
        if (to case ['lib', 'features', final other, final otherLayer, ...]) {
          if (feature != other) {
            return '다른 feature($feature → $other)를 직접 참조할 수 없습니다.';
          }
          return _layerViolation(layer, otherLayer);
        }
        if (!const {'core', 'shared', 'design_system'}.contains(area)) {
          return 'feature는 다른 앱 계층 중 core, shared, design_system만 참조할 수 있습니다.';
        }
        if (isSharedData) {
          return _layerViolation(layer, 'data');
        }
        if (layer == 'domain' && area == 'design_system') {
          return 'domain은 UI 계층인 design_system을 참조할 수 없습니다.';
        }
    }
    return null;
  }

  bool _usesFlutter(String target) {
    const flutterLibraries = {'dart:ui', 'dart:ui_web'};
    if (flutterLibraries.contains(target)) return true;
    if (!target.startsWith('package:')) return false;
    return flutterPackages.contains(Uri.parse(target).pathSegments.firstOrNull);
  }

  String? _layerViolation(String from, String to) => switch ((from, to)) {
    ('presentation', 'data') ||
    ('domain', 'presentation' || 'data') ||
    ('data', 'presentation') => '$from에서 $to를 직접 참조할 수 없습니다.',
    _ => null,
  };
}
