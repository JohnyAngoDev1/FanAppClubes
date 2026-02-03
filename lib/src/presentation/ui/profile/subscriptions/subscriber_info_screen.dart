import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/src/data/api/subscriptions/subscriptions_api_service.dart';
import 'package:fan_app_base/src/domain/models/subscription.dart';
import 'package:fan_app_base/src/domain/models/subscription_cart_item.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/money_utils.dart';
import 'package:fan_app_base/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

class SubscriberInfoScreen extends ConsumerStatefulWidget {
  const SubscriberInfoScreen({
    super.key,
    required this.subscription,
    required this.categoryItem,

    required this.subscriptionCart,
  });

  final Subscription subscription;
  final PrecioCategoria categoryItem;
  final SubscriptionCart subscriptionCart;

  @override
  SubscriberInfoScreenState createState() => SubscriberInfoScreenState();
}

class SubscriberInfoScreenState extends ConsumerState<SubscriberInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _documentIdController = TextEditingController();
  final _cellphoneController = TextEditingController();
  final _emailController = TextEditingController();

  String _selectedDocumentType = 'Cédula';
  final List<String> _documentTypes = ['Cédula', 'Pasaporte', 'RUC'];

  @override
  void dispose() {
    _nameController.dispose();
    _lastNameController.dispose();
    _documentIdController.dispose();
    _cellphoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        title: Text(
          'Ingresa información del abonado',
          style: robotoTitleMediumStyle(context),
        ),
        backgroundColor: AppTheme.lightModeBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.subscription.nombre,
                            style: robotoTitleMediumStyle(context),
                          ),
                          Text(
                            widget.categoryItem.category.contains('Tercera')
                                ? 'Tercera edad y personas con discapacidad'
                                : widget.categoryItem.category,
                            style: robotoBodyMediumStyle(
                              context,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      child: Text(
                        textAlign: TextAlign.end,
                        MoneyUtils.formatCurrency(widget.categoryItem.price),
                        style: robotoTitleLargeStyle(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                if (widget.categoryItem.category.toLowerCase().contains(
                      'niño',
                    ) ||
                    widget.categoryItem.category.toLowerCase().contains(
                      'tercera',
                    )) ...[
                  Row(
                    children: [
                      Icon(Icons.info, color: AppTheme.orange, size: 25),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FittedBox(
                          child: Text(
                            "Se solicitará su cédula de identidad para ingresar al evento",
                            style: robotoLabelMediumStyle(
                              context,
                              color: AppTheme.orange,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                // Formulario
                _buildTextField(
                  controller: _nameController,
                  label: 'Nombre',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el nombre';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 35),

                _buildTextField(
                  controller: _lastNameController,
                  label: 'Apellido',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el apellido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 35),

                // Dropdown para tipo de documento
                DropdownButtonFormField<String>(
                  initialValue: _selectedDocumentType,
                  decoration: InputDecoration(
                    labelText: 'Tipo de documento de identidad',
                    labelStyle: robotoBodyMediumStyle(context).copyWith(
                      color: AppTheme.lightModeBlack.withValues(alpha: 0.6),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: BorderSide(color: AppTheme.lightModeBlack),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: BorderSide(color: AppTheme.lightModeBlack),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: BorderSide(color: AppTheme.lightModeBlack),
                    ),
                  ),
                  items: _documentTypes.map((String type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedDocumentType = newValue!;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor selecciona el tipo de documento';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 35),

                _buildTextField(
                  controller: _documentIdController,
                  label: _selectedDocumentType,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa tu número de documento';
                    }
                    if (!Validator.validate(
                      _selectedDocumentType == 'Cédula'
                          ? ValidatorType.cedula
                          : _selectedDocumentType == 'RUC'
                          ? ValidatorType.ruc
                          : ValidatorType.passport,
                      value,
                    )) {
                      return 'Número de ${_selectedDocumentType.toLowerCase()} no válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 35),

                _buildTextField(
                  controller: _cellphoneController,
                  label: 'Celular',
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el número de celular';
                    }
                    if (value.length < 10) {
                      return 'El número de celular debe tener al menos 10 dígitos';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 35),

                _buildTextField(
                  controller: _emailController,
                  label: 'Correo electrónico',
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el correo electrónico';
                    }
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value)) {
                      return 'Por favor ingresa un correo electrónico válido';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 40),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    fixedSize: const Size(225, 50),
                    backgroundColor: cs.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _saveSubscriberInfo,
                  icon: Icon(
                    Icons.person_outline,
                    color: Colors.white,
                    size: 25,
                  ),
                  label: Text(
                    'Guardar abonado',
                    style: robotoTitleSmallStyle(
                      context,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: robotoBodyMediumStyle(context),
      maxLength: _getMaxLength(label),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: robotoBodyMediumStyle(
          context,
          color: AppTheme.lightModeBlack.withValues(alpha: 0.75),
        ),
        counterText: '', // Ocultar contador de caracteres
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: AppTheme.lightModeBlack),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: AppTheme.lightModeBlack),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: AppTheme.lightModeBlack),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: Colors.red),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
      validator: validator,
    );
  }

  int? _getMaxLength(String label) {
    switch (label) {
      case 'Cédula':
      case 'Celular':
        return 10;
      case 'Pasaporte':
      case 'RUC':
        return 13;

      default:
        return null;
    }
  }

  Future<void> _saveSubscriberInfo() async {
    if (_formKey.currentState!.validate()) {
      try {
        final documentId = _documentIdController.text.trim();

        SmartDialog.showLoading(
          msg: 'Chequeando disponibilidad...',
          backType: SmartBackType.ignore,
          clickMaskDismiss: false,
        );

        final isAvailable = await _validateAvailability(documentId);

        SmartDialog.dismiss();

        if (!isAvailable) {
          return;
        }

        final subscriberData = {
          'name': _nameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
          'documentType': _selectedDocumentType,
          'documentId': documentId,
          'cellphone': _cellphoneController.text.trim(),
          'email': _emailController.text.trim(),
          'isChild': widget.categoryItem.category.toLowerCase().contains(
            'niño',
          ),
        };

        // Regresar con los datos del abonado
        if (mounted) {
          Navigator.of(context).pop(subscriberData);
        }
      } catch (e) {
        SmartDialog.dismiss();
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              'Error al guardar la información del abonado: $e',
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      }
    }
  }

  Future<bool> _validateAvailability(String documentId) async {
    // Validar que el documento no esté duplicado
    final validation = widget.subscriptionCart.validarDocumento(documentId);
    if (!validation.isValid) {
      // Mostrar error de documento duplicado
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            validation.message,
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
      return false;
    }

    // Validar que la persona a ingresarse no tiene un abono activo
    final result = await SubscriptionsApiService.checkSubscriberAvailability(
      documentId,
    );

    if (result['response'] ?? result['status'] ?? false) {
      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
        result['data'] ?? [],
      );

      if (data.isNotEmpty) {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              'El abonado ya tiene un abono activo.',
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
        return false;
      }
    }
    return true;
  }
}
