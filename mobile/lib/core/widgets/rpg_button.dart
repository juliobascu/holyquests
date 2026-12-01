import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../skin/skin_assets.dart';
import '../skin/skin_image.dart';
import '../skin/skin_scope.dart';
import '../sound/kingdom_sound_player.dart';
import '../sound/sound_assets.dart';

/// Botón principal estilo RPG con feedback táctil (escala + vibración).
class RpgButton extends StatefulWidget {
  const RpgButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isSecondary = false,
    this.expanded = true,
  });

  final String label;
  final FutureOr<void> Function()? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isSecondary;
  final bool expanded;

  @override
  State<RpgButton> createState() => _RpgButtonState();
}

class _RpgButtonState extends State<RpgButton> {
  bool _pressed = false;
  bool _busy = false;

  bool get _enabled =>
      widget.onPressed != null && !widget.isLoading && !_busy;

  Future<void> _handleTap(BuildContext context) async {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
    unawaited(
      ProviderScope.containerOf(context)
          .read(kingdomSoundPlayerProvider)
          .playEvent(SoundEvent.buttonTap),
    );
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final skin = SkinScope.maybeOf(context);
    final assetFile = widget.isSecondary
        ? SkinAssetFiles.buttonSecondary
        : SkinAssetFiles.buttonPrimary;
    final assetPath = skin?.path(assetFile);

    final fgColor = widget.isSecondary
        ? const Color(AppColors.gold)
        : const Color(AppColors.backgroundDark);

    final loading = widget.isLoading || _busy;

    final content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: fgColor,
            ),
          )
        else ...[
          if (widget.icon != null) ...[
            Icon(widget.icon, color: fgColor, size: 22),
            const SizedBox(width: 10),
          ],
          Text(
            widget.label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ],
    );

    Widget button;
    if (assetPath != null) {
      button = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _enabled ? () => _handleTap(context) : null,
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedScale(
            scale: _pressed ? 0.96 : 1,
            duration: const Duration(milliseconds: 90),
            child: Opacity(
              opacity: _enabled ? 1 : 0.5,
              child: SkinPanel(
                assetPath: assetPath,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                borderRadius: BorderRadius.circular(16),
                fallback: _CodedButtonBackground(isSecondary: widget.isSecondary),
                child: content,
              ),
            ),
          ),
        ),
      );
    } else {
      button = _CodedButtonShell(
        isSecondary: widget.isSecondary,
        enabled: _enabled,
        pressed: _pressed,
        onTap: _enabled ? () => _handleTap(context) : null,
        onTapDown: _enabled ? () => setState(() => _pressed = true) : null,
        onTapUp: () => setState(() => _pressed = false),
        child: content,
      );
    }

    return widget.expanded
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

class _CodedButtonBackground extends StatelessWidget {
  const _CodedButtonBackground({required this.isSecondary});

  final bool isSecondary;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSecondary
        ? const Color(AppColors.surface)
        : const Color(AppColors.gold);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(isSecondary ? AppColors.gold : AppColors.goldDark),
          width: isSecondary ? 1.5 : 0,
        ),
      ),
      child: const SizedBox(width: double.infinity),
    );
  }
}

class _CodedButtonShell extends StatelessWidget {
  const _CodedButtonShell({
    required this.isSecondary,
    required this.enabled,
    required this.child,
    required this.pressed,
    this.onTap,
    this.onTapDown,
    this.onTapUp,
  });

  final bool isSecondary;
  final bool enabled;
  final bool pressed;
  final Widget child;
  final FutureOr<void> Function()? onTap;
  final VoidCallback? onTapDown;
  final VoidCallback? onTapUp;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSecondary
        ? const Color(AppColors.surface)
        : const Color(AppColors.gold);

    return AnimatedScale(
      scale: pressed ? 0.96 : 1,
      duration: const Duration(milliseconds: 90),
      child: Material(
        color: bgColor.withValues(alpha: enabled ? 1 : 0.5),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          onTapDown: onTapDown == null ? null : (_) => onTapDown!(),
          onTapUp: onTapUp == null ? null : (_) => onTapUp!(),
          onTapCancel: onTapUp,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Color(
                  isSecondary ? AppColors.gold : AppColors.goldDark,
                ),
                width: isSecondary ? 1.5 : 0,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
