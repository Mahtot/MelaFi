import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/finance_model.dart';
import '../../providers/finance_provider.dart';

class IncomeExpensesScreen extends ConsumerStatefulWidget {
  const IncomeExpensesScreen({super.key});

  @override
  ConsumerState<IncomeExpensesScreen> createState() =>
      _IncomeExpensesScreenState();
}

class _IncomeExpensesScreenState extends ConsumerState<IncomeExpensesScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _income;
  late TextEditingController _rent;
  late TextEditingController _food;
  late TextEditingController _transport;
  late TextEditingController _utilities;
  late TextEditingController _other;
  late TextEditingController _emergency;

  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final f = ref.read(financeProvider);
    _income = TextEditingController(text: f.income.toStringAsFixed(0));
    _rent = TextEditingController(text: f.rent.toStringAsFixed(0));
    _food = TextEditingController(text: f.food.toStringAsFixed(0));
    _transport = TextEditingController(text: f.transport.toStringAsFixed(0));
    _utilities = TextEditingController(text: f.utilities.toStringAsFixed(0));
    _other = TextEditingController(text: f.other.toStringAsFixed(0));
    _emergency =
        TextEditingController(text: f.emergencyFundCurrent.toStringAsFixed(0));
  }

  @override
  void dispose() {
    for (final c in [
      _income,
      _rent,
      _food,
      _transport,
      _utilities,
      _other,
      _emergency,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = FinanceModel(
      income: double.tryParse(_income.text) ?? 0,
      rent: double.tryParse(_rent.text) ?? 0,
      food: double.tryParse(_food.text) ?? 0,
      transport: double.tryParse(_transport.text) ?? 0,
      utilities: double.tryParse(_utilities.text) ?? 0,
      other: double.tryParse(_other.text) ?? 0,
      emergencyFundCurrent: double.tryParse(_emergency.text) ?? 0,
    );
    ref.read(financeProvider.notifier).update(updated);
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Budget saved!',
            style: GoogleFonts.poppins(color: AppColors.white)),
        backgroundColor: AppColors.success,
      ),
    );
    Future.delayed(const Duration(seconds: 2),
        () => mounted ? setState(() => _saved = false) : null);
  }

  @override
  Widget build(BuildContext context) {
    final finance = ref.watch(financeProvider);

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        title: const Text('Income & Budget'),
        automaticallyImplyLeading: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          children: [
            _SummaryBanner(finance: finance),
            const SizedBox(height: 24),
            _SectionHeader(
                icon: Icons.payments_outlined,
                label: 'Monthly Income',
                color: AppColors.success),
            const SizedBox(height: 12),
            _NumField(
                controller: _income,
                label: 'Total Income (ETB)',
                onChanged: (_) => setState(() {})),
            const SizedBox(height: 24),
            _SectionHeader(
                icon: Icons.receipt_long_outlined,
                label: 'Monthly Expenses',
                color: AppColors.error),
            const SizedBox(height: 12),
            _NumField(
                controller: _rent,
                label: 'Rent / Housing (ETB)',
                onChanged: (_) => setState(() {})),
            const SizedBox(height: 12),
            _NumField(
                controller: _food,
                label: 'Food & Groceries (ETB)',
                onChanged: (_) => setState(() {})),
            const SizedBox(height: 12),
            _NumField(
                controller: _transport,
                label: 'Transport (ETB)',
                onChanged: (_) => setState(() {})),
            const SizedBox(height: 12),
            _NumField(
                controller: _utilities,
                label: 'Utilities (ETB)',
                onChanged: (_) => setState(() {})),
            const SizedBox(height: 12),
            _NumField(
                controller: _other,
                label: 'Other Expenses (ETB)',
                onChanged: (_) => setState(() {})),
            const SizedBox(height: 24),
            _SectionHeader(
                icon: Icons.shield_outlined,
                label: 'Emergency Fund',
                color: AppColors.warning),
            const SizedBox(height: 12),
            _NumField(
                controller: _emergency,
                label: 'Current Emergency Savings (ETB)',
                onChanged: (_) => setState(() {})),
            const SizedBox(height: 28),
            _ExpensePieChart(finance: finance),
            const SizedBox(height: 28),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: Icon(_saved ? Icons.check : Icons.save_outlined),
                label: Text(_saved ? 'Saved!' : 'Save Budget'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  final FinanceModel finance;
  const _SummaryBanner({required this.finance});

  @override
  Widget build(BuildContext context) {
    final free = finance.freeMoney;
    final color = free >= 0 ? AppColors.success : AppColors.error;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _BannerStat(
              label: 'Total Income',
              value: 'ETB ${finance.income.toStringAsFixed(0)}',
              color: AppColors.success,
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.whiteOpacity40),
          Expanded(
            child: _BannerStat(
              label: 'Total Expenses',
              value: 'ETB ${finance.totalExpenses.toStringAsFixed(0)}',
              color: AppColors.error,
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.whiteOpacity40),
          Expanded(
            child: _BannerStat(
              label: 'Free Money',
              value: 'ETB ${free.toStringAsFixed(0)}',
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _BannerStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 10, color: AppColors.whiteOpacity60),
            textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color),
            textAlign: TextAlign.center),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _SectionHeader(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.white)),
      ],
    );
  }
}

class _NumField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onChanged;

  const _NumField(
      {required this.controller, required this.label, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: AppColors.white),
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Required';
        if (double.tryParse(v) == null) return 'Enter a valid number';
        return null;
      },
    );
  }
}

class _ExpensePieChart extends StatelessWidget {
  final FinanceModel finance;
  const _ExpensePieChart({required this.finance});

  @override
  Widget build(BuildContext context) {
    if (finance.totalExpenses <= 0) return const SizedBox.shrink();

    final colors = [
      AppColors.chartBlue,
      AppColors.gold,
      AppColors.chartTeal,
      AppColors.chartPurple,
      AppColors.chartPink,
    ];
    final breakdown = finance.expenseBreakdown;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Expense Breakdown',
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white)),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: Row(
              children: [
                Expanded(
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 36,
                      sections: List.generate(breakdown.length, (i) {
                        final amt =
                            (breakdown[i]['amount'] as double);
                        if (amt <= 0) return null;
                        return PieChartSectionData(
                          value: amt,
                          color: colors[i % colors.length],
                          radius: 52,
                          title: '',
                        );
                      }).whereType<PieChartSectionData>().toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(breakdown.length, (i) {
                    final name = breakdown[i]['name'] as String;
                    final amt = breakdown[i]['amount'] as double;
                    if (amt <= 0) return const SizedBox.shrink();
                    final pct =
                        (amt / finance.totalExpenses * 100).toStringAsFixed(0);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: colors[i % colors.length],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$name ($pct%)',
                            style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.whiteOpacity80),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
