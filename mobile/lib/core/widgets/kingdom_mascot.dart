import 'package:flutter/material.dart';
import 'package:kingdom_quest/app/theme/app_colors.dart';
import 'package:kingdom_quest/core/widgets/rpg_card.dart';
import 'package:kingdom_quest/l10n/app_localizations.dart';

/// Mascota animada del reino con mensajes motivadores.
class KingdomMascot extends StatefulWidget {
  const KingdomMascot({super.key, required this.level, required this.streak});

  final int level;
  final int streak;

  @override
  State<KingdomMascot> createState() => _KingdomMascotState();
}

class _KingdomMascotState extends State<KingdomMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  String _message(AppLocalizations l10n) {
    if (widget.streak >= 7) return l10n.kingdomMascotGreeting3;
    if (widget.level >= 3) return l10n.kingdomMascotGreeting2;
    return l10n.kingdomMascotGreeting1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return RpgCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.05).animate(
              CurvedAnimation(parent: _bounce, curve: Curves.easeInOut),
            ),
            child: const Text('🐉', style: TextStyle(fontSize: 44)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.kingdomMascotName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: const Color(AppColors.gold),
                  ),
                ),
                const SizedBox(height: 4),
                Text(_message(l10n), style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
