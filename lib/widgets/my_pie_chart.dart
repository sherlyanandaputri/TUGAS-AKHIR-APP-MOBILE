// lib/widgets/my_pie_chart.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';

class MyPieChart extends StatelessWidget {
  const MyPieChart({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final totalExpense = provider.totalExpense;
    final totalIncome = provider.totalIncome;

    // Formatter untuk Rupiah (tanpa desimal)
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    if (totalExpense == 0 && totalIncome == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Text(
            "No transaction data to display.",
            style: GoogleFonts.poppins(color: Colors.grey),
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: AspectRatio(
          aspectRatio: 1.5,
          child: Row(
            children: <Widget>[
              // --- 1. GRAFIK PIE CHART ---
              Expanded(
                flex: 3,
                child: PieChart(
                  PieChartData(
                    sections: _buildMonthlySummarySections(
                      totalIncome,
                      totalExpense,
                    ),
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // --- 2. LEGEND (Ringkasan Samping) ---
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _buildLegendItem(
                      context,
                      'Income',
                      totalIncome,
                      Colors.green,
                      currency,
                    ),
                    const SizedBox(height: 12),
                    _buildLegendItem(
                      context,
                      'Expense',
                      totalExpense,
                      Colors.red,
                      currency,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper untuk membuat bagian-bagian Pie Chart
  List<PieChartSectionData> _buildMonthlySummarySections(
    double income,
    double expense,
  ) {
    final total = income + expense;

    if (total == 0) {
      return [];
    }

    final incomePercentage = (income / total) * 100;
    final expensePercentage = (expense / total) * 100;

    return [
      PieChartSectionData(
        color: Colors.green,
        value: income,
        title: income > 0 ? '${incomePercentage.toStringAsFixed(0)}%' : '',
        radius: 60,
        titleStyle: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.red,
        value: expense,
        title: expense > 0 ? '${expensePercentage.toStringAsFixed(0)}%' : '',
        radius: 60,
        titleStyle: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];
  }

  // Helper untuk membuat item Legend
  Widget _buildLegendItem(
    BuildContext context,
    String title,
    double amount,
    Color color,
    NumberFormat currency,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          currency.format(amount),
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black,
          ),
        ),
      ],
    );
  }
}
