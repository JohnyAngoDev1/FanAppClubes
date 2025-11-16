// theme_providers.dart (v3)
import 'package:fan_app_base/src/presentation/providers/theme/theme_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'splash_image_provider.g.dart';

@riverpod
String? splashImageUrl(Ref ref) {
  final cfg = ref.watch(themeControllerProvider).asData?.value;
  return cfg?.splashUrl;
}
