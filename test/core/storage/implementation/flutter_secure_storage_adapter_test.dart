import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/storage/storage.dart';

void main() {
  group('FlutterSecureStorageAdapter', () {
    const SecureStorage storage = FlutterSecureStorageAdapter();
    late _SecurePlatform platform;

    setUp(() {
      final original = FlutterSecureStoragePlatform.instance;
      final previousTarget = debugDefaultTargetPlatformOverride;
      addTearDown(() {
        FlutterSecureStoragePlatform.instance = original;
        debugDefaultTargetPlatformOverride = previousTarget;
      });
      platform = _SecurePlatform();
      FlutterSecureStoragePlatform.instance = platform;
    });

    test('저장한 값을 같은 키로 갱신하고 삭제한다', () async {
      expect(await storage.read('key'), isNull);
      await storage.write('key', 'first');
      expect(await storage.read('key'), 'first');
      await storage.write('key', 'second');
      expect(await storage.read('key'), 'second');
      await storage.delete('key');
      expect(await storage.read('key'), isNull);
    });

    test('빈 문자열과 값 부재를 구분한다', () async {
      await storage.write('empty', '');
      expect(await storage.read('empty'), '');
      expect(await storage.read('missing'), isNull);
    });

    test('같은 키를 두 번 삭제해도 다른 값은 유지한다', () async {
      await storage.write('keep', 'value');
      await storage.write('remove', 'other');
      await storage.delete('remove');
      await storage.delete('remove');
      expect(await storage.read('keep'), 'value');
    });

    Future<void> verifyOptions(Matcher expected) async {
      await storage.write('key', 'value');
      await storage.read('key');
      await storage.delete('key');

      expect(platform.writeOptions, expected, reason: '저장');
      expect(platform.readOptions, expected, reason: '조회');
      expect(platform.deleteOptions, expected, reason: '삭제');
    }

    test('Android에서 모든 작업의 오류 시 자동 초기화를 끈다', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await verifyOptions(containsPair('resetOnError', 'false'));
    });

    test('iOS에서 모든 작업에 첫 잠금 해제 후 접근 가능한 현재 기기 전용 설정을 적용한다', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await verifyOptions(
        allOf(
          containsPair('accessibility', 'first_unlock_this_device'),
          containsPair('synchronizable', 'false'),
          isNot(contains('groupId')),
        ),
      );
    });

    group('플랫폼 오류', () {
      setUp(() {
        platform.unavailable = true;
      });

      test('조회 실패를 값 부재와 구분한다', () async {
        await expectLater(storage.read('key'), _failsOn(StorageOperation.read));
      });

      test('저장 실패 시 키와 값을 예외 메시지에 노출하지 않는다', () async {
        await expectLater(
          storage.write('private-key', 'private-value'),
          throwsA(
            isA<StorageException>()
                .having((e) => e.operation, 'operation', StorageOperation.write)
                .having(
                  (e) => e.toString(),
                  'message',
                  isNot(contains('private-key')),
                )
                .having(
                  (e) => e.toString(),
                  'message',
                  isNot(contains('private-value')),
                ),
          ),
        );
      });

      test('삭제 실패를 전달한다', () async {
        await expectLater(
          storage.delete('key'),
          _failsOn(StorageOperation.delete),
        );
      });
    });
  });
}

Matcher _failsOn(StorageOperation operation) => throwsA(
  isA<StorageException>().having((e) => e.operation, 'operation', operation),
);

class _SecurePlatform extends TestFlutterSecureStoragePlatform {
  _SecurePlatform() : super({});

  bool unavailable = false;
  late Map<String, String> readOptions;
  late Map<String, String> writeOptions;
  late Map<String, String> deleteOptions;

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async {
    if (unavailable) throw PlatformException(code: 'unavailable');
    readOptions = options;
    return super.read(key: key, options: options);
  }

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async {
    if (unavailable) {
      throw PlatformException(code: 'unavailable', message: '$key $value');
    }
    writeOptions = options;
    await super.write(key: key, value: value, options: options);
  }

  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) async {
    if (unavailable) throw PlatformException(code: 'unavailable');
    deleteOptions = options;
    await super.delete(key: key, options: options);
  }
}
