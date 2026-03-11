import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../services/storage_service.dart';
import '../widgets/expense_list.dart';
import 'add_expense_screen.dart';

/// The main dashboard screen of the app.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Expense> _expenses = [];
  bool _isLoading = true;
  int _currentIndex = 0; // 0 = Home, 1 = Summary

  // ─── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final loaded = await StorageService.loadExpenses();
    if (loaded.isEmpty) {
      // Seed mock data on first launch so the user sees a functioning app.
      final mock = _generateMockData();
      await StorageService.saveExpenses(mock);
      setState(() {
        _expenses = mock;
        _isLoading = false;
      });
    } else {
      setState(() {
        _expenses = loaded;
        _isLoading = false;
      });
    }
  }

  /// Generates a set of realistic mock expenses spread across the last 30 days.
  List<Expense> _generateMockData() {
    final now = DateTime.now();
    int id = 1000;

    Expense mock(
        double amount, String cat, String desc, int daysAgo) {
      id++;
      return Expense(
        id: id.toString(),
        amount: amount,
        category: cat,
        description: desc,
        date: DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: daysAgo)),
      );
    }

    return [
      // Today
      mock(120, 'Food', 'Morning coffee & breakfast', 0),
      mock(45, 'Transport', 'Auto to office', 0),
      mock(250, 'Food', 'Team lunch at restaurant', 0),
      // Yesterday
      mock(500, 'Shopping', 'New headphones', 1),
      mock(80, 'Food', 'Evening snacks', 1),
      mock(150, 'Entertainment', 'Movie tickets', 1),
      // 2 days ago
      mock(1200, 'Bills', 'Electricity bill', 2),
      mock(60, 'Transport', 'Bus pass recharge', 2),
      // 3 days ago
      mock(350, 'Food', 'Groceries', 3),
      mock(200, 'Shopping', 'Books from store', 3),
      // 5 days ago
      mock(100, 'Entertainment', 'Spotify subscription', 5),
      mock(75, 'Food', 'Dinner takeaway', 5),
      // 7 days ago
      mock(3000, 'Bills', 'Internet bill', 7),
      mock(400, 'Shopping', 'Clothes shopping', 7),
      // 10 days ago
      mock(180, 'Transport', 'Uber ride', 10),
      mock(550, 'Food', 'Restaurant dinner', 10),
      // 14 days ago
      mock(900, 'Entertainment', 'Concert tickets', 14),
      mock(250, 'Other', 'Gift for friend', 14),
      // 20 days ago
      mock(2500, 'Bills', 'Phone bill', 20),
      mock(300, 'Shopping', 'Stationery', 20),
      // 25 days ago
      mock(450, 'Food', 'Birthday party food', 25),
      mock(600, 'Entertainment', 'Amusement park', 25),
      // 28 days ago
      mock(150, 'Transport', 'Train ticket', 28),
      mock(80, 'Other', 'Parking fee', 28),
    ];
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  List<Expense> get _sortedExpenses {
    final list = List<Expense>.from(_expenses);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get _todayTotal {
    final today = DateTime.now();
    return _expenses
        .where((e) =>
            e.date.year == today.year &&
            e.date.month == today.month &&
            e.date.day == today.day)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get _monthTotal {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get _allTimeTotal {
    return _expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, double> get _categoryTotals {
    final map = <String, double>{};
    for (final cat in Expense.categories) {
      final total = _expenses
          .where((e) => e.category == cat)
          .fold(0.0, (sum, e) => sum + e.amount);
      if (total > 0) map[cat] = total;
    }
    return map;
  }

  // ─── Actions ────────────────────────────────────────────────────────────────

  Future<void> _addExpense() async {
    final result = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
    );
    if (result != null) {
      setState(() => _expenses.add(result));
      await StorageService.saveExpenses(_expenses);
    }
  }

  Future<void> _deleteExpense(String id) async {
    setState(() => _expenses.removeWhere((e) => e.id == id));
    await StorageService.saveExpenses(_expenses);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Expense deleted'),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _currentIndex == 0
              ? _buildHome()
              : _buildSummary(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExpense,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Summary',
          ),
        ],
      ),
    );
  }

  // ─── Home tab ───────────────────────────────────────────────────────────────

  Widget _buildHome() {
    final colorScheme = Theme.of(context).colorScheme;
    final sorted = _sortedExpenses;

    return Column(
      children: [
        // Summary cards
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: "Today",
                  amount: _todayTotal,
                  icon: Icons.today,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  title: DateFormat('MMMM').format(DateTime.now()),
                  amount: _monthTotal,
                  icon: Icons.calendar_month,
                  color: colorScheme.tertiary,
                ),
              ),
            ],
          ),
        ),

        // Section header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              Text(
                'Recent Transactions',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              Text(
                '${sorted.length} items',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // Expense list
        Expanded(
          child: ExpenseList(
            expenses: sorted,
            onDelete: _deleteExpense,
          ),
        ),
      ],
    );
  }

  // ─── Summary tab ────────────────────────────────────────────────────────────

  Widget _buildSummary() {
    final colorScheme = Theme.of(context).colorScheme;
    final catTotals = _categoryTotals;
    // Sort categories by total descending
    final sortedCats = catTotals.keys.toList()
      ..sort((a, b) => catTotals[b]!.compareTo(catTotals[a]!));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total card
          Card(
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            color: colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Icon(Icons.account_balance_wallet,
                      size: 40, color: colorScheme.onPrimaryContainer),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Expenses',
                        style:
                            Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: colorScheme.onPrimaryContainer
                                      .withValues(alpha: 0.7),
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${_allTimeTotal.toStringAsFixed(2)}',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          Text(
            'Category Breakdown',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 12),

          // Category list
          ...sortedCats.map((cat) {
            final total = catTotals[cat]!;
            final fraction =
                _allTimeTotal > 0 ? total / _allTimeTotal : 0.0;
            final catColor = Expense.colorForCategory(cat);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                color: colorScheme.surface,
                surfaceTintColor: colorScheme.surfaceTint,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: catColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Expense.iconForCategory(cat),
                                color: catColor, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              cat,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            '₹${total.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 8,
                          backgroundColor: catColor.withValues(alpha: 0.12),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(catColor),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${(fraction * 100).toStringAsFixed(1)}%',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colorScheme.outline,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Small reusable widget for the summary cards on the Home tab
// ─────────────────────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '₹${amount.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
