import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/skin/skin_assets.dart';
import 'package:kingdom_quest/core/skin/skin_image.dart';
import 'package:kingdom_quest/core/skin/skin_scope.dart';

/// Fondo del salón real (padre) — PNG `background_parent.png`.
class ParentRealmBackground extends StatelessWidget {
  const ParentRealmBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        SkinImage(
          assetPath: skin.path(SkinAssetFiles.backgroundParent),
          fit: BoxFit.cover,
          fallback: const _CodedParentBackground(),
        ),
        child,
      ],
    );
  }
}

class _CodedParentBackground extends StatelessWidget {
  const _CodedParentBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF121828),
            Color(0xFF1A2238),
            Color(0xFF0E1420),
          ],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.2,
            colors: [
              Color(0x22D4AF37),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

/// Panel pergamino del trono (`parent_panel.png`).
class ParentRealmPanel extends StatelessWidget {
  const ParentRealmPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.of(context);
    return SkinPanel(
      assetPath: skin.path(SkinAssetFiles.parentPanel),
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
      borderRadius: BorderRadius.circular(12),
      fallback: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(AppColors.surface).withValues(alpha: 0.92),
              const Color(0xFF1E2438).withValues(alpha: 0.92),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(AppColors.goldDark), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const SizedBox(width: double.infinity),
      ),
      child: child,
    );
  }
}
