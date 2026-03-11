import 'dart:convert';
import 'package:flutter/material.dart';

/// Represents a single expense entry.
class Expense {
  final String id;
  final double amount;
  final String category;
  final String description;
  final DateTime date;

  Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  /// Convert an Expense to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  /// Create an Expense from a JSON map.
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }

  /// Encode a list of expenses to a JSON string.
  static String encode(List<Expense> expenses) {
    return jsonEncode(expenses.map((e) => e.toJson()).toList());
  }

  /// Decode a JSON string into a list of expenses.
  static List<Expense> decode(String jsonString) {
    final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
    return jsonList
        .map((item) => Expense.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Category helpers
  // ---------------------------------------------------------------------------

  /// All available categories.
  static const List<String> categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Other',
  ];

  /// Map each category to a Material icon.
  static IconData iconForCategory(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_car;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Bills':
        return Icons.receipt_long;
      case 'Entertainment':
        return Icons.movie;
      case 'Other':
      default:
        return Icons.category;
    }
  }

  /// Map each category to a colour used for its icon circle.
  static Color colorForCategory(String category) {
    switch (category) {
      case 'Food':
        return Colors.orange;
      case 'Transport':
        return Colors.blue;
      case 'Shopping':
        return Colors.pink;
      case 'Bills':
        return Colors.teal;
      case 'Entertainment':
        return Colors.purple;
      case 'Other':
      default:
        return Colors.grey;
    }
  }
}
