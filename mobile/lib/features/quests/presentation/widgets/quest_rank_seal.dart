import 'package:flutter/material.dart';
import 'package:kingdom_quest/core/constants/quest_rank.dart';

/// Sello de cera con rango de misión (A, B, C…).
class QuestRankSeal extends StatelessWidget {
  const QuestRankSeal({
    super.key,
    required this.rank,
    this.size = 44,
  });

  final QuestRank rank;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            rank.sealColor.withValues(alpha: 0.9),
            rank.sealColor,
            rank.sealColor.withValues(alpha: 0.7),
          ],
        ),
        border: Border.all(color: const Color(0xFF4A3728), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 4,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        rank.letter,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: size * 0.42,
          shadows: const [
            Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 2),
          ],
        ),
      ),
    );
  }
}
