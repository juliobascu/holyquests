import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Tarjeta con marco sutil estilo pergamino/RPG.
class RpgCard extends StatelessWidget {
  const RpgCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(AppColors.surface).withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(AppColors.gold).withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(AppColors.purple).withValues(alpha: 0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
