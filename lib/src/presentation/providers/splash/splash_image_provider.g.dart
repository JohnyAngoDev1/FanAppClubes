// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'splash_image_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(splashImageUrl)
const splashImageUrlProvider = SplashImageUrlProvider._();

final class SplashImageUrlProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  const SplashImageUrlProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'splashImageUrlProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$splashImageUrlHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return splashImageUrl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$splashImageUrlHash() => r'4bf71bb7d24eee0ef3124a4b13c600574d973c6c';
