import 'package:fan_app_base/extensions/num_extensions.dart';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/helpers/purchase_types.dart';
import 'package:fan_app_base/src/data/api/satisfaction_form/satisfaction_form_api_service.dart';
import 'package:fan_app_base/src/presentation/providers/configs/configs_provider.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/datafast/datafast_payment_screen.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/deUna/deuna_payment_screen.dart';
import 'package:fan_app_base/utils/ticket_utils.dart';
import 'package:fan_app_base/src/data/api/tickets/tickets_api_service.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/ui/tickets/ticket_details_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/match_card.dart';
import 'package:fan_app_base/src/presentation/widgets/purchase_resume.dart';
import 'package:fan_app_base/src/presentation/widgets/satisfaction_survey.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/global_navigator.dart';
import 'package:fan_app_base/utils/url_launcher_utils.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/company/company_provider.dart';

class TicketsBuyingScreen extends ConsumerStatefulWidget {
  const TicketsBuyingScreen({required this.ticket, super.key});

  final TicketEntry ticket;

  static String name = '/tickets-buying';
  @override
  TicketsBuyingScreenState createState() => TicketsBuyingScreenState();
}

class TicketsBuyingScreenState extends ConsumerState<TicketsBuyingScreen> {
  bool isLoadingCode = false;
  bool isInvalidCode = false;
  String? codeErrorText;
  final TextEditingController _codeController = TextEditingController();
  bool _purchaseSuccess = false;
  int membershipDiscountPercentage = 0;
  bool _isBuying = false;
  late TicketEntry ticket;
  late int numOfDiscounts;
  TicketEntry? createdTicket;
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

  @override
  void initState() {
    SharedPreferences.getInstance().then((prefs) {
      membershipDiscountPercentage = prefs.getInt('descuento_abonado') ?? 0;
      setState(() {});
    });

    ticket = TicketEntry.fromJson(widget.ticket.toJson());

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final cs = Theme.of(context).colorScheme;
    final commercialName = ref.watch(companyCommercialNameProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
      },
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
                    context.pop();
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: size.height * 0.18,
                    child: MatchCard(
                      match: ticket.match,
                      hideDetails: true,
                      hideAcquiredLabel: !_purchaseSuccess ? true : false,
                    ),
                  ),
                  Column(
                    children: !_purchaseSuccess
                        ? [
                            const SizedBox(height: 15),
                            PurchaseResume(
                              ticket: ticket,
                              onDiscountCodeTap: _showDiscountCodeModal,
                            ),
                            const SizedBox(height: 10),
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
                                          onTap: () => _buyTicket(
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
                                      // Opacity(
                                      //   opacity:
                                      //       (!acceptedTerms ||
                                      //               !acceptedDataPolicies)
                                      //           ? 0.5
                                      //           : 1,
                                      //   child: ListTile(
                                      //     minTileHeight: 75,
                                      //     tileColor: AppTheme.lightModeLightBlue,
                                      //     shape: RoundedRectangleBorder(
                                      //       borderRadius: BorderRadius.circular(
                                      //         20,
                                      //       ),
                                      //     ),
                                      //     onTap:
                                      //         () => _buyTicket(
                                      //           PurchaseType.googlePay,
                                      //         ),
                                      //     leading: SizedBox(
                                      //       width: 50,
                                      //       child: Image.asset(
                                      //         'assets/images/google_pay.png',
                                      //       ),
                                      //     ),
                                      //     title: Text(
                                      //       'Google Pay',
                                      //       style: robotoStyle(500, 15),
                                      //     ),
                                      //     trailing: Icon(Icons.arrow_right_sharp),
                                      //   ),
                                      // ),
                                      // const SizedBox(height: 10),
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
                                          onTap: () =>
                                              _buyTicket(PurchaseType.deUna),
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
                          ]
                        : [
                            const SizedBox(height: 15),
                            Icon(
                              Icons.check_circle_outline,
                              color: AppTheme.lightModeSuccessGreen,
                              size: size.width * 0.175,
                            ),
                            const SizedBox(height: 10),
                            Text("Compra exitosa", style: robotoStyle(500, 22)),
                            const SizedBox(height: 5),
                            Text(
                              "Ya puedes ver tus entradas para ingresar al partido",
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
                            createdTicket != null
                                ? SizedBox(
                                    width: size.width * 0.6,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        shadowColor: Colors.transparent,
                                        surfaceTintColor:
                                            AppTheme.lightModeLightBlue,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        backgroundColor:
                                            AppTheme.lightModeLightBlue,
                                      ),
                                      onPressed: _goToTicketDetails,
                                      icon: Icon(Icons.share),
                                      label: Text(
                                        "Ver y compartir entradas",
                                        style: robotoStyle(500, 14),
                                      ),
                                    ),
                                  )
                                : const SizedBox(),
                            const SizedBox(height: 5),
                            SizedBox(
                              width: size.width * 0.6,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  shadowColor: Colors.transparent,
                                  surfaceTintColor: AppTheme.lightModeLightBlue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  backgroundColor: AppTheme.lightModeLightBlue,
                                ),
                                onPressed: _goToHome,
                                icon: Icon(Icons.sports_soccer),
                                label: Text(
                                  "Volver al inicio",
                                  style: robotoStyle(500, 14),
                                ),
                              ),
                            ),
                            // Survey section
                            if (!_surveySubmitted)
                              SatisfactionSurvey(onSubmit: _handleSurveySubmit),
                          ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _goToHome() {
    context.pop("ticket_purchased");
  }

  Future<void> _handleSurveySubmit(int rating, String comment) async {
    final result = await SatisfactionFormApiService().submitSatisfactionForm(
      rating,
      comment,
      SubmissionType.tickets,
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

  Future<void> _goToTicketDetails() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TicketDetailsScreen(ticket: createdTicket!),
      ),
    );
  }

  // Future<void> _goToCheckout() async {
  //   final total = TicketUtils.calculateTotalPrice(ticket);

  //   await context.pushNamed(
  //     '/tickets-checkout',
  //     queryParameters: {"total": total.toString()},
  //   );
  // }

  Future<void> _buyTicket(PurchaseType purchaseType) async {
    if (!acceptedTerms || !acceptedDataPolicies) {
      await GlobalNavigator.showBasicAlert(
        "Error",
        "Debe aceptar los términos y condiciones y las políticas de protección de datos para continuar.",
        "Aceptar",
      );
      setState(() {
        _isBuying = false;
      });
      return;
    }

    setState(() {
      _isBuying = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userUuid = prefs.getString('uuid') ?? '';
      ticket = await TicketUtils.completeWithCalculatedValues(ticket);
      final empresa = ref.read(companyIdProvider);
      final ticketData = {
        "match": ticket.match.id,
        "empresa": empresa,
        "user": userUuid,
        "areas": Area.toJsonList(ticket.areas),
        "billingData": ticket.billingData.toJson(),
        "status": "pending",
        "discountCode": ticket.discountCode?.toJson(),
        "logic": "i",
        "total": ticket.total.toMoney(),
        "subtotal": ticket.subtotal,
        "iva": ticket.iva,
        "finaldescuento": ticket.finalDescuento,
        "impuesto_municipal": ticket.impuestoMunicipal,
      };
      // log("Ticket data: ${jsonEncode(ticketData)}");
      // return;

      final result = await TicketsApiService.insertTicket(ticketData);
      if (result["response"] ?? result["status"] ?? false) {
        List<Area> createdAreas = Area.fromJsonList((result["data"]["areas"]));
        createdTicket = TicketEntry(
          id: result["data"]["_id"],
          user: result["data"]["user"],
          createdAt: DateTime.parse(result["data"]["createdAt"]),
          updatedAt: DateTime.parse(result["data"]["updatedAt"]),
          match: ticket.match,
          total: 0.1,
          subtotal: ticket.subtotal,
          iva: ticket.iva,
          finalDescuento: ticket.finalDescuento,
          areas: createdAreas,
          billingData: ticket.billingData,
          discountCode: ticket.discountCode,
        );

        if (ticket.total == 0) {
          setState(() {
            _purchaseSuccess = true;
          });
        } else {
          // just for testing purposes
          // setState(() {
          //   _isBuying = false;
          //   _purchaseSuccess = true;
          // });
          // return;

          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('token') ?? '';
          switch (purchaseType) {
            case PurchaseType.creditCard:
              await _goToDatafastPayment(createdTicket!, token);
              break;

            case PurchaseType.deUna:
              await _goToDeUnaPayment(createdTicket!);
              break;

            default:
              break;
          }
        }
      } else {
        final message =
            result["message"] ?? result["error"] ?? "Error desconocido";
        await GlobalNavigator.showBasicAlert(
          "Error al comprar su ticket",
          message,
          "Aceptar",
        );
      }
    } catch (e) {
      await GlobalNavigator.showBasicAlert(
        "Error al comprar su ticket",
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
    TicketEntry createdTicket,
    String token,
  ) async {
    final navigatorState = Navigator.of(context);
    final result = await navigatorState.push(
      MaterialPageRoute(
        builder: (context) => DatafastPaymentScreen(
          serviceLabel: 'id_ticket',
          total: ticket.total,
          serviceId: createdTicket.id,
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

  Future<void> _goToDeUnaPayment(TicketEntry createdTicket) async {
    final navigatorState = Navigator.of(context);
    final result = await TicketsApiService.requestDeUnaPayment(
      'id_ticket',
      createdTicket.id,
    );
    if (result['response'] ?? false) {
      final Map<String, dynamic> data = Map<String, dynamic>.from(
        result['data'] ?? {},
      );

      final deUnaResult = await navigatorState.push(
        MaterialPageRoute(
          builder: (context) =>
              DeUnaPaymentScreen(data: data, total: ticket.total.toMoney()),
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
                  height: size.height * 0.25,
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
                                    _getSubtotal(),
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
                                ticket.discountCode = DiscountCode(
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

  double _getMembershipDiscount(TicketEntry ticket) {
    double discount = 0;
    for (final area in ticket.areas) {
      for (final attendee in area.attendees) {
        if (attendee.aplicaDescuentoPorMembresia) {
          discount +=
              attendee.finalPrice * (membershipDiscountPercentage / 100);
        }
      }
    }
    return discount;
  }

  double _getSubtotal() {
    double subtotal = 0;
    for (final ticket in ticket.areas) {
      for (final attendee in ticket.attendees) {
        subtotal += attendee.finalPrice;
      }
    }
    subtotal -= _getMembershipDiscount(ticket);
    return subtotal;
  }
}
