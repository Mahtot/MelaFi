import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/finance_model.dart';

final financeProvider =
    StateNotifierProvider<FinanceNotifier, FinanceModel>(
  (ref) => FinanceNotifier(),
);

class FinanceNotifier extends StateNotifier<FinanceModel> {
  FinanceNotifier() : super(FinanceModel.mockData) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('finance');
    if (raw != null) {
      state = FinanceModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
  }

  Future<void> update(FinanceModel finance) async {
    state = finance;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('finance', jsonEncode(finance.toJson()));
  }
}
