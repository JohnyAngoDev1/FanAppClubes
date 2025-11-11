import 'dart:convert';

import 'package:fan_app_base/src/data/api/matches/matches_api_service.dart';
import 'package:fan_app_base/src/domain/models/match.dart' as match;
import 'package:fan_app_base/src/presentation/providers/company/company_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final matchesProvider = FutureProvider.autoDispose((ref) async {
  final result = await MatchesApiService.fetchMatches();
  List<match.Match> matches = [];
  if (result["response"] ?? false) {
    matches = match.parseMatches(jsonEncode(result));
    // matches.add(match.Match.returnMockMatch()); //? Testing purposes
    // sort matches by date from newest to oldest
    matches.sort((a, b) => b.date.compareTo(a.date));

    ref.read(companyIdProvider.notifier).state = matches.isNotEmpty
        ? matches.first.company!['_id']
        : null;
    ref.read(companyNameProvider.notifier).state = matches.isNotEmpty
        ? (matches.first.company!['nombre_corto'])
        : null;
    ref.read(companyLogoUrlProvider.notifier).state = matches.isNotEmpty
        ? (matches.first.company!['logo'] ?? '')
        : null;
    ref
        .read(companySubscriptionsEnabledProvider.notifier)
        .state = matches.isNotEmpty
        ? (matches.first.company!['ventaAbonado'] ?? false)
        : false;

    return matches;
  } else {
    final String message =
        result["message"] ?? result["error"] ?? "Error desconocido";
    throw Exception(message);
  }
});
