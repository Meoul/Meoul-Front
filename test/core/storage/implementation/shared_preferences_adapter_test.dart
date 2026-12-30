import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/storage/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

void main() {
  group('SharedPreferencesAdapter', () {
    late LocalStorage storage;

    setUp(() {
      final original = SharedPreferencesAsyncPlatform.instance;
      addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      storage = SharedPreferencesAdapter();
    });

    Future<void> verifyValues<T extends Object>(
      Future<T?> Function(String) read,
      Future<void> Function(String, T) write,
      T first,
      T updated,
    ) async {
      const key = 'feature.setting';
      final preferences = SharedPreferencesAsync();
      expect(await read(key), isNull);
      await write(key, first);
      expect(await read(key), first);
      await write(key, updated);
      expect(await read(key), updated);
      final stored = updated is String ? 'meoul:string:$updated' : updated;
      expect(await preferences.getAll(), {'meoul.feature.setting': stored});
      await storage.delete(key);
      expect(await read(key), isNull);
      expect(await preferences.getAll(), isEmpty);
    }

    test('문자열을 저장하고 빈 문자열로 갱신한 뒤 삭제한다', () async {
      await verifyValues(storage.readString, storage.writeString, '머울', '');
    });

    test('Android 실수형 예약 접두사로 시작하는 문자열을 그대로 읽는다', () async {
      SharedPreferencesAsyncPlatform.instance = _AndroidPreferences();
      const text = '${_AndroidPreferences.doublePrefix}1.25';

      await storage.writeString('key', text);
      expect(await storage.readString('key'), text);
    });

    test('원문이 저장용 접두사로 시작해도 원문을 보존한다', () async {
      const text = 'meoul:string:머울';
      await storage.writeString('key', text);
      expect(await storage.readString('key'), text);
    });

    test('저장용 접두사 없이 저장한 기존 문자열은 그대로 읽는다', () async {
      const text = '기존 meoul:string:값';
      await SharedPreferencesAsync().setString('meoul.key', text);
      expect(await storage.readString('key'), text);
    });

    test('double 값을 문자열로 조회하면 읽기 예외를 던진다', () async {
      await storage.writeDouble('key', 1.25);
      await expectLater(
        storage.readString('key'),
        _failsOn(StorageOperation.read),
      );
      expect(await storage.readDouble('key'), 1.25);
    });

    test('불리언을 저장하고 false로 갱신한 뒤 삭제한다', () async {
      await verifyValues(storage.readBool, storage.writeBool, true, false);
    });

    test('정수를 저장하고 0으로 갱신한 뒤 삭제한다', () async {
      await verifyValues(storage.readInt, storage.writeInt, 16, 0);
    });

    test('실수를 저장하고 0.0으로 갱신한 뒤 삭제한다', () async {
      await verifyValues(storage.readDouble, storage.writeDouble, 1.25, 0.0);
    });

    test('문자열 목록을 저장하고 빈 목록으로 갱신한 뒤 삭제한다', () async {
      await verifyValues(storage.readStringList, storage.writeStringList, [
        '가',
        '나',
        '가',
      ], <String>[]);
    });

    test('같은 이름의 시스템 설정을 읽거나 덮어쓰거나 삭제하지 않는다', () async {
      final preferences = SharedPreferencesAsync();
      const key = 'AppleLanguages';
      await preferences.setStringList(key, ['ko']);

      expect(await storage.readStringList(key), isNull);
      await storage.writeStringList(key, ['en']);
      expect(await storage.readStringList(key), ['en']);
      expect(await preferences.getStringList(key), ['ko']);

      await storage.delete(key);
      expect(await storage.readStringList(key), isNull);
      expect(await preferences.getStringList(key), ['ko']);
    });

    test('같은 키를 두 번 삭제해도 다른 값은 유지한다', () async {
      await storage.writeString('keep', 'value');
      await storage.writeBool('remove', true);
      await storage.delete('remove');
      await storage.delete('remove');
      expect(await storage.readString('keep'), 'value');
    });

    test('다른 타입으로 조회하면 원래 값을 보존하고 읽기 예외를 던진다', () async {
      await storage.writeInt('count', 3);
      await expectLater(
        storage.readBool('count'),
        _failsOn(StorageOperation.read),
      );
      expect(await storage.readInt('count'), 3);
    });

    test('Android처럼 목록이 문자열로 인코딩돼도 문자열 조회는 실패한다', () async {
      SharedPreferencesAsyncPlatform.instance = _AndroidPreferences();
      const cities = ['서울', '부산'];
      await storage.writeStringList('recent', cities);

      await expectLater(
        storage.readString('recent'),
        _failsOn(StorageOperation.read),
      );
      expect(await storage.readStringList('recent'), cities);
    });

    test('목록처럼 보이는 문자열은 원문을 유지하고 목록 조회는 실패한다', () async {
      const text = '["서울","부산"]';
      await storage.writeString('recent', text);

      await expectLater(
        storage.readStringList('recent'),
        _failsOn(StorageOperation.read),
      );
      expect(await storage.readString('recent'), text);
    });

    test('목록의 요소 타입이 다르면 조회 시점에 예외를 던진다', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({
            'meoul.list': <Object>['가', 1],
          });
      await expectLater(
        storage.readStringList('list'),
        _failsOn(StorageOperation.read),
      );
    });

    test('초기화가 실패하면 예외를 던지고 다음 요청에서 다시 시도한다', () async {
      SharedPreferencesAsyncPlatform.instance = null;
      await expectLater(
        storage.readInt('count'),
        _failsOn(StorageOperation.read),
      );
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      await storage.writeInt('count', 2);
      expect(await storage.readInt('count'), 2);
    });

    group('플랫폼 오류', () {
      setUp(() {
        SharedPreferencesAsyncPlatform.instance = _FailingPreferences();
      });

      test('조회 실패를 값 부재와 구분한다', () async {
        await expectLater(
          storage.readString('key'),
          _failsOn(StorageOperation.read),
        );
      });

      test('저장 실패를 전달한다', () async {
        await expectLater(
          storage.writeString('key', 'value'),
          _failsOn(StorageOperation.write),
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

final class _AndroidPreferences extends InMemorySharedPreferencesAsync {
  _AndroidPreferences() : super.empty();

  static const doublePrefix = 'VGhpcyBpcyB0aGUgcHJlZml4IGZvciBEb3VibGUu';

  @override
  Future<Map<String, Object>> getPreferences(
    GetPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) async {
    final values = await super.getPreferences(parameters, options);
    values.updateAll((key, value) {
      if (value is String && value.startsWith(doublePrefix)) {
        return double.parse(value.substring(doublePrefix.length));
      }
      return value;
    });
    return values;
  }

  @override
  Future<String?> getString(
    String key,
    SharedPreferencesOptions options,
  ) async {
    final values = await super.getPreferences(
      const GetPreferencesParameters(filter: PreferencesFilters()),
      options,
    );
    final value = values[key];
    return value is List<String> ? jsonEncode(value) : value as String?;
  }
}

final class _FailingPreferences extends InMemorySharedPreferencesAsync {
  _FailingPreferences() : super.empty();

  @override
  Future<Map<String, Object>> getPreferences(
    GetPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) async => throw PlatformException(code: 'unavailable');

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) => throw ArgumentError.value(value);

  @override
  Future<bool> clear(
    ClearPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) async => throw PlatformException(code: 'unavailable');
}
