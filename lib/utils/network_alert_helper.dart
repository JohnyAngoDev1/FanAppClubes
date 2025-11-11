import 'package:fan_app_base/services/network_service.dart';
import 'package:fan_app_base/theme/app_theme.dart';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:flutter/material.dart';

/// Widget helper para mostrar alertas relacionadas con conectividad de red
class NetworkAlertHelper {
  /// Muestra un diálogo informando sobre problemas de conectividad
  static Future<void> showNetworkErrorDialog(
    BuildContext context, {
    String? customMessage,
    VoidCallback? onRetry,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.orange),
              SizedBox(width: 8),
              Text('Problema de conectividad', style: robotoStyle(600, 16)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                customMessage ??
                    'No se pudo conectar al servidor. Por favor verifica tu conexión a internet y vuelve a intentar.',
                style: robotoStyle(400, 14),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.lightModeLightBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sugerencias:', style: robotoStyle(600, 12)),
                    SizedBox(height: 4),
                    Text(
                      '• Verifica tu conexión WiFi o datos móviles\n'
                      '• Intenta cambiar de red\n'
                      '• Reinicia la aplicación si persiste',
                      style: robotoStyle(400, 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancelar',
                style: robotoStyle(500, 14, color: Colors.grey),
              ),
            ),
            if (onRetry != null)
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onRetry();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lightModeBlue,
                ),
                child: Text(
                  'Reintentar',
                  style: robotoStyle(500, 14, color: Colors.white),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Muestra un SnackBar con información de conectividad
  static void showNetworkSnackBar(
    BuildContext context, {
    required String message,
    bool isError = true,
    VoidCallback? onRetry,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.wifi_off : Icons.wifi,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: robotoStyle(400, 14, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        duration: Duration(seconds: 4),
        action: onRetry != null
            ? SnackBarAction(
                label: 'Reintentar',
                textColor: Colors.white,
                onPressed: onRetry,
              )
            : null,
      ),
    );
  }

  /// Verifica la conectividad y muestra alerta si hay problemas
  static Future<bool> checkConnectivityAndShowAlert(
    BuildContext context, {
    String? customMessage,
    bool showDialog = true,
  }) async {
    final networkStatus = await NetworkService.getNetworkStatus();

    if (!networkStatus.isHealthy && context.mounted) {
      final message =
          customMessage ??
          networkStatus.error ??
          'No hay conexión a internet disponible';

      if (showDialog) {
        await showNetworkErrorDialog(context, customMessage: message);
      } else {
        showNetworkSnackBar(context, message: message);
      }

      return false;
    }

    return networkStatus.isHealthy;
  }

  /// Widget que muestra el estado actual de la red
  static Widget buildNetworkStatusWidget() {
    return FutureBuilder<NetworkStatus>(
      future: NetworkService.getNetworkStatus(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        }

        final status = snapshot.data!;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              status.isHealthy ? Icons.wifi : Icons.wifi_off,
              color: status.isHealthy ? Colors.green : Colors.red,
              size: 16,
            ),
            SizedBox(width: 4),
            Text(
              status.connectionType.toUpperCase(),
              style: robotoStyle(
                400,
                10,
                color: status.isHealthy ? Colors.green : Colors.red,
              ),
            ),
          ],
        );
      },
    );
  }

  /// Ejecuta una operación con manejo automático de errores de red
  static Future<T?> executeWithNetworkHandling<T>(
    BuildContext context,
    Future<T> Function() operation, {
    String? errorMessage,
    bool showRetryDialog = true,
    int maxRetries = 3,
  }) async {
    try {
      // Verificar conectividad primero
      if (!await checkConnectivityAndShowAlert(context, showDialog: false)) {
        return null;
      }

      // Ejecutar operación con reintentos
      return await NetworkService.executeWithRetry<T>(
        operation,
        maxRetries: maxRetries,
      );
    } on NetworkException catch (e) {
      if (!context.mounted) return null;

      final message = errorMessage ?? e.message;

      if (showRetryDialog) {
        await showNetworkErrorDialog(
          context,
          customMessage: message,
          onRetry: () async {
            if (context.mounted) {
              await executeWithNetworkHandling(
                context,
                operation,
                errorMessage: errorMessage,
                showRetryDialog: false, // Evitar bucle infinito
                maxRetries: 1,
              );
            }
          },
        );
      } else {
        if (context.mounted) {
          showNetworkSnackBar(context, message: message);
        }
      }

      return null;
    } catch (e) {
      if (!context.mounted) return null;

      final message = errorMessage ?? 'Error inesperado: $e';
      showNetworkSnackBar(context, message: message);
      return null;
    }
  }
}
