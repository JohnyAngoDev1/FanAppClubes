import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:fan_app_base/src/presentation/providers/splash/splash_image_provider.dart';
import 'package:fan_app_base/src/presentation/widgets/global_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const name = '/splash';

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _showImage = false;

  @override
  void initState() {
    super.initState();
    _startAnimation();
    var d = const Duration(seconds: 4);
    Future.delayed(d, () async {
      final prefs = await SharedPreferences.getInstance();
      prefs.setBool('hasSplashed', true);
      // prefs.setBool('isLoggedIn', true);

      // GoRouter.of(
      //   navigatorKey.currentContext!,
      // ).pushReplacementNamed('/onboarding');

      GoRouter.of(navigatorKey.currentContext!).pushReplacementNamed('/');
    });
  }

  void _startAnimation() async {
    await Future.delayed(
      Duration(milliseconds: 600),
    ); // Small delay before showing image
    setState(() => _showImage = true); // Show the logo
  }

  @override
  Widget build(BuildContext context) {
    final url = ref.watch(splashImageUrlProvider);
    final cs = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
      },
      child: Scaffold(
        body: Stack(
          children: [
            // 2) Full-bleed remote image (cover keeps aspect, no letterboxing)
            if (url != null && url.isNotEmpty)
              Positioned.fill(
                child: AnimatedOpacity(
                  opacity: _showImage ? 1 : 0,
                  duration: const Duration(milliseconds: 350),
                  child: Image.network(
                    url,
                    fit: BoxFit
                        .cover, // <— cover the entire screen without white bands
                    // Optional: show a quick spinner until first bytes arrive
                    loadingBuilder: (ctx, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        alignment: Alignment.center,
                        color: cs.surface, // avoid flicker
                        child: GlobalWidgets.circularProgressIndicator(
                          color: cs.primary,
                        ),
                      );
                    },
                    errorBuilder: (ctx, err, stack) => Container(
                      alignment: Alignment.center,
                      color: cs.surface,
                      child: GlobalWidgets.circularProgressIndicator(
                        color: cs.primary,
                      ),
                    ),
                  ),
                ),
              )
            else
              // 3) Fallback: full-bleed spinner (no white bars)
              Positioned.fill(
                child: Center(child: GlobalWidgets.circularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
