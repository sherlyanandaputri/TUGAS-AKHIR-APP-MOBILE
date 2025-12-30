import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import 'form_transaction_screen.dart';
import 'settings_screen.dart';
import 'report_screen.dart';
import 'detailed_transactions_screen.dart'; // <--- IMPORT BARU
import '../widgets/my_pie_chart.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => Provider.of<TransactionProvider>(
        context,
        listen: false,
      ).loadTransactions(),
    );
  }

  // Formatter untuk Rupiah (tanpa desimal)
  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final currentBalance = provider.totalIncome - provider.totalExpense;
        // Ambil 5 transaksi terbaru untuk Recent Transactions
        final recentTransactions = provider.transactions.take(5).toList();

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,

          appBar: AppBar(
            title: Text(
              "MoneyTrack",
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            actions: [
              // --- TOMBOL VIEW ALL TRANSACTIONS (LIST) ---
              IconButton(
                icon: const Icon(Icons.list_alt),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DetailedTransactionsScreen(),
                    ),
                  );
                },
              ),

              // --- TOMBOL REPORT ---
              IconButton(
                icon: const Icon(Icons.bar_chart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReportScreen()),
                  );
                },
              ),

              // --- TOMBOL SETTINGS ---
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
            ],
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                // --- 1. CURRENT BALANCE ---
                Text(
                  "Current Balance",
                  style: GoogleFonts.poppins(color: Colors.grey),
                ),
                Text(
                  currency.format(currentBalance),
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Kolom Pencarian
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

                // 3. Kartu Ringkasan (Income vs Expense)
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        "Income",
                        provider.totalIncome,
                        Colors.green,
                        currency,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildSummaryCard(
                        "Expense",
                        provider.totalExpense,
                        Colors.red,
                        currency,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // --- 4. GRAFIK PIE CHART (Monthly Summary) ---
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Monthly Summary",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const MyPieChart(),

                const SizedBox(height: 20),

                // 5. Daftar Transaksi (ListView)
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

                recentTransactions.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24.0),
                          child: Text(
                            "No transactions found",
                            style: GoogleFonts.poppins(color: Colors.grey),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount:
                            recentTransactions.length, // HANYA 5 TRANSAKSI
                        itemBuilder: (context, index) {
                          final item = recentTransactions[index];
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
                                    "${item.type == 'income' ? '+' : '-'} ${currency.format(item.amount)}",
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
              ],
            ),
          ),

          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.blue[800],
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FormTransactionScreen()),
            ),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(
    String title,
    double amount,
    Color color,
    NumberFormat currency,
  ) {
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
            currency.format(amount),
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
}
