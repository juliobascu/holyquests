import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/sound/kingdom_sound_player.dart';
import 'package:kingdom_quest/core/sound/sound_assets.dart';

export 'package:kingdom_quest/core/sound/sound_assets.dart' show KingdomCelebrationKind;

/// Confetti + modal + sonido del pack activo.
abstract final class KingdomCelebration {
  static Future<void> show(
    BuildContext context, {
    required String title,
    String? subtitle,
    KingdomCelebrationKind kind = KingdomCelebrationKind.questApproved,
  }) async {
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;

    final container = ProviderScope.containerOf(context);
    unawaited(
      container.read(kingdomSoundPlayerProvider).playForCelebration(kind),
    );

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: title,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, __, ___) => _CelebrationDialog(
        title: title,
        subtitle: subtitle,
        kind: kind,
      ),
      transitionBuilder: (ctx, anim, __, child) {
        final scale = CurvedAnimation(parent: anim, curve: Curves.elasticOut);
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: scale, child: child),
        );
      },
    );
  }
}

class _CelebrationDialog extends StatefulWidget {
  const _CelebrationDialog({
    required this.title,
    required this.kind,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final KingdomCelebrationKind kind;

  @override
  State<_CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<_CelebrationDialog> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _confetti.play();
    unawaited(Future<void>.delayed(const Duration(milliseconds: 2200), _close));
  }

  void _close() {
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  String get _emoji => switch (widget.kind) {
        KingdomCelebrationKind.questApproved => '🏆',
        KingdomCelebrationKind.questAccepted => '🛡️',
        KingdomCelebrationKind.redemptionRequested => '🪙',
        KingdomCelebrationKind.redemptionFulfilled => '🎁',
        KingdomCelebrationKind.achievementUnlock => '🏅',
        KingdomCelebrationKind.levelUp => '⭐',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _close,
              behavior: HitTestBehavior.opaque,
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.08,
            numberOfParticles: 22,
            maxBlastForce: 28,
            minBlastForce: 12,
            gravity: 0.18,
            colors: const [
              Color(AppColors.gold),
              Color(AppColors.goldLight),
              Color(AppColors.purple),
              Color(AppColors.success),
              Color(AppColors.coin),
              Colors.white,
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2A1D14), Color(0xFF1E1630)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(AppColors.gold), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(AppColors.gold).withValues(alpha: 0.35),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_emoji, style: const TextStyle(fontSize: 52)),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: const Color(AppColors.goldLight),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (widget.subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.subtitle!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: const Color(AppColors.textSecondary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Alias legacy — usar [KingdomCelebration].
typedef QuestCelebration = KingdomCelebration;
typedef QuestCelebrationKind = KingdomCelebrationKind;
