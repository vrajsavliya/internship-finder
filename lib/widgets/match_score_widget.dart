import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MatchScoreWidget extends StatelessWidget {
  final int score;

  const MatchScoreWidget({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final isHighMatch = score > 80;
    final color = isHighMatch ? AppColors.success : AppColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '\$score% Match',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
