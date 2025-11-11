import 'package:fan_app_base/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/models/user.dart';

class MySubscriptionsScreen extends ConsumerWidget {
  const MySubscriptionsScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.lightModeBackground,
      appBar: AppBar(
        title: const Text('Mis Abonados'),
        centerTitle: false,
        backgroundColor: AppTheme.lightModeBackground,
      ),
      body: Column(
        children: user.abonados!.map((abonado) {
          return ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: Text(
              "${abonado.fullName} (${abonado.type} - ${abonado.abono.nombre})",
            ),
            subtitle: Text(abonado.documentId),
          );
        }).toList(),
      ),
    );
  }
}
