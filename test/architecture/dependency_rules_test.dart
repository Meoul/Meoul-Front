import 'package:flutter_test/flutter_test.dart';

import 'support/dart_dependencies.dart';
import 'support/dependency_rules.dart';

void main() {
  const rules = DependencyRules(
    flutterPackages: {'flutter', 'flutter_riverpod'},
  );
  const screen = 'lib/features/auth/presentation/login.dart';
  const domain = 'lib/features/auth/domain/user.dart';
  const data = 'lib/features/auth/data/user_api.dart';
  const entity = 'lib/shared/entity/user/user.dart';
  const repository = 'lib/shared/repository/user/user_repository.dart';
  const shared = 'lib/shared/data/mock/user/mock_user_repository.dart';
  const core = 'lib/core/storage/storage.dart';
  const design = 'lib/design_system/theme/theme.dart';

  test('패키지 이름이나 개발 의존성과 관계없이 Flutter를 직접 사용하는 패키지를 분류한다', () {
    const graph = '''
{
  "packages": [
    {"name": "ui_kit", "dependencies": ["meta", "flutter"]},
    {"name": "flutter_tools_helper", "dependencies": ["meta"]},
    {"name": "model", "dependencies": [], "devDependencies": ["flutter"]}
  ]
}
''';
    expect(flutterPackagesFromGraph(graph), {'flutter', 'ui_kit'});
  });

  group('Dart 참조 경로', () {
    test('직접 작성한 Dart 파일만 검사한다', () {
      expect(isSourceFile('lib/app/router/app_routes.dart'), isTrue);
      expect(isSourceFile('lib/app/router/app_routes.g.dart'), isFalse);
      expect(
        isSourceFile('lib/shared/entity/track/track.freezed.dart'),
        isFalse,
      );
      expect(isSourceFile('lib/features/.gitkeep'), isFalse);
    });

    test('Windows와 POSIX에서 상대 경로와 패키지 경로를 같은 파일로 해석한다', () {
      for (final path in [screen, screen.replaceAll('/', r'\')]) {
        final dependencies = dartDependencies(path, '''
import '../domain/./user.dart' as user;
export 'package:meoul/features/auth/domain/user.dart'
    show User;
''');
        expect(dependencies.map((d) => d.target), [domain, domain]);
        expect(dependencies.map((d) => d.source), everyElement(screen));
      }
    });

    test('경로 중간에 상위 폴더를 거쳐도 같은 data 참조를 탐지한다', () {
      const content = '''
import '../domain/../data/user_api.dart';
export 'package:meoul/features/auth/domain/../data/user_api.dart';
''';
      expect(dartDependencies(screen, content).map((d) => d.target), [
        data,
        data,
      ]);
      expect(rules.violations(screen, content), hasLength(2));
    });

    test('주석과 문자열 안의 지시문, 생성 파일의 part는 무시한다', () {
      const content = '''
// import 'package:meoul/app/app.dart';
/* export '../data/user_api.dart'; */
part 'user.g.dart';
const example = "import 'package:flutter/material.dart';";
''';
      expect(dartDependencies(domain, content), isEmpty);
    });

    test('조건부 import와 export의 기본 경로와 모든 분기를 검사한다', () {
      const content = '''
import '../domain/user.dart'
    if (dart.library.io) '../data/native.dart'
    if (dart.library.js_interop) 'web.dart';
export 'login.dart'
    if (dart.library.io) 'package:meoul/features/home/home.dart';
''';
      expect(dartDependencies(screen, content).map((d) => d.line), [
        1,
        2,
        3,
        4,
        5,
      ]);
      final violations = rules.violations(screen, content).toList();
      expect(violations, hasLength(2));
      expect(violations.first, contains('$screen:2 → ../data/native.dart'));
      expect(violations.first, contains('presentation에서 data'));
      expect(
        violations.last,
        contains('$screen:5 → package:meoul/features/home/home.dart'),
      );
      expect(violations.last, contains('auth → home'));
    });

    test('계층의 대소문자를 구분하지 않고 진단에는 원래 경로를 표시한다', () {
      const path = r'lib\features\Auth\Presentation\Login.dart';
      final violation = rules
          .violations(path, "export '../Data/Api.dart';")
          .single;
      expect(
        violation,
        contains('lib/features/Auth/Presentation/Login.dart:1'),
      );
      expect(violation, contains('../Data/Api.dart'));
      expect(violation, contains('presentation에서 data'));
    });

    test('불완전한 패키지 참조 앞뒤의 위반도 모두 보고한다', () {
      const content = '''
import 'dart:ui';
import 'package:';
export 'package:flutter/widgets.dart';
''';
      final violations = rules.violations(domain, content).toList();
      expect(violations, hasLength(3));
      expect(violations.first, contains('$domain:1 → dart:ui'));
      expect(violations[1], contains('$domain:2 → package:'));
      expect(violations[1], contains('올바르지 않은 참조 경로'));
      expect(
        violations.last,
        contains('$domain:3 → package:flutter/widgets.dart'),
      );
    });

    test('조건부 선언에서도 잘못된 패키지 참조를 보고한다', () {
      for (final uri in [
        'package:',
        'package:/api.dart',
        'package:meoul',
        'package:meoul/shared/',
        'package://[',
        'package:meoul/%ff/user.dart',
      ]) {
        final content = "import 'dart:async' if (dart.library.io) '$uri';";
        expect(
          rules.violations(screen, content).single,
          allOf(contains('$screen:1 → $uri'), contains('올바르지 않은 참조 경로')),
        );
      }
    });

    test('구문 오류가 있는 파일을 조용히 건너뛰지 않는다', () {
      expect(
        () => dartDependencies(screen, 'import ;').toList(),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            '위치',
            contains('$screen:1'),
          ),
        ),
      );
    });
  });

  group('허용하는 의존 방향', () {
    for (final (source, uri) in [
      ('lib/main.dart', 'app/app.dart'),
      (
        'lib/app/di/app_overrides.dart',
        'package:meoul/shared/data/mock/mock.dart',
      ),
      ('lib/app/router/guards.dart', 'package:meoul/features/auth/auth.dart'),
      (core, '../config/config.dart'),
      (core, 'package:flutter/services.dart'),
      (repository, 'package:meoul/shared/entity/entity.dart'),
      (shared, 'package:meoul/core/storage/storage.dart'),
      (shared, 'package:meoul/shared/entity/entity.dart'),
      (shared, '../../../repository/repository.dart'),
      (design, '../component/button.dart'),
      (design, '../../core/util/formatter.dart'),
      (design, '../../core//util/formatter.dart'),
      (design, 'package:meoul/core//util/formatter.dart'),
      (design, 'package:meoul/Core/Util/formatter.dart'),
      (design, 'package:flutter/material.dart'),
      (screen, 'widgets/login_button.dart'),
      (screen, '../domain/user.dart'),
      (screen, 'package:meoul/features/AUTH/Domain/user.dart'),
      (screen, 'package:meoul/shared/provider/provider.dart'),
      (screen, 'package:meoul/design_system/design_system.dart'),
      (screen, 'package:flutter_riverpod/flutter_riverpod.dart'),
      (domain, 'package:meoul/shared/entity/entity.dart'),
      (domain, 'package:riverpod_annotation/riverpod_annotation.dart'),
      (domain, 'package:freezed_annotation/freezed_annotation.dart'),
      (domain, 'dart:async'),
      (data, '../domain/user.dart'),
      (data, 'package:meoul/core/network/network.dart'),
      (core, 'package:meoul_tools/app/app.dart'),
    ]) {
      test('$source → $uri', () {
        expect(rules.violations(source, "import '$uri';"), isEmpty);
      });
    }
  });

  group('금지하는 의존 방향', () {
    for (final (source, uri) in [
      (screen, 'package:meoul/features/home/presentation/home_screen.dart'),
      (screen, '../../home/presentation/controller/home_controller.dart'),
      (data, '../../home/data/remote.dart'),
      (screen, '../data/user_api.dart'),
      (screen, '../Data/user_api.dart'),
      (screen, '..//data/user_api.dart'),
      (screen, 'package:meoul/features/auth//data/user_api.dart'),
      (screen, 'package:meoul/shared/data/mock/mock.dart'),
      (screen, 'package:meoul/shared/Data/mock/mock.dart'),
      ('lib/features/auth/DOMAIN/user.dart', 'package:flutter/widgets.dart'),
      (screen, 'package:meoul/shared//data/mock/mock.dart'),
      (screen, 'package:meoul/app/router/app_router.dart'),
      (domain, '../data/user_api.dart'),
      (domain, '../presentation/login.dart'),
      (data, '../presentation/login.dart'),
      (domain, 'package:flutter/material.dart'),
      (domain, 'dart:ui'),
      (domain, 'dart:ui_web'),
      (domain, 'package:flutter_riverpod/flutter_riverpod.dart'),
      (domain, 'package:meoul/design_system/design_system.dart'),
      (entity, 'package:flutter/widgets.dart'),
      (entity, 'dart:ui_web'),
      (repository, 'dart:ui'),
      (entity, '../../data/mock/mock.dart'),
      (repository, 'package:meoul/shared/data/mock/mock.dart'),
      ('lib/shared/domain/user.dart', '../data/remote/user_api.dart'),
      (shared, 'package:meoul/app/di/di.dart'),
      (shared, '../../../../features/auth/auth.dart'),
      (shared, 'package:meoul/design_system/design_system.dart'),
      (design, '../../core/network/network.dart'),
      (design, 'package:meoul/core/utility/formatter.dart'),
      (design, 'package:meoul/shared/entity/entity.dart'),
      (design, '../../features/auth/auth.dart'),
      (design, '../../app/app.dart'),
      (core, '../../app/app.dart'),
      (core, 'package:meoul/features/auth/auth.dart'),
      (core, 'package:meoul/shared/entity/entity.dart'),
      (core, '../../design_system/design_system.dart'),
    ]) {
      test('$source → $uri', () {
        expect(rules.violations(source, "import '$uri';"), hasLength(1));
      });
    }
  });

  test('공용 저장소의 공개 파일에서 구현체를 export하면 위반 규칙을 알린다', () {
    const source = 'lib/shared/repository/repository.dart';
    const content = "export '../data/mock/mock.dart';";
    expect(
      rules.violations(source, content).single,
      allOf(
        contains('$source:1 → ../data/mock/mock.dart'),
        contains('shared/data'),
      ),
    );
  });

  test('공개 파일에서 금지된 계층을 export하면 파일, 줄, 경로, 규칙을 알린다', () {
    const source = 'lib/shared/provider/provider.dart';
    const content = '''
export 'track/track_repository_provider.dart';
export '../../app/di/di.dart' show secureStorageProvider;
''';
    expect(
      rules.violations(source, content).single,
      allOf(
        contains('$source:2'),
        contains('../../app/di/di.dart'),
        contains('shared'),
        contains('core'),
      ),
    );
  });
}
