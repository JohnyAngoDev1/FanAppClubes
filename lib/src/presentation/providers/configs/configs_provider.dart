// theme_providers.dart (v3)
import 'package:fan_app_base/src/presentation/providers/theme/theme_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'configs_provider.g.dart';

@riverpod
String? splashImageUrl(Ref ref) {
  final cfg = ref.watch(themeControllerProvider).asData?.value;
  return cfg?.splashUrl;
}

@riverpod
String? companyCommercialName(Ref ref) {
  final cfg = ref.watch(themeControllerProvider).asData?.value;
  return cfg?.commercialName;
}

@riverpod
String? companySocialReason(Ref ref) {
  final cfg = ref.watch(themeControllerProvider).asData?.value;
  return cfg?.socialReason;
}

@riverpod
String? termsAndConditionsUrl(Ref ref) {
  final cfg = ref.watch(themeControllerProvider).asData?.value;
  return cfg?.termsAndConditionsUrl;
}

@riverpod
String? dataPolicyUrl(Ref ref) {
  final cfg = ref.watch(themeControllerProvider).asData?.value;
  return cfg?.dataPolicyUrl;
}

@riverpod
String? subscriberTitle(Ref ref) {
  final cfg = ref.watch(themeControllerProvider).asData?.value;
  return cfg?.subscriberTitle;
}

@riverpod
String? subscriberDescription(Ref ref) {
  final cfg = ref.watch(themeControllerProvider).asData?.value;
  return cfg?.subscriberDescription;
}
