import 'package:flutter_riverpod/flutter_riverpod.dart';

final countdownProvider = StreamProvider.autoDispose.family<Duration, DateTime>(
  (ref, matchDate) {
    return Stream.periodic(const Duration(seconds: 1), (_) {
      final duration = matchDate.difference(DateTime.now());
      return duration.isNegative
          ? Duration.zero
          : duration; // Prevent negative countdown
    });
  },
);
