import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Fondo con degradado RPG para pantallas principales.
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(AppColors.backgroundDark),
            Color(AppColors.backgroundMid),
            Color(0xFF12111C),
          ],
        ),
      ),
      child: child,
    );
  }
}
