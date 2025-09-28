// lib/providers/transaction_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';

class TransactionProvider with ChangeNotifier {
  static const String _kTransactionsKey = 'transactions_v1';
  static const String _kBudgetKey = 'monthly_budget_v1';
  static const String _kDarkModeKey = 'dark_mode_v1';

  List<TransactionModel> _transactions = [];
  double _monthlyBudget = 0.0;
  bool _isDarkMode = false;

  TransactionProvider() {
    _loadFromPrefs();
  }

  List<TransactionModel> get transactions => List.unmodifiable(_transactions);

  double get monthlyBudget => _monthlyBudget;
  bool get isDarkMode => _isDarkMode;

  // --- Totals (optionally filtered by month)
  double totalIncome({DateTime? forMonth}) {
    final list = _filterByMonth(forMonth);
    return list.where((t) => !t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
  }

  double totalExpense({DateTime? forMonth}) {
    final list = _filterByMonth(forMonth);
    return list.where((t) => t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
  }

  double balance({DateTime? forMonth}) {
    return totalIncome(forMonth: forMonth) - totalExpense(forMonth: forMonth);
  }

  // category breakdown for a month or all time
  Map<String, double> categoryBreakdown({DateTime? forMonth}) {
    final Map<String, double> map = {};
    final list = _filterByMonth(forMonth);
    for (var t in list.where((t) => t.isExpense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  List<TransactionModel> _filterByMonth(DateTime? forMonth) {
    if (forMonth == null) return _transactions;
    return _transactions.where((t) => t.date.year == forMonth.year && t.date.month == forMonth.month).toList();
  }

  // CRUD
  void addTransaction(TransactionModel tx) {
    _transactions.insert(0, tx); // newest first
    notifyListeners();
    _saveToPrefs();
  }

  void updateTransaction(String id, TransactionModel updated) {
    final idx = _transactions.indexWhere((t) => t.id == id);
    if (idx >= 0) {
      _transactions[idx] = updated;
      notifyListeners();
      _saveToPrefs();
    }
  }

  void deleteTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
    _saveToPrefs();
  }

  List<TransactionModel> search(String query, {DateTime? forMonth}) {
    final list = _filterByMonth(forMonth);
    if (query.trim().isEmpty) return list;
    return list.where((t) => t.title.toLowerCase().contains(query.toLowerCase())).toList();
  }

  // Budget
  void setMonthlyBudget(double amount) {
    _monthlyBudget = amount;
    notifyListeners();
    _saveToPrefs();
  }

  // Theme
  void setDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
    _saveToPrefs();
  }

  // Persistence
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final txString = prefs.getString(_kTransactionsKey);
    if (txString != null) {
      try {
        final List<dynamic> decoded = json.decode(txString);
        _transactions = decoded.map((e) => TransactionModel.fromMap(e as Map<String, dynamic>)).toList();
      } catch (e) {
        _transactions = [];
      }
    } else {
      _transactions = [];
    }

    _monthlyBudget = prefs.getDouble(_kBudgetKey) ?? 0.0;
    _isDarkMode = prefs.getBool(_kDarkModeKey) ?? false;
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(_transactions.map((t) => t.toMap()).toList());
    await prefs.setString(_kTransactionsKey, encoded);
    await prefs.setDouble(_kBudgetKey, _monthlyBudget);
    await prefs.setBool(_kDarkModeKey, _isDarkMode);
  }
}
