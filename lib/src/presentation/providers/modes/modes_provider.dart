import 'package:flutter_riverpod/legacy.dart';

final bottomNavigationIndexProvider = StateProvider<int>((ref) => 0);

final ticketBuyingModeEnabledProvider = StateProvider<bool>((ref) => false);
