import 'dart:async';
import 'package:fan_app_base/firebase_options.dart';
import 'package:fan_app_base/firebase_options_loader.dart';
import 'package:fan_app_base/global.dart';
import 'package:fan_app_base/my_app.dart';
import 'package:fan_app_base/services/shared_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playx_version_update/playx_version_update.dart';

const forceCrashlyticsInDebug = false;

class AppInitializer {
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(options: firebaseOptionsFor('cuencajrs'));
    FlutterError.onError = (FlutterErrorDetails details) {
      // Log específico para errores de imágenes de red
      if (details.exception.toString().contains('No host specified in URI') ||
          details.exception.toString().contains('file:///') ||
          details.exception.toString().contains('NetworkImage')) {
        debugPrint('🖼️ Network Image Error detected:');
        debugPrint('   Exception: ${details.exception}');
        debugPrint('   Stack: ${details.stack}');

        // Reportar como no fatal para monitoreo
        FirebaseCrashlytics.instance.recordError(
          details.exception,
          details.stack,
          fatal: false,
          information: ['NetworkImage error with invalid URI scheme'],
        );
      }
      // Log específico para errores de DNS lookup
      else if (details.exception.toString().contains('Failed host lookup') ||
          details.exception.toString().contains('SocketException') ||
          details.exception.toString().contains('amazonaws.com')) {
        debugPrint('🌐 DNS/Network Error detected:');
        debugPrint('   Exception: ${details.exception}');
        debugPrint('   Stack: ${details.stack}');

        // Reportar como no fatal para monitoreo
        FirebaseCrashlytics.instance.recordError(
          details.exception,
          details.stack,
          fatal: false,
          information: ['DNS lookup or network connectivity error'],
        );
      } else {
        // Otros errores como antes
        FirebaseCrashlytics.instance.recordFlutterFatalError(details);
      }
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      // Log específico para errores de URL
      if (error.toString().contains('No host specified in URI') ||
          error.toString().contains('file:///')) {
        debugPrint('🌐 URL Error detected:');
        debugPrint('   Error: $error');
        debugPrint('   Stack: $stack');

        // Reportar como no fatal
        FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          fatal: false,
          information: ['URL parsing error with invalid scheme'],
        );
      }
      // Log específico para errores de DNS/AWS
      else if (error.toString().contains('Failed host lookup') ||
          error.toString().contains('SocketException') ||
          error.toString().contains('amazonaws.com') ||
          error.toString().contains('ClientException')) {
        debugPrint('🌐 Network/DNS Error detected:');
        debugPrint('   Error: $error');
        debugPrint('   Stack: $stack');

        // Reportar como no fatal
        FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          fatal: false,
          information: ['Network connectivity or DNS resolution error'],
        );
      } else {
        // Otros errores como antes
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      }
      return true;
    };
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      kDebugMode ? forceCrashlyticsInDebug : true,
    );
  }
}

// Top-level function for background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Optionally show a local notification
  showLocalNotificationCuenca(message);
}

// Local notification display function
void showLocalNotificationCuenca(RemoteMessage message) async {
  RemoteNotification? notification = message.notification;

  if (notification != null) {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'default_channel',
          'Default',
          channelDescription: 'Default channel for notifications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );

    const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      platformDetails,
      payload: message.data['payload'] ?? '',
    );
  }
}

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> checkForUpdates(String packageName) async {
  debugPrint('Checking for updates with playx_version_update...');

  try {
    final result = await PlayxVersionUpdate.checkVersion(
      options: PlayxUpdateOptions(
        forceUpdate: true,
        androidPackageName: packageName,
        iosBundleId: packageName,
        country: 'EC',
      ),
    );

    result.when(
      success: (versionInfo) {
        debugPrint('✅ Version check successful');
        debugPrint('🆕 Nueva versión: ${versionInfo.newVersion}');
        debugPrint('✨ Puede actualizar: ${versionInfo.canUpdate}');
        debugPrint('🔒 Forzar actualización: ${versionInfo.forceUpdate}');
        debugPrint('🔗 URL de tienda: ${versionInfo.storeUrl}');
        if (versionInfo.releaseNotes?.isNotEmpty == true) {
          debugPrint('📝 Notas de versión: ${versionInfo.releaseNotes}');
        }

        if (versionInfo.canUpdate) {
          // Guardar información para mostrar el diálogo de actualización
          SharedService.storeUrl = versionInfo.storeUrl;
          SharedService.storeVersion = versionInfo.newVersion;
          SharedService.storeReleaseNotes = versionInfo.releaseNotes ?? '';

          debugPrint(
            '📱 Update available to version: ${versionInfo.newVersion}',
          );

          needsUpdate = true;
        } else {
          debugPrint('✅ App está actualizada');
        }
      },
      error: (error) {
        debugPrint('❌ Version check failed: ${error.message}');
      },
    );
  } catch (e) {
    debugPrint('❌ Exception during version check: $e');
  }
}

Future<void> _setupFcmTopic(String topic) async {
  try {
    final messaging = FirebaseMessaging.instance;
    await messaging.setAutoInitEnabled(true);
    // Si quieres pedir permiso en iOS explícitamente, hazlo aquí:
    // await messaging.requestPermission();
    await messaging.subscribeToTopic(topic);
    debugPrint('📮 Subscribed to topic: $topic');
  } catch (e) {
    debugPrint('❌ Error subscribing to topic $topic: $e');
  }
}

Future<void> main() async {
  runZonedGuarded(
    () async {
      await AppInitializer.initialize();
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // Local notifications setup
      const AndroidInitializationSettings androidInit =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // No solicitar permisos de notificaciones en iOS al iniciar
      const DarwinInitializationSettings iOSInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const InitializationSettings initSettings = InitializationSettings(
        android: androidInit,
        iOS: iOSInit,
      );

      await flutterLocalNotificationsPlugin.initialize(
        initSettings,
        // For handling notification taps
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // handle notification tap here if needed
        },
      );

      // Lock the orientation
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      Global.clubRuc = '0195133506001';
      Global.clubKey = 'cuencajrs';
      Global.packageName = 'com.magdata.fanApp.cuencajrs';

      await _setupFcmTopic(Global.clubKey);

      await checkForUpdates(Global.packageName);

      runApp(ProviderScope(child: MyApp(), retry: (retryCount, error) => null));
    },
    (error, stackTrace) {
      FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
    },
  );
}
