import 'package:fan_app_base/src/data/api/subscriptions/subscriptions_api_service.dart';
import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final subscriptionsProvider = FutureProvider.autoDispose((ref) async {
  try {
    final result = await SubscriptionsApiService.fetchSubscriptions();
    if (result["response"] ?? false) {
      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
        result["data"] ?? [],
      );
      if (data.isEmpty) {
        return <Subscription>[];
      }

      List<Subscription> subscriptionsList = [];

      for (final subscription in data) {
        subscriptionsList.add(Subscription.fromJson(subscription));
      }
      return subscriptionsList;
    } else {
      final String message =
          result["message"] ?? result["error"] ?? "Error desconocido";
      throw Exception(message);
    }
  } catch (e) {
    throw Exception("$e");
  }
});
