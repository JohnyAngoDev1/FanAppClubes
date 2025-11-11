import 'package:fan_app_base/src/data/api/users/users_api_service.dart';
import 'package:fan_app_base/src/data/cache/shared_preferences_manager.dart';
import 'package:fan_app_base/src/domain/models/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final userUuidProvider = FutureProvider.autoDispose<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('uuid') ?? '';
});

final userProfileProvider = FutureProvider.autoDispose((ref) async {
  final result = await UsersApiService.getUser();
  if (result['response'] ?? false) {
    final user = User.fromJson(result['data']);
    if (user.isAbonado) {
      await _updateUserMembership(user.abonado!);
    }

    return user;
  } else {
    final String message =
        result["message"] ?? result["error"] ?? "Error desconocido";
    return Future.error(Exception(message));
  }
});

Future<void> _updateUserMembership(Abonado abonadoDetails) async {
  await SharedPreferencesManager.setFields(
    stringFields: {
      "fecha_inicio_abonado": abonadoDetails.dateStartSuscriber
          .toIso8601String(),
      "fecha_fin_abonado": abonadoDetails.dateEndSuscriber.toIso8601String(),
      "numero_abonado": abonadoDetails.numberSubscriber ?? "",
    },
    intFields: {
      "descuento_abonado": abonadoDetails.suscriberDiscount,
      "cantidad_descuento_abonado": abonadoDetails.suscriberQuantityDiscount,
    },
  );
}
