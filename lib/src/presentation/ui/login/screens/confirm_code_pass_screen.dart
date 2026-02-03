import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/helpers/hex_color.dart';
import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/src/data/api/users/users_api_service.dart';
import 'package:fan_app_base/src/presentation/providers/company/company_provider.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/responsive.dart';
import 'package:fan_app_base/utils/validator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConfirmCodePassScreen extends ConsumerStatefulWidget {
  const ConfirmCodePassScreen({super.key, required this.email});

  final String email;

  @override
  ConfirmCodePassScreenState createState() => ConfirmCodePassScreenState();
}

class ConfirmCodePassScreenState extends ConsumerState<ConfirmCodePassScreen> {
  final _formKey = GlobalKey<FormState>();

  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _codeController = TextEditingController();
  bool _isOperationInProgress = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _success = false;

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightModeBackground,
        appBar: AppBar(
          title: Text(
            "Recuperar contraseña",
            style: robotoTitleLargeStyle(context),
          ),
          centerTitle: false,
          backgroundColor: AppTheme.lightModeBackground,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (_success) {
                Navigator.pop(context);
              }
              Navigator.pop(context);
            },
          ),
        ),
        body: Padding(
          padding: GlobalWidgets.pagePadding(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                Center(
                  child: SizedBox(
                    height: responsive.hPercent(10),
                    child: Image.asset(
                      'assets/images/${Global.clubKey}/team_logo.png',
                    ),
                  ),
                ),
                SizedBox(height: responsive.hp(5)),
                Column(
                  children: !_success
                      ? [
                          Text(
                            textAlign: TextAlign.center,
                            'Restablecer contraseña',
                            style: robotoTitleLargeStyle(context),
                          ),
                          Text(
                            textAlign: TextAlign.center,
                            'Ingresa el código de verificación que se envió a tu correo electrónico y establece una nueva contraseña.',
                            style: robotoBodyMediumStyle(
                              context,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          SizedBox(height: responsive.hp(20)),
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Requisito de contraseña: ',
                                  style: robotoStyle(500, 12),
                                ),
                                TextSpan(
                                  text:
                                      'mínimo 8 caracteres y debe contener una mezcla de mayúsculas, minúsculas, números y caracteres especiales',
                                  style: robotoStyle(300, 12),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: responsive.hp(20)),
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  keyboardType: TextInputType.visiblePassword,
                                  obscureText: !_isPasswordVisible,
                                  obscuringCharacter: '*',
                                  style: robotoBodyMediumStyle(context),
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
                                          _isPasswordVisible =
                                              !_isPasswordVisible;
                                        });
                                      },
                                    ),
                                    labelText:
                                        'Introduce una contraseña segura',
                                    hintText: '*********',
                                    hintStyle: robotoBodyMediumStyle(
                                      context,
                                      fontWeight: FontWeight.w200,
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
                                      return 'Por favor ingresa tu contraseña';
                                    }
                                    if (!Validator.validate(
                                      ValidatorType.passwordStrong,
                                      value,
                                    )) {
                                      return 'Contraseña no válida';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: responsive.hp(20)),
                                TextFormField(
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  keyboardType: TextInputType.visiblePassword,
                                  obscureText: !_isConfirmPasswordVisible,
                                  obscuringCharacter: '*',
                                  style: robotoBodyMediumStyle(context),
                                  controller: _confirmPasswordController,
                                  decoration: InputDecoration(
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isConfirmPasswordVisible
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                        color: hexOrRGBToColor("#7F8083"),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isConfirmPasswordVisible =
                                              !_isConfirmPasswordVisible;
                                        });
                                      },
                                    ),
                                    labelText:
                                        'Vuelve a escribir la contraseña',
                                    hintText: '*********',
                                    hintStyle: robotoBodyMediumStyle(
                                      context,
                                      fontWeight: FontWeight.w200,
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
                                      return 'Por favor confirma tu contraseña';
                                    }
                                    if (!Validator.validate(
                                      ValidatorType.passwordStrong,
                                      value,
                                    )) {
                                      return 'Contraseña no válida';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: responsive.hp(20)),
                                TextFormField(
                                  keyboardType: TextInputType.numberWithOptions(
                                    decimal: false,
                                  ),
                                  maxLength: 6,
                                  style: robotoBodyMediumStyle(context),
                                  controller: _codeController,
                                  decoration: InputDecoration(
                                    labelText: 'Código de verificación',
                                    hintText: '123456',
                                    hintStyle: robotoBodyMediumStyle(
                                      context,
                                      fontWeight: FontWeight.w300,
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
                                      return 'Por favor ingresa el código de verificación';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: responsive.hp(30)),

                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.lightModeBlue,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: responsive.wp(30),
                                      vertical: responsive.hp(10),
                                    ),
                                    disabledBackgroundColor:
                                        AppTheme.lightModeBlue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        responsive.wp(20),
                                      ),
                                    ),
                                  ),
                                  onPressed: !_isOperationInProgress
                                      ? () async {
                                          if (_formKey.currentState!
                                              .validate()) {
                                            if (_passwordController.text !=
                                                _confirmPasswordController
                                                    .text) {
                                              ScaffoldMessenger.of(
                                                navigatorKey.currentContext!,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Las contraseñas no coinciden',
                                                  ),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                              return;
                                            }
                                            setState(() {
                                              _isOperationInProgress = true;
                                            });
                                            final empresa = ref.read(
                                              companyIdProvider,
                                            );

                                            final confirmData = {
                                              "email": widget.email,
                                              "empresa": empresa,
                                              "password":
                                                  _passwordController.text,
                                              "code": _codeController.text,
                                            };

                                            if (kDebugMode) {
                                              print(
                                                "confirmData: $confirmData",
                                              );
                                            }

                                            try {
                                              final result =
                                                  await UsersApiService.confirmResetPassword(
                                                    confirmData,
                                                    "es",
                                                  );

                                              if (result['response'] ?? false) {
                                                setState(() {
                                                  _success = true;
                                                });
                                              } else {
                                                ScaffoldMessenger.of(
                                                  navigatorKey.currentContext!,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      result['message'],
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                              }
                                            } catch (e) {
                                              if (kDebugMode) {
                                                print(e);
                                              }
                                            } finally {
                                              setState(() {
                                                _isOperationInProgress = false;
                                              });
                                            }
                                          }
                                        }
                                      : null,
                                  child: !_isOperationInProgress
                                      ? Text(
                                          'Guardar nueva contraseña',
                                          style: robotoTitleSmallStyle(
                                            context,
                                            color: AppTheme.lightModeBackground,
                                            fontWeight: FontWeight.w600,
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
                                SizedBox(height: responsive.hp(30)),
                                InkWell(
                                  onTap: () => Navigator.pop(context),
                                  child: Text(
                                    'Volver al login',
                                    style: robotoLabelLargeStyle(
                                      context,
                                      fontWeight: FontWeight.w500,
                                      color: hexOrRGBToColor("#007AFF"),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ]
                      : [
                          Text(
                            textAlign: TextAlign.center,
                            '¡Contraseña restablecida!',
                            style: robotoTitleLargeStyle(context),
                          ),
                          Text(
                            textAlign: TextAlign.center,
                            'Excelentes noticias, tu contraseña ha sido restablecida. Ya puedes iniciar sesión con tu correo electrónico registrado.',
                            style: robotoBodyMediumStyle(
                              context,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          SizedBox(height: responsive.hp(30)),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.lightModeBlue,
                              padding: EdgeInsets.symmetric(
                                horizontal: responsive.wp(30),
                                vertical: responsive.hp(10),
                              ),
                              disabledBackgroundColor: AppTheme.lightModeBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  responsive.wp(20),
                                ),
                              ),
                            ),
                            onPressed: () async {
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                            child: Text(
                              'Ir al login',
                              style: robotoTitleSmallStyle(
                                context,
                                color: AppTheme.lightModeBackground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
