import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/src/presentation/providers/profile/profile_provider.dart';
import 'package:fan_app_base/src/presentation/providers/tickets/tickets_provider.dart';
import 'package:fan_app_base/src/presentation/ui/profile/subscriptions/my_subscriptions_screen.dart';
import 'package:fan_app_base/src/presentation/ui/profile/user_data_screen.dart';
import 'package:fan_app_base/src/presentation/ui/invoice/screens/invoice_data_screen.dart';
import 'package:fan_app_base/src/presentation/ui/purchases/purchases_screen.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/user.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        title: const Text('Configuración'),
        centerTitle: false,
        backgroundColor: AppTheme.lightModeBackground,
      ),
      body: Column(
        children: [
          //cuenta, Datos de facturacion y cerrar sesion
          _buildProfileTile(
            'Cuenta',
            'Edita la información de tu cuenta',
            const Icon(Icons.account_circle_outlined),
            const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const UserDataScreen()),
              );
            },
          ),
          if (user.abonados?.isNotEmpty ?? false)
            _buildProfileTile(
              'Mis abonados',
              'Revisa la información de tus abonados',
              const Icon(Icons.supervised_user_circle),
              const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MySubscriptionsScreen(user: user),
                  ),
                );
              },
            ),
          _buildProfileTile(
            'Datos de facturación',
            'Edita tus datos de facturación',
            const Icon(Icons.payment),
            const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const InvoiceDataScreen(),
                ),
              );
            },
          ),
          _buildProfileTile(
            'Compras realizadas',
            'Revisa los comprobantes de las compras',
            const Icon(Icons.shopping_bag_outlined),
            const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PurchasesScreen(),
                ),
              );
            },
          ),
          _buildProfileTile(
            'Cerrar sesión',
            null,
            color: AppTheme.lightModeErrorRed,
            Icon(Icons.logout, color: AppTheme.lightModeErrorRed),
            null,
            onTap: () async {
              final navigatorState = Navigator.of(context);
              final shouldExit = await GlobalWidgets.showConfirmationModal(
                context,
                title: "¿Cerrar sesión?",
                content:
                    "¿Estás seguro que deseas cerrar sesión en\nla aplicación? Si sales no podrás ver las\nentradas para futuros eventos.",
                confirmText: "Cerrar sesión",
                cancelText: "Cancelar",
                icon: Icon(Icons.logout, color: AppTheme.lightModeErrorRed),
                height: MediaQuery.sizeOf(context).height * 0.35,
              );
              if (shouldExit) {
                await SharedService.logOut();
                ref.invalidate(userUuidProvider);
                ref.invalidate(userProfileProvider);
                ref.invalidate(ticketFilterProvider);
                navigatorState.pop();
              }
            },
          ),
        ],
      ),
    );
  }

  ListTile _buildProfileTile(
    String title,
    String? subtitle,
    Widget leading,
    Widget? trailing, {
    Function()? onTap,
    Color color = Colors.black,
  }) {
    return ListTile(
      title: Text(title, style: robotoStyle(500, 15, color: color)),
      leading: leading,
      subtitle: subtitle != null
          ? Text(subtitle, style: robotoStyle(300, 12.5))
          : null,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
