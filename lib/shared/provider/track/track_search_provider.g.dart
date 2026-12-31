// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_search_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(trackSearch)
final trackSearchProvider = TrackSearchFamily._();

final class TrackSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Track>>,
          List<Track>,
          FutureOr<List<Track>>
        >
    with $FutureModifier<List<Track>>, $FutureProvider<List<Track>> {
  TrackSearchProvider._({
    required TrackSearchFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'trackSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$trackSearchHash();

  @override
  String toString() {
    return r'trackSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Track>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Track>> create(Ref ref) {
    final argument = this.argument as String;
    return trackSearch(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TrackSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$trackSearchHash() => r'ecebea42d83acacc2bba497105bf3d04254ddb32';

final class TrackSearchFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Track>>, String> {
  TrackSearchFamily._()
    : super(
        retry: _noRetry,
        name: r'trackSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TrackSearchProvider call(String query) =>
      TrackSearchProvider._(argument: query, from: this);

  @override
  String toString() => r'trackSearchProvider';
}
