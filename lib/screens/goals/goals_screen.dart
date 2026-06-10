import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/goal_model.dart';
import '../../providers/goals_provider.dart';
import '../../widgets/goal_card.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      appBar: AppBar(
        title: const Text('My Goals'),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showGoalDialog(context, ref, null),
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.darkNavy,
        icon: const Icon(Icons.add),
        label: Text('New Goal',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: goals.isEmpty
          ? _EmptyState(onAdd: () => _showGoalDialog(context, ref, null))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              itemCount: goals.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final goal = goals[i];
                return GoalCard(
                  goal: goal,
                  onUpdate: () => _showUpdateDialog(context, ref, goal),
                  onDelete: () => _confirmDelete(context, ref, goal.id),
                );
              },
            ),
    );
  }

  void _showGoalDialog(
      BuildContext context, WidgetRef ref, GoalModel? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _GoalForm(
        existing: existing,
        onSave: (goal) {
          if (existing == null) {
            ref.read(goalsProvider.notifier).addGoal(goal);
          } else {
            ref.read(goalsProvider.notifier).updateGoal(goal);
          }
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showUpdateDialog(
      BuildContext context, WidgetRef ref, GoalModel goal) {
    final ctrl = TextEditingController(
        text: goal.currentSavings.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Update Savings',
            style: GoogleFonts.poppins(
                color: AppColors.white, fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Update current savings for "${goal.name}"',
                style: GoogleFonts.poppins(
                    color: AppColors.whiteOpacity60, fontSize: 13)),
            const SizedBox(height: 16),
            TextFormField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.white),
              decoration:
                  const InputDecoration(labelText: 'Current Savings (ETB)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(ctrl.text);
              if (amount != null) {
                ref.read(goalsProvider.notifier).updateGoal(
                      goal.copyWith(currentSavings: amount),
                    );
              }
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete Goal',
            style: GoogleFonts.poppins(
                color: AppColors.white, fontWeight: FontWeight.w600)),
        content: Text('Are you sure you want to delete this goal?',
            style: GoogleFonts.poppins(color: AppColors.whiteOpacity60)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              ref.read(goalsProvider.notifier).deleteGoal(id);
              Navigator.pop(context);
            },
            child: Text('Delete',
                style: GoogleFonts.poppins(color: AppColors.white)),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.flag_outlined,
                size: 72, color: AppColors.gold.withValues(alpha: 0.4)),
            const SizedBox(height: 20),
            Text('No goals yet',
                style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white)),
            const SizedBox(height: 8),
            Text(
              'Set your first savings goal and start building your future.',
              style: GoogleFonts.poppins(
                  color: AppColors.whiteOpacity60, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Create Goal'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalForm extends StatefulWidget {
  final GoalModel? existing;
  final ValueChanged<GoalModel> onSave;
  const _GoalForm({this.existing, required this.onSave});

  @override
  State<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<_GoalForm> {
  final _form = GlobalKey<FormState>();
  late TextEditingController _name;
  late TextEditingController _target;
  late TextEditingController _current;
  DateTime _deadline = DateTime.now().add(const Duration(days: 180));

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _target =
        TextEditingController(text: e?.targetAmount.toStringAsFixed(0) ?? '');
    _current = TextEditingController(
        text: e?.currentSavings.toStringAsFixed(0) ?? '0');
    if (e != null) _deadline = e.deadline;
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _current.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.gold),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _deadline = d);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'New Goal' : 'Edit Goal',
              style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              style: const TextStyle(color: AppColors.white),
              decoration: const InputDecoration(labelText: 'Goal Name'),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Enter a goal name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _target,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.white),
              decoration:
                  const InputDecoration(labelText: 'Target Amount (ETB)'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (double.tryParse(v) == null) return 'Invalid number';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _current,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.white),
              decoration:
                  const InputDecoration(labelText: 'Current Savings (ETB)'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (double.tryParse(v) == null) return 'Invalid number';
                return null;
              },
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.whiteOpacity40.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        color: AppColors.gold, size: 18),
                    const SizedBox(width: 12),
                    Text(
                      'Deadline: ${_deadline.day}/${_deadline.month}/${_deadline.year}',
                      style: GoogleFonts.poppins(
                          color: AppColors.white, fontSize: 14),
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right,
                        color: AppColors.whiteOpacity60),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  widget.onSave(GoalModel(
                    id: widget.existing?.id ??
                        DateTime.now()
                            .millisecondsSinceEpoch
                            .toString(),
                    name: _name.text.trim(),
                    targetAmount: double.parse(_target.text),
                    currentSavings: double.parse(_current.text),
                    deadline: _deadline,
                  ));
                },
                child: const Text('Save Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
