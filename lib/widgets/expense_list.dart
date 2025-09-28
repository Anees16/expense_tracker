// lib/widgets/expense_list.dart
import 'package:flutter/material.dart';
import '../models/transaction.dart';

class ExpenseList extends StatelessWidget {
  final List<TransactionModel> transactions;
  final void Function(TransactionModel) onEdit;
  final void Function(TransactionModel) onDelete;

  const ExpenseList({
    super.key,
    required this.transactions,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return Card(
        child: SizedBox(
          height: 120,
          child: Center(child: Text('No transactions found')),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (ctx, i) {
        final tx = transactions[i];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: tx.isExpense ? Colors.red : Colors.green,
              child: Text(tx.title.isNotEmpty ? tx.title[0].toUpperCase() : '?'),
            ),
            title: Text(tx.title),
            subtitle: Text('${tx.category} • ${tx.date.toLocal().toString().split(' ')[0]}'),
            trailing: SizedBox(
              width: 140,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('₹${tx.amount.toStringAsFixed(2)}', style: TextStyle(color: tx.isExpense ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
                  IconButton(onPressed: () => onEdit(tx), icon: const Icon(Icons.edit)),
                  IconButton(onPressed: () => onDelete(tx), icon: const Icon(Icons.delete, color: Colors.red)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
