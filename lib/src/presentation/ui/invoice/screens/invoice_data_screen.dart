import 'dart:convert';
import 'dart:developer';
import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/src/data/api/tickets/tickets_api_service.dart';
import 'package:fan_app_base/src/data/api/users/users_api_service.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/domain/models/user.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/ui/login/views/login_view.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:go_router/go_router.dart';

class InvoiceDataScreen extends ConsumerStatefulWidget {
  const InvoiceDataScreen({super.key, this.ticket});

  final TicketEntry? ticket;

  static String name = '/invoice-data';
  @override
  InvoiceDataScreenState createState() => InvoiceDataScreenState();
}

class InvoiceDataScreenState extends ConsumerState<InvoiceDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _documentNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _telephoneController = TextEditingController();

  bool firstTimeLoading = true;
  int numOfDiscounts = 0;
  String typeSubscriber = '';
  bool isAbonado = false;

  @override
  Widget build(BuildContext context) {
    final userProvider = ref.watch(userProfileProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.lightModeBackground,
        centerTitle: false,
        title: FittedBox(child: Text('Datos de facturación')),
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: userProvider.when(
              data: (user) {
                final invoiceData = user.datosFacturacion;
                isAbonado = user.abonado != null;

                if (invoiceData != null && firstTimeLoading) {
                  firstTimeLoading = false;
                  _nameController.text = invoiceData['nombres'] ?? '';
                  _documentNumberController.text =
                      invoiceData['num_documento'] ?? '';
                  _emailController.text = invoiceData['email'] ?? '';
                  _addressController.text = invoiceData['direccion'] ?? '';
                  _telephoneController.text =
                      invoiceData['celular'] ?? invoiceData['telefono'] ?? '';
                }

                if (widget.ticket != null) {
                  numOfDiscounts =
                      user.abonado?.abono.suscriberQuantityDiscount ?? 0;
                  typeSubscriber = user.abonado?.abono.nombre ?? '';
                }

                return Column(
                  children: [
                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.name,
                      style: robotoStyle(400, 14),
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Razón social / Nombre',
                        labelStyle: robotoStyle(300, 14),
                        hintStyle: robotoStyle(400, 14),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa el nombre para la factura';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.number,
                      style: robotoStyle(400, 14),
                      controller: _documentNumberController,
                      maxLength: 13,
                      decoration: InputDecoration(
                        counter: const SizedBox.shrink(),
                        labelText: 'Cédula, RUC o pasaporte',
                        labelStyle: robotoStyle(300, 14),
                        hintStyle: robotoStyle(400, 14),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa un número de documento';
                        }
                        if (!Validator.validate(
                          ValidatorType.document,
                          value,
                        )) {
                          return 'Número de documento no válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.emailAddress,
                      style: robotoStyle(400, 14),
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Correo electrónico',
                        labelStyle: robotoStyle(300, 14),
                        hintText: 'Ingresa tu correo electrónico',
                        hintStyle: robotoStyle(400, 14),

                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa un correo electrónico';
                        }
                        if (!Validator.validate(ValidatorType.email, value)) {
                          return 'Correo electrónico no válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.streetAddress,
                      style: robotoStyle(400, 14),
                      controller: _addressController,
                      decoration: InputDecoration(
                        labelText: 'Dirección',
                        labelStyle: robotoStyle(300, 14),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa una dirección';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.phone,
                      style: robotoStyle(400, 14),
                      controller: _telephoneController,
                      decoration: InputDecoration(
                        labelText: 'Teléfono',
                        // hintText: 'Ingresa tu número de teléfono',
                        hintStyle: robotoStyle(400, 14),
                        labelStyle: robotoStyle(300, 14),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa un número de teléfono';
                        }
                        if (!Validator.validate(ValidatorType.phone, value)) {
                          return 'Número de teléfono no válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.lightModeBlue,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 10,
                          ),
                          disabledBackgroundColor: AppTheme.lightModeBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () async {
                          final navigatorState = Navigator.of(context);
                          if (_formKey.currentState!.validate()) {
                            final Map<String, dynamic> newInvoiceData = {
                              'fullName': _nameController.text,
                              'dni': _documentNumberController.text,
                              'email': _emailController.text,
                              'address': _addressController.text,
                              'phone': _telephoneController.text,
                            };

                            final Map<String, dynamic> invoiceReferenceData = {
                              'fullName': invoiceData?['nombres'] ?? '',
                              'dni': invoiceData?['num_documento'] ?? '',
                              'email': invoiceData?['email'] ?? '',
                              'address': invoiceData?['direccion'] ?? '',
                              'phone':
                                  invoiceData?['celular'] ??
                                  invoiceData?['telefono'] ??
                                  '',
                            };

                            final invoiceDataEncoded = jsonEncode(
                              newInvoiceData,
                            );
                            final invoiceReferenceDataEncoded = jsonEncode(
                              invoiceReferenceData,
                            );

                            if (invoiceDataEncoded ==
                                invoiceReferenceDataEncoded) {
                              if (widget.ticket != null) {
                                SmartDialog.showLoading(
                                  msg: 'Procesando información de abonado...',
                                  backType: SmartBackType.ignore,
                                  clickMaskDismiss: false,
                                );
                                widget.ticket!.billingData =
                                    BillingData.fromJson(newInvoiceData);
                                await _processTicketAffiliateDiscounts(
                                  widget.ticket!,
                                  user,
                                );
                                SmartDialog.dismiss();
                                _goToTicketsBuyingScreen(widget.ticket!);
                              } else {
                                navigatorState.pop();
                              }
                            } else {
                              SmartDialog.showLoading(
                                msg: 'Actualizando datos de facturación...',
                                backType: SmartBackType.ignore,
                                clickMaskDismiss: false,
                              );

                              final userData = {
                                'datos_facturacion': {
                                  'nombres': _nameController.text,
                                  'apellidos': '',
                                  'num_documento':
                                      _documentNumberController.text,
                                  'email': _emailController.text,
                                  'direccion': _addressController.text,
                                  'celular': _telephoneController.text,
                                },
                              };
                              log('User data: $userData');

                              final result = await UsersApiService.updateUser(
                                userData,
                              );
                              SmartDialog.dismiss();
                              if (result['response'] ?? false) {
                                ScaffoldMessenger.of(
                                  navigatorKey.currentContext!,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Información de facturación actualizada correctamente',
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                ref.invalidate(userProfileProvider);
                                if (widget.ticket != null) {
                                  SmartDialog.showLoading(
                                    msg: 'Procesando información de abonado...',
                                    backType: SmartBackType.ignore,
                                    clickMaskDismiss: false,
                                  );
                                  widget.ticket!.billingData =
                                      BillingData.fromJson(newInvoiceData);
                                  await _processTicketAffiliateDiscounts(
                                    widget.ticket!,
                                    user,
                                  );
                                  SmartDialog.dismiss();
                                  _goToTicketsBuyingScreen(widget.ticket!);
                                } else {
                                  navigatorState.pop();
                                }
                              } else {
                                ScaffoldMessenger.of(
                                  navigatorKey.currentContext!,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(result['message']),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          }
                        },
                        child: Text(
                          'Guardar',
                          style: robotoStyle(
                            500,
                            14,
                            color: AppTheme.lightModeBackground,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
              error: (error, stackTrace) {
                final String errorMessage = error.toString();
                if (errorMessage.contains('Unauthorized')) {
                  return LoginView();
                } else {
                  return Center(child: Text(errorMessage));
                }
              },
              loading: () => Center(
                child: GlobalWidgets.circularProgressIndicator(
                  radius: size.width * 0.1,
                  color: AppTheme.lightModeBlue,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _goToTicketsBuyingScreen(TicketEntry ticket) async {
    final result = await context.pushNamed(
      "/tickets-buying",
      queryParameters: {"ticket": jsonEncode(ticket.toJson())},
    );

    if (result == 'ticket_purchased') {
      _popForPurchasedTicket();
    }
  }

  void _popForPurchasedTicket() {
    context.pop("ticket_purchased");
  }

  Future<void> _processTicketAffiliateDiscounts(
    TicketEntry ticket,
    User user,
  ) async {
    final res = await TicketsApiService.getTicketFilter({
      "user": user.id,
      "match": ticket.match.id,
      "abonado": isAbonado,
    });

    final int totalAbonados = res['totalAbonados'] ?? 0;

    numOfDiscounts -= totalAbonados;

    widget.ticket!.areas = widget.ticket!.areas.map((area) {
      if (area.area == typeSubscriber) {
        for (int i = 0; i < area.attendees.length; i++) {
          if (numOfDiscounts > 0) {
            area.attendees[i].aplicaDescuentoPorMembresia = true;
            numOfDiscounts--;
          } else {
            break;
          }
          if (numOfDiscounts == 0) {
            break;
          }
        }
      }
      return area;
    }).toList();
  }
}
