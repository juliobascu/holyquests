import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/skin/skin_assets.dart';
import 'package:kingdom_quest/core/skin/skin_image.dart';
import 'package:kingdom_quest/core/skin/skin_scope.dart';

/// Fondo configurable por PNG (fallback: degradado mágico).
class FantasyBackground extends StatelessWidget {
  const FantasyBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        SkinImage(
          assetPath: skin.path(SkinAssetFiles.background),
          fit: BoxFit.cover,
          fallback: const _CodedFantasyBackground(),
        ),
        child,
      ],
    );
  }
}

class _CodedFantasyBackground extends StatelessWidget {
  const _CodedFantasyBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0A0812),
                Color(0xFF151025),
                Color(0xFF1A0F2E),
                Color(0xFF0D0A14),
              ],
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -60,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(AppColors.purple).withValues(alpha: 0.12),
            ),
          ),
        ),
        Positioned(
          bottom: 100,
          left: -40,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(AppColors.gold).withValues(alpha: 0.06),
            ),
          ),
        ),
      ],
    );
  }
}
