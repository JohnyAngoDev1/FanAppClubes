import 'package:fan_app_base/src/data/api/sponsors/sponsors_api_service.dart';
import 'package:fan_app_base/src/domain/models/sponsor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final sponsorsProvider = FutureProvider.autoDispose((ref) async {
  try {
    final result = await SponsorsApiService.fetchSponsors();
    if (result["response"] ?? false) {
      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
        result["data"] ?? [],
      );
      if (data.isEmpty) {
        return <Sponsor>[];
      }

      List<Sponsor> sponsorsList = [];

      for (final sponsor in data) {
        sponsorsList.add(Sponsor.fromJson(sponsor));
      }
      return sponsorsList;
    } else {
      final String message =
          result["message"] ?? result["error"] ?? "Error desconocido";
      throw Exception(message);
    }
  } catch (e) {
    throw Exception("$e");
  }
});
