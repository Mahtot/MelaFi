import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/goal_model.dart';

final goalsProvider =
    StateNotifierProvider<GoalsNotifier, List<GoalModel>>(
  (ref) => GoalsNotifier(),
);

class GoalsNotifier extends StateNotifier<List<GoalModel>> {
  GoalsNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('goals');
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      state = list
          .map((e) => GoalModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      state = [
        GoalModel(
          id: '1',
          name: 'Save 30,000 ETB',
          targetAmount: 30000,
          currentSavings: 5000,
          deadline: DateTime.now().add(const Duration(days: 180)),
        ),
      ];
      await _persist();
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'goals',
      jsonEncode(state.map((g) => g.toJson()).toList()),
    );
  }

  Future<void> addGoal(GoalModel goal) async {
    state = [...state, goal];
    await _persist();
  }

  Future<void> updateGoal(GoalModel goal) async {
    state = state.map((g) => g.id == goal.id ? goal : g).toList();
    await _persist();
  }

  Future<void> deleteGoal(String id) async {
    state = state.where((g) => g.id != id).toList();
    await _persist();
  }
}
