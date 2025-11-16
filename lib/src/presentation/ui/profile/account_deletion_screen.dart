import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/src/data/api/users/users_api_service.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/providers/tickets/tickets_provider.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/global_navigator.dart';
import 'package:fan_app_base/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ProcessType { accountSuspension, accountDeletion }

class AccountDeletionScreen extends ConsumerStatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  AccountDeletionScreenState createState() => AccountDeletionScreenState();
}

class AccountDeletionScreenState extends ConsumerState<AccountDeletionScreen> {
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) async {
        if (didPop) return;
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightModeBackground,
        appBar: AppBar(
          centerTitle: false,
          backgroundColor: AppTheme.lightModeBackground,
          title: FittedBox(child: Text('Eliminar o Suspender Cuenta')),
        ),
        resizeToAvoidBottomInset: false,
        body: SizedBox(
          height: size.height,
          width: size.width,
          child: Padding(
            padding: GlobalWidgets.pagePadding(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: size.height * 0.05,
                  decoration: BoxDecoration(
                    color: Colors.red.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_outlined,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Por favor, lea atentamente antes de continuar",
                        style: robotoStyle(500, 14, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: size.height * 0.02),
                Padding(
                  padding: EdgeInsets.only(
                    left: size.width * 0.03,
                    right: size.width * 0.03,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Al eliminar tu cuenta, perderás:",
                        style: robotoStyle(900, 20),
                      ),
                      SizedBox(height: size.height * 0.01),
                      SizedBox(
                        height: size.height * 0.05,
                        child: Row(
                          children: [
                            Icon(
                              Icons.person_remove_alt_1_outlined,
                              color: Colors.red.shade300,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Los datos de tu perfil y preferencias de tu cuenta.",
                                textAlign: TextAlign.justify,
                                style: robotoStyle(400, 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.01),
                      const Divider(color: Colors.grey, height: 1),
                      SizedBox(height: size.height * 0.01),
                      SizedBox(
                        height: size.height * 0.05,
                        child: Row(
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              color: Colors.red.shade300,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Toda la información de tus compras y abonados.",
                                textAlign: TextAlign.justify,
                                style: robotoStyle(400, 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.01),
                      const Divider(color: Colors.grey, height: 1),
                      SizedBox(height: size.height * 0.01),
                      SizedBox(
                        height: size.height * 0.05,
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_note_outlined,
                              color: Colors.red.shade300,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "El registro de tus boletos y eventos programados.",
                                textAlign: TextAlign.justify,
                                style: robotoStyle(400, 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.01),
                      const Divider(color: Colors.grey, height: 1),
                      SizedBox(height: size.height * 0.01),
                      SizedBox(
                        height: size.height * 0.05,
                        child: Row(
                          children: [
                            Icon(
                              Icons.payment_outlined,
                              color: Colors.red.shade300,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Toda la información de tus pagos y transacciones.",
                                textAlign: TextAlign.justify,
                                style: robotoStyle(400, 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.03),
                      Text(
                        "Al suspender tu cuenta:",
                        style: robotoStyle(900, 20),
                      ),
                      SizedBox(height: size.height * 0.01),
                      SizedBox(
                        height: size.height * 0.05,
                        child: Row(
                          children: [
                            Icon(
                              Icons.cloud_done_outlined,
                              color: Colors.amber.shade800,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Toda tu información permanecerá intacta y respaldada en nuestras base de datos.",
                                textAlign: TextAlign.justify,
                                style: robotoStyle(400, 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.01),
                      const Divider(color: Colors.grey, height: 1),
                      SizedBox(height: size.height * 0.01),
                      SizedBox(
                        height: size.height * 0.05,
                        child: Row(
                          children: [
                            Icon(Icons.restore, color: Colors.amber.shade800),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "No podrás acceder a tu cuenta hasta que solicites la reactivación de la misma.",
                                textAlign: TextAlign.justify,
                                style: robotoStyle(400, 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.01),
                      const Divider(color: Colors.grey, height: 1),
                      SizedBox(height: size.height * 0.01),
                      SizedBox(
                        height: size.height * 0.05,
                        child: Row(
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              color: Colors.amber.shade800,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Si la cuenta no es reactivada en un plazo máximo de 30 días, será eliminada de forma permanente.",
                                textAlign: TextAlign.justify,
                                style: robotoStyle(400, 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: size.height * 0.05),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade300,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),

                              onPressed: () async {
                                await _showAccountDeletionDialog(
                                  ProcessType.accountDeletion,
                                );
                              },
                              child: Text(
                                "Eliminar Cuenta",
                                style: robotoLabelLargeStyle(
                                  context,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber.shade800,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),

                              onPressed: () async {
                                await _showAccountDeletionDialog(
                                  ProcessType.accountDeletion,
                                );
                              },
                              child: Text(
                                "Suspender Cuenta",
                                style: robotoLabelLargeStyle(
                                  context,
                                  // color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAccountDeletionDialog(ProcessType processType) async {
    await showDialog(
      context: navigatorKey.currentContext!,
      builder: (context) => PlatformAlertDialog(
        title: Text(
          processType == ProcessType.accountDeletion
              ? "Eliminar Cuenta"
              : "Suspender Cuenta",
          style: robotoStyle(700, 18),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                "Por favor, ingrese su contraseña para validar la ${processType == ProcessType.accountDeletion ? "eliminación" : "suspensión"} de su cuenta.",
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 10),
              TextFormField(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                keyboardType: TextInputType.visiblePassword,
                style: robotoStyle(400, 14),
                controller: passwordController,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  labelStyle: robotoStyle(400, 14, color: Colors.grey.shade700),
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
            ],
          ),
        ),
        actions: [
          PlatformDialogAction(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text("Cancelar", style: robotoStyle(600, 12)),
          ),
          PlatformDialogAction(
            onPressed: () => _deleteAccount(processType),
            child: Text(
              processType == ProcessType.accountDeletion
                  ? "Eliminar"
                  : "Suspender",
              style: robotoStyle(600, 12, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount(ProcessType processType) async {
    final navigatorState = Navigator.of(context);
    final password = passwordController.text;

    if (password.isEmpty) {
      GlobalNavigator.showBasicAlert(
        "Suspender Cuenta",
        "Por favor, ingrese su contraseña para continuar.",
        "Aceptar",
      );
      return;
    }

    final result = await UsersApiService.login({
      "email": SharedService.email.trim(),
      "password": password,
    }, "es");

    if (result["response"] ?? false) {
      final result2 = processType == ProcessType.accountDeletion
          ? await UsersApiService.deleteUserComplete()
          : await UsersApiService.deleteUser();

      if (result2["response"] ?? false) {
        await GlobalNavigator.showBasicAlert(
          "Cuenta ${processType == ProcessType.accountDeletion ? "Eliminada" : "Suspendida"}",
          "Su cuenta ha sido ${processType == ProcessType.accountDeletion ? "eliminada" : "suspendida"} exitosamente.",
          "Aceptar",
        );
        await SharedService.logOut();
        ref.invalidate(userUuidProvider);
        ref.invalidate(userProfileProvider);
        ref.invalidate(ticketFilterProvider);

        // Cerrar el dialog de confirmación de password
        navigatorState.pop();
        // Cerrar AccountDeletionScreen
        navigatorState.pop();
        // Cerrar UserDataScreen (si venimos desde ahí)
        navigatorState.pop();

        // El HomeScreen se reconstruirá automáticamente y mostrará LoginView
        // porque userUuidProvider fue invalidado
      } else {
        await GlobalNavigator.showBasicAlert(
          "Error",
          "Ha ocurrido un error al intentar ${processType == ProcessType.accountDeletion ? "eliminar" : "suspender"} su cuenta.",
          "Aceptar",
        );
        navigatorState.pop();
      }
    } else {
      await GlobalNavigator.showBasicAlert(
        "Error",
        "Por favor, ingrese su contraseña correctamente.",
        "Aceptar",
      );
      navigatorState.pop();
    }
  }
}
