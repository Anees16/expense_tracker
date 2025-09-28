// lib/screens/add_edit_transaction_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final TransactionModel? existing;
  const AddEditTransactionScreen({super.key, this.existing});

  @override
  State<AddEditTransactionScreen> createState() => _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  bool _isExpense = true;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _titleCtrl.text = widget.existing!.title;
      _amountCtrl.text = widget.existing!.amount.toString();
      _categoryCtrl.text = widget.existing!.category;
      _isExpense = widget.existing!.isExpense;
      _date = widget.existing!.date;
    } else {
      _categoryCtrl.text = "General";
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 3650)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    final amountText = _amountCtrl.text.trim();
    final category = _categoryCtrl.text.trim().isEmpty ? 'General' : _categoryCtrl.text.trim();

    if (title.isEmpty || amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter title and amount')));
      return;
    }

    double? amount;
    try {
      amount = double.parse(amountText);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    final provider = Provider.of<TransactionProvider>(context, listen: false);

    if (widget.existing != null) {
      final updated = TransactionModel(
        id: widget.existing!.id,
        title: title,
        amount: amount,
        category: category,
        date: _date,
        isExpense: _isExpense,
      );
      provider.updateTransaction(widget.existing!.id, updated);
    } else {
      final newTx = TransactionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        amount: amount,
        category: category,
        date: _date,
        isExpense: _isExpense,
      );
      provider.addTransaction(newTx);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat.yMMMd().format(_date);
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Add Transaction' : 'Edit Transaction')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 8),
            TextField(
              controller: _amountCtrl,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 8),
            TextField(controller: _categoryCtrl, decoration: const InputDecoration(labelText: 'Category')),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(dateLabel),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: _isExpense,
                  onChanged: (v) => setState(() => _isExpense = v),
                ),
                const SizedBox(width: 6),
                const Text('Expense'),
              ],
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
