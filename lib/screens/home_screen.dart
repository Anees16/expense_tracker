// lib/screens/home_screen.dart
import 'package:expense_tracker/screens/settings_screens.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/expense_chart.dart';
import '../widgets/expense_list.dart';
import 'add_edit_transaction_screen.dart';
import '../models/transaction.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _selectedMonth; // null = all time
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _chooseMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      builder: (ctx, child) => child!,
    );
    if (picked != null) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month, 1);
      });
    }
  }

  void _clearMonth() {
    setState(() {
      _selectedMonth = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);
    final totalIncome = txProvider.totalIncome(forMonth: _selectedMonth);
    final totalExpense = txProvider.totalExpense(forMonth: _selectedMonth);
    final bal = txProvider.balance(forMonth: _selectedMonth);

    final searchQuery = _searchCtrl.text;
    final transactions = txProvider.search(searchQuery, forMonth: _selectedMonth);

    final budget = txProvider.monthlyBudget;
    final expenseForMonth = txProvider.totalExpense(forMonth: _selectedMonth ?? DateTime.now());

    final budgetProgress = (budget > 0) ? (expenseForMonth / budget).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // provider loads on init; force rebuild
          setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Month selector & search
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _chooseMonth,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(_selectedMonth == null
                        ? 'All Time'
                        : '${_selectedMonth!.year}-${_selectedMonth!.month.toString().padLeft(2, '0')}'),
                  ),
                  const SizedBox(width: 8),
                  if (_selectedMonth != null)
                    TextButton(onPressed: _clearMonth, child: const Text('Clear')),
                  const Spacer(),
                  IconButton(
                    onPressed: () => setState(() => txProvider.setDarkMode(!txProvider.isDarkMode)),
                    icon: Icon(txProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode),
                    tooltip: 'Toggle theme',
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Search field
              TextField(
                controller: _searchCtrl,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search transactions by title',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 12),

              // Summary Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Balance', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text('₹${bal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('Income'),
                              Text('₹${totalIncome.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
                              const SizedBox(height: 6),
                              const Text('Expense'),
                              Text('₹${totalExpense.toStringAsFixed(2)}', style: const TextStyle(color: Colors.red)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Budget progress
                      if (budget > 0)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Budget: ₹${budget.toStringAsFixed(0)}'),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(value: budgetProgress),
                            const SizedBox(height: 6),
                            Text('Used: ₹${expenseForMonth.toStringAsFixed(2)} (${(budgetProgress * 100).toStringAsFixed(0)}%)'),
                            if (budgetProgress >= 0.9) ...[
                              const SizedBox(height: 6),
                              Row(children: const [
                                Icon(Icons.warning, color: Colors.orange),
                                SizedBox(width: 6),
                                Expanded(child: Text('You have used over 90% of your budget this month', style: TextStyle(color: Colors.orange)))
                              ])
                            ]
                          ],
                        )
                      else
                        const Text('Set a monthly budget in settings to track spending.'),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Charts
              ExpenseChart(
                totalIncome: totalIncome,
                totalExpense: totalExpense,
                breakdown: txProvider.categoryBreakdown(forMonth: _selectedMonth),
              ),

              const SizedBox(height: 12),

              // Transaction list widget
              ExpenseList(
                transactions: transactions,
                onEdit: (TransactionModel tx) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditTransactionScreen(existing: tx)));
                },
                onDelete: (TransactionModel tx) {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete transaction?'),
                      content: const Text('Are you sure you want to delete this transaction?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () {
                            Provider.of<TransactionProvider>(context, listen: false).deleteTransaction(tx.id);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted')));
                          },
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditTransactionScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
