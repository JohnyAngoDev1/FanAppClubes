import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/src/data/api/users/users_api_service.dart';
import 'package:fan_app_base/src/domain/models/cross_sell_product.dart';
import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:fan_app_base/src/domain/models/subscription_cart_item.dart';
import 'package:fan_app_base/src/domain/models/ticket_entry.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/ui/login/views/login_view.dart';
import 'package:fan_app_base/src/presentation/ui/profile/subscriptions/subscription_checkout_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SubscriptionBillingDataScreen extends ConsumerStatefulWidget {
  const SubscriptionBillingDataScreen({
    super.key,
    required this.subscriptionCart,
    required this.subscription,
    required this.crossSellProducts,
  });

  final SubscriptionCart subscriptionCart;
  final Subscription subscription;
  final CrossSellCart crossSellProducts;

  @override
  SubscriptionBillingDataScreenState createState() =>
      SubscriptionBillingDataScreenState();
}

class SubscriptionBillingDataScreenState
    extends ConsumerState<SubscriptionBillingDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _documentNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _telephoneController = TextEditingController();

  bool firstTimeLoading = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _documentNumberController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = ref.watch(userProfileProvider);
    final size = MediaQuery.of(context).size;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.lightModeBackground,
        centerTitle: false,
        title: const FittedBox(child: Text('Datos de facturación')),
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: userProvider.when(
              data: (user) {
                final invoiceData = user.datosFacturacion;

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
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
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
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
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
                          return 'Por favor ingresa un número de documento válido';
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
                        labelText: 'Email',
                        labelStyle: robotoStyle(300, 14),
                        hintStyle: robotoStyle(400, 14),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa un email';
                        }
                        if (!Validator.validate(ValidatorType.email, value)) {
                          return 'Por favor ingresa un email válido';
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
                        hintStyle: robotoStyle(400, 14),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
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
                        labelText: 'Celular',
                        labelStyle: robotoStyle(300, 14),
                        hintStyle: robotoStyle(400, 14),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.black,
                            width: 0.5,
                          ),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.black, width: 1),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa un número de celular';
                        }
                        if (!Validator.validate(ValidatorType.celular, value)) {
                          return 'Por favor ingresa un número de celular válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      height: 50,
                      width: size.width,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.primary,
                          disabledBackgroundColor: AppTheme.lightModeGrey2,
                        ),
                        onPressed: _isSaving ? null : _saveAndContinue,
                        child: _isSaving
                            ? GlobalWidgets.circularProgressIndicator(
                                color: AppTheme.lightModeBackground,
                                radius: 20,
                              )
                            : Text(
                                'Guardar y continuar',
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
                  return const LoginView();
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

  Future<void> _saveAndContinue() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Construir los datos de facturación
      final newInvoiceData = {
        'nombres': _nameController.text,
        'num_documento': _documentNumberController.text,
        'email': _emailController.text,
        'direccion': _addressController.text,
        'celular': _telephoneController.text,
      };

      // Construir los datos del usuario para actualizar
      final userData = {'datos_facturacion': newInvoiceData};

      // Guardar los datos de facturación
      final result = await UsersApiService.updateUser(userData);

      if (result['response'] ?? false) {
        // Actualizar el provider
        ref.invalidate(userProfileProvider);

        // Crear el BillingData para pasar al checkout
        final billingData = BillingData(
          fullName: _nameController.text,
          dni: _documentNumberController.text,
          email: _emailController.text,
          address: _addressController.text,
          phone: _telephoneController.text,
        );

        // Navegar al checkout
        if (!mounted) return;
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SubscriptionCheckoutScreen(
              subscriptionCart: widget.subscriptionCart,
              subscription: widget.subscription,
              crossSellProducts: widget.crossSellProducts,
              billingData: billingData,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Error al guardar datos'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
