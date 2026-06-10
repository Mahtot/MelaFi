import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../models/goal_model.dart';

class GoalCard extends StatelessWidget {
  final GoalModel goal;
  final VoidCallback? onUpdate;
  final VoidCallback? onDelete;

  const GoalCard({
    super.key,
    required this.goal,
    this.onUpdate,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final pct = goal.progressPercent;
    final Color progressColor = pct >= 0.8
        ? AppColors.success
        : pct >= 0.5
            ? AppColors.gold
            : AppColors.chartBlue;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.whiteOpacity40.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  goal.name,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
              if (onUpdate != null)
                IconButton(
                  onPressed: onUpdate,
                  icon: const Icon(Icons.edit_outlined,
                      color: AppColors.gold, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              const SizedBox(width: 8),
              if (onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.error, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _AmountChip(
                  label: 'Saved',
                  value: goal.currentSavings,
                  color: progressColor),
              _AmountChip(
                  label: 'Target',
                  value: goal.targetAmount,
                  color: AppColors.whiteOpacity60),
            ],
          ),
          const SizedBox(height: 14),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: LinearGradient(
                      colors: [
                        progressColor.withValues(alpha: 0.7),
                        progressColor
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(pct * 100).toStringAsFixed(1)}% complete',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: progressColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${goal.monthsRemaining} months left',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.whiteOpacity60),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Monthly contribution: ETB ${goal.monthlyContribution.toStringAsFixed(0)}',
            style: GoogleFonts.poppins(
                fontSize: 12, color: AppColors.whiteOpacity60),
          ),
        ],
      ),
    );
  }
}

class _AmountChip extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _AmountChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11, color: AppColors.whiteOpacity60)),
        Text(
          'ETB ${value.toStringAsFixed(0)}',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
