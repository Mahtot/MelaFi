import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/user_provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/goals_provider.dart';
import '../../providers/score_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/health_score_ring.dart';
import '../../widgets/quote_card.dart';

const _quotes = [
  _Quote(
    text:
        'Do not save what is left after spending, but spend what is left after saving.',
    author: 'Warren Buffett',
  ),
  _Quote(
    text:
        'Financial freedom is available to those who learn about it and work for it.',
    author: 'Robert Kiyosaki',
  ),
  _Quote(
    text:
        'A budget is telling your money where to go instead of wondering where it went.',
    author: 'Dave Ramsey',
  ),
  _Quote(
    text: 'An investment in knowledge pays the best interest.',
    author: 'Benjamin Franklin',
  ),
  _Quote(
    text:
        'You must gain control over your money or the lack of it will forever control you.',
    author: 'Dave Ramsey',
  ),
  _Quote(
    text:
        'The secret to wealth is simple: find a way to do more for others than anyone else does.',
    author: 'Tony Robbins',
  ),
  _Quote(
    text:
        'Your financial future is created by what you do today, not tomorrow.',
    author: 'MelaFi',
  ),
];

class _Quote {
  final String text;
  final String author;
  const _Quote({required this.text, required this.author});
}

class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final finance = ref.watch(financeProvider);
    final goals = ref.watch(goalsProvider);
    final score = ref.watch(healthScoreProvider);
    final investable = ref.watch(investableAmountProvider);
    final goalsProgress = ref.watch(goalsProgressProvider);

    final weekOfYear = DateTime.now().difference(DateTime(DateTime.now().year)).inDays ~/ 7;
    final quote = _quotes[weekOfYear % _quotes.length];

    final totalGoalContributions =
        goals.fold<double>(0, (s, g) => s + g.monthlyContribution);

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: _AppBarBg(name: user?.name ?? 'User'),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded),
                onPressed: () async {
                  await ref.read(userProvider.notifier).logout();
                  if (context.mounted) context.go('/auth');
                },
                tooltip: 'Logout',
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Health Score
                _SectionLabel('Financial Health Score'),
                const SizedBox(height: 16),
                _HealthCard(score: score),
                const SizedBox(height: 28),

                // Quick Stats
                _SectionLabel('Monthly Overview'),
                const SizedBox(height: 16),
                _StatsGrid(
                  freeMoney: finance.freeMoney,
                  investable: investable,
                  goalsProgress: goalsProgress,
                  monthlyContribution: totalGoalContributions,
                ),
                const SizedBox(height: 28),

                // Emergency Fund
                _EmergencyFundCard(finance: finance),
                const SizedBox(height: 28),

                // Weekly Quote
                _SectionLabel('Weekly Wisdom'),
                const SizedBox(height: 16),
                QuoteCard(quote: quote.text, author: quote.author),
                const SizedBox(height: 8),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppBarBg extends StatelessWidget {
  final String name;
  const _AppBarBg({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkNavy, Color(0xFF0D1B35)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Hello, $name 👋',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
          Text(
            'Here\'s your financial overview',
            style: GoogleFonts.poppins(
                fontSize: 13, color: AppColors.whiteOpacity60),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
      ),
    );
  }
}

class _HealthCard extends StatelessWidget {
  final int score;
  const _HealthCard({required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E2A45), Color(0xFF16213E)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppColors.gold.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          HealthScoreRing(score: score, size: 130),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your Score',
                    style: GoogleFonts.poppins(
                        fontSize: 13, color: AppColors.whiteOpacity60)),
                const SizedBox(height: 4),
                Text(
                  '$score / 100',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 16),
                _ScoreLegend(label: 'Emergency Fund', pts: 30),
                const SizedBox(height: 6),
                _ScoreLegend(label: 'Goal Contributions', pts: 40),
                const SizedBox(height: 6),
                _ScoreLegend(label: 'Investable Amount', pts: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreLegend extends StatelessWidget {
  final String label;
  final int pts;
  const _ScoreLegend({required this.label, required this.pts});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
                color: AppColors.gold, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: AppColors.whiteOpacity60)),
        ),
        Text('$pts pts',
            style: GoogleFonts.poppins(
                fontSize: 11,
                color: AppColors.gold,
                fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final double freeMoney;
  final double investable;
  final double goalsProgress;
  final double monthlyContribution;

  const _StatsGrid({
    required this.freeMoney,
    required this.investable,
    required this.goalsProgress,
    required this.monthlyContribution,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: [
        StatCard(
          label: 'Free Money',
          value: 'ETB ${freeMoney.toStringAsFixed(0)}',
          icon: Icons.savings_outlined,
          valueColor:
              freeMoney > 0 ? AppColors.success : AppColors.error,
        ),
        StatCard(
          label: 'Investable',
          value: 'ETB ${investable.toStringAsFixed(0)}',
          icon: Icons.trending_up_rounded,
          iconColor: AppColors.chartBlue,
          valueColor: AppColors.chartBlue,
        ),
        StatCard(
          label: 'Goals Progress',
          value: '${(goalsProgress * 100).toStringAsFixed(0)}%',
          icon: Icons.flag_rounded,
          iconColor: AppColors.chartPurple,
          valueColor: AppColors.chartPurple,
        ),
        StatCard(
          label: 'Monthly to Goals',
          value: 'ETB ${monthlyContribution.toStringAsFixed(0)}',
          icon: Icons.rocket_launch_outlined,
          iconColor: AppColors.warning,
          valueColor: AppColors.warning,
        ),
      ],
    );
  }
}

class _EmergencyFundCard extends StatelessWidget {
  final dynamic finance;
  const _EmergencyFundCard({required this.finance});

  @override
  Widget build(BuildContext context) {
    final ratio =
        (finance.emergencyFundCurrent / finance.emergencyFundTarget)
            .clamp(0.0, 1.0) as double;
    final color = ratio >= 1.0
        ? AppColors.success
        : ratio >= 0.5
            ? AppColors.warning
            : AppColors.error;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_outlined, color: color, size: 22),
              const SizedBox(width: 10),
              Text('Emergency Fund',
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white)),
              const Spacer(),
              Text(
                '${(ratio * 100).toStringAsFixed(0)}%',
                style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                  height: 8,
                  decoration: BoxDecoration(
                      color: AppColors.cardDark,
                      borderRadius: BorderRadius.circular(4))),
              FractionallySizedBox(
                widthFactor: ratio,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ETB ${finance.emergencyFundCurrent.toStringAsFixed(0)} saved',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.whiteOpacity60),
              ),
              Text(
                'Target: ETB ${finance.emergencyFundTarget.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.whiteOpacity60),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
