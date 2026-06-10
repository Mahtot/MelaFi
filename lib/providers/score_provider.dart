import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'finance_provider.dart';
import 'goals_provider.dart';

final investableAmountProvider = Provider<double>((ref) {
  final finance = ref.watch(financeProvider);
  final goals = ref.watch(goalsProvider);

  final totalGoalContributions =
      goals.fold<double>(0, (sum, g) => sum + g.monthlyContribution);
  final investable =
      finance.freeMoney - totalGoalContributions - finance.emergencyFundTopUp;
  return investable.clamp(0, double.infinity);
});

final healthScoreProvider = Provider<int>((ref) {
  final finance = ref.watch(financeProvider);
  final goals = ref.watch(goalsProvider);
  final investable = ref.watch(investableAmountProvider);

  int score = 0;

  // Emergency fund: 30 pts
  if (finance.emergencyFundTarget > 0) {
    final efRatio =
        (finance.emergencyFundCurrent / finance.emergencyFundTarget)
            .clamp(0.0, 1.0);
    score += (efRatio * 30).round();
  }

  // Goal contributions: 40 pts
  if (goals.isNotEmpty) {
    final hitting = goals
        .where((g) => finance.freeMoney >= g.monthlyContribution)
        .length;
    score += ((hitting / goals.length) * 40).round();
  } else {
    score += 20;
  }

  // Investable amount: 30 pts
  if (investable > 0) score += 30;

  return score.clamp(0, 100);
});

final goalsProgressProvider = Provider<double>((ref) {
  final goals = ref.watch(goalsProvider);
  if (goals.isEmpty) return 0;
  final avg = goals.fold<double>(0, (s, g) => s + g.progressPercent) /
      goals.length;
  return avg.clamp(0.0, 1.0);
});
