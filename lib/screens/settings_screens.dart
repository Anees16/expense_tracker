// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _budgetCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final prov = Provider.of<TransactionProvider>(context, listen: false);
    _budgetCtrl.text = prov.monthlyBudget > 0 ? prov.monthlyBudget.toStringAsFixed(0) : '';
  }

  @override
  void dispose() {
    _budgetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<TransactionProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            SwitchListTile(
              value: prov.isDarkMode,
              onChanged: (v) => prov.setDarkMode(v),
              title: const Text('Dark mode'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _budgetCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Monthly Budget (leave empty to unset)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                final text = _budgetCtrl.text.trim();
                if (text.isEmpty) {
                  prov.setMonthlyBudget(0.0);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Budget cleared')));
                  return;
                }
                double? val;
                try {
                  val = double.parse(text);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid number')));
                  return;
                }
                prov.setMonthlyBudget(val);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Budget saved')));
              },
              child: const Text('Save Budget'),
            ),
          ],
        ),
      ),
    );
  }
}
