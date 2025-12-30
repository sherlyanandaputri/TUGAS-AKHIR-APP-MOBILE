import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../providers/transaction_provider.dart';
import 'form_transaction_screen.dart';

// Catatan: Fungsi buildSummaryCard dan logikanya harus dipindahkan juga.

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // Fungsi _buildSummaryCard harus dipindahkan ke sini atau dibuat sebagai fungsi global
  Widget _buildSummaryCard(String title, double amount, Color color) {
    // ... Salin dan tempel kode _buildSummaryCard dari home_screen.dart di sini ...
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.poppins(color: Colors.grey[700])),
          const SizedBox(height: 8),
          Text(
            "\$${amount.toStringAsFixed(2)}",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // 1. Kolom Pencarian
                TextField(
                  onChanged: (value) => provider.searchTransaction(value),
                  decoration: InputDecoration(
                    hintText: "Search transactions...",
                    prefixIcon: const Icon(Icons.search),
                    fillColor: Theme.of(context).cardColor,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 2. Kartu Ringkasan (Income vs Expense)
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        "Income",
                        provider.totalIncome,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildSummaryCard(
                        "Expense",
                        provider.totalExpense,
                        Colors.red,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Recent Transactions",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // 3. Daftar Transaksi (ListView)
                Expanded(
                  child: provider.transactions.isEmpty
                      ? Center(
                          child: Text(
                            "No transactions found",
                            style: GoogleFonts.poppins(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: provider.transactions.length,
                          itemBuilder: (context, index) {
                            final item = provider.transactions[index];
                            // ... Salin dan tempel kode Card/ListTile di sini ...
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: item.type == 'income'
                                      ? Colors.green[100]
                                      : Colors.red[100],
                                  child: Icon(
                                    item.type == 'income'
                                        ? Icons.arrow_downward
                                        : Icons.arrow_upward,
                                    color: item.type == 'income'
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                title: Text(
                                  item.title,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  "${item.category} • ${DateFormat('MMM dd, yyyy').format(DateTime.parse(item.date))}",
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "${item.type == 'income' ? '+' : '-'} \$${item.amount.toStringAsFixed(0)}",
                                      style: GoogleFonts.poppins(
                                        color: item.type == 'income'
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    PopupMenuButton(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  FormTransactionScreen(
                                                    transaction: item,
                                                  ),
                                            ),
                                          );
                                        } else {
                                          provider.deleteTransaction(item.id!);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Edit'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
