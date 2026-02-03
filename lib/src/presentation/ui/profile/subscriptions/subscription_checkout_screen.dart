import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/helpers/money_cents.dart';
import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/helpers/purchase_types.dart';
import 'package:fan_app_base/src/data/api/satisfaction_form/satisfaction_form_api_service.dart';
import 'package:fan_app_base/src/data/api/subscriptions/subscriptions_api_service.dart';
import 'package:fan_app_base/src/data/api/tickets/tickets_api_service.dart';
import 'package:fan_app_base/src/domain/models/cross_sell_product.dart';
import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:fan_app_base/src/domain/models/subscription_cart_item.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/providers/configs/configs_provider.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/datafast/datafast_payment_screen.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/deUna/deuna_payment_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/src/presentation/widgets/satisfaction_survey.dart';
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
    this.crossSellProducts,
    this.billingData,
  });

  final SubscriptionCart subscriptionCart;
  final Subscription subscription;
  final CrossSellCart? crossSellProducts;
  final BillingData? billingData;

  @override
  ConsumerState<SubscriptionCheckoutScreen> createState() =>
      _SubscriptionCheckoutScreenState();
}

class _SubscriptionCheckoutScreenState
    extends ConsumerState<SubscriptionCheckoutScreen> {
  SubscriptionCart get subscriptionCart => widget.subscriptionCart;
  Subscription get subscription => widget.subscription;
  CrossSellCart? get crossSellProducts => widget.crossSellProducts;
  BillingData? get billingData => widget.billingData;

  bool _purchaseSuccess = false;
  bool _isBuying = false;
  bool acceptedTerms = false;
  bool acceptedDataPolicies = false;
  bool _surveySubmitted = false;

  TapGestureRecognizer get tapTermsrecognizer => TapGestureRecognizer()
    ..onTap = () {
      final termsAndConditions = ref.watch(termsAndConditionsUrlProvider);
      try {
        UrlLauncherUtils.launch(termsAndConditions ?? "");
      } catch (e) {
        GlobalNavigator.showBasicAlert(
          "Error",
          "No se pudo abrir el enlace de términos y condiciones. Por favor, inténtalo más tarde",
          "Aceptar",
        );
      }
    };

  TapGestureRecognizer get tapDataPolicyRecognizer => TapGestureRecognizer()
    ..onTap = () {
      final dataPolicy = ref.watch(dataPolicyUrlProvider);

      try {
        UrlLauncherUtils.launch(dataPolicy ?? "");
      } catch (e) {
        GlobalNavigator.showBasicAlert(
          "Error",
          "No se pudo abrir el enlace de términos y condiciones. Por favor, inténtalo más tarde",
          "Aceptar",
        );
      }
    };

  bool isLoadingCode = false;
  bool isInvalidCode = false;
  String? codeErrorText;
  final TextEditingController _codeController = TextEditingController();
  DiscountCode? discountCode;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final commercialName = ref.watch(companyCommercialNameProvider);
    final cs = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppTheme.lightModeBackground,
        appBar: !_purchaseSuccess
            ? AppBar(
                backgroundColor: AppTheme.lightModeBackground,
                centerTitle: false,
                title: FittedBox(child: Text('Resumen de la compra')),
                leading: IconButton(
                  icon: Icon(Icons.arrow_back_ios_new),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              )
            : AppBar(leading: const SizedBox()),
        body: GestureDetector(
          // hide keyboard when tapping outside
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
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
                            imgAsset:
                                'assets/images/${Global.clubKey}/team_logo.png',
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
                                      backgroundColor: cs.secondary,
                                    ),
                                    onPressed: _goToProfile,
                                    icon: Icon(FontAwesome.id_card),
                                    label: Text(
                                      "Volver a mi perfil",
                                      style: robotoStyle(500, 14),
                                    ),
                                  ),
                                ),
                                // Survey section
                                if (!_surveySubmitted)
                                  SatisfactionSurvey(
                                    onSubmit: _handleSurveySubmit,
                                  ),
                              ],
                            )
                          : const SizedBox(),
                      const SizedBox(height: 15),

                      SubscriptionPurchaseResume(
                        subscriptionLocality: widget.subscription.nombre,
                        subscriptionCart: subscriptionCart,
                        subscription: subscription,
                        crossSellProducts: crossSellProducts,
                        // onDiscountCodeTap: _showDiscountCodeModal,
                        discountCode: discountCode,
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
                            Row(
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
                                          text: " de $commercialName",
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
                            Row(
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
                                          recognizer: tapDataPolicyRecognizer,
                                        ),
                                        TextSpan(
                                          text: " de $commercialName",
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
                                          tileColor: cs.secondary,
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
                                              color: AppTheme
                                                  .lightModePrimaryColor,
                                            ),
                                          ),
                                          title: Text(
                                            'Tarjeta de crédito o débito',
                                            style: robotoStyle(500, 15),
                                          ),
                                          trailing: Icon(
                                            Icons.arrow_right_sharp,
                                          ),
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
                                          tileColor: cs.secondary,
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
                                          trailing: Icon(
                                            Icons.arrow_right_sharp,
                                          ),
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
      ),
    );
  }

  Future<void> _handleSurveySubmit(int rating, String comment) async {
    final result = await SatisfactionFormApiService().submitSatisfactionForm(
      rating,
      comment,
      SubmissionType.abono,
    );

    if (result["response"] ?? result["status"] ?? false) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.lightModeSuccessGreen,
          content: Text(
            '¡Gracias por tu feedback!',
            style: robotoStyle(400, 14, color: Colors.white),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      setState(() {
        _surveySubmitted = true;
      });
    } else {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.lightModeErrorRed,
          content: Text(
            'Error al enviar la encuesta. Por favor, inténtalo de nuevo más tarde.',
            style: robotoStyle(400, 14, color: Colors.white),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _showDiscountCodeModal() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightModeBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final size = MediaQuery.sizeOf(context);
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: SizedBox(
                  height: size.height * 0.3,
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Añadir código de descuento",
                              style: robotoStyle(500, 18),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          keyboardType: TextInputType.text,
                          style: robotoStyle(400, 14),
                          controller: _codeController,
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.local_activity,
                              color: hexOrRGBToColor("#7F8083"),
                            ),
                            suffixIcon: isInvalidCode
                                ? Icon(
                                    Icons.error,
                                    color: AppTheme.lightModeErrorRed,
                                  )
                                : null,
                            labelText: 'Código de descuento',
                            labelStyle: robotoStyle(400, 14),
                            hintText: 'K2345UJ',
                            hintStyle: robotoStyle(300, 14),
                            errorText: codeErrorText,
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey.shade900,
                                width: 0.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey.shade900,
                                width: 1,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppTheme.lightModeErrorRed,
                                width: 0.5,
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppTheme.lightModeErrorRed,
                                width: 0.5,
                              ),
                            ),
                          ),
                        ),

                        const Spacer(),
                        SizedBox(
                          width: size.width,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.lightModeBlue,
                              disabledBackgroundColor: AppTheme.lightModeGrey2,
                            ),
                            onPressed: () async {
                              final navigatorState = Navigator.of(context);
                              setModalState(() {
                                isLoadingCode = true;
                                isInvalidCode = false;
                                codeErrorText = null;
                              });

                              final result =
                                  await TicketsApiService.validateDiscountCode(
                                    _codeController.text,
                                    _getPurchaseTotal(
                                      subscriptionCart,
                                      crossSellProducts,
                                    ),
                                  );

                              final isValid =
                                  (result["status"] ?? true) == true;

                              if (!isValid) {
                                setModalState(() {
                                  isInvalidCode = true;
                                  codeErrorText = "El código no es válido";
                                  isLoadingCode = false;
                                });
                              } else {
                                setModalState(() {
                                  isLoadingCode = false;
                                  isInvalidCode = false;
                                  codeErrorText = null;
                                });
                                final discount = double.parse(
                                  result["descuento"].toString(),
                                );
                                discountCode = DiscountCode(
                                  codigo: _codeController.text,
                                  descuento: discount,
                                );
                                _codeController.clear();
                                setState(() {});
                                navigatorState.pop();
                              }
                            },
                            child: !isLoadingCode
                                ? Text(
                                    "Validar y continuar",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.lightModeBackground,
                                    ),
                                  )
                                : GlobalWidgets.circularProgressIndicator(
                                    color: AppTheme.lightModeBackground,
                                    radius: 20,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _buySubscriptions(PurchaseType purchaseType) async {
    try {
      setState(() {
        _isBuying = true;
      });

      // Calcular el subtotal en centavos
      int subtotalCents = subscriptionCart.totalPriceCents;
      if (crossSellProducts != null && crossSellProducts!.isNotEmpty) {
        subtotalCents += crossSellProducts!.totalCents;
      }

      // Aplicar descuento por código ANTES del IVA
      int codeDiscountCents = 0;
      if (discountCode != null) {
        final discountBps = (discountCode!.descuento * 100)
            .toInt(); // 15% -> 1500 bps
        codeDiscountCents =
            ((subtotalCents * discountBps) + 5000) ~/ 10000; // half-up
      }
      int subtotalAfterDiscountCents = subtotalCents - codeDiscountCents;

      // Calcular IVA sobre el subtotal después del descuento (15% = 1500 bps)
      int ivaCents = vatCentsOnTotal(
        subtotalCents: subtotalAfterDiscountCents,
        vatBps: 1500,
      );
      int totalConIvaCents = subtotalAfterDiscountCents + ivaCents;

      // Convertir a doubles solo para enviar a la API
      double subtotal = doubleFromCents(subtotalCents);
      double codeDiscount = doubleFromCents(codeDiscountCents);
      double iva = doubleFromCents(ivaCents);
      double totalConIva = doubleFromCents(totalConIvaCents);

      final subscriptionCartJson = subscriptionCart.toJson();

      final abonadosData = List<Map<String, dynamic>>.from(
        subscriptionCartJson['individualSubscriptions'],
      );

      // Construir la lista de productos para enviar a la API
      final productsData = <Map<String, dynamic>>[];

      if (crossSellProducts != null && crossSellProducts!.isNotEmpty) {
        for (final product in crossSellProducts!.products) {
          if (product.variantId != null) {
            // Producto con variante
            productsData.add({
              'productId': product.productId,
              'variantId': product.variantId,
              'quantity': product.quantity,
            });
          } else {
            // Producto simple
            productsData.add({
              'productId': product.productId,
              'quantity': product.quantity,
            });
          }
        }
      }

      final subscriptionData = {
        'abonados': abonadosData,
        'products': productsData,
        'logic': 'i',
        "billingData": billingData?.toJson(),
        "discountCode": discountCode?.toJson(),
        "total": totalConIva,
        "subtotal": subtotal,
        "finalDescuento": codeDiscount,
        "iva": iva,
      };
      // dev.log(
      //   "Datos de suscripciones a enviar: ${jsonEncode(subscriptionData)}",
      // );
      // return;

      final result = await SubscriptionsApiService.addSubscriptions(
        subscriptionData,
      );

      if (result["response"] ?? result["status"] ?? false) {
        // just for testing purposes
        // setState(() {
        //   _isBuying = false;
        //   _purchaseSuccess = true;
        // });
        // return;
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
            await _goToDatafastPayment(loteId, token, totalConIva);
            break;

          case PurchaseType.deUna:
            await _goToDeUnaPayment(loteId, totalConIva);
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

  Future<void> _goToDatafastPayment(
    String loteId,
    String token,
    double total,
  ) async {
    final navigatorState = Navigator.of(context);
    final result = await navigatorState.push(
      MaterialPageRoute(
        builder: (context) => DatafastPaymentScreen(
          serviceLabel: 'id_abonado',
          total: total,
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

  Future<void> _goToDeUnaPayment(String loteId, double total) async {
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
          builder: (context) =>
              DeUnaPaymentScreen(data: data, isAbonado: true, total: total),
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

  double _getPurchaseTotal(
    SubscriptionCart cart,
    CrossSellCart? crossSellProducts,
  ) {
    int totalCents = cart.totalPriceCents;

    if (crossSellProducts != null && crossSellProducts.isNotEmpty) {
      totalCents += crossSellProducts.totalCents;
    }

    return doubleFromCents(totalCents);
  }

  void _goToProfile() {
    final navigatorState = Navigator.of(context);
    //TODO: Revisar si es necesario invalidar otros providers
    ref.invalidate(userUuidProvider);
    ref.invalidate(userProfileProvider);
    navigatorState.popUntil((route) => route.isFirst);
  }
}
