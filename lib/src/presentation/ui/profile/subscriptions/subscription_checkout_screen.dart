import 'dart:developer' as dev;

import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/helpers/purchase_types.dart';
import 'package:fan_app_base/src/data/api/subscriptions/subscriptions_api_service.dart';
import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:fan_app_base/src/domain/models/subscription_cart_item.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/datafast/datafast_payment_screen.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/deUna/deuna_payment_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/global_navigator.dart';
import 'package:fan_app_base/utils/url_launcher_utils.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../widgets/subscription_purchase_resume.dart';

class SubscriptionCheckoutScreen extends ConsumerStatefulWidget {
  const SubscriptionCheckoutScreen({
    super.key,
    required this.subscriptionCart,
    required this.subscription,
  });

  final SubscriptionCart subscriptionCart;
  final Subscription subscription;

  @override
  ConsumerState<SubscriptionCheckoutScreen> createState() =>
      _SubscriptionCheckoutScreenState();
}

class _SubscriptionCheckoutScreenState
    extends ConsumerState<SubscriptionCheckoutScreen> {
  SubscriptionCart get subscriptionCart => widget.subscriptionCart;
  Subscription get subscription => widget.subscription;

  bool _purchaseSuccess = false;
  bool _isBuying = false;
  bool acceptedTerms = false;
  bool acceptedDataPolicies = false;

  TapGestureRecognizer get tapTermsrecognizer => TapGestureRecognizer()
    ..onTap = () {
      try {
        UrlLauncherUtils.launch(
          "https://files-gear-prod.s3.us-east-1.amazonaws.com/no-borrar/Terminos+y+Condiciones+FanApp.pdf",
        );
      } catch (e) {
        GlobalNavigator.showBasicAlert(
          "Error",
          "No se pudo abrir el enlace de términos y condiciones. Por favor, inténtalo más tarde",
          "Aceptar",
        );
      }
    };

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppTheme.lightModeBackground,
        appBar: AppBar(
          centerTitle: false,
          title: Text(
            'Resumen de la compra',
            style: robotoTitleLargeStyle(context),
          ),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          backgroundColor: AppTheme.lightModeBackground,
        ),
        body: Padding(
          padding: GlobalWidgets.pagePadding(),
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header con información de la suscripción
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: widget.subscription.colorAsColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.lightModeBlack.withValues(alpha: 0.1),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.subscription.nombre,
                          style: robotoTitleMediumStyle(
                            context,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: size.height * 0.07,
                        width: size.height * 0.07,
                        child: PredefinedImage(
                          imgUrl: widget.subscription.logoUrl ?? "",
                          imgId: widget.subscription.id,
                          removeBackground: true,
                          imgAsset: 'assets/images/team_logo.png',
                        ),
                      ),
                    ],
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 15),
                    _purchaseSuccess
                        ? Column(
                            children: [
                              const SizedBox(height: 15),
                              Icon(
                                Icons.check_circle_outline,
                                color: AppTheme.lightModeSuccessGreen,
                                size: size.width * 0.175,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Compra exitosa",
                                style: robotoStyle(500, 22),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                "Ya puedes ver tus credenciales de abonado",
                                style: robotoStyle(400, 15),
                              ),
                              const SizedBox(height: 20),
                              Divider(
                                color: AppTheme.lightModeGrey2,
                                height: 1,
                                thickness: 1,
                                indent: size.width * 0.05,
                                endIndent: size.width * 0.05,
                              ),
                              const SizedBox(height: 20),

                              SizedBox(
                                width: size.width * 0.6,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    shadowColor: Colors.transparent,
                                    surfaceTintColor:
                                        AppTheme.lightModeLightBlue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    backgroundColor:
                                        AppTheme.lightModeLightBlue,
                                  ),
                                  onPressed: _goToProfile,
                                  icon: Icon(FontAwesome.id_card),
                                  label: Text(
                                    "Volver a mi perfil",
                                    style: robotoStyle(500, 14),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const SizedBox(),
                    const SizedBox(height: 15),

                    SubscriptionPurchaseResume(
                      subscriptionLocality: widget.subscription.nombre,
                      subscriptionCart: subscriptionCart,
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Pasarelas de pago
                !_purchaseSuccess
                    ? Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Selecciona el método de pago",
                              style: robotoStyle(500, 15),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Row(
                              children: [
                                Checkbox(
                                  activeColor: AppTheme.lightModeBlue,
                                  value: acceptedTerms,
                                  onChanged: (bool? value) => setState(() {
                                    acceptedTerms = value ?? false;
                                  }),
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "Sí acepto los ",
                                          style: robotoLabelMediumStyle(
                                            context,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        TextSpan(
                                          text: "términos y condiciones",
                                          style: robotoLabelMediumStyle(
                                            context,
                                            color: AppTheme.lightModeBlue,
                                            decoration:
                                                TextDecoration.underline,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          recognizer: tapTermsrecognizer,
                                        ),
                                        TextSpan(
                                          text: " de Sociedad Deportivo Quito",
                                          style: robotoLabelMediumStyle(
                                            context,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Row(
                              children: [
                                Checkbox(
                                  activeColor: AppTheme.lightModeBlue,
                                  value: acceptedDataPolicies,
                                  onChanged: (bool? value) => setState(() {
                                    acceptedDataPolicies = value ?? false;
                                  }),
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "Sí acepto las ",
                                          style: robotoLabelMediumStyle(
                                            context,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              "políticas de protección de datos",
                                          style: robotoLabelMediumStyle(
                                            context,
                                            color: AppTheme.lightModeBlue,
                                            decoration:
                                                TextDecoration.underline,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          recognizer: tapTermsrecognizer,
                                        ),
                                        TextSpan(
                                          text: " de Sociedad Deportivo Quito",
                                          style: robotoLabelMediumStyle(
                                            context,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          !_isBuying
                              ? Column(
                                  children: [
                                    Opacity(
                                      opacity:
                                          (!acceptedTerms ||
                                              !acceptedDataPolicies)
                                          ? 0.5
                                          : 1,
                                      child: ListTile(
                                        minTileHeight: 75,
                                        tileColor: AppTheme.lightModeLightBlue,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        onTap: () => _buySubscriptions(
                                          PurchaseType.creditCard,
                                        ),
                                        leading: SizedBox(
                                          width: 50,
                                          child: Icon(
                                            Icons.credit_card,
                                            size: size.width * 0.1,
                                            color:
                                                AppTheme.lightModePrimaryColor,
                                          ),
                                        ),
                                        title: Text(
                                          'Tarjeta de crédito o débito',
                                          style: robotoStyle(500, 15),
                                        ),
                                        trailing: Icon(Icons.arrow_right_sharp),
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    Opacity(
                                      opacity:
                                          (!acceptedTerms ||
                                              !acceptedDataPolicies)
                                          ? 0.5
                                          : 1,
                                      child: ListTile(
                                        minTileHeight: 75,
                                        tileColor: AppTheme.lightModeLightBlue,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        onTap: () => _buySubscriptions(
                                          PurchaseType.deUna,
                                        ),
                                        leading: SizedBox(
                                          width: 50,
                                          child: Image.asset(
                                            'assets/images/deuna.png',
                                          ),
                                        ),
                                        title: Text(
                                          'Deuna',
                                          style: robotoStyle(500, 15),
                                        ),
                                        trailing: Icon(Icons.arrow_right_sharp),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                )
                              : Center(
                                  child:
                                      GlobalWidgets.circularProgressIndicator(
                                        color: AppTheme.lightModeBlue,
                                        radius: 30,
                                      ),
                                ),
                        ],
                      )
                    : const SizedBox(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _buySubscriptions(PurchaseType purchaseType) async {
    try {
      setState(() {
        _isBuying = true;
      });

      // Calcular el total de la compra incluyendo IVA del 15%
      num purchaseTotal = _getPurchaseTotal(subscriptionCart);

      num iva = purchaseTotal * 0.15;
      num totalConIva = purchaseTotal + iva;
      dev.log(
        "Subtotal: $purchaseTotal, IVA (15%): $iva, Total con IVA: $totalConIva",
      );

      final subscriptionCartJson = subscriptionCart.toJson();

      final subscriptionsData = List<Map<String, dynamic>>.from(
        subscriptionCartJson['individualSubscriptions'],
      );

      // dev.log("Datos de suscripciones a enviar: $subscriptionsData");
      // return;

      final result = await SubscriptionsApiService.addSubscriptions(
        subscriptionsData,
      );

      if (result["response"] ?? result["status"] ?? false) {
        // final resultData = result["data"];
        final String loteId = result["lote_id"] ?? '';
        // final String idAbonado = resultData["_id"] ?? '';
        // if (idAbonado.isEmpty) {
        //   throw Exception("ID de abonado no encontrado, no se puede continuar");
        // }

        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token') ?? '';
        switch (purchaseType) {
          case PurchaseType.creditCard:
            await _goToDatafastPayment(loteId, token);
            break;

          case PurchaseType.deUna:
            await _goToDeUnaPayment(loteId);
            break;

          default:
            break;
        }
      } else {
        String message =
            result["message"] ?? result["error"] ?? "Error desconocido";

        await GlobalNavigator.showBasicAlert(
          "Error al adquirir sus abonados",
          message,
          "Aceptar",
        );
      }
    } catch (e) {
      await GlobalNavigator.showBasicAlert(
        "Error al adquirir sus abonados",
        e.toString(),
        "Aceptar",
      );
    } finally {
      setState(() {
        _isBuying = false;
      });
    }
  }

  Future<void> _goToDatafastPayment(String loteId, String token) async {
    final navigatorState = Navigator.of(context);
    final result = await navigatorState.push(
      MaterialPageRoute(
        builder: (context) => DatafastPaymentScreen(
          serviceLabel: 'id_abonado',
          total: _getPurchaseTotal(subscriptionCart),
          serviceId: loteId,
          token: token,
        ),
      ),
    );
    if (result != null) {
      if (result['response'] ?? false) {
        setState(() {
          _purchaseSuccess = true;
        });
      } else {
        final String error =
            result['message'] ?? result['error'] ?? 'Ha ocurrido un error';
        final Map<String, dynamic> datafastData = Map<String, dynamic>.from(
          result['data'] ?? {},
        );
        final Map<String, dynamic> datafastResult = Map<String, dynamic>.from(
          datafastData['result'] ??
              {'description': 'Error desconocido, por favor intente más tarde'},
        );
        final String description = datafastResult['description']!;

        await GlobalNavigator.showBasicAlert(error, description, "Aceptar");
      }
    } else {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.orange,
          content: Text(
            "El pago ha sido cancelado. Por favor, intente nuevamente.",
            style: robotoStyle(400, 14, color: Colors.white),
          ),
        ),
      );
    }
  }

  Future<void> _goToDeUnaPayment(String loteId) async {
    final navigatorState = Navigator.of(context);
    final result = await SubscriptionsApiService.requestDeUnaPayment(
      'id_abonado',
      loteId,
    );
    if (result['response'] ?? false) {
      final Map<String, dynamic> data = Map<String, dynamic>.from(
        result['data'] ?? {},
      );

      final deUnaResult = await navigatorState.push(
        MaterialPageRoute(
          builder: (context) => DeUnaPaymentScreen(
            data: data,
            isAbonado: true,
            total: _getPurchaseTotal(subscriptionCart),
          ),
        ),
      );
      if (deUnaResult != null) {
        final String status = deUnaResult['status'] ?? 'unknown';
        if (status == 'APPROVED') {
          setState(() {
            _purchaseSuccess = true;
          });
        } else {
          await GlobalNavigator.showBasicAlert(
            'Estado: $status',
            'El pago aún no ha sido verificado',
            "Aceptar",
          );
        }
      } else {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.orange,
            content: Text(
              "El pago ha sido cancelado. Por favor, intente nuevamente.",
              style: robotoStyle(400, 14, color: Colors.white),
            ),
          ),
        );
      }
    } else {
      final String error =
          result['message'] ??
          result['error'] ??
          'error desconocido, por favor intente más tarde';

      await GlobalNavigator.showBasicAlert(
        'Ha ocurrido un error al solicitar el pago con DeUna',
        error,
        "Aceptar",
      );
    }
  }

  double _getPurchaseTotal(SubscriptionCart cart) {
    double total = 0;
    for (final item in cart.items) {
      total += item.precio * item.cantidad;
    }
    return total;
  }

  void _goToProfile() {
    final navigatorState = Navigator.of(context);
    ref.invalidate(userProfileProvider);
    navigatorState.popUntil((route) => route.isFirst);
  }
}
