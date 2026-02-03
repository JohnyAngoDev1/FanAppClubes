import 'dart:async';
import 'package:fan_app_base/config/router/app_router.dart';
import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/main_cfcuencajrs.dart';
import 'package:fan_app_base/main_sdquito.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:fan_app_base/services/notification_service.dart';
import 'package:fan_app_base/src/presentation/providers/theme/theme_providers.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_intro/flutter_intro.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

bool needsUpdate = false;

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initFCM();
    try {
      final userId = SharedService.uuid;
      NotificationService.instance.ensureRegisteredForSignedInUser(
        userId: userId,
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Verificar si hay actualización flexible pendiente de instalar al resumir la app
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Al volver a primer plano, si hay sesión, asegurar token actualizado sin prompt
    if (state == AppLifecycleState.resumed) {
      try {
        final userId = SharedService.uuid;
        NotificationService.instance.ensureRegisteredForSignedInUser(
          userId: userId,
        );
      } catch (_) {}
    }
  }

  Future<void> _initFCM() async {
    // iOS foreground notification permission
    // await messaging.requestPermission();

    // Listen to foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Received a foreground message: ${message.messageId}');
      }
      switch (Global.clubKey) {
        case 'cfcuencajrs':
          showLocalNotificationCuenca(message);
        case 'sdquito':
          showLocalNotificationQuito(message);
        default:
          showLocalNotificationCuenca(message);
      }
    });

    // Notification tapped when app in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('User tapped a notification: ${message.messageId}');
      }
      // Handle navigation or logic here
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch dynamic theme
    final light = ref.watch(lightThemeProvider);
    final dark = ref.watch(darkThemeProvider);
    final mode = ref.watch(themeModeControllerProvider);

    // Keep system nav/status bars readable
    final scheme = Theme.of(context).colorScheme; // uses inherited if any
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: mode == ThemeMode.dark
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarColor: scheme.surface,
        systemNavigationBarIconBrightness: mode == ThemeMode.dark
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    // Si el tema está listo, mostrar la app normal
    return MaterialApp.router(
      routerConfig: !needsUpdate ? appRouter : updateRouter,
      debugShowCheckedModeBanner: false,
      title: Global.clubKey,
      theme: light,
      darkTheme: dark,
      themeMode: mode,
      builder: FlutterSmartDialog.init(
        builder: (context, child) {
          final query = MediaQuery.of(context);
          return MediaQuery(
            data: query.copyWith(
              textScaler: query.textScaler.clamp(
                minScaleFactor: 0.9,
                maxScaleFactor: 1.1,
              ),
            ),
            child: Intro(child: child!),
          );
        },
      ),
    );
  }
}

class _ThemeError extends ConsumerStatefulWidget {
  const _ThemeError({required this.error, required this.stack});
  final Object error;
  final StackTrace stack;

  @override
  ConsumerState<_ThemeError> createState() => _ThemeErrorState();
}

class _ThemeErrorState extends ConsumerState<_ThemeError> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: cs.error),
            const SizedBox(height: 12),
            Text(
              'Ha ocurrido un error cargando los componentes de arranque de la aplicación.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('${widget.error}', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.invalidate(themeControllerProvider),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
