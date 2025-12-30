// lib/screens/detailed_transactions_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/transaction_provider.dart';
import '../models/transaction_model.dart';
import 'form_transaction_screen.dart';

class DetailedTransactionsScreen extends StatefulWidget {
  const DetailedTransactionsScreen({super.key});

  @override
  State<DetailedTransactionsScreen> createState() =>
      _DetailedTransactionsScreenState();
}

class _DetailedTransactionsScreenState extends State<DetailedTransactionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'All'; // State untuk filter kategori

  // State untuk Date Range Filter
  DateTime? _startDate;
  DateTime? _endDate;

  // Daftar Kategori dummy (Sesuaikan dengan kategori yang Anda gunakan)
  final List<String> _categories = [
    'All',
    'Food',
    'Transport',
    'Utilities',
    'Income',
    'Entertainment',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Formatter Rupiah (Sama seperti di HomeScreen)
  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Transactions",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Search feature coming soon!')),
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // 1. Tab Bar (All, Income, Expense)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Theme.of(context).primaryColor,
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Theme.of(
                  context,
                ).textTheme.bodyLarge?.color,
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Income'),
                  Tab(text: 'Expense'),
                ],
              ),
            ),
          ),

          // 2. Filter Kategori dan Tanggal
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                _buildCategoryFilter(),
                const SizedBox(width: 10),
                _buildDateRangeFilter(context),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Tab Bar View (List Transaksi)
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTransactionList('All'),
                _buildTransactionList('income'),
                _buildTransactionList('expense'),
              ],
            ),
          ),
        ],
      ),

      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormTransactionScreen()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCategory,
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          items: _categories.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value, style: GoogleFonts.poppins(fontSize: 14)),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedCategory = newValue!;
            });
          },
        ),
      ),
    );
  }

  // --- FUNGSI DATE RANGE FILTER YANG DIPERBARUI ---
  Widget _buildDateRangeFilter(BuildContext context) {
    // Teks yang ditampilkan pada filter
    String filterText = 'Date Range';
    if (_startDate != null && _endDate != null) {
      final formatter = DateFormat('dd/MM');
      filterText =
          '${formatter.format(_startDate!)} - ${formatter.format(
            // Cek jika _endDate adalah akhir hari, tampilkan tanggal hari itu saja
            _endDate!.day == _startDate!.day && _endDate!.month == _startDate!.month ? _startDate! : _endDate!,
          )}';
    } else if (_startDate != null) {
      filterText = DateFormat('dd/MM/yyyy').format(_startDate!);
    }

    return InkWell(
      onTap: () async {
        final initialRange = (_startDate != null && _endDate != null)
            ? DateTimeRange(
                start: _startDate!,
                end: _endDate!.subtract(
                  const Duration(hours: 23, minutes: 59, seconds: 59),
                ),
              ) // Kurangi agar picker menampilkan tanggal end yang benar
            : null;

        final newRange = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2000),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          currentDate: DateTime.now(),
          initialDateRange: initialRange,
          helpText: 'Select Date Range',
          saveText: 'Apply',
        );

        if (newRange != null) {
          setState(() {
            _startDate = newRange.start;
            // Penting: Set endDate ke akhir hari (23:59:59) untuk mencakup transaksi di hari terakhir
            _endDate = newRange.end.add(
              const Duration(hours: 23, minutes: 59, seconds: 59),
            );
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 20,
              color: (_startDate != null)
                  ? Theme.of(context).primaryColor
                  : Colors.grey,
            ),
            const SizedBox(width: 5),
            Text(
              filterText,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: (_startDate != null)
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: (_startDate != null)
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            // Tombol Clear Filter
            if (_startDate != null)
              InkWell(
                onTap: () {
                  setState(() {
                    _startDate = null;
                    _endDate = null;
                  });
                },
                child: const Padding(
                  padding: EdgeInsets.only(left: 4.0),
                  child: Icon(Icons.close, size: 16, color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList(String type) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        // Filter list berdasarkan tipe, kategori, DAN TANGGAL
        List<TransactionModel> displayList = provider.transactions.where((t) {
          // 1. Cek Type & Category
          bool typeMatch = type == 'All' || t.type == type;
          bool categoryMatch =
              _selectedCategory == 'All' ||
              (_selectedCategory == 'Income' && t.type == 'income') ||
              t.category == _selectedCategory;

          // 2. Cek Date Range
          bool dateMatch = true;
          if (_startDate != null && _endDate != null) {
            final transactionDate = DateTime.parse(t.date);

            // Logika Date Range: transactionDate harus berada dalam rentang [startDate, endDate]
            dateMatch =
                (transactionDate.isAfter(_startDate!) ||
                    transactionDate.isAtSameMomentAs(_startDate!)) &&
                (transactionDate.isBefore(_endDate!) ||
                    transactionDate.isAtSameMomentAs(_endDate!));
          }

          return typeMatch &&
              categoryMatch &&
              dateMatch; // Gabungkan semua filter
        }).toList();

        if (displayList.isEmpty) {
          return Center(
            child: Text(
              "No transactions found for these filters.",
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          );
        }

        // Kelompokkan berdasarkan tanggal
        Map<String, List<TransactionModel>> grouped = {};
        for (var item in displayList) {
          String dateKey;
          try {
            // Format tanggal yang dapat dibaca manusia
            dateKey = DateFormat(
              'MMM dd, yyyy',
            ).format(DateTime.parse(item.date));
          } catch (e) {
            dateKey = 'Unknown Date';
          }
          grouped.putIfAbsent(dateKey, () => []).add(item);
        }

        return ListView.builder(
          itemCount: grouped.keys.length,
          itemBuilder: (context, index) {
            String dateKey = grouped.keys.elementAt(index);
            List<TransactionModel> transactions = grouped[dateKey]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    dateKey,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                ...transactions.map(
                  (item) => _buildTransactionListItem(context, provider, item),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTransactionListItem(
    BuildContext context,
    TransactionProvider provider,
    TransactionModel item,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: item.type == 'income'
              ? Colors.green[100]
              : Colors.red[100],
          child: Icon(
            // --- KODE ICON YANG SUDAH DIPERBAIKI (TIDAK ADA LAGI ERROR SINTAKS) ---
            item.type == 'income' ? Icons.arrow_downward : Icons.arrow_upward,
            color: item.type == 'income' ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          item.title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(item.category),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${item.type == 'income' ? '+' : '-'} ${currency.format(item.amount)}",
              style: GoogleFonts.poppins(
                color: item.type == 'income' ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            // PopupMenuButton untuk Edit dan Delete
            PopupMenuButton(
              onSelected: (value) {
                if (value == 'edit') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormTransactionScreen(transaction: item),
                    ),
                  ).then((_) {
                    provider.loadTransactions();
                  });
                } else {
                  // Logika Delete
                  provider.deleteTransaction(item.id!);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
