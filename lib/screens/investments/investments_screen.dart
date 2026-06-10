import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/score_provider.dart';
import '../../providers/finance_provider.dart';

class InvestmentsScreen extends ConsumerWidget {
  const InvestmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final investable = ref.watch(investableAmountProvider);
    final finance = ref.watch(financeProvider);
    final suggestions = _getSuggestions(investable);

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        title: const Text('Investment Suggestions'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          _InvestableCard(amount: investable, freeMoney: finance.freeMoney),
          const SizedBox(height: 28),
          if (investable <= 0) ...[
            _NoInvestableState(),
          ] else ...[
            Text(
              'Suggested for You',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Based on your ETB ${investable.toStringAsFixed(0)} monthly investable amount',
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppColors.whiteOpacity60),
            ),
            const SizedBox(height: 16),
            ...suggestions.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _InvestmentCard(suggestion: s),
                )),
            const SizedBox(height: 8),
            _DisclaimerBox(),
          ],
        ],
      ),
    );
  }

  List<_Suggestion> _getSuggestions(double amount) {
    if (amount <= 0) return [];

    if (amount < 2000) {
      return [
        _Suggestion(
          title: 'Iqub (Community Savings)',
          description:
              'Join a rotating savings group with trusted community members. Pool money together and each member receives the pot in turns. Zero fees, high trust, great for discipline.',
          riskLevel: 'Very Low',
          expectedReturn: 'N/A',
          minAmount: 500,
          icon: Icons.people_outline_rounded,
          color: AppColors.chartGreen,
        ),
        _Suggestion(
          title: 'High-Yield Savings Account',
          description:
              'Open a savings account at a cooperative or commercial bank offering above-average interest rates. Fully liquid and insured.',
          riskLevel: 'Very Low',
          expectedReturn: '7–12% p.a.',
          minAmount: 500,
          icon: Icons.savings_outlined,
          color: AppColors.chartBlue,
        ),
      ];
    }

    if (amount < 10000) {
      return [
        _Suggestion(
          title: 'Money Market Fund',
          description:
              'Invest in short-term debt instruments through licensed fund managers. Higher returns than a savings account with very low risk and good liquidity.',
          riskLevel: 'Low',
          expectedReturn: '10–14% p.a.',
          minAmount: 2000,
          icon: Icons.account_balance_outlined,
          color: AppColors.chartTeal,
        ),
        _Suggestion(
          title: 'Cooperative Bank Savings Plan',
          description:
              'Structured savings plan with a cooperative bank that offers locked-in rates. Your money grows consistently while you stay disciplined.',
          riskLevel: 'Very Low',
          expectedReturn: '8–11% p.a.',
          minAmount: 1000,
          icon: Icons.corporate_fare_rounded,
          color: AppColors.gold,
        ),
      ];
    }

    if (amount < 50000) {
      return [
        _Suggestion(
          title: 'Treasury Bills (T-Bills)',
          description:
              'Short-term government securities sold at a discount. Backed by the Ethiopian government — one of the safest investments available.',
          riskLevel: 'Very Low',
          expectedReturn: '12–16% p.a.',
          minAmount: 10000,
          icon: Icons.verified_outlined,
          color: AppColors.success,
        ),
        _Suggestion(
          title: 'Fixed Deposit',
          description:
              'Lock your money in a bank fixed deposit for 3–12 months and earn guaranteed, above-savings interest. Great for medium-term goals.',
          riskLevel: 'Very Low',
          expectedReturn: '10–14% p.a.',
          minAmount: 5000,
          icon: Icons.lock_clock_outlined,
          color: AppColors.chartPurple,
        ),
      ];
    }

    return [
      _Suggestion(
        title: 'Stocks & Equities',
        description:
            'Invest in shares of publicly listed Ethiopian companies through the Ethiopian Securities Exchange (ESX). Higher risk but strong long-term growth potential.',
        riskLevel: 'Medium–High',
        expectedReturn: '15–30%+ p.a.',
        minAmount: 50000,
        icon: Icons.candlestick_chart_outlined,
        color: AppColors.chartPink,
      ),
      _Suggestion(
        title: 'Mutual Funds',
        description:
            'Pool money with other investors into a diversified portfolio managed by professionals. Balances risk across multiple asset classes.',
        riskLevel: 'Medium',
        expectedReturn: '14–22% p.a.',
        minAmount: 20000,
        icon: Icons.pie_chart_outline_rounded,
        color: AppColors.gold,
      ),
      _Suggestion(
        title: 'Real Estate Fund',
        description:
            'Invest in a real estate fund or REIT for exposure to the booming Ethiopian property market without buying property outright.',
        riskLevel: 'Medium',
        expectedReturn: '15–25% p.a.',
        minAmount: 50000,
        icon: Icons.apartment_outlined,
        color: AppColors.chartTeal,
      ),
    ];
  }
}

class _Suggestion {
  final String title;
  final String description;
  final String riskLevel;
  final String expectedReturn;
  final double minAmount;
  final IconData icon;
  final Color color;

  const _Suggestion({
    required this.title,
    required this.description,
    required this.riskLevel,
    required this.expectedReturn,
    required this.minAmount,
    required this.icon,
    required this.color,
  });
}

class _InvestableCard extends StatelessWidget {
  final double amount;
  final double freeMoney;
  const _InvestableCard({required this.amount, required this.freeMoney});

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
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.trending_up_rounded,
                    color: AppColors.gold, size: 24),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Monthly Investable',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppColors.whiteOpacity60)),
                  Text(
                    'ETB ${amount.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Color(0xFF2A3555)),
          const SizedBox(height: 16),
          Text(
            'This is calculated as:\nFree Money – Goal Contributions – Emergency Fund Top-up',
            style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.whiteOpacity60,
                height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _InvestmentCard extends StatelessWidget {
  final _Suggestion suggestion;
  const _InvestmentCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: suggestion.color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: suggestion.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(suggestion.icon,
                    color: suggestion.color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  suggestion.title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            suggestion.description,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.whiteOpacity60,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Tag(
                  label: 'Risk: ${suggestion.riskLevel}',
                  color: _riskColor(suggestion.riskLevel)),
              const SizedBox(width: 8),
              _Tag(
                  label: 'Return: ${suggestion.expectedReturn}',
                  color: AppColors.success),
              const SizedBox(width: 8),
              _Tag(
                  label:
                      'Min: ETB ${suggestion.minAmount.toStringAsFixed(0)}',
                  color: AppColors.whiteOpacity60),
            ],
          ),
        ],
      ),
    );
  }

  Color _riskColor(String risk) {
    if (risk.contains('High')) return AppColors.error;
    if (risk.contains('Medium')) return AppColors.warning;
    return AppColors.success;
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: GoogleFonts.poppins(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500)),
    );
  }
}

class _NoInvestableState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.info_outline,
              size: 48, color: AppColors.warning.withValues(alpha: 0.7)),
          const SizedBox(height: 16),
          Text(
            'Not ready to invest yet',
            style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.white),
          ),
          const SizedBox(height: 10),
          Text(
            'Once your emergency fund is on track and goal contributions are covered, investable funds will appear here. Update your budget to see your potential.',
            style: GoogleFonts.poppins(
                color: AppColors.whiteOpacity60, fontSize: 13, height: 1.6),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _DisclaimerBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.whiteOpacity40.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: AppColors.whiteOpacity40.withValues(alpha: 0.1)),
      ),
      child: Text(
        '⚠️  These are educational suggestions only and do not constitute financial advice. Consult a licensed financial advisor before investing.',
        style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.whiteOpacity60,
            height: 1.5),
      ),
    );
  }
}
