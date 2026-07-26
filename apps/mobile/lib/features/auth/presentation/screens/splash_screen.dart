// QYENOS — Auth Presentation Screens: SplashScreen
// Loop 035: Session persistence splash/loading screen preventing login flash.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/design_tokens.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: QyColors.primary900,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '🌾 QYENOS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
            SizedBox(height: QySpacing.sm),
            Text(
              'Agricultural Intelligence Platform',
              style: TextStyle(
                color: QyColors.primary200,
                fontSize: 16,
              ),
            ),
            SizedBox(height: QySpacing.xxl),
            CircularProgressIndicator(
              color: QyColors.primary400,
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}
