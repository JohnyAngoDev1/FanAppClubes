import 'package:fan_app_base/extensions/responsive_extensions.dart';
import 'package:fan_app_base/helpers/navigator_key.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const name = '/splash';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showImage = false;

  @override
  void initState() {
    super.initState();
    _startAnimation();
    var d = const Duration(seconds: 3);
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
    final size = MediaQuery.sizeOf(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
      },
      child: Scaffold(
        body: Container(
          width: size.width,
          height: size.height,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/splash_background.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: AnimatedOpacity(
              duration: Duration(milliseconds: 1700),
              opacity: _showImage ? 1.0 : 0.0,
              child: Image.asset(
                'assets/images/team_logo.png',
                width: context.wp(253),
                height: context.hp(253),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
