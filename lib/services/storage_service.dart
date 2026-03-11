import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

/// Handles reading and writing expenses to local storage via SharedPreferences.
class StorageService {
  static const String _storageKey = 'expenses';

  /// Load all saved expenses from local storage.
  static Future<List<Expense>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    return Expense.decode(jsonString);
  }

  /// Save the full list of expenses to local storage.
  static Future<void> saveExpenses(List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, Expense.encode(expenses));
  }

  /// Clear all expenses (useful for testing / reset).
  static Future<void> clearExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
