import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/src/data/api/users/users_api_service.dart';
import 'package:fan_app_base/src/domain/models/user.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/ui/images/full_screen_url_image.dart';
import 'package:fan_app_base/src/presentation/ui/login/views/login_view.dart';
import 'package:fan_app_base/src/presentation/ui/profile/account_deletion_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/src/presentation/widgets/predefined_image.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/global_navigator.dart';
import 'package:fan_app_base/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_intl_phone_field/country_picker_dialog.dart';
import 'package:flutter_intl_phone_field/flutter_intl_phone_field.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:share_plus/share_plus.dart';

class UserDataScreen extends ConsumerStatefulWidget {
  const UserDataScreen({super.key});

  @override
  UserDataScreenState createState() => UserDataScreenState();
}

class UserDataScreenState extends ConsumerState<UserDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lastNameController = TextEditingController();
  int? _documentType;
  final _documentNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _completeNumber = "";

  final List<DropdownMenuItem<int>> _documentTypes = [
    DropdownMenuItem(value: 1, child: Text('Cédula de identidad')),
    DropdownMenuItem(value: 2, child: Text('RUC')),
    DropdownMenuItem(value: 3, child: Text('Pasaporte')),
  ];

  bool _isOperationInProgress = false;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    _nameController.addListener(() {
      setState(() {});
    });
    _lastNameController.addListener(() {
      setState(() {});
    });
    _emailController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  bool _firstCharge = true;
  XFile? _selectedImage;

  @override
  Widget build(BuildContext context) {
    final userProvider = ref.watch(userProfileProvider);

    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: AppTheme.lightModeBackground,
        title: FittedBox(child: Text('Mis Datos')),
      ),
      body: Padding(
        padding: GlobalWidgets.pagePadding(),
        child: userProvider.when(
          data: (user) {
            if (_firstCharge) {
              _nameController.text = user.nombres;
              _lastNameController.text = user.apellidos;
              _documentNumberController.text = user.numDocumento;
              _emailController.text = user.email;
              _firstCharge = false;
            }

            final String googleId = user.googleId ?? "";
            final String appleId = user.appleId ?? "";

            _documentType = user.tipoDocumento == 'cedula'
                ? 1
                : user.tipoDocumento == 'ruc'
                ? 2
                : 3;

            _completeNumber = user.celular
                .replaceAll(" ", "")
                .replaceAll("+593", "")
                .replaceFirst("0", "");

            //make completeNumber this format 99 800 8022
            _completeNumber = _completeNumber.replaceAllMapped(
              RegExp(r'(\d{2})(\d{3})(\d{4})'),
              (Match m) => "${m[1]} ${m[2]} ${m[3]}",
            );

            return Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _nameController.text.isNotEmpty &&
                            _lastNameController.text.isNotEmpty &&
                            _emailController.text.isNotEmpty
                        ? Column(
                            children: [
                              (googleId.isNotEmpty || appleId.isNotEmpty)
                                  ? ListTile(
                                      contentPadding: const EdgeInsets.all(0),
                                      minVerticalPadding: 0,
                                      leading: _userImage(user, 60),
                                      title: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "${_nameController.text} ${_lastNameController.text}",
                                            style: robotoStyle(
                                              500,
                                              16,
                                              color: AppTheme.lightModeBlack,
                                            ),
                                          ),
                                          Text(
                                            _emailController.text,
                                            style: robotoStyle(
                                              400,
                                              12,
                                              color: AppTheme.lightModeBlack,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: SizedBox(
                                        width: 75,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            if (googleId.isNotEmpty)
                                              Brand(Brands.google, size: 30),
                                            if (appleId.isNotEmpty)
                                              Brand(
                                                Brands.apple_logo,
                                                size: 35,
                                              ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : Column(
                                      children: [
                                        _userImage(user, 100),
                                        Text(
                                          "${_nameController.text} ${_lastNameController.text}",
                                          style: robotoStyle(
                                            500,
                                            16,
                                            color: AppTheme.lightModeBlack,
                                          ),
                                        ),
                                        Text(
                                          _emailController.text,
                                          style: robotoStyle(
                                            400,
                                            12,
                                            color: AppTheme.lightModeBlack,
                                          ),
                                        ),
                                      ],
                                    ),
                              const SizedBox(height: 30),
                            ],
                          )
                        : const SizedBox.shrink(),

                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.name,
                      style: robotoStyle(400, 14),
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Nombre',
                        labelStyle: robotoStyle(
                          400,
                          14,
                          color: Colors.grey.shade700,
                        ),
                        hintText: 'Ingresa tu nombre',
                        hintStyle: robotoStyle(400, 14),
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
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa tu nombre';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.name,
                      style: robotoStyle(400, 14),
                      controller: _lastNameController,
                      decoration: InputDecoration(
                        labelText: 'Apellido',
                        labelStyle: robotoStyle(
                          400,
                          14,
                          color: Colors.grey.shade700,
                        ),
                        hintText: 'Ingresa tu apellido',
                        hintStyle: robotoStyle(
                          400,
                          14,
                          color: Colors.grey.shade700,
                        ),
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
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa tu apellido';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<int>(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      initialValue: _documentType,
                      items: _documentTypes,
                      onChanged: (int? value) {
                        setState(() {
                          _documentType = value;
                        });
                      },
                      style: robotoStyle(400, 14),
                      decoration: InputDecoration(
                        labelText: 'Tipo de documento transaccional',
                        hintText: 'Selecciona tu tipo de documento',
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
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null) {
                          return 'Por favor selecciona tu tipo de documento';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    _documentType != null
                        ? Column(
                            children: [
                              TextFormField(
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                keyboardType: TextInputType.number,
                                style: robotoStyle(400, 14),
                                controller: _documentNumberController,
                                maxLength: _documentType == 1
                                    ? 10
                                    : _documentType == 2
                                    ? 13
                                    : 20,
                                decoration: InputDecoration(
                                  counter: const SizedBox.shrink(),
                                  labelText:
                                      'Número de ${_documentType == 1
                                          ? 'cédula'
                                          : _documentType == 2
                                          ? 'RUC'
                                          : 'pasaporte'}',
                                  labelStyle: robotoStyle(
                                    400,
                                    14,
                                    color: Colors.grey.shade700,
                                  ),
                                  hintText:
                                      'Ingresa tu número de ${_documentType == 1
                                          ? 'cédula'
                                          : _documentType == 2
                                          ? 'RUC'
                                          : 'pasaporte'}',
                                  hintStyle: robotoStyle(400, 14),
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
                                      color: Colors.red,
                                      width: 0.5,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: Colors.red,
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor ingresa tu número de documento';
                                  }
                                  if (!Validator.validate(
                                    _documentType == 1
                                        ? ValidatorType.cedula
                                        : _documentType == 2
                                        ? ValidatorType.ruc
                                        : ValidatorType.passport,
                                    value,
                                  )) {
                                    return 'Número de ${_documentType == 1
                                        ? 'cédula'
                                        : _documentType == 2
                                        ? 'RUC'
                                        : 'pasaporte'} no válido';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),
                            ],
                          )
                        : const SizedBox.shrink(),
                    //email
                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.emailAddress,
                      style: robotoStyle(400, 14),
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Correo electrónico',
                        labelStyle: robotoStyle(
                          400,
                          14,
                          color: Colors.grey.shade700,
                        ),
                        hintText: 'Ingresa tu correo electrónico',
                        hintStyle: robotoStyle(400, 14),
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
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa tu correo electrónico';
                        }
                        if (!Validator.validate(ValidatorType.email, value)) {
                          return 'Correo electrónico no válido';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),
                    Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.lightModeLightBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(10),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "Requisito de contraseña: ",
                                  style: robotoLabelLargeStyle(
                                    context,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      "mínimo 8 caracteres y debe contener una mezcla mayúsculas, minúsculas, números y caracteres especiales.",
                                  style: robotoLabelLargeStyle(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                    TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      keyboardType: TextInputType.visiblePassword,
                      obscureText: !_isPasswordVisible,
                      obscuringCharacter: '*',
                      style: robotoStyle(400, 14),
                      controller: _passwordController,
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: hexOrRGBToColor("#7F8083"),
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                        labelText: 'Contraseña',
                        labelStyle: robotoStyle(
                          400,
                          14,
                          color: Colors.grey.shade700,
                        ),
                        hintText: 'Ingresa tu contraseña',
                        hintStyle: robotoStyle(400, 14),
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
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                      ),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (!Validator.validate(
                            ValidatorType.passwordStrong,
                            value,
                          )) {
                            return 'Contraseña no válida';
                          }
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // TextFormField(
                    //   autovalidateMode: AutovalidateMode.onUserInteraction,
                    //   keyboardType: TextInputType.phone,
                    //   style: robotoStyle(400, 14),
                    //   controller: _cellphoneController,
                    //   decoration: InputDecoration(
                    //     labelText: 'Celular',
                    //     labelStyle: robotoStyle(400, 14, color: Colors.grey.shade700),
                    //     hintText: 'Ingresa tu número de celular',
                    //     hintStyle: robotoStyle(400, 14),
                    //     enabledBorder: OutlineInputBorder(
                    //       borderSide: BorderSide(color: Colors.grey.shade900, width: 0.5),
                    //     ),
                    //     focusedBorder: OutlineInputBorder(
                    //       borderSide: BorderSide(color: Colors.grey.shade900, width: 1),
                    //     ),
                    //     errorBorder: OutlineInputBorder(
                    //       borderSide: BorderSide(color: Colors.red, width: 0.5),
                    //     ),
                    //     focusedErrorBorder: OutlineInputBorder(
                    //       borderSide: BorderSide(color: Colors.red, width: 0.5),
                    //     ),
                    //   ),
                    //   validator: (value) {
                    //     if (value == null || value.isEmpty) {
                    //       return 'Por favor ingresa tu número de celular';
                    //     }
                    //     if (!Validator.validate(ValidatorType.none, value)) {
                    //       return 'Número de celular no válido';
                    //     }
                    //     return null;
                    //   },
                    // ),
                    IntlPhoneField(
                      pickerDialogStyle: PickerDialogStyle(
                        backgroundColor: Colors.white,
                        searchFieldInputDecoration: InputDecoration(
                          hintText: 'Buscar',
                          suffixIcon: const Icon(Icons.search),
                          hintStyle: TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                          border: const UnderlineInputBorder(),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.completeNumber.isEmpty) {
                          return 'Por favor ingresa tu número de celular';
                        }
                        if (!Validator.validate(
                          ValidatorType.phoneFormattedWithSpaces,
                          value.completeNumber,
                        )) {
                          return 'Número de celular no válido';
                        }
                        return null;
                      },
                      flagsButtonPadding: const EdgeInsets.only(left: 10),
                      decoration: InputDecoration(
                        counterText: "",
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
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.red, width: 0.5),
                        ),
                        labelText: 'Teléfono o celular',
                        hintText: '00 000 0000',
                        labelStyle: robotoStyle(
                          400,
                          14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      initialCountryCode: 'EC',
                      maxLength: 11,

                      initialValue: _completeNumber,
                      showDropdownIcon: false,
                      inputFormatters: [
                        // Only allow digits
                        FilteringTextInputFormatter.digitsOnly,
                        EcuadorPhoneNumberFormatter(),
                      ],
                      onSaved: (value) {
                        setState(() {
                          _completeNumber = value!.number;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: size.width,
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
                        onPressed: !_isOperationInProgress ? _update : null,
                        child: !_isOperationInProgress
                            ? Text(
                                'Guardar',
                                style: robotoStyle(
                                  500,
                                  14,
                                  color: AppTheme.lightModeBackground,
                                ),
                              )
                            : SizedBox(
                                height: 15,
                                width: 15,
                                child: CircularProgressIndicator(
                                  color: AppTheme.lightModeBackground,
                                  strokeWidth: 2,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade100,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () async {
                          Navigator.of(context).push(
                            platformPageRoute(
                              context: context,
                              builder: (_) => const AccountDeletionScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.no_accounts_outlined,
                          color: Colors.red,
                        ),
                        label: Text(
                          "Eliminar mi cuenta",
                          style: robotoStyle(600, 14, color: Colors.red),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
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
    );
  }

  SizedBox _userImage(User user, double diameter) {
    return SizedBox(
      width: diameter,
      height: diameter,
      child: Stack(
        children: [
          _selectedImage == null
              ? GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FullScreenUrlImage(
                        imageUrl: user.foto,
                        subjectName: "${user.nombres} ${user.apellidos}",
                        imgAsset: 'assets/images/fan_app_user.png',
                        cacheKey: user.updatedAt.toString(),
                      ),
                    ),
                  ),
                  child: PredefinedImage(
                    circular: true,
                    cacheKey: user.updatedAt.toString(),
                    imgUrl: user.foto,
                    imgId: user.id,
                    imgAsset: 'assets/images/fan_app_user.png',
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 0),
                      ),
                    ],
                    image: DecorationImage(
                      image: FileImage(File(_selectedImage!.path)),
                      fit: BoxFit.cover,
                    ),
                    shape: BoxShape.circle,
                  ),
                  width: 100,
                  height: 100,
                ),
          //edit icon
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () async {
                final XFile? result =
                    await GlobalNavigator.imagePickerCropperModal(2.5, 2.5);
                if (result != null) {
                  final file = await result.readAsBytes();
                  if (await Validator.isImageValid(file)) {
                    setState(() {
                      _selectedImage = result;
                    });
                  }
                }
              },
              child: CircleAvatar(
                radius: diameter * 0.175,
                backgroundColor: AppTheme.lightModeGrey3,
                child: Icon(
                  Icons.mode_edit_outline_outlined,
                  color: AppTheme.lightModeBlack,
                  size: diameter * 0.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _update() async {
    // Validar estado del formulario de forma segura
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    formState.save();

    if (_documentType != null &&
        _documentNumberController.text.trim().isEmpty) {
      GlobalNavigator.showBasicAlert(
        "Ingrese un número de documento",
        "El número de documento es un dato importante para la verificación de tu identidad y propiedad de tu mascota, además de dar validez a tus comprobantes electrónicos y facturas. Por favor ingresa un número de documento válido.",
        "Entendido",
      );
      return;
    }

    try {
      final navigatorState = Navigator.of(context);
      setState(() {
        _isOperationInProgress = true;
      });

      // Validar que documentType no sea null y calcular índice de forma segura
      if (_documentType == null) {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text('Por favor selecciona un tipo de documento'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isOperationInProgress = false;
        });
        return;
      }

      final int documentIndex = _documentType! - 1;
      if (documentIndex < 0 || documentIndex >= _documentTypes.length) {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text('Tipo de documento inválido'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isOperationInProgress = false;
        });
        return;
      }

      final Text documentWidget = _documentTypes[documentIndex].child as Text;
      final String? documentData = documentWidget.data;
      if (documentData == null) {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text('Error en el tipo de documento seleccionado'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isOperationInProgress = false;
        });
        return;
      }

      final String documentType = parsedDocument(documentData);

      final celular = _completeNumber.replaceAll(" ", "").padLeft(10, "0");

      Map<String, dynamic> updateData = {
        "nombres": _nameController.text.trim(),
        "apellidos": _lastNameController.text.trim(),
        "num_documento": _documentNumberController.text.trim(),
        "tipo_documento": documentType,
        "email": _emailController.text.trim(),
        "celular": celular,
      };

      if (_passwordController.text.trim().isNotEmpty) {
        updateData["password"] = _passwordController.text.trim();
      }

      log(jsonEncode(updateData));
      // return;

      final result = await UsersApiService.updateUser(
        updateData,
        image: _selectedImage,
      );

      if (result["response"] ?? false) {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.green,
          ),
        );
        SharedService.email = updateData["email"];
        SharedService.nombres = updateData["nombres"];
        SharedService.apellidos = updateData["apellidos"];
        ref.invalidate(userProfileProvider);
        navigatorState.pop();
      } else {
        GlobalNavigator.showBasicAlert(
          "Error",
          result["message"] ??
              result["error"] ??
              "Error al intentar la actualización de datos",
          "Entendido",
        );
      }
      setState(() {
        _isOperationInProgress = false;
      });
    } catch (e) {
      SnackBar(
        content: Text("Error: $e", style: robotoStyle(400, 14)),
        backgroundColor: Colors.red,
      );
      setState(() {
        _isOperationInProgress = false;
      });
    } finally {
      setState(() {
        _isOperationInProgress = false;
      });
    }
  }

  String parsedDocument(String documentType) {
    switch (documentType) {
      case 'Cédula de identidad':
        return "cedula";
      case 'RUC':
        return "ruc";
      case 'Pasaporte':
        return "pasaporte";
      default:
        return "";
    }
  }
}

class EcuadorPhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Strip non-digits
    String digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');

    // Limit to 9 digits
    if (digitsOnly.length > 9) {
      digitsOnly = digitsOnly.substring(0, 9);
    }

    // Format: 00 000 0000
    final buffer = StringBuffer();
    for (int i = 0; i < digitsOnly.length; i++) {
      if (i == 2 || i == 5) buffer.write(' ');
      buffer.write(digitsOnly[i]);
    }

    final formatted = buffer.toString();

    // Maintain cursor at end
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
