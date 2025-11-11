import 'package:flutter_riverpod/legacy.dart';

final companyIdProvider = StateProvider<String?>((ref) => null);
final companyNameProvider = StateProvider<String?>((ref) => null);
final companyLogoUrlProvider = StateProvider<String?>((ref) => null);
final companySubscriptionsEnabledProvider = StateProvider<bool>((ref) => false);
