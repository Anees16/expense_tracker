// lib/widgets/expense_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ExpenseChart extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;
  final Map<String, double> breakdown;

  const ExpenseChart({
    super.key,
    required this.totalIncome,
    required this.totalExpense,
    required this.breakdown,
  });

  @override
  Widget build(BuildContext context) {
    final total = totalIncome + totalExpense;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Align(alignment: Alignment.centerLeft, child: Text('Overview', style: TextStyle(fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: total == 0
                  ? const Center(child: Text('No data to show charts yet'))
                  : Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              centerSpaceRadius: 30,
                              sections: [
                                PieChartSectionData(
                                  value: totalIncome,
                                  title: '${((totalIncome / total) * 100).toStringAsFixed(0)}%',
                                  color: Colors.green,
                                  radius: 60,
                                  titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                                PieChartSectionData(
                                  value: totalExpense,
                                  title: '${((totalExpense / total) * 100).toStringAsFixed(0)}%',
                                  color: Colors.red,
                                  radius: 60,
                                  titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Categories (expenses)'),
                                const SizedBox(height: 8),
                                if (breakdown.isEmpty) const Text('No expense categories yet'),
                                ...breakdown.entries
                                    .map((e) => Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(child: Text(e.key)),
                                              Text('₹${e.value.toStringAsFixed(2)}'),
                                            ],
                                          ),
                                        ))
                                    .toList()
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
