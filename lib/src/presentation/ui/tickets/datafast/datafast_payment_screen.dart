import 'dart:convert';
import 'package:fan_app_base/theme/fonts.dart';
import 'package:fan_app_base/utils/money_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:webview_flutter_plus/webview_flutter_plus.dart';
import 'package:http/http.dart' as http;

class DatafastPaymentScreen extends StatefulWidget {
  const DatafastPaymentScreen({
    super.key,
    required this.total,
    required this.serviceId,
    required this.token,
    required this.serviceLabel,
  });

  final num total;
  final String serviceLabel;
  final String serviceId;
  final String token;

  @override
  State<DatafastPaymentScreen> createState() => _DatafastPaymentScreenState();
}

class _DatafastPaymentScreenState extends State<DatafastPaymentScreen> {
  late final WebViewControllerPlus _controller;

  @override
  void initState() {
    super.initState();
    final uri = Uri.https('fanapp.magdata.com.ec', '/datafast', {
      widget.serviceLabel: widget.serviceId,
      'token': widget.token,
    });
    if (kDebugMode) print('🔗 Loading Datafast URL: $uri');

    _controller = WebViewControllerPlus()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final navigatorState = Navigator.of(context);
            final url = request.url;
            const resultPrefix =
                'https://api-fanapp.magdata.com.ec/pasarela/result/';

            if (url.startsWith(resultPrefix)) {
              // prevent the WebView from actually navigating
              final NavigationDecision decision = NavigationDecision.prevent;

              // now fetch the JSON from that URL
              http
                  .get(Uri.parse(url))
                  .then((response) {
                    if (response.statusCode == 200) {
                      try {
                        final Map<String, dynamic> data = jsonDecode(
                          response.body,
                        );
                        if (kDebugMode) {
                          print('🔗 Fetched JSON result: $data');
                        }
                        // pop and return the real JSON map
                        navigatorState.pop(data);
                      } catch (e) {
                        if (kDebugMode) print('⚠️ JSON parse error: $e');
                        navigatorState.pop({'error': 'invalid_json'});
                      }
                    } else {
                      if (kDebugMode) {
                        print('❌ HTTP ${response.statusCode}');
                      }
                      navigatorState.pop({
                        'error': 'http_${response.statusCode}',
                      });
                    }
                  })
                  .catchError((e) {
                    if (kDebugMode) print('⚠️ Fetch failed: $e');
                    navigatorState.pop({'error': e.toString()});
                  });

              return decision;
            }

            return NavigationDecision.navigate;
          },
          onPageFinished: (u) {
            if (kDebugMode) print('Page loaded: $u');
          },
          onWebResourceError: (err) {
            if (kDebugMode) print('WebView error: ${err.description}');
          },
        ),
      )
      ..loadRequest(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        leading: IconButton(
          icon: Icon(context.platformIcons.back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: FittedBox(
          child: Text('Total a pagar', style: robotoTitleLargeStyle(context)),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Text(
              MoneyUtils.formatCurrency(widget.total),
              style: robotoTitleLargeStyle(
                context,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: WebViewWidget(controller: _controller),
      ),
    );
  }
}
